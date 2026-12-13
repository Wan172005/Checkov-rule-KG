"""
Neo4j client for the Terraform Agent
"""

import os
from typing import Dict, Any
from neo4j import GraphDatabase

# Neo4j connection
NEO4J_URI = os.getenv("NEO4J_URI", "bolt://localhost:7687")
NEO4J_USER = os.getenv("NEO4J_USER", "neo4j")
NEO4J_PASSWORD = os.getenv("NEO4J_PASSWORD", "12345678")

# Initialize the Neo4j driver
neo4j_driver = GraphDatabase.driver(NEO4J_URI, auth=(NEO4J_USER, NEO4J_PASSWORD))

def format_prompt_from_neo4j_result(resource_data):
    if "error" in resource_data:
        return f"Error: {resource_data['error']}"

    lines = []

    # Resource header
    lines.append(f"Resource: {resource_data['name']}")
    lines.append(f"Description: {resource_data['description']}\n")


    # Required arguments
    if resource_data["required_arguments"]:
        lines.append("Required Arguments:")
        for arg in resource_data["required_arguments"]:
            lines.append(f"- {arg['name']} ({arg['type']}): {arg['description']}")
        lines.append("")

    # Optional arguments
    if resource_data["optional_arguments"]:
        lines.append("Optional Arguments:")
        for arg in resource_data["optional_arguments"]:
            lines.append(f"- {arg['name']} ({arg['type']})")
        lines.append("")

    # Required blocks
    if resource_data["required_blocks"]:
        lines.append("Required Blocks:")
        for block in resource_data["required_blocks"]:
            block_name = block["name"]
            block_desc = block.get("description", "")
            lines.append(f"- Block: {block_name} —  {block_desc}")

            # Required block arguments
            for arg in block.get("required_arguments", []):
                lines.append(f"  - {arg['name']} ({arg['type']}):  {arg['description']}")

            # Required nested blocks
            nested_blocks = block.get("required_nested_blocks", [])
            if nested_blocks:
                lines.append("  Nested Required Blocks:")
                for nested in nested_blocks:
                    nested_name = nested["name"]
                    nested_desc = nested.get("description", "")
                    lines.append(f"    - {nested_name} —  {nested_desc}")

                    # Required nested block arguments
                    for arg in nested.get("required_arguments", []):
                        lines.append(f"      - {arg['name']} ({arg['type']}): {arg['description']}")

            lines.append("")

    #example
    if resource_data["example"]:
        lines.append("Example:")
        # add the title of the example
        lines.append(f"- {resource_data['example']['name']}")
        # add the code of the example
        lines.append(f"```hcl\n{resource_data['example']['code']}\n```")


    # Optional blocks with required arguments (if needed)
    # You can choose to include or exclude this section based on your needs

    return "\n".join(lines)


