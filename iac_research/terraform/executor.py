"""
Core functionality for executing Terraform commands using tflocal.
"""
import os
import subprocess
import requests
import logging

logger = logging.getLogger(__name__)


def run_terraform_init(dir_path):
    """
    Run terraform init in the specified directory

    Args:
        dir_path: Path to the directory containing Terraform files

    Returns:
        tuple: (success, output) where success is a boolean and output is the command output
    """
    logger.info(f"Running tflocal init in {dir_path}")

    try:
        process = subprocess.run(
            ["tflocal", "init", "-no-color"],
            capture_output=True,
            text=True
        )
        success = process.returncode == 0
        output = process.stdout + process.stderr

        if success:
            logger.info(f"✅ Tflocal init successful in {os.path.basename(dir_path)}")
        else:
            logger.error(f"❌ Tflocal init failed in {os.path.basename(dir_path)}")

        return success, output
    except Exception as e:
        logger.exception(f"Error during tflocal init in {os.path.basename(dir_path)}")
        return False, str(e)


def run_terraform_plan(dir_path):
    """
    Run terraform plan in the specified directory

    Args:
        dir_path: Path to the directory containing Terraform files

    Returns:
        tuple: (success, output) where success is a boolean and output is the command output
    """
    logger.info(f"Running tflocal plan in {dir_path}")

    try:
        plan_process = subprocess.run(
            ["tflocal", "plan", "-no-color", "-out=tfplan"],
            capture_output=True,
            text=True
        )
        plan_output = plan_process.stdout + plan_process.stderr
        plan_success = plan_process.returncode == 0

        status_icon = "✅" if plan_success else "❌"
        logger.info(
            f"{status_icon} Tflocal plan {'successful' if plan_success else 'failed'} in {os.path.basename(dir_path)}")

        if plan_success:
            # Export the plan to JSON
            logger.info(f"Exporting plan to JSON in {os.path.basename(dir_path)}")
            json_process = subprocess.run(
                ["tflocal", "show", "-json", "tfplan"],
                capture_output=True,
                text=True
            )

            if json_process.returncode == 0:
                with open("tfplan.json", "w") as f:
                    f.write(json_process.stdout)
                logger.info(f"✅ Plan JSON exported in {os.path.basename(dir_path)}")
            else:
                logger.error(f"❌ Failed to export plan to JSON in {os.path.basename(dir_path)}")

        return plan_success, plan_output
    except Exception as e:
        logger.exception(f"Error during tflocal plan in {os.path.basename(dir_path)}")
        return False, str(e)


def reset_localstack_state():
    """
    Reset the LocalStack state

    Returns:
        bool: True if successful, False otherwise
    """
    try:
        logger.info("Resetting LocalStack state")
        response = requests.post("http://localhost:4566/_localstack/state/reset")
        if response.status_code == 200:
            logger.info("✅ Successfully reset LocalStack state")
            return True
        else:
            logger.warning(f"⚠️ Failed to reset LocalStack state: Status code {response.status_code}")
            return False
    except Exception as e:
        logger.exception("⚠️ Error resetting LocalStack state")
        return False


def run_terraform_commands(dir_path):
    """
    Run tflocal init and plan in the specified directory

    Args:
        dir_path: Path to the directory containing Terraform files

    Returns:
        tuple: (directory_name, init_success, plan_success, plan_output)
    """
    dir_name = os.path.basename(dir_path)
    logger.info(f"Processing directory: {dir_name}")

    # Change to the target directory
    original_dir = os.getcwd()
    os.chdir(dir_path)

    try:
        # Run tflocal init
        init_success, init_output = run_terraform_init(dir_path)

        if init_success:
            # Run tflocal plan
            plan_success, plan_output = run_terraform_plan(dir_path)
        else:
            plan_success = False
            plan_output = init_output

    except Exception as e:
        logger.exception(f"Error in {dir_name}")
        plan_success = False
        plan_output = str(e)

    # Change back to the original directory
    os.chdir(original_dir)

    # Reset LocalStack state
    reset_localstack_state()

    return (dir_name, init_success, plan_success, plan_output)