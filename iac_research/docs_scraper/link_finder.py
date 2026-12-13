"""
Module for finding Terraform documentation links using Google Custom Search API.
"""

import json
import os
import time
import requests
import logging
from datetime import datetime

logger = logging.getLogger(__name__)


def search_terraform_resource(api_key, search_engine_id, resource_name, provider="aws"):
    """
    Search for a Terraform resource documentation using Google Custom Search API.

    Args:
        api_key (str): Google API key
        search_engine_id (str): Google Custom Search Engine ID
        resource_name (str): Terraform resource name (e.g., 's3_bucket')
        provider (str): Terraform provider (default: 'aws')

    Returns:
        str: URL to the Terraform documentation, or None if not found
    """
    # Construct the query
    query = f"terraform {resource_name} documentation"

    # Build the API URL
    url = "https://www.googleapis.com/customsearch/v1"
    params = {
        "key": api_key,
        "cx": search_engine_id,
        "q": query
    }

    try:
        # Make the request
        logger.info(f"Searching for: {query}")
        response = requests.get(url, params=params)
        response.raise_for_status()

        # Parse the response
        data = response.json()

        # Check if we have search results
        if "items" not in data or not data["items"]:
            logger.warning(f"No results found for {resource_name}")
            return None

        # Look for the first result that matches the Terraform registry pattern
        for item in data["items"]:
            if "link" in item and "registry.terraform.io" in item["link"]:
                # Check if it's a resource or data source
                if "/resources/" in item["link"] or "/data-sources/" in item["link"]:
                    logger.info(f"Found documentation: {item['link']}")
                    return item["link"]

        # If we get here, we didn't find a good match
        logger.warning(f"No Terraform registry links found for {resource_name}")
        return None

    except requests.exceptions.RequestException as e:
        logger.error(f"API request error: {str(e)}")
        return None


def process_resources(api_key, search_engine_id, resources, output_dir, provider="aws",
                      delay=1.0, resume=True, retry_failed=False):
    """
    Process resources one by one without batching.

    Args:
        api_key (str): Google API key
        search_engine_id (str): Google Custom Search Engine ID
        resources (list): List of resource names
        output_dir (str): Directory to save output files
        provider (str): Terraform provider (default: 'aws')
        delay (float): Delay between requests in seconds
        resume (bool): Whether to resume from previous runs
        retry_failed (bool): Whether to retry only failed resources from previous runs

    Returns:
        tuple: (successful_count, failed_count)
    """
    # Create output directory if it doesn't exist
    os.makedirs(output_dir, exist_ok=True)

    # State file for resuming
    state_file = os.path.join(output_dir, "search_state.json")

    # Initialize or load state
    state = {
        "provider": provider,
        "total_resources": len(resources),
        "processed_resources": [],
        "successful": [],
        "failed": [],
        "last_updated": datetime.now().isoformat(),
    }

    # If resume is enabled and state file exists, load it
    if resume and os.path.exists(state_file):
        try:
            with open(state_file, 'r') as f:
                state = json.load(f)
            logger.info(
                f"Resumed from previous state. Already processed {len(state['processed_resources'])} resources.")
        except Exception as e:
            logger.error(f"Error loading state file: {str(e)}")

    # Handle retry_failed mode - if enabled, we'll focus only on previously failed resources
    if retry_failed and "failed" in state and state["failed"]:
        logger.info(f"Retry failed mode enabled. Will retry {len(state['failed'])} failed resources.")
        # Store the failed resources before clearing the list
        resources_to_process = state["failed"].copy()  # Make a copy to avoid reference issues
        # Clear the failed list to avoid duplicates
        state["failed"] = []
    else:
        # Process all resources, but skip already processed ones
        resources_to_process = [r for r in resources if r not in state["processed_resources"]]

    logger.info(f"Found {len(resources_to_process)} resources to process")

    # Process each resource one by one
    for i, resource in enumerate(resources_to_process):
        logger.info(f"Processing resource {i + 1}/{len(resources_to_process)}: {resource}")

        url = search_terraform_resource(api_key, search_engine_id, resource, provider)

        if url:
            state["successful"].append({"resource": resource, "url": url})
            logger.info(f"Success: Found documentation for {resource}")
        else:
            state["failed"].append(resource)
            logger.warning(f"Failed to find documentation for {resource}")

        # Mark as processed (only if not in retry mode, or we'll double count)
        if not retry_failed or resource not in state["processed_resources"]:
            state["processed_resources"].append(resource)

        # Update state
        state["last_updated"] = datetime.now().isoformat()
        with open(state_file, 'w') as f:
            json.dump(state, f, indent=2)

        # Update the consolidated results
        consolidated_output_file = os.path.join(output_dir, "consolidated_results.json")
        consolidated_url_file = os.path.join(output_dir, "consolidated_urls.json")

        consolidated_results = {
            "provider": provider,
            "total": len(resources),
            "processed": len(state["processed_resources"]),
            "successful": len(state["successful"]),
            "failed": len(state["failed"]),
            "urls": state["successful"],
            "failed_resources": state["failed"],
            "last_updated": state["last_updated"]
        }

        with open(consolidated_output_file, 'w') as f:
            json.dump(consolidated_results, f, indent=2)

        consolidated_urls = [item["url"] for item in state["successful"]]

        with open(consolidated_url_file, 'w') as f:
            json.dump(consolidated_urls, f, indent=2)

        # Be respectful to the API
        time.sleep(delay)

    logger.info(f"Processing completed. Success: {len(state['successful'])}, Failed: {len(state['failed'])}")

    return len(state["successful"]), len(state["failed"])


def load_resources_from_file(resources_file):
    """
    Load resource names from a JSON file.

    Args:
        resources_file (str): Path to the JSON file

    Returns:
        list: List of resource names
    """
    try:
        with open(resources_file, 'r') as f:
            resources_data = json.load(f)

        # Extract resource names based on the file format
        if isinstance(resources_data, list):
            # Simple list of resource names
            resources = resources_data
        elif isinstance(resources_data, dict) and "resources" in resources_data:
            # Dictionary with a "resources" key
            resources = resources_data["resources"]
        else:
            logger.error("Invalid resources file format. Expected a JSON array or an object with a 'resources' key.")
            return []

        return resources

    except Exception as e:
        logger.error(f"Error loading resources file: {str(e)}")
        return []