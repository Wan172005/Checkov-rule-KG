"""
Script to parse Terraform HTML documentation files and convert them to markdown and JSON.
"""

import argparse
import logging
import sys
from pathlib import Path

# Add the parent directory to the sys.path to import from the iac_research package
sys.path.append(str(Path(__file__).parent.parent.parent))

# Assuming this will be placed in a similar structure as your other modules
from iac_research.docs_scraper.html_parser import process_documentation_files
from iac_research.utils.logging import setup_logger
from iac_research.utils.paths import TF_DOCS_HTML_DIR, TF_DOCS_PARSED_DIR, LOGS_DIR, ensure_directories_exist
ensure_directories_exist()


def main():
    """Main entry point for the script."""
    parser = argparse.ArgumentParser(description='Parse Terraform HTML documentation to markdown and JSON.')
    parser.add_argument('--input-dir', default=str(TF_DOCS_HTML_DIR),
                        help='Directory containing HTML documentation files')
    parser.add_argument('--output-dir', default=str(TF_DOCS_PARSED_DIR),
                        help='Directory to save converted files')
    parser.add_argument('--log-dir', default=str(LOGS_DIR), help='Directory for log files')

    args = parser.parse_args()

    # Set up logging
    logger = setup_logger('terraform_doc_parser', log_dir=args.log_dir)

    logger.info(f"Processing Terraform documentation from {args.input_dir}")

    # Process the files
    processed_count = process_documentation_files(
        input_dir=args.input_dir,
        output_dir=args.output_dir
    )

    logger.info(f"Processed {processed_count} documentation files. Results saved to {args.output_dir}")


if __name__ == "__main__":
    main()