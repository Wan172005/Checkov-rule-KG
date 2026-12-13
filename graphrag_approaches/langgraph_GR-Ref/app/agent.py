# agent.py

"""
Agent logic for Terraform Agent with comprehensive reference handling
"""

import os
import json
from typing import Dict, List, Any, TypedDict, Set
from langchain_openai import AzureChatOpenAI
from app.neo4j_client_2 import get_resource_information2, find_all_referenced_resources

import inspect

print(inspect.signature(get_resource_information2))

from langchain_chroma import Chroma
from langchain_huggingface import HuggingFaceEmbeddings


# Define the state type
class AgentState(TypedDict):
    """State for the Terraform Agent graph."""
    query: str
    identified_resources: List[str]  # All resources (directly identified + referenced)
    directly_identified_resources: List[str]  # Resources identified from the query
    referenced_resources: List[str]  # Resources identified through references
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


# Fixed agent.py Function for Resource Identification

def identify_resources(state: AgentState) -> AgentState:
    """
    Identify Terraform resources needed based on the user's query.
    Also identifies resources that are referenced by the initially identified resources,
    including references from identified optional arguments and blocks.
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

        # Filter by unique resource type (directly identified resources)
        directly_identified_resources = set()
        for result in results:
            directly_identified_resources.add(result["resource type"])
        print(f"Directly identified resource types: {directly_identified_resources}")

        # Find all referenced resources including those from optional identified arguments and blocks
        all_resources = set(directly_identified_resources)
        referenced_resources = set()

        if directly_identified_resources:
            # For each directly identified resource, find optional arguments and blocks to identify
            for resource in directly_identified_resources:
                print(f"Finding optional arguments and blocks for resource: {resource}")
                # Find optional arguments for this resource based on the query
                optional_arguments = []
                optional_blocks = []

                # This part uses the existing vector search to identify relevant optional arguments and blocks
                arguments_blocks = vector_store_optional_arguments_blocks.similarity_search_with_score(
                    query=query,
                    k=5,  # best match
                    filter={"resource": resource}
                )

                for doc, score in arguments_blocks:
                    if doc.metadata["type"] == "argument" and (len(doc.metadata["path"].split(".")) == 1):
                        optional_arguments.append(doc.metadata["path"])
                    if doc.metadata["type"] == "block" or (len(doc.metadata["path"].split(".")) > 1):
                        optional_blocks.append(doc.metadata["path"].split(".")[0])
                optional_blocks = list(set(optional_blocks))

                print(f"Identified optional arguments: {optional_arguments}")
                print(f"Identified optional blocks: {optional_blocks}")

                try:
                    # Find resources referenced by this resource, including from identified optional arguments and blocks
                    deps = find_all_referenced_resources(
                        resource,
                        identified_optional_arguments_names=optional_arguments,
                        identified_optional_blocks_names=optional_blocks
                    )

                    if deps:
                        print(f"Resources referenced by {resource} (including optional references): {deps}")
                        referenced_resources.update(deps)
                except Exception as e:
                    print(f"Error finding references for resource {resource}: {e}")

                    # Fallback to simpler reference finding if the comprehensive one fails
                    try:
                        # Just try to find required references as a fallback
                        basic_deps = find_referenced_resources(resource)
                        if basic_deps:
                            print(f"Fallback: Resources referenced by {resource} (required only): {basic_deps}")
                            referenced_resources.update(basic_deps)
                    except Exception as fallback_error:
                        print(f"Fallback error finding references for resource {resource}: {fallback_error}")

            # Add referenced resources to the complete set
            all_resources.update(referenced_resources)
            print(f"All resources (including references): {all_resources}")

        # Update the state with identified resources
        return {
            **state,
            "identified_resources": list(all_resources),
            "directly_identified_resources": list(directly_identified_resources),
            "referenced_resources": list(referenced_resources - directly_identified_resources),
            # Only include resources not already directly identified
            "error": "" if all_resources else "No resources identified"
        }
    except Exception as e:
        print(f"Error identifying resources: {e}")
        # Provide a default state that can be used even if resource identification fails
        return {
            **state,
            "identified_resources": [],
            "directly_identified_resources": [],
            "referenced_resources": [],
            "error": f"Error identifying resources: {e}"
        }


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
            else:
                example_title = '0'  # Default example

            print(f"Best example found: {example_title}")

            # Find optional arguments and blocks that are relevant to the query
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

            print(f"Query-relevant optional arguments: {optional_arguments}")
            print(f"Query-relevant optional blocks: {optional_blocks}")

            print(f"Querying knowledge graph for: {resource}")
            # Note whether this is a directly identified or referenced resource
            is_referenced = resource in state["referenced_resources"]
            resource_type = "referenced" if is_referenced else "directly identified"
            print(f"Resource type: {resource_type}")

            resource_information[resource] = get_resource_information2(resource_name=resource,
                                                                       example_title=example_title,
                                                                       identified_optionals_args=optional_arguments,
                                                                       identified_optionals_blocks=optional_blocks
                                                                       )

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
    all_resources = state["identified_resources"]
    directly_identified = state["directly_identified_resources"]
    referenced = state["referenced_resources"]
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
    Note that these resources include both required and OPTIONAL elements, with the optional elements that are relevant to the user query being highlighted.

    ## Directly Identified Resources (based on user query):
    {", ".join(directly_identified)}
    """

    if referenced:
        response_prompt += f"""

    ## Referenced Resources (identified through dependencies):
    {", ".join(referenced)}
    """

    response_prompt += """

    ## Resource Details:
    """

    # First provide details for directly identified resources
    for resource in directly_identified:
        response_prompt += f"\n### {resource} (directly identified) ###\n{resource_info.get(resource, 'No info available.')}\n"

    # Then provide details for referenced resources
    for resource in referenced:
        response_prompt += f"\n### {resource} (referenced by other resources) ###\n{resource_info.get(resource, 'No info available.')}\n"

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