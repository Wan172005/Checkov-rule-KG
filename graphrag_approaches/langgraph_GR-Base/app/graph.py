"""
Graph definition for Terraform Agent
"""

from typing import Dict, List, Any, TypedDict, Annotated
from langgraph.graph import StateGraph, END
from app.agent import identify_resources, retrieve_resource_information, generate_response

# Define the state schema
class AgentState(TypedDict):
    """State for the Terraform Agent graph."""
    query: str
    identified_resources: List[str]
    resource_information: Dict[str, Any]
    response: str
    error: str
    should_end: bool


def should_end(state: AgentState) -> bool:
    """
    Determine if the workflow should end.
    """
    return state.get("should_end", False)


def get_graph():
    """
    Create and return the agent workflow graph.
    This is the function that LangGraph server will look for.
    """
    # Define and create the workflow with the state schema
    workflow = StateGraph(AgentState)

    # Add the nodes
    workflow.add_node("identify_resources", identify_resources)
    workflow.add_node("retrieve_resource_information", retrieve_resource_information)
    workflow.add_node("generate_response", generate_response)

    # Add the edges with conditional routing
    workflow.add_conditional_edges(
        "retrieve_resource_information",
        should_end,
        {
            True: END,
            False: "generate_response"
        }
    )

    # Add the remaining edges
    workflow.add_edge("identify_resources", "retrieve_resource_information")
    workflow.add_edge("generate_response", END)

    # Set the entry point
    workflow.set_entry_point("identify_resources")

    # Compile the workflow
    return workflow.compile()