"""
Module for parsing Terraform HTML documentation into markdown and structured JSON.
"""

import json
import logging
import os
import re
from bs4 import BeautifulSoup

# Set up module logger
logger = logging.getLogger(__name__)


class HTMLDocParser:
    """A parser that focuses on preserving all content from Terraform docs."""

    def __init__(self, html_content):
        """
        Initialize the parser with HTML content.

        Args:
            html_content (str): HTML content to parse
        """
        logger.debug("Initializing SimpleDocParser")
        self.soup = BeautifulSoup(html_content, 'html.parser')
        self.provider_doc = self.soup.select_one('div.markdown#provider-doc')

        if self.provider_doc:
            logger.debug("Provider documentation section found")
        else:
            logger.warning("Provider documentation section not found in HTML")

    def extract_documentation_summary(self):
        """
        Extract markdown representation of the entire doc including all code examples.

        Returns:
            str: Markdown representation of the document
        """
        logger.debug("Extracting documentation summary")
        if not self.provider_doc:
            logger.error("Cannot extract documentation: Provider doc section not found")
            return "# Error: Provider documentation not found"

        # Start with empty markdown string
        markdown = ""
        element_counts = {'headings': 0, 'paragraphs': 0, 'lists': 0, 'code_blocks': 0}

        # Process all elements sequentially
        for element in self.provider_doc.find_all(['h1', 'h2', 'h3', 'h4', 'h5', 'p', 'ul', 'ol', 'div']):
            # Headings
            if element.name.startswith('h'):
                level = int(element.name[1])
                markdown += f"\n{'#' * level} {element.text.strip()}\n\n"
                element_counts['headings'] += 1

            # Paragraphs
            elif element.name == 'p':
                markdown += f"{element.text.strip()}\n\n"
                element_counts['paragraphs'] += 1

            # Lists
            elif element.name in ['ul', 'ol']:
                list_items = element.find_all('li')
                logger.debug(f"Processing list with {len(list_items)} items")
                element_counts['lists'] += 1

                for li in list_items:
                    # Process the list item correctly with all its inline code
                    markdown += f"- {self._process_inline_code(li)}\n"
                markdown += "\n"

            # Code blocks
            elif element.name == 'div' and 'code-wrapper-with-cp-btn' in element.get('class', []):
                code_tag = element.find('code')
                if code_tag:
                    # Determine language
                    lang = "hcl"
                    class_list = code_tag.get('class', [])
                    if class_list and 'language-' in class_list[0]:
                        lang = class_list[0].replace('language-', '')

                    # Extract code and clean it
                    code_text = code_tag.get_text()
                    # Remove span tags used for syntax highlighting
                    code_text = re.sub(r'<span[^>]*>|</span>', '', code_text)

                    element_counts['code_blocks'] += 1
                    markdown += f"```{lang}\n{code_text.strip()}\n```\n\n"

        logger.info(f"Extracted markdown content with {element_counts['headings']} headings, "
                   f"{element_counts['paragraphs']} paragraphs, {element_counts['lists']} lists, "
                   f"and {element_counts['code_blocks']} code blocks")
        return markdown.strip()

    def _process_inline_code(self, element):
        """
        Process an element with potential inline code tags to properly format for markdown.

        Args:
            element (BeautifulSoup.Tag): The BeautifulSoup element to process

        Returns:
            str: Processed text with correctly formatted inline code
        """
        # This method handles inline code tags by processing the element contents recursively
        result = ""

        # Process all child nodes of the element
        for child in element.children:
            # If it's a code tag, wrap content in backticks
            if child.name == 'code':
                result += f"`{child.get_text()}`"
            # If it's a string (NavigableString), just add it
            elif isinstance(child, str):
                result += child
            # If it's some other tag (but not code), process its content
            elif child.name and child.name != 'code':
                result += self._process_inline_code(child)

        return result.strip()

    def extract_resource_info(self):
        """
        Extract basic resource info with all examples preserved.

        Returns:
            dict: Structured resource information
        """
        logger.debug("Extracting resource information")
        if not self.provider_doc:
            logger.error("Cannot extract resource info: Provider doc section not found")
            return {"error": "Provider documentation not found"}

        result = {
            "resource_name": "",
            "description": "",
            "examples": [],
            "arguments": []
        }

        # Resource name (h1)
        h1 = self.provider_doc.find('h1')
        if h1:
            result["resource_name"] = h1.text.strip()
            logger.debug(f"Found resource name: {result['resource_name']}")
        else:
            logger.warning("No h1 heading found for resource name")

        # Description (first p after h1)
        if h1 and h1.find_next('p'):
            result["description"] = h1.find_next('p').text.strip()
            logger.debug(f"Found resource description ({len(result['description'])} chars)")
        else:
            logger.warning("No description paragraph found after h1")

        # Find all code examples
        current_section = None
        for element in self.provider_doc.find_all(['h2', 'h3', 'div']):
            # Track section headers
            if element.name in ['h2', 'h3']:
                current_section = element.text.strip()

            # Find code blocks
            elif element.name == 'div' and 'code-wrapper-with-cp-btn' in element.get('class', []):
                code_tag = element.find('code')
                if code_tag and current_section:
                    code_text = code_tag.get_text()
                    # Clean up syntax highlighting
                    code_text = re.sub(r'<span[^>]*>|</span>', '', code_text)

                    result["examples"].append({
                        "title": current_section,
                        "code": code_text.strip()
                    })
                    logger.debug(f"Found code example in section: {current_section}")

        # Extract arguments
        arg_section = None
        for h2 in self.provider_doc.find_all('h2'):
            if 'argument' in h2.text.lower():
                arg_section = h2
                break

        if arg_section:
            ul = arg_section.find_next('ul')
            if ul:
                for li in ul.find_all('li'):
                    code = li.find('code')
                    if code:
                        arg_name = code.text.strip()
                        is_required = '(Required)' in li.text
                        description = li.text.replace(arg_name, '', 1).strip()

                        result["arguments"].append({
                            "name": arg_name,
                            "required": is_required,
                            "description": description
                        })
                        logger.debug(f"Found argument: {arg_name} (Required: {is_required})")

        logger.info(f"Extracted resource info with {len(result['examples'])} examples and "
                  f"{len(result['arguments'])} arguments")
        return result


