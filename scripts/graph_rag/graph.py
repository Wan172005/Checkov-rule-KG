#!/usr/bin/env python3
"""
Script to run the Graph RAG system for Terraform documentation.
"""
import os
import sys
import argparse
from datetime import datetime
from pathlib import Path

# Add the parent directory to the Python path to enable relative imports
sys.path.append(str(Path(__file__).parent.parent.parent))

from iac_research.utils.logging import setup_logger
from iac_research.utils.generating import load_prompts, save_terraform_script, save_token_usage_summary
from iac_research.utils.llm import get_model
from iac_research.utils.paths import TF_DOCS_PARSED_DIR
from iac_research.naive_rag.rag import NaiveRAG
from langchain_openai import AzureChatOpenAI
from langgraph_sdk import get_sync_client


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Run the Naive RAG system for Terraform documentation')
    parser.add_argument('--experiment-name', type=str, default='graph_rag')
    parser.add_argument('--log-dir', type=str, default='logs',
                        help='Directory to store log files')

    return parser.parse_args()


def main():
    args = parse_args()

    # Set up logging
    logger = setup_logger('graph_rag_runner', log_dir=args.log_dir)


    prompts = load_prompts()
    logger.info(f"Loaded {len(prompts)} prompts")

    client = get_sync_client(url="http://localhost:2024")

    MAX_RETRIES = 2

    for index, prompt in prompts.items():
        logger.info(f"Generating response for prompt {index}: {prompt}")

        retries = 0
        response = None

        while retries < MAX_RETRIES and response is None:
            try:
                response_data = client.runs.wait(
                    thread_id=None,
                    assistant_id="terraform_agent",
                    input={"query": prompt}
                )
                response = response_data.get('response', None)

                if response is None:
                    logger.warning(f"Attempt {retries + 1}: No response received.")
                    retries += 1

            except Exception as e:
                logger.error(f"Attempt {retries + 1}: Error generating response: {e}")
                retries += 1

        if response is None:
            logger.error(f"Failed to get a response for prompt {index} after {MAX_RETRIES} retries.")
            continue  # Skip this prompt

        save_terraform_script(response, index, args.experiment_name)
        logger.info("Saved generated script")


if __name__ == "__main__":
    main()