"""
Script to use Google Custom Search API to find Terraform documentation links.
"""
import argparse
import sys
import logging
import os

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))
from iac_research.docs_scraper.link_finder import (
    load_resources_from_file,
    process_resources
)

from iac_research.utils.logging import setup_logger


def main():
    parser = argparse.ArgumentParser(description='Find Terraform documentation links using Google Search API.')
    parser.add_argument('--api-key', required=True, help='Google API Key')
    parser.add_argument('--search-engine-id', required=True, help='Google Custom Search Engine ID')
    parser.add_argument('--resources-file', default='data/tf_docs/unique_terraform_resources.json', help='JSON file containing resource names')
    parser.add_argument('--output-dir', default='data/tf_docs/links', help='Directory to save results')
    parser.add_argument('--provider', default='aws', help='Terraform provider (default: aws)')
    parser.add_argument('--delay', type=float, default=1.0, help='Delay between requests in seconds')
    parser.add_argument('--no-resume', action='store_true', help='Do not resume from previous state')
    parser.add_argument('--retry-failed', action='store_true', help='Retry only failed resources from previous runs')
    parser.add_argument('--log-dir', default='logs', help='Directory for log files')

    args = parser.parse_args()

    logger = setup_logger('terraform_link_finder', log_dir=args.log_dir)
    try:
        # Load resources from file
        resources = load_resources_from_file(args.resources_file)

        if not resources:
            logger.error("No resources found in the file. Exiting.")
            sys.exit(1)

        logger.info(f"Found {len(resources)} resources in the file")

        # Process resources one by one
        successful, failed = process_resources(
            args.api_key,
            args.search_engine_id,
            resources,
            args.output_dir,
            args.provider,
            args.delay,
            not args.no_resume,
            args.retry_failed
        )

        logger.info(f"Completed. Found documentation for {successful} resources. Failed: {failed}")

    except Exception as e:
        logger.error(f"Error: {str(e)}")
        sys.exit(1)


if __name__ == "__main__":
    main()