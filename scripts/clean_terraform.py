#!/usr/bin/env python3
"""
Script to clean Terraform files (e.g., remove version constraints).
"""
import os
import sys
import argparse

# Add the parent directory to the Python path to enable relative imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from iac_research.utils.logging import setup_logger
from iac_research.file_operations.terraform_cleaner import process_terraform_files, remove_version_constraint


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Clean Terraform files')
    parser.add_argument('--base-dir', type=str, required=True,
                        help='Base directory containing Terraform files to clean')
    parser.add_argument('--operation', type=str,
                        choices=['remove_version_constraint'],
                        default='remove_version_constraint',
                        help='Cleaning operation to perform')
    parser.add_argument('--pattern', type=str, default=None,
                        help='Custom regex pattern for version constraint (optional)')
    parser.add_argument('--log-dir', type=str, default='logs',
                        help='Directory to store log files')

    return parser.parse_args()


def main():
    args = parse_args()

    # Set up logging
    logger = setup_logger('clean_terraform', log_dir=args.log_dir)

    logger.info(f"Starting Terraform cleaning operation: {args.operation}")
    logger.info(f"Base directory: {args.base_dir}")

    if not os.path.exists(args.base_dir):
        logger.error(f"Base directory {args.base_dir} does not exist.")
        sys.exit(1)

    if args.operation == 'remove_version_constraint':
        # Process all terraform files to remove version constraints
        processed, modified = process_terraform_files(
            args.base_dir,
            remove_version_constraint,
            constraint_pattern=args.pattern
        )

        logger.info(f"Cleaning completed: processed {processed} files, modified {modified} files")

    else:
        logger.error(f"Unknown operation: {args.operation}")
        sys.exit(1)


if __name__ == "__main__":
    main()