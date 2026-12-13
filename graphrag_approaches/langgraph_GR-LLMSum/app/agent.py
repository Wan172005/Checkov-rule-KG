"""
Agent logic for Terraform Agent
"""

import os
import json
from typing import Dict, List, Any, TypedDict
from langchain_openai import AzureChatOpenAI
#from app.neo4j_client import query_knowledge_graph
from app.neo4j_client_2 import get_resource_information2

import inspect
print(inspect.signature(get_resource_information2))

from langchain_chroma import Chroma
from langchain_huggingface import HuggingFaceEmbeddings

# Define the state type
class AgentState(TypedDict):
    """State for the Terraform Agent graph."""
    query: str
    identified_resources: List[str]
    resource_information: Dict[str, Any]
    response: str
    error: str
    should_end: bool
    resource_identification_prompt: str
    response_prompt: str

# Initialize the OpenAI model
llm = AzureChatOpenAI(
        azure_deployment="gpt-4o",
        api_version="2024-12-01-preview",
        temperature=0.0,
    )

embeddings = HuggingFaceEmbeddings(model_name="all-mpnet-base-v2")
persist_directory = "app/chroma_vectors_sumarries"
vector_store_chunks = Chroma(
                persist_directory='app/naive_chroma_db',
                embedding_function=embeddings
               # collection_name="terraform_resources",
            )

vector_store_examples = Chroma(
    embedding_function=embeddings,
    persist_directory='app/chroma_examples_test',
    collection_name="terraform_examples"
)

vector_store_optional_arguments_blocks = Chroma(
    embedding_function=embeddings,
    persist_directory=persist_directory,
    collection_name="terraform_arguments_blocks"
)

def identify_resources(state: AgentState) -> AgentState:
    """
    Identify Terraform resources needed based on the user's query.

    This function uses an LLM to analyze the query and determine which
    AWS Terraform resources would be needed to fulfill the request.
    """
    print("🔍 IDENTIFYING TERRAFORM RESOURCES NEEDED...")

    query = state["query"]

    k = 5
    docs_and_scores = vector_store_chunks.similarity_search_with_score(
        query=query,
        k=k
    )

    # Call the LLM to identify resources
    try:
        results = []
        for doc, score in docs_and_scores:
            results.append({
                "content": doc.page_content,
                "metadata": doc.metadata,
                "score": score,
                "resource type": doc.metadata["resource_type"]
            })

        # filter by unique resource type
        unique_resource_types = set()
        for result in results:
            unique_resource_types.add(result["resource type"])
        print(f"Identified resource types: {unique_resource_types}")

        # Update the state with identified resources
        return {
            **state,
            "identified_resources": unique_resource_types,
            "error": "" if unique_resource_types else "No resources identified"
        }
    except Exception as e:
        print(f"Error identifying resources: {e}")
        return {**state, "error": f"Error identifying resources: {e}", "should_end": True}


def retrieve_resource_information(state: AgentState) -> AgentState:
    """
    Retrieve information about the identified resources from the Neo4j knowledge graph.
    """
    print("📚 RETRIEVING RESOURCE INFORMATION FROM KNOWLEDGE GRAPH...")
    query = state["query"]

    resources = state["identified_resources"]
    if not resources:
        return {**state, "error": "No resources to retrieve information for", "should_end": True}

    resource_information = {}

    try:
        for resource in resources:
            print(f"Finding best example for: {resource}")
            example_title = vector_store_examples.similarity_search(
                query=query,
                k=1,  # best match
                filter={"resource": resource}
            )
            if example_title:
                example_title = example_title[0].metadata['title']

            print(f"Best example found: {example_title}")


            arguments_blocks = vector_store_optional_arguments_blocks.similarity_search_with_score(
                query=query,
                k=5,  # best match
                filter={"resource": resource}
            )

            optional_arguments = []
            optional_blocks = []
            for doc, score in arguments_blocks:
                if doc.metadata["type"] == "argument" and (len(doc.metadata["path"].split(".")) == 1):
                    optional_arguments.append(doc.metadata["path"])
                if doc.metadata["type"] == "block" or (len(doc.metadata["path"].split(".")) > 1):
                    optional_blocks.append(doc.metadata["path"].split(".")[0])
            optional_blocks = list(set(optional_blocks))

            print(f"Querying knowledge graph for: {resource}")
            resource_information[resource] = get_resource_information2(resource_name=resource,
                                                                       example_title=example_title,
                                                                       identified_optionals_args=optional_arguments,
                                                                       identified_optionals_blocks=optional_blocks
                                                                       )

            # Print some information about what was found
            #required_args = len(resource_information[resource]["required_arguments"])
            #blocks = len(resource_information[resource]["blocks"])
            #print(f"Found {required_args} required arguments and {blocks} blocks for {resource}")

        # Update the state with the resource information
        return {**state, "resource_information": resource_information}
    except Exception as e:
        print(f"Error retrieving resource information: {e}")
        return {**state, "error": f"Error retrieving resource information: {e}", "should_end": True}


def generate_response(state: AgentState) -> AgentState:
    """
    Generate a response based on the retrieved resource information.
    """
    print("✍️ GENERATING RESPONSE...")

    query = state["query"]
    resources = state["identified_resources"]
    resource_info = state["resource_information"]

    if state["error"]:
        return {**state, "response": f"Error: {state['error']}", "should_end": True}

    system_message = """
                        You are TerraformAI, an AI agent that builds and deploys Cloud Infrastructure written in Terraform HCL. 
                        Generate a description of the Terraform program you will define, followed by a single Terraform HCL program in response to each of my Instructions. 
                        Make sure the configuration is deployable. Create IAM roles as needed. If variables are used, make sure default values are supplied. 
                        Be sure to include a valid provider configuration within a valid region. 
                        Make sure there are no undeclared resources (e.g., as references) or variables, that is, all resources and variables needed in the configuration should be fully specified. 
                        """

    # Create a prompt for the LLM to generate a response
    response_prompt = f"""
    Below is additional context retrieved from Terraform documentation, listing required arguments and blocks for the identified resources. 
    Note that these resources include both required and optional elements, with the optional elements that are relevant to the user query being highlighted.
    
    ## Identified Resources:
    {", ".join(resources)}
    
    ## Resource Details:
    """
    for resource in resources:
        response_prompt += f"\n### {resource} ###\n{resource_info.get(resource, 'No info available.')}\n"

    response_prompt += f"""
    
    ## User Query: "{query}"
    
    Based on the user instruction and the resource context above, generate a valid and deployable Terraform configuration.
    Always start by breaking down the the user's query and identifying the resources plus configurations needed to fulfill the request in text and then in code.
    """

    messages = [
        {"role": "system", "content": system_message},
        {"role": "user", "content": response_prompt}
    ]

    state_with_prompts = {**state, "response_prompt": response_prompt}

    try:
        response_content = llm.invoke(messages)

        return {
            **state_with_prompts,
            "response": response_content.content.strip(),
            "should_end": True
        }
    except Exception as e:
        print(f"Error generating response: {e}")
        return {
            **state,
            "response": "I apologize, but I encountered an error while generating your response.",
            "should_end": True
        }