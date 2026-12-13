"""
Module for parsing Terraform HTML documentation into structured JSON.
"""

import json
import logging
import os
import re
from bs4 import BeautifulSoup

# Set up module logger
logger = logging.getLogger(__name__)


class HTMLDocParser:
    """A parser that extracts specific sections from Terraform docs."""

    def __init__(self, html_content):
        """
        Initialize the parser with HTML content.

        Args:
            html_content (str): HTML content to parse
        """
        logger.debug("Initializing HTMLDocParser")
        self.soup = BeautifulSoup(html_content, 'html.parser')
        self.provider_doc = self.soup.select_one('div.markdown#provider-doc')

        if self.provider_doc:
            logger.debug("Provider documentation section found")
        else:
            logger.warning("Provider documentation section not found in HTML")

    def extract_resource_info(self):
        """
        Extract resource information focusing on specific sections.

        Returns:
            dict: Structured resource information
        """
        logger.debug("Extracting resource information")
        if not self.provider_doc:
            logger.error("Cannot extract resource info: Provider doc section not found")
            return {"error": "Provider documentation not found"}

        # Initialize the result structure
        result = {
            "resource": {
                "name": "",
                "description": ""
            },
            "examples": [],
            "argument_reference": [],
            "attribute_reference": []
        }

        # Resource name (h1) and description
        h1 = self.provider_doc.find('h1')
        if h1:
            resource_name = h1.text.strip().replace('Resource: ', '')
            result["resource"]["name"] = resource_name
            logger.debug(f"Found resource name: {resource_name}")
        else:
            logger.warning("No h1 heading found for resource name")

        # Description (first p after h1)
        if h1 and h1.find_next('p'):
            result["resource"]["description"] = h1.find_next('p').text.strip()
            logger.debug(f"Found resource description")
        else:
            logger.warning("No description paragraph found after h1")

        # Process each main section (h2)
        for h2 in self.provider_doc.find_all('h2'):
            section_title = h2.text.strip()

            # Process Example Usage section
            if "Example Usage" in section_title:
                logger.debug("Processing Example Usage section")
                self._extract_examples(h2, result)

            # Process Argument Reference section
            elif "Argument Reference" in section_title:
                logger.debug("Processing Argument Reference section")
                self._extract_arguments(h2, result)

            # Process Attribute Reference section
            elif "Attribute Reference" in section_title:
                logger.debug("Processing Attribute Reference section")
                self._extract_attributes(h2, result)

        logger.info(f"Extracted resource info with {len(result['examples'])} examples, "
                    f"{len(result['argument_reference'])} arguments, and "
                    f"{len(result['attribute_reference'])} attributes")
        return result

    def _extract_examples(self, h2_element, result):
        """
        Extract code examples from the Example Usage section and additional example sections.

        Args:
            h2_element: BeautifulSoup element for the Example Usage h2
            result: Dict to update with examples
        """
        # Find all h2s that might contain examples
        all_h2s = self.provider_doc.find_all('h2')
        arg_ref_h2 = None

        # Find the Argument Reference h2 to know where examples end
        for h2 in all_h2s:
            if "Argument Reference" in h2.text:
                arg_ref_h2 = h2
                break

        # If we didn't find the Argument Reference h2, use the last h2 as the boundary
        if not arg_ref_h2 and len(all_h2s) > 1:
            arg_ref_h2 = all_h2s[-1]

        # Collect all h2s between Example Usage and Argument Reference
        example_h2s = []
        collecting = False

        for h2 in all_h2s:
            if h2 == h2_element:
                collecting = True
                example_h2s.append(h2)
            elif h2 == arg_ref_h2:
                collecting = False
            elif collecting:
                example_h2s.append(h2)

        # Process each h2 section that might contain examples
        for example_h2 in example_h2s:
            self._extract_examples_from_section(example_h2, result)

    def _extract_examples_from_section(self, h2_element, result):
        """
        Extract examples from a single section.

        Args:
            h2_element: BeautifulSoup element for a h2 that might contain examples
            result: Dict to update with examples
        """
        current_example = h2_element.text.strip()
        if current_example == "Example Usage":
            current_example = "Example"  # Default title for general examples

        # Find the next h2
        next_h2 = h2_element.find_next('h2')

        # Get all elements between this h2 and the next h2
        elements = []
        current = h2_element.next_sibling

        while current and (next_h2 is None or current != next_h2):
            if hasattr(current, 'name') and (current.name in ['h3', 'h4'] or
                  (current.name == 'div' and 'code-wrapper-with-cp-btn' in current.get('class', []))):
                elements.append(current)
            current = current.next_sibling

        # Keep track if we've seen any h3s/h4s (to handle unlabeled examples)
        has_headings = False
        found_code_after_h2 = False

        # Track the current heading at each level
        current_h3 = None
        current_h4 = None

        for element in elements:
            # If it's an h3, set the current example title
            if hasattr(element, 'name') and element.name == 'h3':
                current_h3 = element.text.strip()
                current_h4 = None  # Reset h4 when we see a new h3
                current_example = current_h3
                has_headings = True

            # If it's an h4, set the current example title under the current h3
            elif hasattr(element, 'name') and element.name == 'h4':
                current_h4 = element.text.strip()
                # Use hierarchical title if we have both h3 and h4
                if current_h3:
                    current_example = f"{current_h3} - {current_h4}"
                else:
                    current_example = current_h4
                has_headings = True

            # If it's a code block, add it to examples
            elif hasattr(element, 'name') and element.name == 'div' and 'code-wrapper-with-cp-btn' in element.get('class', []):
                code_tag = element.find('code')
                if code_tag:
                    code_text = code_tag.get_text()
                    # Clean up syntax highlighting
                    code_text = re.sub(r'<span[^>]*>|</span>', '', code_text)

                    # If this is the first code block right after the h2 and we haven't seen any h3s,
                    # use the h2's title as the example title
                    if not has_headings and not found_code_after_h2:
                        found_code_after_h2 = True

                    result["examples"].append({
                        "title": current_example,
                        "code": code_text.strip()
                    })
                    logger.debug(f"Found code example: {current_example}")

    def _extract_arguments(self, h2_element, result):
        """
        Extract arguments from the Argument Reference section.

        Args:
            h2_element: BeautifulSoup element for the Argument Reference h2
            result: Dict to update with arguments
        """
        logger.debug("Extracting arguments from Argument Reference section")

        # Get all headings (h3, h4, h5) that follow this h2 until the next h2
        next_h2 = h2_element.find_next('h2')

        # Find all headings between h2_element and next_h2
        headings = []
        current = h2_element.next_sibling

        while current and (next_h2 is None or current != next_h2):
            if hasattr(current, 'name') and current.name in ['h3', 'h4', 'h5']:
                headings.append(current)
            current = current.next_sibling

        # Create a hierarchical map of all blocks by their names
        block_map = self._build_block_hierarchy(headings)

        # Look for all UL elements after the h2 and before the next h2
        # Some argument reference sections have multiple ULs (required vs optional)
        uls = []
        current = h2_element.next_sibling

        while current and (next_h2 is None or current != next_h2):
            if hasattr(current, 'name') and current.name == 'ul':
                uls.append(current)
            current = current.next_sibling

        if not uls:
            logger.warning("No argument lists found in Argument Reference section")
            return

        # Track arguments to avoid duplicates from option lists
        seen_args = set()

        # Process each UL to extract arguments
        for ul in uls:
            self._process_arg_list(ul, result, block_map, headings, seen_args)

    def _process_arg_list(self, ul, result, block_map, headings, seen_args, parent_arg=None):
        """
        Process a list of arguments from a UL element.

        Args:
            ul: BeautifulSoup element for the UL
            result: Dict to update with arguments
            block_map: Map of block names to their details
            headings: List of all headings
            seen_args: Set of argument names already processed
            parent_arg: Parent argument if this is an option list
        """
        for li in ul.find_all('li', recursive=False):
            # Find the first code tag which is the argument name
            code_tags = li.find_all('code')
            if not code_tags:
                continue

            # Use the first code tag as the argument name
            arg_name = code_tags[0].text.strip()

            # Skip if we've already seen this argument
            if arg_name in seen_args and not parent_arg:
                continue

            # Mark as seen to avoid duplicates
            seen_args.add(arg_name)

            is_required = 'Required' in li.text
            description = li.text.replace(code_tags[0].text, '', 1).strip()

            # Remove leading/trailing parentheses that might be in the description
            description = re.sub(r'^\s*\([^)]*\)\s*', '', description).strip()

            # Check if this is a list of options (nested UL)
            nested_ul = li.find('ul')

            # If this argument has options, add them to the description
            if nested_ul and not parent_arg:
                # Don't process option lists as separate arguments
                # Instead, include them in the parent argument's description
                option_names = []

                # For each li in the nested ul, extract only the first code tag as the option name
                for option_li in nested_ul.find_all('li', recursive=False):
                    option_code_tags = option_li.find_all('code')
                    if option_code_tags:
                        # Use only the first code tag in each option li as the option name
                        option_names.append(option_code_tags[0].text.strip())

                # Determine if this is a block by checking if it's in our block map
                is_block = arg_name in block_map

                arg_info = {
                    "name": arg_name,
                    "description": description,
                    "required": is_required,
                    "type": "block" if is_block else "argument",
                }

                # If it has options, add them to the argument info
                if option_names:
                    arg_info["options"] = option_names

                # If it's a block, find its nested arguments recursively
                if is_block:
                    arg_info["arguments"] = self._extract_block_arguments_recursive(arg_name, block_map, headings, seen_args)

                # Add to the main result if not a nested option
                if not parent_arg:
                    result["argument_reference"].append(arg_info)
                    logger.debug(f"Found argument: {arg_name} (Required: {is_required}, Block: {is_block})")

            elif not nested_ul:
                # Determine if this is a block by checking if it's in our block map
                is_block = arg_name in block_map

                arg_info = {
                    "name": arg_name,
                    "description": description,
                    "required": is_required,
                    "type": "block" if is_block else "argument"
                }

                # If it's a block, find its nested arguments recursively
                if is_block:
                    arg_info["arguments"] = self._extract_block_arguments_recursive(arg_name, block_map, headings, seen_args)

                # Add to the main result if not a nested option
                if not parent_arg:
                    result["argument_reference"].append(arg_info)
                    logger.debug(f"Found argument: {arg_name} (Required: {is_required}, Block: {is_block})")

    def _build_block_hierarchy(self, headings):
        """
        Build a hierarchical map of blocks and their nested blocks.

        Args:
            headings: List of h3, h4, h5 elements

        Returns:
            dict: Map of block names to their details
        """
        block_map = {}

        for heading in headings:
            # Extract the block name from heading text
            heading_text = heading.text.strip()
            block_name = self._extract_block_name_from_heading(heading_text)

            if block_name:
                # Get next ul that contains the block's arguments
                ul = heading.find_next('ul')
                if ul:
                    block_map[block_name] = {
                        'heading': heading,
                        'heading_level': int(heading.name[1]),  # h3 -> 3, h4 -> 4, etc.
                        'ul': ul
                    }

        return block_map

    def _extract_block_name_from_heading(self, heading_text):
        """
        Extract block name from heading text, handling different heading formats.

        Args:
            heading_text: Text content of a heading element

        Returns:
            str: The extracted block name or None
        """
        # Strip any anchor or ID information
        heading_text = re.sub(r'<a[^>]*>.*?</a>', '', heading_text)
        heading_text = heading_text.strip()

        # Check if this is a configuration block heading
        if 'Block' in heading_text:
            # Handle patterns like "tls_config Configuration Block" or "studio_web_portal_settings Block"
            match = re.search(r'`?([a-z0-9_]+)`?\s+(Configuration\s+)?Block', heading_text)
            if match:
                return match.group(1)

        # Handle direct block references like "user_settings"
        match = re.search(r'^([a-z0-9_]+)$', heading_text)
        if match:
            return match.group(1)

        # Handle backticked block names like "`app_lifecycle_management` Block"
        match = re.search(r'`([a-z0-9_]+)`', heading_text)
        if match:
            return match.group(1)

        return heading_text.lower().replace(' ', '_').replace('-', '_')

    def _extract_block_arguments_recursive(self, block_name, block_map, headings, seen_args=None):
        """
        Extract arguments for a block recursively, handling nested blocks.

        Args:
            block_name: Name of the block to find arguments for
            block_map: Map of block names to their details
            headings: List of all headings
            seen_args: Set of argument names already processed

        Returns:
            list: List of argument dictionaries for this block
        """
        if seen_args is None:
            seen_args = set()

        if block_name not in block_map:
            logger.warning(f"Could not find heading for block {block_name}")
            return []

        block_info = block_map[block_name]
        block_ul = block_info['ul']
        block_args = []

        if not block_ul:
            logger.warning(f"No argument list found for block {block_name}")
            return block_args

        # Process each argument in the list
        for li in block_ul.find_all('li', recursive=False):
            # Find the first code tag which is the argument name
            code_tags = li.find_all('code')
            if not code_tags:
                continue

            # Use the first code tag as the argument name
            arg_name = code_tags[0].text.strip()

            # Skip if we've already seen this argument
            if arg_name in seen_args:
                continue

            # Mark as seen to avoid duplicates
            seen_args.add(arg_name)

            is_required = 'Required' in li.text
            description = li.text.replace(code_tags[0].text, '', 1).strip()

            # Remove leading/trailing parentheses
            description = re.sub(r'^\s*\([^)]*\)\s*', '', description).strip()

            # Check if this is a list of options (nested UL)
            nested_ul = li.find('ul')

            # If this argument has options, add them to the description
            if nested_ul:
                # Don't process option lists as separate arguments
                # Instead, include them in the parent argument's description
                option_names = []

                # For each li in the nested ul, extract only the first code tag as the option name
                for option_li in nested_ul.find_all('li', recursive=False):
                    option_code_tags = option_li.find_all('code')
                    if option_code_tags:
                        # Use only the first code tag in each option li as the option name
                        option_names.append(option_code_tags[0].text.strip())

                # Check if this argument is itself a block
                is_nested_block = arg_name in block_map

                arg_info = {
                    "name": arg_name,
                    "description": description,
                    "required": is_required,
                    "type": "block" if is_nested_block else "argument"
                }

                # If it has options, add them to the argument info
                if option_names:
                    arg_info["options"] = option_names

                # If this is a nested block, extract its arguments recursively
                if is_nested_block:
                    arg_info["arguments"] = self._extract_block_arguments_recursive(arg_name, block_map, headings, seen_args)

                block_args.append(arg_info)
                logger.debug(f"Found block argument: {block_name}.{arg_name}")

            else:
                # Check if this argument is itself a block
                is_nested_block = arg_name in block_map

                arg_info = {
                    "name": arg_name,
                    "description": description,
                    "required": is_required,
                    "type": "block" if is_nested_block else "argument"
                }

                # If this is a nested block, extract its arguments recursively
                if is_nested_block:
                    arg_info["arguments"] = self._extract_block_arguments_recursive(arg_name, block_map, headings, seen_args)

                block_args.append(arg_info)
                logger.debug(f"Found block argument: {block_name}.{arg_name}")

        return block_args

    def _extract_attributes(self, h2_element, result):
        """
        Extract attributes from the Attribute Reference section.

        Args:
            h2_element: BeautifulSoup element for the Attribute Reference h2
            result: Dict to update with attributes
        """
        # Find all UL elements after the h2 and before the next h2
        next_h2 = h2_element.find_next('h2')
        uls = []
        current = h2_element.next_sibling

        while current and (next_h2 is None or current != next_h2):
            if hasattr(current, 'name') and current.name == 'ul':
                uls.append(current)
            current = current.next_sibling

        if not uls:
            logger.warning("No attribute lists found in Attribute Reference section")
            return

        # Process each UL to extract attributes
        for ul in uls:
            for li in ul.find_all('li'):
                code = li.find('code')
                if code:
                    attr_name = code.text.strip()
                    description = li.text.replace(attr_name, '', 1).strip()

                    # Remove leading/trailing parentheses
                    description = re.sub(r'^\s*\([^)]*\)\s*', '', description).strip()

                    result["attribute_reference"].append({
                        "name": attr_name,
                        "description": description
                    })
                    logger.debug(f"Found attribute: {attr_name}")


def process_documentation_files(input_dir, output_dir, logger=None):
    """
    Process all HTML documentation files in a directory and convert to structured JSON.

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

            # Extract resource info
            resource_info = parser.extract_resource_info()

            # Save output
            resource_name = resource_info.get('resource', {}).get('name', '')
            if not resource_name:
                resource_name = os.path.splitext(filename)[0]
                logger.warning(f"No resource name found, using filename: {resource_name}")
            else:
                logger.debug(f"Using resource name: {resource_name}")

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