#!/usr/bin/env python3
"""
Script for common file operations like copying structures and replacing files.
"""
import os
import sys
import argparse

# Add the parent directory to the Python path to enable relative imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from iac_research.utils.logging import setup_logger
from iac_research.file_operations.file_manager import copy_directory_structure, replace_main_tf_files


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Perform file operations for Terraform files')
    parser.add_argument('--operation', type=str, required=True,
                        choices=['copy_structure', 'replace_files'],
                        help='Operation to perform')
    parser.add_argument('--source-dir', type=str, required=True,
                        help='Source directory')
    parser.add_argument('--target-dir', type=str, required=True,
                        help='Target directory')
    parser.add_argument('--exclude-dirs', type=str, nargs='+', default=['.terraform'],
                        help='Directories to exclude when copying (space-separated)')
    parser.add_argument('--exclude-files', type=str, nargs='+', default=['.terraform.lock.hcl'],
                        help='Files to exclude when copying (space-separated)')
    parser.add_argument('--create-missing', action='store_true',
                        help='Create missing target directories when replacing files')
    parser.add_argument('--log-dir', type=str, default='logs',
                        help='Directory to store log files')

    return parser.parse_args()


def main():
    args = parse_args()

    # Set up logging
    logger = setup_logger('file_operations', log_dir=args.log_dir)

    if not os.path.exists(args.source_dir):
        logger.error(f"Source directory {args.source_dir} does not exist.")
        sys.exit(1)

    if args.operation == 'copy_structure':
        logger.info(f"Copying directory structure from {args.source_dir} to {args.target_dir}")

        # Create target directory if it doesn't exist
        os.makedirs(args.target_dir, exist_ok=True)

        # Copy the directory structure
        copied, skipped = copy_directory_structure(
            args.source_dir,
            args.target_dir,
            excluded_dirs=args.exclude_dirs,
            excluded_files=args.exclude_files
        )

        logger.info(f"Copy operation completed: copied {copied} files, skipped {skipped} files")

    elif args.operation == 'replace_files':
        logger.info(f"Replacing main.tf files from {args.source_dir} to {args.target_dir}")

        # Replace main.tf files
        replaced, errors = replace_main_tf_files(
            args.source_dir,
            args.target_dir,
            create_missing=args.create_missing
        )

        logger.info(f"Replace operation completed: replaced {replaced} files, encountered {errors} errors")

    else:
        logger.error(f"Unknown operation: {args.operation}")
        sys.exit(1)


if __name__ == "__main__":
    main()