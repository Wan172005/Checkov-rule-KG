#!/usr/bin/env python3
"""
Script to run Terraform validation on all directories.
"""
import os
import sys
import argparse

# Add the parent directory to the Python path to enable relative imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from iac_research.utils.logging import setup_logger
from iac_research.validation.runner import run_validation


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Run Terraform validation on all directories')
    parser.add_argument('--base-dir', type=str, default=None,
                        help='Base directory containing Terraform subdirectories')
    parser.add_argument('--output-dir', type=str, default='init_results',
                        help='Path to output dir for CSV file')
    parser.add_argument('--log-dir', type=str, default='logs',
                        help='Directory to store log files')

    return parser.parse_args()


def main():
    args = parse_args()

    # Set up logging
    logger = setup_logger('validation', log_dir=args.log_dir)

    # Determine base directory
    if args.base_dir:
        base_dir = args.base_dir
    else:
        # Default to 'dataset' in the validation directory
        base_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'validation', 'dataset')

    logger.info(f"Starting validation with base directory: {base_dir}")

    # Run validation
    results, output_file = run_validation(base_dir, args.output_dir)

    if not results:
        logger.error("Validation failed or no directories were processed.")
        sys.exit(1)

    logger.info(f"Validation completed. Results saved to {output_file}")


if __name__ == "__main__":
    main()