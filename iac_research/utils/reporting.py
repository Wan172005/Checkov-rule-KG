"""
Utilities for generating and managing reports.
"""
import csv
import os
import logging
from datetime import datetime

logger = logging.getLogger(__name__)


def save_results_to_csv(results, output_file):
    """
    Save terraform execution results to a CSV file

    Args:
        results: List of tuples (directory, init_success, plan_success, plan_output)
        output_file: Path to the output CSV file
    """
    try:
        with open(output_file, 'w', newline='') as f:
            writer = csv.writer(f)
            writer.writerow(['Directory', 'Init Success', 'Plan Success', 'Plan Output'])
            for result in results:
                writer.writerow(result)
        logger.info(f"Results saved to {output_file}")
    except Exception as e:
        logger.exception(f"Error saving results to {output_file}")


def read_failed_directories(csv_file):
    """
    Read a CSV file and return directories where init or plan failed

    Args:
        csv_file: Path to the CSV file with previous results

    Returns:
        list: List of directory names where init or plan failed
    """
    failed_dirs = []
    try:
        with open(csv_file, 'r', newline='') as f:
            reader = csv.DictReader(f)
            for row in reader:
                if row['Init Success'].lower() == 'false' or row['Plan Success'].lower() == 'false':
                    failed_dirs.append(row['Directory'])
        logger.info(f"Found {len(failed_dirs)} failed directories in {csv_file}")
        return failed_dirs
    except Exception as e:
        logger.exception(f"Error reading CSV file {csv_file}")
        return []


def generate_summary(results):
    """
    Generate a summary of terraform execution results

    Args:
        results: List of tuples (directory, init_success, plan_success, plan_output)

    Returns:
        str: Summary text
    """
    successful_inits = sum(1 for _, init, _, _ in results if init)
    successful_plans = sum(1 for _, _, plan, _ in results if plan)
    total = len(results)

    if total == 0:
        return "No directories were processed."

    summary = f"\nSummary:\n"
    summary += f"- Total directories processed: {total}\n"
    summary += f"- Successful tflocal init: {successful_inits} ({successful_inits / total * 100:.1f}%)\n"
    summary += f"- Successful tflocal plan: {successful_plans} ({successful_plans / total * 100:.1f}%)"

    return summary


def create_timestamped_file(base_path, prefix):
    """
    Create a timestamped filename

    Args:
        base_path: Directory path
        prefix: Filename prefix

    Returns:
        str: Path with timestamped filename
    """
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    filename = f"{prefix}_{timestamp}.csv"
    return os.path.join(base_path, filename)