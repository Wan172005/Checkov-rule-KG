import os
import pandas as pd
import re
import json

from .paths import IAC_EVAL_CSV, RUNS_DIR

def load_prompts():
    """
    Load prompts from a CSV file.

    Args:
        csv_path: Path to the CSV file containing prompts

    Returns:
        List of dictionaries containing prompt data, one per row
    """
    try:
        # Try using pandas for more robust CSV handling
        df = pd.read_csv(IAC_EVAL_CSV)
        return df['Prompt'].to_dict()
    except Exception as csv_error:
            raise Exception(f"Failed to load prompts from {IAC_EVAL_CSV}: {csv_error}")


def _extract_code(text):
    """Extract code from text that might contain markdown code blocks."""
    # If the text is wrapped in a code block, extract just the code
    if "```hcl" in text or "```terraform" in text:
        # Find the first code block
        match = re.search(r'```(?:hcl|terraform)\n(.*?)```', text, re.DOTALL)
        if match:
            return match.group(1).strip()
    elif "```" in text:
        # Generic code block
        match = re.search(r'```\n?(.*?)```', text, re.DOTALL)
        if match:
            return match.group(1).strip()

    # If no code block found or text doesn't need extraction, return as is
    return text

def save_terraform_script(script_content, row_index,
                          experiment,
                          filename="main.tf"):
    """
    Save a generated terraform script to a numbered directory.

    Args:
        script_content: The content of the terraform script
        row_index: The index of the row/prompt that generated this script
        experiment: Experiment name
        filename: The filename to save the script as (default: main.tf)

    Returns:
        Path where the script was saved
    """
    # Create base directory if it doesn't exist
    output_base_dir = os.path.join(RUNS_DIR, experiment)
    os.makedirs(output_base_dir, exist_ok=True)

    output_generated_dir = os.path.join(output_base_dir, 'generated')
    os.makedirs(output_base_dir, exist_ok=True)

    # Create directory for this specific output
    output_dir = os.path.join(output_generated_dir, str(row_index))
    os.makedirs(output_dir, exist_ok=True)

    # Save the terraform script
    output_path = os.path.join(output_dir, filename)
    with open(output_path, 'w', encoding='utf-8') as file:
        file.write(_extract_code(script_content))

    return output_path

def save_token_usage_summary(token_usage_summary, experiment_name):
    """
    Save the token usage summary to a JSON file.
    """


    # Create output directory if it doesn't exist
    usage_dir = os.path.join(RUNS_DIR, experiment_name, 'token_usage')
    os.makedirs(usage_dir, exist_ok=True)

    # Create filename based on timestamp
    filename = f"token_usage_summary.json"

    # Write token usage summary to file
    with open(os.path.join(usage_dir, filename), "w") as f:
        json.dump(token_usage_summary, f, indent=2)