"""
Utilities for processing CSV data for Terraform evaluation.
"""
import csv
import os
import pandas as pd
import logging
from iac_research.file_operations.terraform_cleaner import clean_terraform_script

logger = logging.getLogger(__name__)


def csv_to_terraform_files(csv_file, output_dir, script_column='Generated Script'):
    """
    Convert scripts in a CSV file to individual Terraform files.

    Args:
        csv_file (str): Path to CSV file
        output_dir (str): Output directory for Terraform files
        script_column (str): Column name containing Terraform scripts

    Returns:
        int: Number of files created
    """
    # Create the base directory if it doesn't exist
    os.makedirs(output_dir, exist_ok=True)

    created_count = 0

    try:
        # Open the CSV file and process each row
        with open(csv_file, 'r', encoding='utf-8') as file:
            reader = csv.DictReader(file)
            for i, row in enumerate(reader):
                # Extract the generated script
                if script_column not in row:
                    logger.error(f"Column '{script_column}' not found in CSV")
                    return created_count

                script = row[script_column]

                # Clean the script
                clean_script_text = clean_terraform_script(script)

                # Create a directory for this script
                dir_name = f'{i}'
                dir_path = os.path.join(output_dir, dir_name)
                os.makedirs(dir_path, exist_ok=True)

                # Write the script to a main.tf file
                tf_file_path = os.path.join(dir_path, 'main.tf')
                with open(tf_file_path, 'w', encoding='utf-8') as tf_file:
                    tf_file.write(clean_script_text)

                logger.info(f"Created {tf_file_path}")
                created_count += 1

        logger.info(f"Generated {created_count} Terraform files from CSV")
        return created_count

    except Exception as e:
        logger.exception(f"Error processing CSV file: {e}")
        return created_count


def generate_test_files_from_csv(csv_file, output_dir):
    """
    Generate full test directories with Terraform files and Rego intent files.

    Args:
        csv_file (str): Path to CSV file with evaluation data
        output_dir (str): Output directory for generated files

    Returns:
        int: Number of directories created
    """
    try:
        # Read the CSV file
        df = pd.read_csv(csv_file)

        # Create base directory if it doesn't exist
        if not os.path.exists(output_dir):
            os.makedirs(output_dir)

        created_count = 0

        # Process each row
        for index, row in df.iterrows():
            # Create directory for the row
            dir_name = os.path.join(output_dir, f"{index}")
            if not os.path.exists(dir_name):
                os.makedirs(dir_name)

            # Create main.tf file with Reference output content if it exists
            if 'Reference output' in df.columns and not pd.isna(row['Reference output']):
                reference_output = clean_terraform_script(row['Reference output'])
                with open(os.path.join(dir_name, 'main.tf'), 'w') as f:
                    f.write(reference_output)

            # Create intent.rego file with Rego intent content if it exists
            if 'Rego intent' in df.columns and not pd.isna(row['Rego intent']):
                rego_intent = clean_terraform_script(row['Rego intent'])
                with open(os.path.join(dir_name, 'intent.rego'), 'w') as f:
                    f.write(rego_intent)

            # Create a README.md file with details about the prompt
            readme_content = []
            readme_content.append(f"# Prompt {index}\n")

            for field in ['Resource', 'Prompt', 'Difficulty', 'Intent']:
                if field in df.columns and not pd.isna(row[field]):
                    readme_content.append(f"## {field}\n\n{row[field]}\n")

            with open(os.path.join(dir_name, 'README.md'), 'w') as f:
                f.write("\n".join(readme_content))

            created_count += 1
            logger.info(f"Created test directory: {dir_name}")

        logger.info(f"Generated {created_count} test directories")
        return created_count

    except Exception as e:
        logger.exception(f"Error generating test files: {e}")
        return 0