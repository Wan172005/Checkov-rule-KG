import os
import time
import json
import logging
from datetime import datetime
from urllib.parse import urlparse
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from webdriver_manager.chrome import ChromeDriverManager


class TerraformDocScraper:
    """
    A class for scraping Terraform documentation from the registry using Selenium.
    """

    def __init__(self, output_dir='terraform_docs', delay=1, headless=True):
        """
        Initialize the scraper with output directory and request delay.

        Args:
            output_dir (str): Directory where scraped documentation will be saved
            delay (int): Delay between requests in seconds to be respectful to the server
            headless (bool): Whether to run Chrome in headless mode
        """
        self.output_dir = output_dir
        self.delay = delay
        self.headless = headless
        self.logger = logging.getLogger(__name__)
        self.driver = None

        # Create output directory if it doesn't exist
        os.makedirs(output_dir, exist_ok=True)

    def _initialize_driver(self):
        """Initialize the Selenium WebDriver."""
        if self.driver is not None:
            return

        options = Options()
        if self.headless:
            options.add_argument("--headless")

        options.add_argument("--no-sandbox")
        options.add_argument("--disable-dev-shm-usage")
        options.add_argument("--disable-gpu")
        options.add_argument("--window-size=1920,1080")

        self.logger.info("Initializing Chrome WebDriver...")
        self.driver = webdriver.Chrome(
            service=Service(ChromeDriverManager().install()),
            options=options
        )

    def _close_driver(self):
        """Close the Selenium WebDriver."""
        if self.driver:
            self.driver.quit()
            self.driver = None

    def get_filename_from_url(self, url):
        """
        Generate a filename from URL for saving.

        Args:
            url (str): URL to convert to filename

        Returns:
            str: Filename to use for saving
        """
        parsed_url = urlparse(url)
        path_parts = parsed_url.path.strip('/').split('/')

        # Extract the resource type and name
        if len(path_parts) >= 5 and path_parts[-2] in ['resources', 'data-sources']:
            resource_type = path_parts[-2]  # 'resources' or 'data-sources'
            resource_name = path_parts[-1]  # The actual resource name
            provider = path_parts[-4]  # The provider name, e.g., 'aws'

            # Create a descriptive filename
            filename = f"{provider}_{resource_type}_{resource_name}.html"
        else:
            # Fallback: use the last part of the path
            filename = path_parts[-1] + ".html" if path_parts else "index.html"

        return filename

    def scrape_url(self, url):
        """
        Scrape a single URL and save its content.

        Args:
            url (str): URL to scrape

        Returns:
            bool: True if successful, False otherwise
        """
        self.logger.info(f"Scraping: {url}")

        try:
            # Initialize the driver if not already done
            self._initialize_driver()

            # Navigate to the URL
            self.driver.get(url)

            # Wait for the page to load
            # We're looking for the main content div that typically contains Terraform documentation
            try:
                WebDriverWait(self.driver, 10).until(
                    EC.presence_of_element_located((By.CLASS_NAME, "docs-content"))
                )
                self.logger.info("Page loaded successfully")
            except Exception as e:
                self.logger.warning(f"Timeout waiting for page to load: {str(e)}")

            # Add a small delay to ensure JavaScript has completed rendering
            time.sleep(2)

            # Get the rendered HTML content
            html_content = self.driver.page_source

            # Generate a filename from the URL
            filename = self.get_filename_from_url(url)
            filepath = os.path.join(self.output_dir, filename)

            # Save the HTML content
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(html_content)

            self.logger.info(f"Saved to: {filepath}")
            return True

        except Exception as e:
            self.logger.error(f"Error scraping {url}: {str(e)}")
            return False

        finally:
            # Be respectful to the server
            time.sleep(self.delay)

    def scrape_urls(self, urls):
        """
        Scrape a list of URLs.

        Args:
            urls (list): List of URLs to scrape

        Returns:
            tuple: (successful_urls, failed_urls)
        """
        successful = []
        failed = []

        try:
            for i, url in enumerate(urls):
                self.logger.info(f"Processing {i + 1}/{len(urls)}: {url}")

                if self.scrape_url(url):
                    successful.append(url)
                else:
                    failed.append(url)

            self.logger.info(f"Scraping complete. Success: {len(successful)}, Failed: {len(failed)}")
            return successful, failed

        finally:
            # Make sure to close the driver when done
            self._close_driver()


