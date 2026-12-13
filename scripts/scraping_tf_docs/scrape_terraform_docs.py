"""
Script to scrape Terraform documentation links found by the terraform_link_finder.
Uses functions and classes from the iac_research.docs_scraper.html_scraper module.
"""

import argparse
import sys
from pathlib import Path

# Add the parent directory to the sys.path to import from the iac_research package
sys.path.append(str(Path(__file__).parent.parent))

from iac_research.docs_scraper.html_scraper import load_urls_from_file, process_urls
from iac_research.utils.logging import setup_logger
from iac_research.utils.paths import ensure_directories_exist, TF_DOCS_HTML_DIR, TF_DOCS_LINKS_DIR
ensure_directories_exist()

def main():
    """Main entry point for the script."""
    parser = argparse.ArgumentParser(description='Scrape Terraform documentation from found links.')
    parser.add_argument('--urls-file', default=str(TF_DOCS_LINKS_DIR / 'consolidated_urls.json'),
                        help='JSON file containing URLs (from terraform_link_finder)')
    parser.add_argument('--output-dir', default=str(TF_DOCS_HTML_DIR),
                        help='Directory to save scraped documentation')
    parser.add_argument('--batch-size', type=int, default=1,
                        help='Number of URLs to process in each browser session')
    parser.add_argument('--delay', type=float, default=1.0,
                        help='Delay between requests in seconds')
    parser.add_argument('--visible', action='store_true',
                        help='Run Chrome in visible mode (not headless)')
    parser.add_argument('--no-resume', action='store_true',
                        help='Do not resume from previous state')
    parser.add_argument('--retry-failed', action='store_true',
                        help='Retry only failed URLs from previous runs')
    parser.add_argument('--log-dir', default='logs', help='Directory for log files')

    args = parser.parse_args()

    logger = setup_logger('terraform_docs_html_scraper', log_dir=args.log_dir)

    # Load URLs
    urls = load_urls_from_file(args.urls_file, logger=logger)
    if not urls:
        logger.error("No URLs found. Exiting.")
        sys.exit(1)

    # Process URLs
    process_urls(
        urls=urls,
        output_dir=args.output_dir,
        batch_size=args.batch_size,
        delay=args.delay,
        headless=not args.visible,
        resume=not args.no_resume,
        retry_failed=args.retry_failed,
        logger=logger
    )


if __name__ == "__main__":
    main()