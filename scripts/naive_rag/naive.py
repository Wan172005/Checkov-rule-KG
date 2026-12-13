#!/usr/bin/env python3
"""
Script to run the Naive RAG system for Terraform documentation.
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


def parse_args():
    """Parse command line arguments"""
    parser = argparse.ArgumentParser(description='Run the Naive RAG system for Terraform documentation')
    parser.add_argument('--operation', type=str,
                        choices=['setup', 'query', 'generate', 'generate_all'],
                        default='query',
                        help='Operation to perform')
    parser.add_argument('--llm', type=str,
                        choices=['azure_gpt_4o_mini', 'azure_gpt_4o'],
                        default='azure_gpt_4o_mini',
                        help='LLM to use for generation')
    parser.add_argument('--experiment-name', type=str, default='naive_rag')
    parser.add_argument('--query', type=str, default=None,
                        help='Query text for retrieval or generation')
    parser.add_argument('--k', type=int, default=5,
                        help='Number of documents to retrieve')
    parser.add_argument('--persist-dir', type=str, default='./naive_chroma_db',
                        help='Directory to store the vector database')
    parser.add_argument('--embedding-model', type=str, default='all-mpnet-base-v2',
                        help='HuggingFace model name for embeddings')
    parser.add_argument('--log-dir', type=str, default='logs',
                        help='Directory to store log files')

    return parser.parse_args()


def main():
    args = parse_args()

    # Set up logging
    logger = setup_logger('naive_rag_runner', log_dir=args.log_dir)

    logger.info(f"Starting operation: {args.operation}")
    logger.info(f"Documents directory: {TF_DOCS_PARSED_DIR}")

    # Initialize the RAG system
    naive_rag = NaiveRAG(
        docs_dir=TF_DOCS_PARSED_DIR,
        embedding_model=args.embedding_model,
        persist_directory=args.persist_dir
    )
    logger.info(f"Initialized Naive RAG with persist directory: {args.persist_dir}")

    llm = get_model(args.llm)

    if args.operation == 'setup':
        # Just initialize the vector store
        logger.info(f"Vector store setup complete at {args.persist_dir}")

    elif args.operation == 'query':
        if not args.query:
            logger.error("Query text is required for 'query' operation")
            sys.exit(1)

        # Perform retrieval
        logger.info(f"Retrieving documents for query: {args.query}")
        results = naive_rag.query(args.query, k=args.k)

        # Display results
        print(f"\nResults for query: {args.query}")
        print("-" * 80)
        for i, result in enumerate(results):
            print(f"Result {i + 1}:")
            print(f"Source: {result['metadata']['source']}")
            print(f"Resource Type: {result['metadata']['resource_type']}")
            print(f"Score: {result['score']}")
            print(f"Content: {result['content'][:200]}...")
            print("-" * 80)

        logger.info(f"Retrieved {len(results)} documents")

    elif args.operation == 'generate':
        if not args.query:
            logger.error("Query text is required for 'generate' operation")
            sys.exit(1)

        # Generate response
        logger.info(f"Generating response for query: {args.query}")
        response = naive_rag.generate(args.query, llm=llm, k=args.k)

        # Display response
        print(f"\nGenerated response for: {args.query}")
        print("-" * 80)
        print(response.content)
        print("-" * 80)

        logger.info("Response generation complete")

    elif args.operation == 'generate_all':
        prompts = load_prompts()
        logger.info(f"Loaded {len(prompts)} prompts")

        token_usage_summary = []

        for index, prompt in prompts.items():
            logger.info(f"Generating response for prompt {index}: {prompt}")
            response = naive_rag.generate(prompt, llm=llm, k=args.k)
            
            # Log token usage
            token_data = response.response_metadata.get("token_usage", {})
            token_data["timestamp"] = datetime.now().isoformat()
            token_data["experiment"] = args.experiment_name
            token_data["prompt_index"] = index
            token_usage_summary.append(token_data)

            # Save the generated script
            save_terraform_script(response.content, index, args.experiment_name)
            logger.info(f"Saved generated script")

        save_token_usage_summary(token_usage_summary, args.experiment_name)

    else:
        logger.error(f"Unknown operation: {args.operation}")
        sys.exit(1)


if __name__ == "__main__":
    main()