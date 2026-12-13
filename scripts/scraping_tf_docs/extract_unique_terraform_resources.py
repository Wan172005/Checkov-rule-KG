"""
Extract all unique Terraform resources from a CSV file.
"""

import csv
import json
import argparse
import os


def extract_resources(csv_file, output_file):
    """
    Extract all unique resources from the CSV file and save to a JSON file.

    Args:
        csv_file (str): Path to the CSV file
        output_file (str): Path to save the JSON output
    """
    # Set to store unique resources
    resources = set()

    # Read the CSV file
    with open(csv_file, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f)

        # Look for the resource column
        for row in reader:
            # The column name from your CSV appears to be "Resource"
            if "Resource" in row and row["Resource"]:
                # Resources might be comma-separated
                resource_value = row["Resource"]
                if resource_value:
                    # Split by comma and add each resource
                    for resource in resource_value.split(','):
                        resource = resource.strip()
                        if resource:
                            resources.add(resource)

    # Convert set to sorted list
    resources_list = sorted(list(resources))

    # Create the output JSON
    output_data = {
        "resources": resources_list
    }

    # Save to JSON file
    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(output_data, f, indent=2)

    print(f"Extracted {len(resources_list)} unique Terraform resources")
    print(f"Saved to {output_file}")

    return resources_list


def main():
    parser = argparse.ArgumentParser(description="Extract Terraform resources from CSV")
    parser.add_argument('--csv-file', default='data/iac_eval.csv', help='Path to the CSV file with resources')
    parser.add_argument('--output', '-o', default='data/tf_docs/unique_terraform_resources.json',
                        help='Output JSON file (default: unique_terraform_resources.json)')

    args = parser.parse_args()

    # Check if the CSV file exists
    if not os.path.isfile(args.csv_file):
        print(f"Error: CSV file '{args.csv_file}' not found")
        return 1

    resources = extract_resources(args.csv_file, args.output)
    return 0


if __name__ == "__main__":
    exit(main())