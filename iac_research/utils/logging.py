import logging
import os
from datetime import datetime


def setup_logger(name=None, log_dir="logs", level=logging.INFO):
    """
    Set up a logger with file and console handlers.
    Also configures root logger so that all submodule loggers inherit it.
    """
    if not os.path.exists(log_dir):
        os.makedirs(log_dir)

    # Create unique log filename with timestamp
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    log_file = os.path.join(log_dir, f"{timestamp}_{name or 'app'}.log")

    # Set up root logger (affects all loggers unless overridden)
    root_logger = logging.getLogger()
    root_logger.setLevel(level)

    if not root_logger.handlers:
        file_handler = logging.FileHandler(log_file)
        file_formatter = logging.Formatter('%(asctime)s - %(name)s - %(levelname)s - %(message)s')
        file_handler.setFormatter(file_formatter)

        console_handler = logging.StreamHandler()
        console_formatter = logging.Formatter('%(levelname)s: %(message)s')
        console_handler.setFormatter(console_formatter)

        root_logger.addHandler(file_handler)
        root_logger.addHandler(console_handler)

    # Return a named logger for use if needed
    return logging.getLogger(name)
