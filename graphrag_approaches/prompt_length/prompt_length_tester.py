import os
import csv
import json
import statistics
from typing import Dict, List, Any
import logging
import tiktoken

from langchain_chroma import Chroma
from langchain_huggingface import HuggingFaceEmbeddings
from explore_and_test.langgraph_test_summaries.app.neo4j_client_2 import get_resource_information2

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler("graphrag_debug.log"),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger("graphrag_analyzer")

class PromptAnalyzer:
    def __init__(self, csv_path: str, use_real_neo4j: bool = True, model_name: str = "gpt-4o"):
        self.csv_path = csv_path
        self.model_name = model_name
        self.prompt_lengths = []
        self.prompt_tokens = []
        self.resource_counts = []
        self.detailed_results = []

        try:
            self.encoding = tiktoken.encoding_for_model(model_name)
        except KeyError:
            self.encoding = tiktoken.get_encoding("cl100k_base")

        self.embeddings = HuggingFaceEmbeddings(model_name="all-mpnet-base-v2")

        self.persist_directory = "langgraph_test_embed/app/naive_chroma_db"
        self.vector_store_chunks = Chroma(
            persist_directory=self.persist_directory,
            embedding_function=self.embeddings
        )

        self.persist_directory_examples = "langgraph_test_embed/app/chroma_examples_test"
        self.vector_store_examples = Chroma(
            embedding_function=self.embeddings,
            persist_directory=self.persist_directory_examples,
            collection_name="terraform_examples"
        )

        self.vector_store_optional_arguments_blocks = Chroma(
            embedding_function=self.embeddings,
            persist_directory=self.persist_directory_examples,
            collection_name="terraform_arguments_blocks"
        )

        self.get_resource_information = get_resource_information2

    def identify_resources(self, query: str) -> List[str]:
        docs_and_scores = self.vector_store_chunks.similarity_search_with_score(query=query, k=5)
        results = [doc.metadata.get("resource_type", "unknown") for doc, _ in docs_and_scores if doc.metadata.get("resource_type", "unknown") != "unknown"]
        return list(set(results))

    def retrieve_resource_information(self, query: str, resources: List[str]) -> Dict[str, str]:
        resource_information = {}
        for resource in resources:
            example_results = self.vector_store_examples.similarity_search(query=query, k=1, filter={"resource": resource})
            example_title = example_results[0].metadata.get('title', '') if example_results else ''

            arguments_blocks = self.vector_store_optional_arguments_blocks.similarity_search_with_score(query=query, k=5, filter={"resource": resource})
            optional_arguments = [doc.metadata["path"] for doc, _ in arguments_blocks if doc.metadata["type"] == "argument" and len(doc.metadata["path"].split(".")) == 1]
            optional_blocks = list(set([doc.metadata["path"].split(".")[0] for doc, _ in arguments_blocks if doc.metadata["type"] == "block" or len(doc.metadata["path"].split(".")) > 1]))

            resource_info = self.get_resource_information(resource_name=resource, example_title=example_title, identified_optionals_args=optional_arguments, identified_optionals_blocks=optional_blocks)
            resource_information[resource] = resource_info

        return resource_information

    def construct_response_prompt(self, query: str, resources: List[str], resource_info: Dict[str, str]) -> str:
        response_prompt = f"""
        You are TerraformAI, an AI agent that builds and deploys Cloud Infrastructure written in Terraform HCL.
        Generate a description of the Terraform program you will define, followed by a single Terraform HCL program in response to each of my Instructions.
        Make sure the configuration is deployable. Create IAM roles as needed. If variables are used, make sure default values are supplied.
        Be sure to include a valid provider configuration within a valid region.
        Make sure there are no undeclared resources (e.g., as references) or variables, that is, all resources and variables needed in the configuration should be fully specified.

        Below is additional context retrieved from Terraform documentation, listing required arguments and blocks for the identified resources.
        Note that these are only the *required* elements — each resource may support additional optional arguments that could be relevant to the user query.

        ## Identified Resources:
        {", ".join(resources)}

        ## Resource Details:
        """
        for resource in resources:
            info = resource_info.get(resource, 'No info available.')
            response_prompt += f"\n### {resource} ###\n{info}\n"

        response_prompt += f"""
        ## User Query: "{query}"

        Based on the user instruction and the resource context above, generate a valid and deployable Terraform configuration.
        """
        return response_prompt

    def count_tokens(self, text: str) -> int:
        return len(self.encoding.encode(text))

    def analyze_prompt(self, query: str) -> Dict[str, Any]:
        query_tokens = self.count_tokens(query)
        resources = self.identify_resources(query)
        resource_info = self.retrieve_resource_information(query, resources) if resources else {}
        response_prompt = self.construct_response_prompt(query, resources, resource_info) if resources else ""
        prompt_length = len(response_prompt)
        prompt_tokens = self.count_tokens(response_prompt)

        return {
            "query": query,
            "query_length": len(query),
            "query_tokens": query_tokens,
            "identified_resources": resources,
            "resource_count": len(resources),
            "prompt_length": prompt_length,
            "prompt_tokens": prompt_tokens,
            "response_prompt": response_prompt
        }

    def process_csv(self):
        with open(self.csv_path, 'r', encoding='utf-8') as file:
            reader = csv.DictReader(file)
            for row in reader:
                query = row['Prompt']
                result = self.analyze_prompt(query)
                self.prompt_lengths.append(result["prompt_length"])
                self.prompt_tokens.append(result["prompt_tokens"])
                self.resource_counts.append(result["resource_count"])
                self.detailed_results.append(result)

    def generate_statistics(self):
        if not self.prompt_lengths:
            return {"error": "No prompts processed"}

        stats = {
            "total_prompts": len(self.prompt_lengths),
            "average_length": statistics.mean(self.prompt_lengths),
            "median_length": statistics.median(self.prompt_lengths),
            "min_length": min(self.prompt_lengths),
            "max_length": max(self.prompt_lengths),
            "std_dev": statistics.stdev(self.prompt_lengths) if len(self.prompt_lengths) > 1 else 0,
            "average_resources": statistics.mean(self.resource_counts),
            "prompts_with_no_resources": self.resource_counts.count(0),
            "prompts_by_resource_count": {count: self.resource_counts.count(count) for count in set(self.resource_counts)},
            "average_tokens": statistics.mean(self.prompt_tokens),
            "median_tokens": statistics.median(self.prompt_tokens),
            "min_tokens": min(self.prompt_tokens),
            "max_tokens": max(self.prompt_tokens),
            "std_dev_tokens": statistics.stdev(self.prompt_tokens) if len(self.prompt_tokens) > 1 else 0
        }
        return stats

    def save_results(self, output_dir: str = "results"):
        os.makedirs(output_dir, exist_ok=True)
        stats = self.generate_statistics()
        with open(os.path.join(output_dir, "prompt_length_statistics.json"), 'w') as f:
            json.dump(stats, f, indent=2)
        with open(os.path.join(output_dir, "prompt_details.json"), 'w') as f:
            json.dump(self.detailed_results, f, indent=2)

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Analyze prompt lengths in Terraform GraphRAG system")
    parser.add_argument("--csv-path", default="iac_eval.csv", help="Path to CSV file with prompts")
    parser.add_argument("--output-dir", default="results", help="Directory to save results")
    args = parser.parse_args()

    analyzer = PromptAnalyzer(args.csv_path)
    analyzer.process_csv()
    analyzer.save_results(args.output_dir)
