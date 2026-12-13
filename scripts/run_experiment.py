#!/usr/bin/env python3
"""
Experiment runner script that orchestrates the full IaC generation flow based on a config file.
"""
import os
import sys
import argparse
import yaml
import subprocess
import logging
from pathlib import Path

# Add the parent directory to the Python path to enable relative imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from iac_research.utils.logging import setup_logger


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Run full IaC generation experiment flow')
    parser.add_argument('--config', type=str, required=True,
                        help='Path to experiment configuration YAML file')
    parser.add_argument('--log-dir', type=str, default='logs',
                        help='Directory to store log files')

    return parser.parse_args()


def load_config(config_path):
    """Load experiment configuration from YAML file"""
    with open(config_path, 'r') as f:
        config = yaml.safe_load(f)

    # Process variables if they exist
    variables = config.get('variables', {})

    # Replace variable references in the config
    if variables:
        # Remove variables section from final config
        del config['variables']

        # Convert config to string, replace variables, then load back as YAML
        config_str = yaml.dump(config)
        for var_name, var_value in variables.items():
            placeholder = f"${{{var_name}}}"
            config_str = config_str.replace(placeholder, str(var_value))

        # Load the processed config back
        config = yaml.safe_load(config_str)

    return config


def run_step(script_path, args, logger):
    """Run a step in the experiment flow"""
    cmd = [sys.executable, script_path] + args
    cmd_str = ' '.join(cmd)

    logger.info(f"Running command: {cmd_str}")

    try:
        process = subprocess.run(cmd, check=True)
        logger.info(f"Command succeeded with output: {process.stdout}")
        return True
    except subprocess.CalledProcessError as e:
        logger.error(f"Command failed with error: {e.stderr}")
        return False


def main():
    args = parse_args()

    # Set up logging
    logger = setup_logger('experiment_runner', log_dir=args.log_dir)

    if not os.path.exists(args.config):
        logger.error(f"Config file {args.config} does not exist.")
        sys.exit(1)

    # Load experiment configuration
    logger.info(f"Loading experiment configuration from {args.config}")
    config = load_config(args.config)

    # Get project root directory
    project_root = Path(__file__).parent.parent

    # Run each step in the pipeline
    steps = config.get('steps', [])
    for i, step in enumerate(steps):
        step_name = step.get('name', f'step_{i + 1}')
        script_path = os.path.join(project_root, step.get('script', ''))

        if not os.path.exists(script_path):
            logger.error(f"Script {script_path} for step '{step_name}' does not exist.")
            sys.exit(1)

        # Construct command-line arguments
        step_args = []
        for arg_name, arg_value in step.get('args', {}).items():
            if arg_value is True:  # For boolean flags
                step_args.append(f"--{arg_name}")
            elif arg_value is not None:
                step_args.append(f"--{arg_name}")
                step_args.append(str(arg_value))

        # Add common arguments if specified
        if config.get('common_args'):
            for arg_name, arg_value in config.get('common_args', {}).items():
                if arg_value is True:
                    step_args.append(f"--{arg_name}")
                elif arg_value is not None:
                    step_args.append(f"--{arg_name}")
                    step_args.append(str(arg_value))

        # Run the step
        logger.info(f"Starting step '{step_name}' ({i + 1}/{len(steps)})")
        success = run_step(script_path, step_args, logger)

        if not success and not step.get('continue_on_error', False):
            logger.error(f"Step '{step_name}' failed, stopping experiment.")
            sys.exit(1)

    logger.info("Experiment completed successfully.")


if __name__ == "__main__":
    main()