#!/usr/bin/env python3
"""
Script to analyze OPA (Open Policy Agent) results from Terraform plans.
"""
import os
import sys
import argparse
import csv

# Add the parent directory to the Python path to enable relative imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from iac_research.utils.logging import setup_logger
from iac_research.validation.analyzer import analyze_opa_results


def get_failed_dirs_from_csv(csv_path):
    """Get a set of directory names that failed in the CSV"""
    failed_dirs = set()

    if not os.path.exists(csv_path):
        return failed_dirs

    try:
        with open(csv_path, 'r') as csvfile:
            reader = csv.DictReader(csvfile)
            for row in reader:
                if row.get('Plan Success', '').lower() == 'false':
                    failed_dirs.add(row.get('Directory', ''))
    except Exception as e:
        print(f"Error reading CSV file: {e}")

    return failed_dirs


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Analyze OPA results from Terraform plans')
    parser.add_argument('--base-dir', type=str, required=True,
                        help='Base directory containing Terraform and OPA files')
    parser.add_argument('--output-dir', type=str, default=None,
                        help='Output directory for results (defaults to base-dir)')
    parser.add_argument('--failed-csv', type=str, default=None,
                        help='CSV file with previously failed directories to skip')
    parser.add_argument('--log-dir', type=str, default='logs',
                        help='Directory to store log files')

    return parser.parse_args()


def main():
    args = parse_args()

    # Set up logging
    logger = setup_logger('analyze_opa', log_dir=args.log_dir)

    if not os.path.exists(args.base_dir):
        logger.error(f"Base directory {args.base_dir} does not exist.")
        sys.exit(1)

    # Get failed directories from CSV if provided
    failed_dirs = set()
    if args.failed_csv:
        logger.info(f"Reading failed directories from {args.failed_csv}")
        failed_dirs = get_failed_dirs_from_csv(args.failed_csv)
        logger.info(f"Found {len(failed_dirs)} failed directories to skip")

    # Set output directory to base directory if not specified
    output_dir = args.output_dir if args.output_dir else args.base_dir
    os.makedirs(output_dir, exist_ok=True)

    # Analyze OPA results
    logger.info(f"Starting OPA analysis on {args.base_dir}")
    summary = analyze_opa_results(args.base_dir, failed_dirs, output_dir)

    # Check if any results were found
    if summary['total_processed'] == 0:
        logger.warning("No directories with OPA results were found.")
        sys.exit(1)

    logger.info("OPA analysis completed successfully.")


if __name__ == "__main__":
    main()