def process_documentation_files(input_dir, output_dir, logger=None):
    """
    Process all HTML documentation files in a directory and convert to markdown and JSON.

    Args:
        input_dir (str): Directory containing HTML documentation files
        output_dir (str): Directory to save converted files
        logger (logging.Logger, optional): Logger instance

    Returns:
        int: Number of files processed
    """
    if logger is None:
        logger = logging.getLogger(__name__)

    logger.info(f"Processing documentation files from {input_dir} to {output_dir}")

    # Create output directory if it doesn't exist
    os.makedirs(output_dir, exist_ok=True)
    logger.debug(f"Ensured output directory exists: {output_dir}")

    processed_count = 0
    error_count = 0

    # Get list of HTML files
    html_files = [f for f in os.listdir(input_dir) if f.endswith('.html')]
    logger.info(f"Found {len(html_files)} HTML files to process")

    # Process each HTML file
    for filename in html_files:
        logger.info(f"Processing file: {filename}")
        input_path = os.path.join(input_dir, filename)

        try:
            with open(input_path, 'r', encoding='utf-8') as f:
                html_content = f.read()
                logger.debug(f"Read {len(html_content)} bytes from {filename}")

            parser = HTMLDocParser(html_content)

            # Extract summary and resource info
            documentation_summary = parser.extract_documentation_summary()
            resource_info = parser.extract_resource_info()

            # Save outputs
            resource_name = resource_info.get('resource_name', '').replace('Resource: ', '').strip()
            if not resource_name:
                resource_name = os.path.splitext(filename)[0]
                logger.warning(f"No resource name found, using filename: {resource_name}")
            else:
                logger.debug(f"Using resource name: {resource_name}")

            # Save markdown summary with ALL content
            md_filename = f"{resource_name}_summary.md"
            md_path = os.path.join(output_dir, md_filename)
            with open(md_path, 'w', encoding='utf-8') as f:
                f.write(documentation_summary)
            logger.debug(f"Saved markdown summary to {md_filename}")

            # Save structured JSON
            json_filename = f"{resource_name}_data.json"
            json_path = os.path.join(output_dir, json_filename)
            with open(json_path, 'w', encoding='utf-8') as f:
                json.dump(resource_info, f, indent=2)
            logger.debug(f"Saved JSON data to {json_filename}")

            processed_count += 1

        except Exception as e:
            logger.error(f"Error processing {filename}: {str(e)}")
            error_count += 1

    logger.info(f"Processing complete. Successfully processed {processed_count} files. "
               f"Errors encountered: {error_count}")
    return processed_count