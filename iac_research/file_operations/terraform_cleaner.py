"""
Utilities for cleaning and fixing Terraform files.
"""
import os
import re
import logging

logger = logging.getLogger(__name__)


def clean_terraform_script(script):
    """
    Clean a Terraform script string.

    Args:
        script (str): Terraform script content

    Returns:
        str: Cleaned script content
    """
    # Remove the markdown code block markers
    script = re.sub(r'```hcl|```terraform|```tf|```', '', script)

    # Replace placeholders with proper comments
    script = re.sub(r'\{…\}', '{\n  # Content omitted for brevity\n}', script)

    # Fix any escaped double quotes
    script = script.replace('""', '"')

    # Remove any leading/trailing whitespace
    script = script.strip()

    return script


def remove_version_constraint(file_path, constraint_pattern=None):
    """
    Remove version constraint from a Terraform file.

    Args:
        file_path (str): Path to the Terraform file
        constraint_pattern (str): Regex pattern for the constraint to remove

    Returns:
        bool: True if the file was modified, False otherwise
    """
    if constraint_pattern is None:
        # Default to remove Terraform 1.9.8 version constraint
        constraint_patterns = [
            r'required_version\s*=\s*"~>\s*1\.9\.8"\s*\n',
            r'required_version\s*=\s*"~>\s*1\.9\.8",?\s*\n'
        ]
    else:
        constraint_patterns = [constraint_pattern]

    try:
        with open(file_path, 'r') as f:
            content = f.read()

        # Check for matches and remove the line if found
        modified = False
        for pattern in constraint_patterns:
            if re.search(pattern, content):
                content = re.sub(pattern, '', content)
                modified = True

        # Save the file if changes were made
        if modified:
            with open(file_path, 'w') as f:
                f.write(content)
            logger.info(f"Removed version constraint from {file_path}")

        return modified

    except Exception as e:
        logger.exception(f"Error processing file {file_path}: {e}")
        return False


def process_terraform_files(base_dir, processor_func, **kwargs):
    """
    Apply a processor function to all Terraform files in a directory.

    Args:
        base_dir (str): Base directory to scan for Terraform files
        processor_func (callable): Function to apply to each file
        **kwargs: Additional arguments to pass to the processor function

    Returns:
        tuple: (processed_count, modified_count)
    """
    processed_count = 0
    modified_count = 0

    # Walk through all directories under the base
    for root, dirs, files in os.walk(base_dir):
        for file in files:
            if file.endswith('.tf'):
                file_path = os.path.join(root, file)
                processed_count += 1

                if processor_func(file_path, **kwargs):
                    modified_count += 1

    logger.info(f"Processed {processed_count} Terraform files")
    logger.info(f"Modified {modified_count} files")

    return processed_count, modified_count