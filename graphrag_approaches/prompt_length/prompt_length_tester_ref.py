import os
import csv
import json
import statistics
from typing import Dict, List, Any
import logging
import tiktoken

from langchain_chroma import Chroma
from langchain_huggingface import HuggingFaceEmbeddings
from explore_and_test.langgraph_test_references_extended.app.neo4j_client_2 import get_resource_information2, find_all_referenced_resources

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler("enhanced_graphrag_debug.log"),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger("enhanced_graphrag_analyzer")

class EnhancedPromptAnalyzer:
    def __init__(self, csv_path: str, model_name: str = "gpt-4o"):
        self.csv_path = csv_path
        self.model_name = model_name
        self.prompt_lengths = []
        self.prompt_tokens = []
        self.resource_counts = []
        self.directly_identified_counts = []
        self.referenced_counts = []
        self.detailed_results = []

        try:
            self.encoding = tiktoken.encoding_for_model(model_name)
        except KeyError:
            self.encoding = tiktoken.get_encoding("cl100k_base")

        self.embeddings = HuggingFaceEmbeddings(model_name="all-mpnet-base-v2")

        self.vector_store_chunks = Chroma(
            persist_directory='langgraph_test_references_extended/app/naive_chroma_db',
            embedding_function=self.embeddings
        )

        self.vector_store_examples = Chroma(
            embedding_function=self.embeddings,
            persist_directory='langgraph_test_references_extended/app/chroma_examples_test',
            collection_name="terraform_examples"
        )

        self.vector_store_optional_arguments_blocks = Chroma(
            embedding_function=self.embeddings,
            persist_directory='langgraph_test_references_extended/app/chroma_vectors_sumarries',
            collection_name="terraform_arguments_blocks"
        )

        self.get_resource_information = get_resource_information2
        self.find_all_referenced_resources = find_all_referenced_resources

    def identify_resources(self, query: str) -> Dict[str, Any]:
        docs_and_scores = self.vector_store_chunks.similarity_search_with_score(query=query, k=5)
        directly_identified_resources = set(
            doc.metadata.get("resource_type") for doc, _ in docs_and_scores if doc.metadata.get("resource_type") != "unknown"
        )

        all_resources = set(directly_identified_resources)
        referenced_resources = set()

        for resource in directly_identified_resources:
            arguments_blocks = self.vector_store_optional_arguments_blocks.similarity_search_with_score(query=query, k=5, filter={"resource": resource})
            optional_arguments = [doc.metadata["path"] for doc, _ in arguments_blocks if doc.metadata["type"] == "argument" and len(doc.metadata["path"].split(".")) == 1]
            optional_blocks = list(set([doc.metadata["path"].split(".")[0] for doc, _ in arguments_blocks if doc.metadata["type"] == "block" or len(doc.metadata["path"].split(".")) > 1]))
            deps = self.find_all_referenced_resources(resource, identified_optional_arguments_names=optional_arguments, identified_optional_blocks_names=optional_blocks)
            referenced_resources.update(deps)

        all_resources.update(referenced_resources)

        return {
            "all_resources": list(all_resources),
            "directly_identified": list(directly_identified_resources),
            "referenced": list(referenced_resources - directly_identified_resources),
            "success": True
        }

    def retrieve_resource_information(self, query: str, all_resources: List[str], directly_identified: List[str], referenced: List[str]) -> Dict[str, str]:
        resource_information = {}
        for resource in all_resources:
            example_results = self.vector_store_examples.similarity_search(query=query, k=1, filter={"resource": resource})
            example_title = example_results[0].metadata.get('title', '0') if example_results else '0'

            arguments_blocks = self.vector_store_optional_arguments_blocks.similarity_search_with_score(query=query, k=5, filter={"resource": resource})
            optional_arguments = [doc.metadata["path"] for doc, _ in arguments_blocks if doc.metadata["type"] == "argument" and len(doc.metadata["path"].split(".")) == 1]
            optional_blocks = list(set([doc.metadata["path"].split(".")[0] for doc, _ in arguments_blocks if doc.metadata["type"] == "block" or len(doc.metadata["path"].split(".")) > 1]))

            resource_info = self.get_resource_information(resource_name=resource, example_title=example_title, identified_optionals_args=optional_arguments, identified_optionals_blocks=optional_blocks)
            resource_information[resource] = resource_info

        return resource_information

    def construct_response_prompt(self, query: str, directly_identified: List[str], referenced: List[str], resource_info: Dict[str, str]) -> str:
        system_message = """
        You are TerraformAI, an AI agent that builds and deploys Cloud Infrastructure written in Terraform HCL.
        """
        response_prompt = f"""
        ## Directly Identified Resources:
        {", ".join(directly_identified)}

        ## Referenced Resources:
        {", ".join(referenced)}

        ## Resource Details:
        """
        for resource in directly_identified:
            response_prompt += f"\n### {resource} (direct)\n{resource_info.get(resource, 'No info available.')}\n"
        for resource in referenced:
            response_prompt += f"\n### {resource} (referenced)\n{resource_info.get(resource, 'No info available.')}\n"

        response_prompt += f"""
        ## User Query:
        "{query}"
        """

        return f"SYSTEM MESSAGE:\n{system_message}\n\nUSER PROMPT:\n{response_prompt}"

    def count_tokens(self, text: str) -> int:
        return len(self.encoding.encode(text))

    def analyze_prompt(self, query: str) -> Dict[str, Any]:
        query_tokens = self.count_tokens(query)
        result = self.identify_resources(query)

        if not result["success"]:
            return {"query": query, "error": "Failed resource identification"}

        all_resources = result["all_resources"]
        directly_identified = result["directly_identified"]
        referenced = result["referenced"]

        resource_info = self.retrieve_resource_information(query, all_resources, directly_identified, referenced)
        response_prompt = self.construct_response_prompt(query, directly_identified, referenced, resource_info)

        return {
            "query": query,
            "query_length": len(query),
            "query_tokens": query_tokens,
            "all_resources": all_resources,
            "directly_identified_resources": directly_identified,
            "referenced_resources": referenced,
            "prompt_length": len(response_prompt),
            "prompt_tokens": self.count_tokens(response_prompt),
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
                self.resource_counts.append(len(result["all_resources"]))
                self.directly_identified_counts.append(len(result["directly_identified_resources"]))
                self.referenced_counts.append(len(result["referenced_resources"]))
                self.detailed_results.append(result)

    def generate_statistics(self):
        return {
            "average_prompt_length": statistics.mean(self.prompt_lengths),
            "average_prompt_tokens": statistics.mean(self.prompt_tokens),
            "average_resources": statistics.mean(self.resource_counts)
        }

    def save_results(self, output_dir: str = "results"):
        os.makedirs(output_dir, exist_ok=True)
        stats = self.generate_statistics()
        with open(os.path.join(output_dir, "enhanced_prompt_stats.json"), 'w') as f:
            json.dump(stats, f, indent=2)
        with open(os.path.join(output_dir, "enhanced_prompt_details.json"), 'w') as f:
            json.dump(self.detailed_results, f, indent=2)

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--csv-path", default="iac_eval.csv")
    parser.add_argument("--output-dir", default="results")
    parser.add_argument("--model-name", default="gpt-4o")
    args = parser.parse_args()

    analyzer = EnhancedPromptAnalyzer(args.csv_path, args.model_name)
    analyzer.process_csv()
    analyzer.save_results(args.output_dir)