def query_knowledge_graph(resource_name: str, example_title: str) -> Dict[str, Any]:
    """
    Query the Neo4j knowledge graph for information about a specific resource.
    """
    # Revised Cypher query - no nested aggregates
    # Revised Cypher query - more flexible approach for simple resources
    # Main query to get resource and all blocks
    # Main query to get resource and all blocks
    # Main query to get resource, required arguments, and required blocks
    #     WHERE e.name = $example_title
    CYPHER_QUERY = """
        MATCH (r:Resource {name: $resource_name})

        // Get required arguments for the resource
        OPTIONAL MATCH (r)-[:HAS_ARGUMENT]->(arg:Argument)
        WHERE arg.required = true

        WITH r, collect(DISTINCT {
          name: arg.name,
          type: arg.type,
          description: arg.description
        }) AS required_arguments

        // Get optional arguments (only name and type)
        OPTIONAL MATCH (r)-[:HAS_ARGUMENT]->(opt_arg:Argument)
        WHERE opt_arg.required = false

        WITH r, required_arguments,
             collect(DISTINCT {
               name: opt_arg.name,
               type: opt_arg.type
             }) AS optional_arguments

        // Get required blocks (where cardinality[0] >= 1)
        OPTIONAL MATCH (r)-[:HAS_BLOCK]->(b:Block)
        WHERE b.cardinality[0] >= 1

        OPTIONAL MATCH (r)-[:HAS_BLOCK]->(all_b:Block)

        // Get example with title
        OPTIONAL MATCH (r)-[:HAS_EXAMPLE]->(e:Example)
        WHERE e.index = 0

        // Return everything
        RETURN r.name AS resource_name,
               r.description AS resource_description,
               required_arguments,
               optional_arguments,
               collect(DISTINCT {
                 element_id: elementId(b),
                 name: b.name,
                 description: b.description,
                 resource: b.resource,
                 cardinality: b.cardinality
               }) AS required_blocks,
               collect(DISTINCT {
                 element_id: elementId(all_b),
                 name: all_b.name,
                 description: all_b.description,
                 resource: all_b.resource,
                 cardinality: all_b.cardinality
               }) AS all_blocks,
               {
                 name: e.name,
                 code: e.code
               } AS example
        """

    # Query for required block arguments
    BLOCK_ARGUMENTS_QUERY = """
    MATCH (b:Block)
    WHERE elementId(b) = $block_id

    // Get required arguments for this block
    OPTIONAL MATCH (b)-[:HAS_ARGUMENT]->(arg:Argument)
    WHERE arg.required = true

    RETURN collect(DISTINCT {
      name: arg.name,
      type: arg.type,
      description: arg.description
    }) AS required_arguments
    """

    # Query for required nested blocks
    NESTED_BLOCKS_QUERY = """
    MATCH (b:Block)-[:HAS_BLOCK]->(bb:Block)
    WHERE elementId(b) = $block_id
    AND bb.cardinality[0] >= 1

    RETURN collect(DISTINCT {
      element_id: elementId(bb),
      name: bb.name,
      description: bb.description,
      resource: bb.resource,
      cardinality: bb.cardinality
    }) AS required_nested_blocks
    """

    with neo4j_driver.session() as session:
        # Get main resource info
        result = session.run(CYPHER_QUERY, resource_name=resource_name, example_title=example_title).single()

        if not result:
            return {"error": f"Resource '{resource_name}' not found"}

        # Build resource data
        resource_data = {
            "name": result["resource_name"],
            "description": result["resource_description"],
            "required_arguments": result["required_arguments"],
            "optional_arguments": result["optional_arguments"],
            "required_blocks": [],
            "optional_blocks": [],
            "example": result["example"]
        }

        # Process required blocks
        for block in result["required_blocks"]:
            if block["element_id"] is None:
                continue

            block_id = block["element_id"]

            # Get required block arguments
            block_args = session.run(BLOCK_ARGUMENTS_QUERY, block_id=block_id).single()
            block["required_arguments"] = block_args["required_arguments"] if block_args else []

            # Get required nested blocks
            nested_blocks = session.run(NESTED_BLOCKS_QUERY, block_id=block_id).single()
            block["required_nested_blocks"] = []

            if nested_blocks and nested_blocks["required_nested_blocks"]:
                for nested_block in nested_blocks["required_nested_blocks"]:
                    if nested_block["element_id"] is None:
                        continue

                    nested_id = nested_block["element_id"]

                    # Get required nested block arguments
                    nested_args = session.run(BLOCK_ARGUMENTS_QUERY, block_id=nested_id).single()
                    nested_block["required_arguments"] = nested_args["required_arguments"] if nested_args else []

                    block["required_nested_blocks"].append(nested_block)

            resource_data["required_blocks"].append(block)

        # Identify optional blocks (all blocks minus required blocks)
        required_block_ids = {block["element_id"] for block in result["required_blocks"] if block["element_id"] is not None}

        for block in result["all_blocks"]:
            if block["element_id"] is None or block["element_id"] in required_block_ids:
                continue

            resource_data["optional_blocks"].append(block)

    neo4j_driver.close()
    return resource_data

def get_resource_information(resource_name: str, example_title: str) -> str:
    """
    Retrieve resource information from the Neo4j knowledge graph.
    """
    resource_data = query_knowledge_graph(resource_name, example_title)
    formatted_prompt = format_prompt_from_neo4j_result(resource_data)
    return formatted_prompt