#!/usr/bin/env python3
"""
Script to run error analysis on Terraform and OPA validation results.
Uses the unified pattern approach with single subcategory_patterns.json file.
"""
import os
import sys
import argparse
import logging
import shutil

# Add the parent directory to the Python path to enable relative imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Analyze multiple errors in Terraform and OPA validation results')
    parser.add_argument('--terraform-results', required=True,
                        help='Path to Terraform validation results CSV')
    parser.add_argument('--opa-results', default=None,
                        help='Path to OPA validation results CSV (optional)')
    parser.add_argument('--output-dir', default='multi_error_analysis_results',
                        help='Output directory for analysis results and visualizations')
    parser.add_argument('--sample-size', type=int, default=10,
                        help='Number of samples per error category for manual analysis')
    parser.add_argument('--log-dir', default='logs',
                        help='Directory for log files')
    parser.add_argument('--detailed-output', action='store_true',
                        help='Generate detailed output with multi-error information')
    parser.add_argument('--patterns-file', default=None,
                        help='Path to custom patterns JSON file (unified category and subcategory patterns)')

    return parser.parse_args()


def main():
    """Main function to run multi-error analysis"""
    # Parse command line arguments
    args = parse_args()

    # Import these here to catch import errors
    try:
        # Import necessary modules
        from iac_research.analysis.error_analyzer import IaCErrorAnalyzer
        from iac_research.utils.logging import setup_logger

        # Set up logging
        logger = setup_logger('multi_error_analysis', log_dir=args.log_dir)
    except ImportError as e:
        print(f"ERROR: Failed to import required modules: {e}")
        print("Make sure the iac_research package is in your PYTHONPATH")
        sys.exit(1)

    # Validate input files
    if not os.path.exists(args.terraform_results):
        logger.error(f"Terraform results file not found: {args.terraform_results}")
        sys.exit(1)

    if args.opa_results and not os.path.exists(args.opa_results):
        logger.warning(f"OPA results file not found: {args.opa_results}")
        args.opa_results = None

    # Check for custom patterns file
    if args.patterns_file and not os.path.exists(args.patterns_file):
        logger.warning(f"Patterns file not found: {args.patterns_file}")
        args.patterns_file = None

    # Create output directory if it doesn't exist
    os.makedirs(args.output_dir, exist_ok=True)

    # Create log directory if it doesn't exist
    if args.log_dir:
        os.makedirs(args.log_dir, exist_ok=True)

    try:
        # Initialize and run error analyzer
        logger.info("Starting multi-error analysis...")
        analyzer = IaCErrorAnalyzer(args.terraform_results, args.opa_results)

        # Copy custom patterns file if provided
        if args.patterns_file:
            try:
                dest_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'iac_research', 'analysis',
                                         'subcategory_patterns.json')
                shutil.copy(args.patterns_file, dest_path)
                logger.info(f"Copied custom patterns to {dest_path}")
            except Exception as e:
                logger.warning(f"Error copying patterns file: {e}")

        # Load and process data
        analyzer.load_data()
        analyzer.merge_results()
        analyzer.classify_errors()

        # Generate error report
        logger.info(f"Generating multi-error report in {args.output_dir}...")
        report_path = analyzer.generate_error_report(args.output_dir)

        # Check if we have individual errors
        individual_errors_path = os.path.join(args.output_dir, 'individual_errors.csv')
        if os.path.exists(individual_errors_path):
            logger.info(f"Generated individual errors file with {len(analyzer.all_errors)} errors")

        # If detailed output is requested, extract more insights
        if args.detailed_output:
            # Get statistics
            stats = analyzer.get_error_statistics()

            # Print summary to console
            print("\n===== MULTI-ERROR ANALYSIS SUMMARY =====")
            print(f"Total scripts analyzed: {stats['overall']['total_scripts']}")
            print(f"Success rate: {stats['overall']['success_rate']:.2%}")

            print("\nError count statistics:")
            print(f"Total individual errors found: {len(analyzer.all_errors)}")
            print(f"Average errors per failed script: {stats['error_counts']['mean']:.2f}")
            print(f"Maximum errors in a script: {stats['error_counts']['max']:.0f}")

            print("\nTop 5 error categories:")
            all_cats = sorted([(cat, count) for cat, count in stats['error_categories']['all_counts'].items()
                               if cat != 'None'], key=lambda x: x[1], reverse=True)[:5]
            for cat, count in all_cats:
                print(f"- {cat}: {count}")

            if 'resource_errors' in stats and stats['resource_errors']:
                print("\nTop 3 problematic resource types:")
                resource_total_counts = {res: sum(cats.values()) for res, cats in stats['resource_errors'].items()}
                top_resources = sorted(resource_total_counts.items(), key=lambda x: x[1], reverse=True)[:3]
                for res, count in top_resources:
                    print(f"- {res}: {count} errors")

            # Save detailed error count distribution
            dist_path = os.path.join(args.output_dir, 'error_count_distribution.csv')
            with open(dist_path, 'w') as f:
                f.write("Error Count,Number of Scripts,Percentage\n")
                total = stats['overall']['total_scripts']
                for count, num_scripts in sorted(stats['error_counts']['distribution'].items()):
                    percentage = num_scripts / total
                    f.write(f"{count},{num_scripts},{percentage:.4f}\n")
            logger.info(f"Saved error count distribution to {dist_path}")

        logger.info(f"Multi-error analysis complete. Report saved to {report_path}")
        print(f"\nAnalysis complete! Report saved to: {os.path.abspath(report_path)}")
        print(f"Individual errors saved to: {os.path.abspath(individual_errors_path)}")

    except Exception as e:
        logger.exception(f"Error during analysis: {e}")
        print(f"\nERROR: Analysis failed: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()