"""
Validation runner functionality for Terraform infrastructure.
"""
import os
import sys
import logging
from ..terraform.executor import run_terraform_commands
from ..utils.reporting import save_results_to_csv, generate_summary, create_timestamped_file

logger = logging.getLogger(__name__)


def run_validation(base_dir, output_dir):
    """
    Validate all Terraform directories in the base directory

    Args:
        base_dir: Base directory containing Terraform subdirectories
        output_dir: Path to output dir for CSV file (optional)

    Returns:
        tuple: (results, output_file_path)
    """
    if not os.path.exists(base_dir):
        logger.error(f"Error: Directory {base_dir} does not exist.")
        return [], None

    # remove all tfplan and tfplan.json files from all subdirectories
    for root, dirs, files in os.walk(base_dir):
        for file in files:
            if file.endswith('tfplan') or file.endswith('tfplan.json'):
                os.remove(os.path.join(root, file))
    logger.info(f"Removed all tfplan and tfplan.json files from {base_dir}")

    # Get all subdirectories
    subdirs = [os.path.join(base_dir, d) for d in os.listdir(base_dir)
               if os.path.isdir(os.path.join(base_dir, d))]

    # Sort subdirectories by numeric name (if possible)
    try:
        subdirs.sort(key=lambda x: int(os.path.basename(x)))
    except ValueError:
        # If not all directory names are numeric, sort them alphabetically
        subdirs.sort()

    results = []

    # Process directories sequentially
    logger.info(f"Processing {len(subdirs)} directories sequentially...")
    for dir_path in subdirs:
        result = run_terraform_commands(dir_path)
        results.append(result)

    if not os.path.exists(output_dir):
        os.makedirs(output_dir, exist_ok=True)

    output_file = os.path.join(output_dir, "terraform_results.csv")

    # Save results to CSV
    save_results_to_csv(results, output_file)

    # Print and log summary
    summary = generate_summary(results)
    logger.info(summary)

    return results, output_file


def rerun_failed_validation(base_dir, previous_results_file, output_file=None):
    """
    Rerun validation for directories that failed in a previous run

    Args:
        base_dir: Base directory containing Terraform subdirectories
        previous_results_file: Path to CSV file with previous results
        output_file: Path to output CSV file (optional)

    Returns:
        tuple: (results, output_file_path)
    """
    from ..utils.reporting import read_failed_directories

    if not os.path.exists(previous_results_file):
        logger.error(f"Error: Previous results file {previous_results_file} does not exist.")
        return [], None

    # Read failed directories from the previous run
    failed_dirs = read_failed_directories(previous_results_file)

    if not failed_dirs:
        logger.info("No failed directories found in the previous run.")
        return [], None

    logger.info(f"Found {len(failed_dirs)} failed directories to rerun.")

    if not os.path.exists(base_dir):
        logger.error(f"Error: Base directory {base_dir} does not exist.")
        return [], None

    results = []

    # Process failed directories sequentially
    logger.info(f"Reprocessing {len(failed_dirs)} failed directories sequentially...")
    for dir_name in failed_dirs:
        dir_path = os.path.join(base_dir, dir_name)
        if os.path.exists(dir_path) and os.path.isdir(dir_path):
            logger.info(f"Reprocessing directory: {dir_name}")
            result = run_terraform_commands(dir_path)
            results.append(result)
        else:
            logger.warning(f"Warning: Directory {dir_path} does not exist, skipping...")

    # Generate an output file path if none was provided
    if not output_file:
        output_dir = os.path.dirname(base_dir)
        output_file = create_timestamped_file(output_dir, "terraform_results_rerun")

    # Save new results to CSV
    save_results_to_csv(results, output_file)

    # Print and log summary
    summary = generate_summary(results)
    logger.info(summary)

    return results, output_file