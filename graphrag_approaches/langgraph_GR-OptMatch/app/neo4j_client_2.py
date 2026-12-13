"""
Neo4j client for the Terraform Agent
"""

import os
from typing import Dict, Any, List
from neo4j import GraphDatabase

# Neo4j connection
NEO4J_URI = os.getenv("NEO4J_URI", "bolt://localhost:7687")
NEO4J_USER = os.getenv("NEO4J_USER", "neo4j")
NEO4J_PASSWORD = os.getenv("NEO4J_PASSWORD", "12345678")

# Initialize the Neo4j driver
neo4j_driver = GraphDatabase.driver(NEO4J_URI, auth=(NEO4J_USER, NEO4J_PASSWORD))

def format_prompt_from_neo4j_result(resource_data: Dict[str, Any]) -> str:
    if "error" in resource_data:
        return f"Error: {resource_data['error']}"

    lines = []

    # Resource header
    lines.append(f"Resource: {resource_data['name']}")
    lines.append(f"Description: {resource_data['description']}\n")

    # Required arguments
    if resource_data.get("required_arguments"):
        lines.append("Required Arguments:")
        for arg in resource_data["required_arguments"]:
            lines.append(f"- {arg['name']} ({arg['type']}): {arg['description']}")
        lines.append("")

    # Optional arguments
    optional_args = resource_data.get("optional_arguments", [])
    if optional_args:
        lines.append("Optional Arguments:")
        identified_args_lines = []
        other_args_lines = []

        for arg in optional_args:
            if arg.get("is_identified"):
                identified_args_lines.append(f"- {arg['name']} ({arg['type']}): {arg.get('description', '(No description available)')}")
            else:
                other_args_lines.append(f"- {arg['name']} ({arg['type']})")

        if identified_args_lines:
            lines.append("Identified for detailed view:")
            lines.extend(identified_args_lines)
            lines.append("Other optional arguments:")

        lines.extend(other_args_lines) # Add remaining non-identified args
        lines.append("")


    def format_block_content(block: Dict[str, Any], indent_prefix: str = ""):
        # Helper to format arguments and nested blocks for any block type

        # Required arguments for this block

        for arg_detail in block.get("required_arguments", []):
            lines.append(f"{indent_prefix}  - {arg_detail['name']} ({arg_detail['type']}):  {arg_detail.get('description', '')}")

        # Optional arguments for this block (relevant if the block itself is identified)
        if block.get("is_identified") or not indent_prefix : # Show for top-level required blocks too, or any identified block
            if block.get("optional_arguments") and block.get("optional_arguments")[0]["name"] is not None:
                lines.append(f"{indent_prefix}  Optional Arguments:")
                for arg_detail in block.get("optional_arguments", []):
                    lines.append(f"{indent_prefix}  - {arg_detail['name']} ({arg_detail['type']})" )#: {arg_detail.get('description', '')}")

        # Required nested blocks
        required_nested_blocks = block.get("required_nested_blocks", [])
        if required_nested_blocks:
            lines.append(f"{indent_prefix}  Nested Required Blocks:")
            for nested in required_nested_blocks:
                nested_name = nested["name"]
                nested_desc = nested.get("description", "")
                lines.append(f"{indent_prefix}    - Block: {nested_name} —  {nested_desc}") # Consistent "Block:" prefix
                # Required arguments for this required nested block
                for nested_arg in nested.get("required_arguments", []):
                    lines.append(f"{indent_prefix}      - {nested_arg['name']} ({nested_arg['type']}): {nested_arg.get('description','')}")
                # Optional arguments for this required nested block (if fetched and desired)
                if nested.get("is_identified_nested") or not indent_prefix: # Example condition
                    if nested.get("optional_arguments") and nested.get("optional_arguments")[0]["name"] is not None:
                        lines.append(f"{indent_prefix}      Optional Arguments:")
                        for nested_arg in nested.get("optional_arguments", []):
                             lines.append(f"{indent_prefix}      - {nested_arg['name']} ({nested_arg['type']})") #: {nested_arg.get('description','')}")


        # Optional nested blocks (relevant if the block itself is identified)
        if block.get("is_identified") or not indent_prefix :
            optional_nested_blocks = block.get("optional_nested_blocks", [])
            if optional_nested_blocks:
                lines.append(f"{indent_prefix}  Optional Nested Blocks") # for this Block: {block['name']}")
                for nested in optional_nested_blocks:
                    nested_name = nested["name"]
                    nested_desc = nested.get("description", "")
                    lines.append(f"{indent_prefix}    - Block: {nested_name}") # —  {nested_desc}") # Consistent "Block:" prefix
                    # Required arguments for this optional nested block
                    for nested_arg in nested.get("required_arguments", []):
                        lines.append(f"{indent_prefix}      - {nested_arg['name']} ({nested_arg['type']}): {nested_arg.get('description','')}")
                    # Optional arguments for this optional nested block
                    if nested.get("optional_arguments") and nested.get("optional_arguments")[0]["name"] is not None:
                        lines.append(f"{indent_prefix}      Optional Arguments:")
                        for nested_arg in nested.get("optional_arguments", []):
                             lines.append(f"{indent_prefix}      - {nested_arg['name']} ({nested_arg['type']})") #: {nested_arg.get('description','')}")

    # Required blocks
    if resource_data.get("required_blocks"):
        lines.append("Required Blocks:")
        for block in resource_data["required_blocks"]:
            block_name = block["name"]
            block_desc = block.get("description", "")
            lines.append(f"- Block: {block_name} —  {block_desc}")
            format_block_content(block) # Use "" as indent_prefix for top-level blocks
            lines.append("")

    # Optional Blocks
    optional_blocks_data = resource_data.get("optional_blocks", [])

    identified_optional_blocks_list = [b for b in optional_blocks_data if b.get("is_identified")]
    non_identified_optional_blocks_list = [b for b in optional_blocks_data if not b.get("is_identified")]

    if identified_optional_blocks_list:
        lines.append("Optional Blocks (Identified for Detailed View):")
        for block in identified_optional_blocks_list:
            block_name = block["name"]
            block_desc = block.get("description", "(No description available)")
            # Format identified optional blocks THE SAME WAY as required blocks
            lines.append(f"- Block: {block_name} —  {block_desc}")
            format_block_content(block) # Use "" as indent_prefix
            lines.append("")

    if non_identified_optional_blocks_list:
        # Determine header based on whether identified blocks were already listed
        if not identified_optional_blocks_list: # If NO identified blocks were listed above
            lines.append("Optional Blocks (Excluding arguments and nested blocks):")
        else: # If there were identified blocks, this is just a list of remaining ones
            lines.append("Other Optional Blocks (Excluding arguments and nested blocks):")

        for block in non_identified_optional_blocks_list:
            lines.append(f"- {block['name']}") # Simple listing for non-identified
        lines.append("")


    # Example
    example_data = resource_data.get("example")
    if example_data and example_data.get("code"):
        lines.append("Example:")
        lines.append(f"- {example_data['name']}")
        lines.append(f"```hcl\n{example_data['code']}\n```")

    return "\n".join(lines)