def load_urls_from_file(urls_file, logger=None):
    """
    Load URLs from a file created by the terraform_link_finder.

    Args:
        urls_file (str): Path to the file containing URLs
        logger (logging.Logger, optional): Logger instance

    Returns:
        list: List of URLs
    """
    if logger is None:
        logger = logging.getLogger(__name__)

    try:
        with open(urls_file, 'r') as f:
            data = json.load(f)

        # Handle different file formats from the link finder
        if isinstance(data, list):
            # Simple list of URLs
            urls = data
        elif isinstance(data, dict) and "urls" in data:
            # Consolidated results format
            urls = [item["url"] for item in data["urls"]]
        else:
            logger.error("Unsupported URL file format.")
            return []

        logger.info(f"Loaded {len(urls)} URLs from {urls_file}")
        return urls

    except Exception as e:
        logger.error(f"Error loading URLs file: {str(e)}")
        return []


def process_urls(urls, output_dir, batch_size=10, delay=1.0, headless=True, resume=True, retry_failed=False,
                 logger=None):
    """
    Process URLs in batches using the TerraformDocScraper.

    Args:
        urls (list): List of URLs to scrape
        output_dir (str): Directory to save scraped documentation
        batch_size (int): Number of URLs to process in each browser session
        delay (float): Delay between requests in seconds
        headless (bool): Whether to run Chrome in headless mode
        resume (bool): Whether to resume from previous runs
        retry_failed (bool): Whether to retry only failed URLs from previous runs
        logger (logging.Logger, optional): Logger instance

    Returns:
        tuple: (successful_count, failed_count)
    """
    if logger is None:
        logger = logging.getLogger(__name__)

    # Create output directory if it doesn't exist
    os.makedirs(output_dir, exist_ok=True)

    # State file for resuming
    state_file = os.path.join(output_dir, "scrape_state.json")

    # Initialize or load state
    state = {
        "total_urls": len(urls),
        "processed_urls": [],
        "successful": [],
        "failed": [],
        "last_updated": datetime.now().isoformat()
    }

    # If resume is enabled and state file exists, load it
    if resume and os.path.exists(state_file):
        try:
            with open(state_file, 'r') as f:
                state = json.load(f)
            logger.info(f"Resumed from previous state. Already processed {len(state['processed_urls'])} URLs.")
        except Exception as e:
            logger.error(f"Error loading state file: {str(e)}")

    # Handle retry_failed mode
    if retry_failed and "failed" in state and state["failed"]:
        logger.info(f"Retry failed mode enabled. Will retry {len(state['failed'])} failed URLs.")
        # Use only the failed URLs
        urls_to_process = state["failed"].copy()
        # Clear the failed list to avoid duplicates
        state["failed"] = []
        # Remove previously failed URLs from processed list so they can be retried
        for url in urls_to_process:
            if url in state["processed_urls"]:
                state["processed_urls"].remove(url)
    else:
        urls_to_process = urls

    # Filter out already processed URLs if resuming
    remaining_urls = [url for url in urls_to_process if url not in state["processed_urls"]]
    logger.info(f"Found {len(remaining_urls)} URLs to process")

    # Process URLs in batches
    for i in range(0, len(remaining_urls), batch_size):
        batch = remaining_urls[i:i + batch_size]
        logger.info(
            f"Processing batch {i // batch_size + 1}/{(len(remaining_urls) + batch_size - 1) // batch_size} with {len(batch)} URLs")

        # Initialize scraper
        scraper = TerraformDocScraper(output_dir=output_dir, delay=delay, headless=headless)

        try:
            # Scrape URLs in batch
            successful, failed = scraper.scrape_urls(batch)

            # Update state
            for url in successful:
                if url not in state["processed_urls"]:
                    state["processed_urls"].append(url)
                if url not in state["successful"]:
                    state["successful"].append(url)

            for url in failed:
                if url not in state["processed_urls"]:
                    state["processed_urls"].append(url)
                if url not in state["failed"]:
                    state["failed"].append(url)

            # Update state file
            state["last_updated"] = datetime.now().isoformat()
            with open(state_file, 'w') as f:
                json.dump(state, f, indent=2)

            logger.info(f"Batch completed. Success: {len(successful)}, Failed: {len(failed)}")

        except Exception as e:
            logger.error(f"Error processing batch: {str(e)}")

        finally:
            # Close the scraper to ensure the driver is closed
            if hasattr(scraper, '_close_driver'):
                scraper._close_driver()

    # Create a results summary
    results_file = os.path.join(output_dir, "scrape_results.json")
    results = {
        "total": len(urls),
        "processed": len(state["processed_urls"]),
        "successful": len(state["successful"]),
        "failed": len(state["failed"]),
        "failed_urls": state["failed"],
        "last_updated": state["last_updated"]
    }

    with open(results_file, 'w') as f:
        json.dump(results, f, indent=2)

    logger.info(f"Scraping completed. Total: {len(urls)}, Processed: {len(state['processed_urls'])}, "
                f"Successful: {len(state['successful'])}, Failed: {len(state['failed'])}")
    logger.info(f"Results saved to {results_file}")

    return len(state["successful"]), len(state["failed"])