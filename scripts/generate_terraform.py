#!/usr/bin/env python3
"""
Script to generate Terraform files from CSV data.
"""
import os
import sys
import argparse

# Add the parent directory to the Python path to enable relative imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from iac_research.utils.logging import setup_logger
from iac_research.data_processing.terraform_generator_csv import csv_to_terraform_files, generate_test_files_from_csv


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Generate Terraform files from CSV data')
    parser.add_argument('--csv-file', type=str, required=True,
                        help='Path to CSV file containing Terraform scripts')
    parser.add_argument('--output-dir', type=str, required=True,
                        help='Output directory for generated Terraform files')
    parser.add_argument('--script-column', type=str, default='Generated Script',
                        help='Column name containing Terraform scripts')
    parser.add_argument('--mode', type=str, choices=['scripts', 'test_dirs'], default='scripts',
                        help='Generation mode: scripts only or full test directories')
    parser.add_argument('--log-dir', type=str, default='logs',
                        help='Directory to store log files')

    return parser.parse_args()


def main():
    args = parse_args()

    # Set up logging
    logger = setup_logger('generate_terraform', log_dir=args.log_dir)

    logger.info(f"Starting Terraform generation from CSV: {args.csv_file}")
    logger.info(f"Output directory: {args.output_dir}")

    if args.mode == 'scripts':
        # Generate Terraform scripts only
        count = csv_to_terraform_files(
            args.csv_file,
            args.output_dir,
            args.script_column
        )
        logger.info(f"Generated {count} Terraform files")
    else:
        # Generate full test directories
        count = generate_test_files_from_csv(
            args.csv_file,
            args.output_dir
        )
        logger.info(f"Generated {count} test directories")

    if count == 0:
        logger.error("No files were generated.")
        sys.exit(1)

    logger.info(f"File generation completed successfully")


if __name__ == "__main__":
    main()