# --- query_knowledge_graph and get_resource_information_with_identified_optionals ---
# --- These functions remain identical to the previous response. ---
# --- For brevity, I am not repeating them here but they are assumed to be the same. ---
# --- Make sure to use the versions that populate:
# ---   - `is_identified` for optional arguments and blocks.
# ---   - `description` for optional arguments.
# ---   - `required_arguments`, `optional_arguments`, `required_nested_blocks`, `optional_nested_blocks`
# ---     (and their respective arguments) for identified optional blocks.

def query_knowledge_graph( # Copied from previous correct version
    resource_name: str,
    example_title: str,
    identified_optional_arguments_names: List[str] = None,
    identified_optional_blocks_names: List[str] = None
) -> Dict[str, Any]:
    """
    Query the Neo4j knowledge graph for information about a specific resource,
    highlighting identified optional arguments and blocks.
    """
    if identified_optional_arguments_names is None:
        identified_optional_arguments_names = []
    if identified_optional_blocks_names is None:
        identified_optional_blocks_names = []

    CYPHER_QUERY = """
        MATCH (r:Resource {name: $resource_name})
        OPTIONAL MATCH (r)-[:HAS_ARGUMENT]->(arg:Argument) WHERE arg.required = true
        WITH r, collect(DISTINCT { name: arg.name, type: arg.type, description: arg.description }) AS required_arguments
        OPTIONAL MATCH (r)-[:HAS_ARGUMENT]->(opt_arg:Argument) WHERE opt_arg.required = false
        WITH r, required_arguments, collect(DISTINCT { name: opt_arg.name, type: opt_arg.type, description: opt_arg.description }) AS optional_arguments_all
        OPTIONAL MATCH (r)-[:HAS_BLOCK]->(b:Block) WHERE b.cardinality[0] >= 1
        WITH r, required_arguments, optional_arguments_all, collect(DISTINCT { element_id: elementId(b), name: b.name, description: b.description, resource: b.resource, cardinality: b.cardinality }) AS required_blocks_raw
        OPTIONAL MATCH (r)-[:HAS_BLOCK]->(all_b:Block)
        WITH r, required_arguments, optional_arguments_all, required_blocks_raw, collect(DISTINCT { element_id: elementId(all_b), name: all_b.name, description: all_b.description, resource: all_b.resource, cardinality: all_b.cardinality }) AS all_blocks_raw
        OPTIONAL MATCH (r)-[:HAS_EXAMPLE]->(e:Example) WHERE e.name = $example_title
        WITH r, required_arguments, optional_arguments_all, required_blocks_raw, all_blocks_raw, e LIMIT 1
        RETURN r.name AS resource_name, r.description AS resource_description, required_arguments, optional_arguments_all, required_blocks_raw, all_blocks_raw,
               CASE WHEN e IS NOT NULL THEN { name: e.name, code: e.code } ELSE null END AS example
        """
    BLOCK_ARGUMENTS_QUERY = """
        MATCH (b:Block) WHERE elementId(b) = $block_id
        OPTIONAL MATCH (b)-[:HAS_ARGUMENT]->(arg:Argument)
        WHERE $fetch_all_block_args = true OR arg.required = true
        RETURN collect(DISTINCT { name: arg.name, type: arg.type, description: arg.description, required: arg.required }) AS arguments
        """
    NESTED_BLOCKS_QUERY = """
        MATCH (b:Block)-[:HAS_BLOCK]->(bb:Block)
        WHERE elementId(b) = $block_id AND ($fetch_all_nested_blocks = true OR bb.cardinality[0] >= 1)
        RETURN collect(DISTINCT { element_id: elementId(bb), name: bb.name, description: bb.description, resource: bb.resource, cardinality: bb.cardinality, required: (bb.cardinality[0] >= 1) }) AS nested_blocks_list // Renamed from required_nested_blocks
        """

    with neo4j_driver.session() as session: # Using the global instance
        result = session.run(CYPHER_QUERY, resource_name=resource_name, example_title=example_title).single()

        if not result:
            return {"error": f"Resource '{resource_name}' not found"}

        resource_data = {
            "name": result["resource_name"], "description": result["resource_description"],
            "required_arguments": [arg for arg in result["required_arguments"] if arg.get("name")],
            "optional_arguments": [], "required_blocks": [], "optional_blocks": [],
            "example": result["example"]
        }

        for opt_arg_data in result["optional_arguments_all"]:
            if opt_arg_data.get("name"):
                opt_arg_data["is_identified"] = opt_arg_data["name"] in identified_optional_arguments_names
                resource_data["optional_arguments"].append(opt_arg_data)
        resource_data["optional_arguments"].sort(key=lambda x: (not x.get("is_identified", False), x["name"]))

        for block_detail in result["required_blocks_raw"]:
            if block_detail["element_id"] is None: continue
            block_id = block_detail["element_id"]
            block_args_res = session.run(BLOCK_ARGUMENTS_QUERY, block_id=block_id, fetch_all_block_args=True).single()
            block_detail["required_arguments"] = [arg for arg in block_args_res["arguments"] if arg.get("required")] if block_args_res else []
            block_detail["optional_arguments"] = [arg for arg in block_args_res["arguments"] if not arg.get("required")] if block_args_res else [] # For completeness in data structure

            nested_blocks_res = session.run(NESTED_BLOCKS_QUERY, block_id=block_id, fetch_all_nested_blocks=True).single()
            block_detail["required_nested_blocks"] = []
            block_detail["optional_nested_blocks"] = [] # For completeness
            if nested_blocks_res and nested_blocks_res["nested_blocks_list"]:
                for nested_block_detail in nested_blocks_res["nested_blocks_list"]:
                    if nested_block_detail["element_id"] is None: continue
                    nested_id = nested_block_detail["element_id"]
                    nested_args_res = session.run(BLOCK_ARGUMENTS_QUERY, block_id=nested_id, fetch_all_block_args=True).single() # Only required for required nested
                    nested_block_detail["required_arguments"] = [arg for arg in nested_args_res["arguments"] if arg.get("required")] if nested_args_res else []
                    nested_block_detail["optional_arguments"] = [arg for arg in nested_args_res["arguments"] if not arg.get("required")] if nested_args_res else []

                    if nested_block_detail.get("required"):
                         block_detail["required_nested_blocks"].append(nested_block_detail)
                    else: # Should not happen with fetch_all_nested_blocks=False
                         block_detail["optional_nested_blocks"].append(nested_block_detail)
            resource_data["required_blocks"].append(block_detail)

        required_block_ids = {b["element_id"] for b in resource_data["required_blocks"] if b["element_id"]}
        for block_detail in result["all_blocks_raw"]:
            if block_detail["element_id"] is None or block_detail["element_id"] in required_block_ids: continue
            block_id = block_detail["element_id"]
            block_detail["is_identified"] = block_detail["name"] in identified_optional_blocks_names

            if block_detail["is_identified"]:
                block_args_res = session.run(BLOCK_ARGUMENTS_QUERY, block_id=block_id, fetch_all_block_args=True).single()
                block_detail["required_arguments"] = [arg for arg in block_args_res["arguments"] if arg.get("required")] if block_args_res else []
                block_detail["optional_arguments"] = [arg for arg in block_args_res["arguments"] if not arg.get("required")] if block_args_res else []

                nested_blocks_res = session.run(NESTED_BLOCKS_QUERY, block_id=block_id, fetch_all_nested_blocks=True).single()
                block_detail["required_nested_blocks"] = []
                block_detail["optional_nested_blocks"] = []
                if nested_blocks_res and nested_blocks_res["nested_blocks_list"]:
                    for nested_block_detail in nested_blocks_res["nested_blocks_list"]:
                        if nested_block_detail["element_id"] is None: continue
                        nested_id = nested_block_detail["element_id"]
                        nested_args_res = session.run(BLOCK_ARGUMENTS_QUERY, block_id=nested_id, fetch_all_block_args=True).single()
                        nested_block_detail["required_arguments"] = [arg for arg in nested_args_res["arguments"] if arg.get("required")] if nested_args_res else []
                        nested_block_detail["optional_arguments"] = [arg for arg in nested_args_res["arguments"] if not arg.get("required")] if nested_args_res else []
                        nested_block_detail["is_identified_nested"] = True # Mark that we fetched details

                        if nested_block_detail.get("required"): # Is this nested block required for its parent?
                            block_detail["required_nested_blocks"].append(nested_block_detail)
                        else:
                            block_detail["optional_nested_blocks"].append(nested_block_detail)
            resource_data["optional_blocks"].append(block_detail)
        resource_data["optional_blocks"].sort(key=lambda x: (not x.get("is_identified", False), x["name"]))
    return resource_data

def get_resource_information2( # Copied from previous correct version
    resource_name: str,
    example_title: str = '0',
    identified_optionals_args: List[str] = None,
    identified_optionals_blocks: List[str] = None
) -> str:
    if identified_optionals_args is None: identified_optionals_args = []
    if identified_optionals_blocks is None: identified_optionals_blocks = []
    resource_data = query_knowledge_graph(
        resource_name, example_title,
        identified_optional_arguments_names=identified_optionals_args,
        identified_optional_blocks_names=identified_optionals_blocks
    )
    return format_prompt_from_neo4j_result(resource_data)