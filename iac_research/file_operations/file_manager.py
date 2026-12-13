"""
File management operations for copying, replacing, and manipulating files.
"""
import os
import shutil
import logging
from pathlib import Path

logger = logging.getLogger(__name__)


def copy_directory_structure(src_dir, dest_dir, excluded_dirs=None, excluded_files=None):
    """
    Copy all files from source directory to destination, excluding specified dirs and files.

    Args:
        src_dir (str): Source directory path
        dest_dir (str): Destination directory path
        excluded_dirs (list): List of directory names to exclude
        excluded_files (list): List of file names to exclude

    Returns:
        tuple: (copied_count, skipped_count)
    """
    if excluded_dirs is None:
        excluded_dirs = ['.terraform']

    if excluded_files is None:
        excluded_files = ['.terraform.lock.hcl']

    copied_count = 0
    skipped_count = 0

    # Walk through the source directory
    for root, dirs, files in os.walk(src_dir):
        # Skip excluded directories
        dirs[:] = [d for d in dirs if d not in excluded_dirs]

        # Get the relative path from source directory
        rel_path = os.path.relpath(root, src_dir)

        # Skip the root directory itself
        if rel_path == '.':
            continue

        # Create corresponding directory in destination
        dest_path = os.path.join(dest_dir, rel_path)
        Path(dest_path).mkdir(parents=True, exist_ok=True)

        # Copy all files except excluded ones
        for file in files:
            if file not in excluded_files:
                src_file = os.path.join(root, file)
                dst_file = os.path.join(dest_path, file)
                shutil.copy2(src_file, dst_file)
                logger.info(f"Copied: {src_file} → {dst_file}")
                copied_count += 1
            else:
                logger.debug(f"Skipped excluded file: {os.path.join(root, file)}")
                skipped_count += 1

    return copied_count, skipped_count


def replace_main_tf_files(source_dir, target_base_dir, create_missing=False):
    """
    Replace main.tf files in target directories with those from source directories.

    Args:
        source_dir (str): Path to source directory containing main.tf files
        target_base_dir (str): Base path of target directories
        create_missing (bool): Create target directory if it doesn't exist

    Returns:
        tuple: (replaced_count, error_count)
    """
    # Check if source directory exists
    if not os.path.isdir(source_dir):
        logger.error(f"Source directory '{source_dir}' does not exist.")
        return 0, 1

    # Check if target base directory exists
    if not os.path.isdir(target_base_dir):
        logger.error(f"Target base directory '{target_base_dir}' does not exist.")
        return 0, 1

    # Get all subdirectories in source directory that might contain main.tf
    source_subdirs = [d for d in os.listdir(source_dir) if os.path.isdir(os.path.join(source_dir, d))]

    # Counter for replaced files
    replaced_count = 0
    error_count = 0

    for subdir in source_subdirs:
        source_file = os.path.join(source_dir, subdir, "main.tf")
        target_dir = os.path.join(target_base_dir, subdir)
        target_file = os.path.join(target_dir, "main.tf")

        # Check if source main.tf exists
        if not os.path.isfile(source_file):
            logger.warning(f"Source file '{source_file}' does not exist. Skipping.")
            continue

        # Check if target directory exists
        if not os.path.isdir(target_dir):
            if create_missing:
                logger.info(f"Creating missing target directory: {target_dir}")
                os.makedirs(target_dir, exist_ok=True)
            else:
                logger.warning(f"Target directory '{target_dir}' does not exist. Skipping.")
                error_count += 1
                continue

        try:
            # Replace the file
            shutil.copy2(source_file, target_file)
            logger.info(f"Replaced: {target_file}")
            replaced_count += 1
        except Exception as e:
            logger.error(f"Error replacing '{target_file}': {e}")
            error_count += 1

    logger.info(f"Files replaced: {replaced_count}")
    logger.info(f"Errors encountered: {error_count}")

    return replaced_count, error_count