# neo4j_client_2.py (Part 1 of 2)

"""
Neo4j client for the Terraform Agent with comprehensive reference tracking
"""

import os
from typing import Dict, Any, List, Set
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
            arg_line = f"- {arg['name']} ({arg['type']}): {arg['description']}"
            # Add reference information if available
            if arg.get("reference_info"):
                ref = arg["reference_info"]
                arg_line += f" [REFERENCES {ref['referenced_resource_name']}.{ref['referenced_property_name']}]"
            lines.append(arg_line)
        lines.append("")

    # Optional arguments
    optional_args = resource_data.get("optional_arguments", [])
    if optional_args:
        lines.append("Optional Arguments:")
        identified_args_lines = []
        other_args_lines = []

        for arg in optional_args:
            arg_line = f"- {arg['name']} ({arg['type']}): {arg.get('description', '(No description available)')}"
            # Add reference information if available
            if arg.get("reference_info"):
                ref = arg["reference_info"]
                arg_line += f" [REFERENCES {ref['referenced_resource_name']}.{ref['referenced_property_name']}]"

            if arg.get("is_identified"):
                identified_args_lines.append(arg_line)
            else:
                other_args_lines.append(f"- {arg['name']} ({arg['type']})")

        if identified_args_lines:
            lines.append("Identified for detailed view:")
            lines.extend(identified_args_lines)
            lines.append("Other optional arguments:")

        lines.extend(other_args_lines)  # Add remaining non-identified args
        lines.append("")

    def format_block_content(block: Dict[str, Any], indent_prefix: str = ""):
        # Helper to format arguments and nested blocks for any block type

        # Required arguments for this block
        for arg_detail in block.get("required_arguments", []):
            arg_line = f"{indent_prefix}  - {arg_detail['name']} ({arg_detail['type']}):  {arg_detail.get('description', '')}"
            # Add reference information if available
            if arg_detail.get("reference_info"):
                ref = arg_detail["reference_info"]
                arg_line += f" [REFERENCES {ref['referenced_resource_name']}.{ref['referenced_property_name']}]"
            lines.append(arg_line)

        # Optional arguments for this block (relevant if the block itself is identified)
        if block.get(
                "is_identified") or not indent_prefix:  # Show for top-level required blocks too, or any identified block
            if block.get("optional_arguments") and block.get("optional_arguments")[0]["name"] is not None:
                lines.append(f"{indent_prefix}  Optional Arguments:")
                for arg_detail in block.get("optional_arguments", []):
                    arg_line = f"{indent_prefix}  - {arg_detail['name']} ({arg_detail['type']})"
                    # Add reference information if available
                    if arg_detail.get("reference_info"):
                        ref = arg_detail["reference_info"]
                        arg_line += f" [REFERENCES {ref['referenced_resource_name']}.{ref['referenced_property_name']}]"
                    lines.append(arg_line)

        # Required nested blocks
        required_nested_blocks = block.get("required_nested_blocks", [])
        if required_nested_blocks:
            lines.append(f"{indent_prefix}  Nested Required Blocks:")
            for nested in required_nested_blocks:
                nested_name = nested["name"]
                nested_desc = nested.get("description", "")
                lines.append(
                    f"{indent_prefix}    - Block: {nested_name} —  {nested_desc}")  # Consistent "Block:" prefix
                # Required arguments for this required nested block
                for nested_arg in nested.get("required_arguments", []):
                    arg_line = f"{indent_prefix}      - {nested_arg['name']} ({nested_arg['type']}): {nested_arg.get('description', '')}"
                    # Add reference information if available
                    if nested_arg.get("reference_info"):
                        ref = nested_arg["reference_info"]
                        arg_line += f" [REFERENCES {ref['referenced_resource_name']}.{ref['referenced_property_name']}]"
                    lines.append(arg_line)
                # Optional arguments for this required nested block (if fetched and desired)
                if nested.get("is_identified_nested") or not indent_prefix:  # Example condition
                    if nested.get("optional_arguments") and nested.get("optional_arguments")[0]["name"] is not None:
                        lines.append(f"{indent_prefix}      Optional Arguments:")
                        for nested_arg in nested.get("optional_arguments", []):
                            arg_line = f"{indent_prefix}      - {nested_arg['name']} ({nested_arg['type']})"
                            # Add reference information if available
                            if nested_arg.get("reference_info"):
                                ref = nested_arg["reference_info"]
                                arg_line += f" [REFERENCES {ref['referenced_resource_name']}.{ref['referenced_property_name']}]"
                            lines.append(arg_line)

        # Optional nested blocks (relevant if the block itself is identified)
        if block.get("is_identified") or not indent_prefix:
            optional_nested_blocks = block.get("optional_nested_blocks", [])
            if optional_nested_blocks:
                lines.append(f"{indent_prefix}  Optional Nested Blocks")  # for this Block: {block['name']}")
                for nested in optional_nested_blocks:
                    nested_name = nested["name"]
                    nested_desc = nested.get("description", "")
                    lines.append(
                        f"{indent_prefix}    - Block: {nested_name}")  # —  {nested_desc}") # Consistent "Block:" prefix
                    # Required arguments for this optional nested block
                    for nested_arg in nested.get("required_arguments", []):
                        arg_line = f"{indent_prefix}      - {nested_arg['name']} ({nested_arg['type']}): {nested_arg.get('description', '')}"
                        # Add reference information if available
                        if nested_arg.get("reference_info"):
                            ref = nested_arg["reference_info"]
                            arg_line += f" [REFERENCES {ref['referenced_resource_name']}.{ref['referenced_property_name']}]"
                        lines.append(arg_line)
                    # Optional arguments for this optional nested block
                    if nested.get("optional_arguments") and nested.get("optional_arguments")[0]["name"] is not None:
                        lines.append(f"{indent_prefix}      Optional Arguments:")
                        for nested_arg in nested.get("optional_arguments", []):
                            arg_line = f"{indent_prefix}      - {nested_arg['name']} ({nested_arg['type']})"
                            # Add reference information if available
                            if nested_arg.get("reference_info"):
                                ref = nested_arg["reference_info"]
                                arg_line += f" [REFERENCES {ref['referenced_resource_name']}.{ref['referenced_property_name']}]"
                            lines.append(arg_line)

    # Required blocks
    if resource_data.get("required_blocks"):
        lines.append("Required Blocks:")
        for block in resource_data["required_blocks"]:
            block_name = block["name"]
            block_desc = block.get("description", "")
            lines.append(f"- Block: {block_name} —  {block_desc}")
            format_block_content(block)  # Use "" as indent_prefix for top-level blocks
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
            format_block_content(block)  # Use "" as indent_prefix
            lines.append("")

    if non_identified_optional_blocks_list:
        # Determine header based on whether identified blocks were already listed
        if not identified_optional_blocks_list:  # If NO identified blocks were listed above
            lines.append("Optional Blocks (Excluding arguments and nested blocks):")
        else:  # If there were identified blocks, this is just a list of remaining ones
            lines.append("Other Optional Blocks (Excluding arguments and nested blocks):")

        for block in non_identified_optional_blocks_list:
            lines.append(f"- {block['name']}")  # Simple listing for non-identified
        lines.append("")

    # Dependencies section
    referenced_resources = resource_data.get("referenced_resources", [])
    if referenced_resources:
        lines.append("Referenced Resources:")
        for ref_res in referenced_resources:
            lines.append(f"- {ref_res}")
        lines.append("")

    # Example
    example_data = resource_data.get("example")
    if example_data and example_data.get("code"):
        lines.append("Example:")
        lines.append(f"- {example_data['name']}")
        lines.append(f"```hcl\n{example_data['code']}\n```")

    return "\n".join(lines)


def find_referenced_resources(resource_name: str) -> List[str]:
    """
    Find resources that are referenced by the required arguments of a given resource.
    This includes required arguments of the resource itself and required arguments
    of any required blocks.

    Returns a list of resource names that are referenced.
    """
    REFERENCE_QUERY = """
    // Direct required arguments references
    MATCH (resource:Resource {name: $resource_name})
    MATCH (resource)-[:HAS_ARGUMENT]->(argument:Argument)
    WHERE argument.required = true

    // Check for references to attributes
    OPTIONAL MATCH (argument)-[:REFERENCES]->(referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(referenced_resource:Resource)

    // Check for references to other arguments
    OPTIONAL MATCH (argument)-[:REFERENCES]->(referenced_argument:Argument)<-[:HAS_ARGUMENT]-(referenced_resource_for_arg:Resource)

    WITH 
        COLLECT(DISTINCT referenced_resource.name) AS attr_refs,
        COLLECT(DISTINCT referenced_resource_for_arg.name) AS arg_refs

    // Required arguments in required blocks
    MATCH (resource:Resource {name: $resource_name})
    MATCH (resource)-[:HAS_BLOCK]->(block:Block)
    WHERE block.cardinality[0] >= 1  // Check if block is required
    MATCH (block)-[:HAS_ARGUMENT]->(block_argument:Argument)
    WHERE block_argument.required = true

    // Check for references to attributes from block arguments
    OPTIONAL MATCH (block_argument)-[:REFERENCES]->(block_referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(block_referenced_resource:Resource)

    // Check for references to other arguments from block arguments
    OPTIONAL MATCH (block_argument)-[:REFERENCES]->(block_referenced_argument:Argument)<-[:HAS_ARGUMENT]-(block_referenced_resource_for_arg:Resource)

    WITH 
        attr_refs,
        arg_refs,
        COLLECT(DISTINCT block_referenced_resource.name) AS block_attr_refs,
        COLLECT(DISTINCT block_referenced_resource_for_arg.name) AS block_arg_refs

    // Combine all references and return
    RETURN 
        attr_refs + arg_refs + block_attr_refs + block_arg_refs AS all_referenced_resources
    """

    with neo4j_driver.session() as session:
        result = session.run(REFERENCE_QUERY, resource_name=resource_name).single()
        if result:
            # Filter out None values and return the list of referenced resources
            return [r for r in result["all_referenced_resources"] if r is not None]
        return []


# Fixed find_all_referenced_resources function

def find_all_referenced_resources(
        resource_name: str,
        identified_optional_arguments_names: List[str] = None,
        identified_optional_blocks_names: List[str] = None
) -> List[str]:
    """
    Find all resources that are referenced by a given resource, including:
    1. References from required arguments (resource and required blocks)
    2. References from identified optional arguments
    3. References from required arguments in identified optional blocks

    Returns a list of resource names that are referenced.
    """
    if identified_optional_arguments_names is None:
        identified_optional_arguments_names = []
    if identified_optional_blocks_names is None:
        identified_optional_blocks_names = []

    # Using separate queries and combining results in Python instead of complex Cypher aggregation

    # 1. Get references from required arguments (direct resource level)
    REQUIRED_ARGS_QUERY = """
    MATCH (resource:Resource {name: $resource_name})
    MATCH (resource)-[:HAS_ARGUMENT]->(argument:Argument)
    WHERE argument.required = true

    // Check for references to attributes
    OPTIONAL MATCH (argument)-[:REFERENCES]->(referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(referenced_resource:Resource)

    // Check for references to other arguments
    OPTIONAL MATCH (argument)-[:REFERENCES]->(referenced_argument:Argument)<-[:HAS_ARGUMENT]-(referenced_resource_for_arg:Resource)

    RETURN 
        COLLECT(DISTINCT referenced_resource.name) AS attr_refs,
        COLLECT(DISTINCT referenced_resource_for_arg.name) AS arg_refs
    """

    # 2. Get references from identified optional arguments
    OPTIONAL_ARGS_QUERY = """
    MATCH (resource:Resource {name: $resource_name})
    MATCH (resource)-[:HAS_ARGUMENT]->(opt_argument:Argument)
    WHERE opt_argument.required = false AND opt_argument.name IN $identified_optional_arguments

    // Check for references to attributes from optional arguments
    OPTIONAL MATCH (opt_argument)-[:REFERENCES]->(opt_referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(opt_referenced_resource:Resource)

    // Check for references to other arguments from optional arguments
    OPTIONAL MATCH (opt_argument)-[:REFERENCES]->(opt_referenced_argument:Argument)<-[:HAS_ARGUMENT]-(opt_referenced_resource_for_arg:Resource)

    RETURN 
        COLLECT(DISTINCT opt_referenced_resource.name) AS attr_refs,
        COLLECT(DISTINCT opt_referenced_resource_for_arg.name) AS arg_refs
    """

    # 3. Get references from required arguments in required blocks
    REQUIRED_BLOCK_ARGS_QUERY = """
    MATCH (resource:Resource {name: $resource_name})
    MATCH (resource)-[:HAS_BLOCK]->(block:Block)
    WHERE block.cardinality[0] >= 1  // Check if block is required
    MATCH (block)-[:HAS_ARGUMENT]->(block_argument:Argument)
    WHERE block_argument.required = true

    // Check for references to attributes from block arguments
    OPTIONAL MATCH (block_argument)-[:REFERENCES]->(block_referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(block_referenced_resource:Resource)

    // Check for references to other arguments from block arguments
    OPTIONAL MATCH (block_argument)-[:REFERENCES]->(block_referenced_argument:Argument)<-[:HAS_ARGUMENT]-(block_referenced_resource_for_arg:Resource)

    RETURN 
        COLLECT(DISTINCT block_referenced_resource.name) AS attr_refs,
        COLLECT(DISTINCT block_referenced_resource_for_arg.name) AS arg_refs
    """

    # 4. Get references from required arguments in identified optional blocks
    OPTIONAL_BLOCK_ARGS_QUERY = """
    MATCH (resource:Resource {name: $resource_name})
    MATCH (resource)-[:HAS_BLOCK]->(opt_block:Block)
    WHERE opt_block.cardinality[0] = 0 AND opt_block.name IN $identified_optional_blocks  // Optional identified blocks
    MATCH (opt_block)-[:HAS_ARGUMENT]->(opt_block_argument:Argument)
    WHERE opt_block_argument.required = true  // Only required args in optional blocks

    // Check for references to attributes from block arguments
    OPTIONAL MATCH (opt_block_argument)-[:REFERENCES]->(opt_block_referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(opt_block_referenced_resource:Resource)

    // Check for references to other arguments from block arguments
    OPTIONAL MATCH (opt_block_argument)-[:REFERENCES]->(opt_block_referenced_argument:Argument)<-[:HAS_ARGUMENT]-(opt_block_referenced_resource_for_arg:Resource)

    RETURN 
        COLLECT(DISTINCT opt_block_referenced_resource.name) AS attr_refs,
        COLLECT(DISTINCT opt_block_referenced_resource_for_arg.name) AS arg_refs
    """

    # 5. Get references from required arguments in required nested blocks within identified optional blocks
    NESTED_BLOCKS_QUERY = """
    MATCH (resource:Resource {name: $resource_name})
    MATCH (resource)-[:HAS_BLOCK]->(opt_block:Block)
    WHERE opt_block.cardinality[0] = 0 AND opt_block.name IN $identified_optional_blocks  // Optional identified blocks
    MATCH (opt_block)-[:HAS_BLOCK]->(nested_block:Block)
    WHERE nested_block.cardinality[0] >= 1  // Required nested blocks
    MATCH (nested_block)-[:HAS_ARGUMENT]->(nested_block_argument:Argument)
    WHERE nested_block_argument.required = true

    // Check for references to attributes from nested block arguments
    OPTIONAL MATCH (nested_block_argument)-[:REFERENCES]->(nested_block_referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(nested_block_referenced_resource:Resource)

    // Check for references to other arguments from nested block arguments
    OPTIONAL MATCH (nested_block_argument)-[:REFERENCES]->(nested_block_referenced_argument:Argument)<-[:HAS_ARGUMENT]-(nested_block_referenced_resource_for_arg:Resource)

    RETURN 
        COLLECT(DISTINCT nested_block_referenced_resource.name) AS attr_refs,
        COLLECT(DISTINCT nested_block_referenced_resource_for_arg.name) AS arg_refs
    """

    with neo4j_driver.session() as session:
        # Collect all referenced resources across the different queries
        all_referenced_resources = set()

        # 1. Get references from required arguments
        result = session.run(
            REQUIRED_ARGS_QUERY,
            resource_name=resource_name
        ).single()

        if result:
            all_referenced_resources.update([r for r in result["attr_refs"] if r is not None])
            all_referenced_resources.update([r for r in result["arg_refs"] if r is not None])

        # 2. Get references from identified optional arguments (only if we have any)
        if identified_optional_arguments_names:
            result = session.run(
                OPTIONAL_ARGS_QUERY,
                resource_name=resource_name,
                identified_optional_arguments=identified_optional_arguments_names
            ).single()

            if result:
                all_referenced_resources.update([r for r in result["attr_refs"] if r is not None])
                all_referenced_resources.update([r for r in result["arg_refs"] if r is not None])

        # 3. Get references from required arguments in required blocks
        result = session.run(
            REQUIRED_BLOCK_ARGS_QUERY,
            resource_name=resource_name
        ).single()

        if result:
            all_referenced_resources.update([r for r in result["attr_refs"] if r is not None])
            all_referenced_resources.update([r for r in result["arg_refs"] if r is not None])

        # 4. Get references from required arguments in identified optional blocks (only if we have any)
        if identified_optional_blocks_names:
            result = session.run(
                OPTIONAL_BLOCK_ARGS_QUERY,
                resource_name=resource_name,
                identified_optional_blocks=identified_optional_blocks_names
            ).single()

            if result:
                all_referenced_resources.update([r for r in result["attr_refs"] if r is not None])
                all_referenced_resources.update([r for r in result["arg_refs"] if r is not None])

            # 5. Get references from required arguments in required nested blocks within identified optional blocks
            result = session.run(
                NESTED_BLOCKS_QUERY,
                resource_name=resource_name,
                identified_optional_blocks=identified_optional_blocks_names
            ).single()

            if result:
                all_referenced_resources.update([r for r in result["attr_refs"] if r is not None])
                all_referenced_resources.update([r for r in result["arg_refs"] if r is not None])

        return list(all_referenced_resources)


# neo4j_client_2.py (Part 2 of 2)

def get_argument_references(session, resource_name, argument_list, is_block=False, block_id=None):
    """
    Helper function to get reference information for a list of arguments.
    """
    references_data = {}

    for arg in argument_list:
        if not arg.get("name"):
            continue

        # Skip if already has reference info
        if arg.get("reference_info"):
            continue

        # Construct the query based on whether this is a resource argument or block argument
        if is_block and block_id:
            # For arguments in blocks
            references_query = """
            MATCH (b:Block) WHERE elementId(b) = $block_id
            MATCH (b)-[:HAS_ARGUMENT]->(argument:Argument {name: $arg_name})

            // Check for references to attributes
            OPTIONAL MATCH (argument)-[:REFERENCES]->(referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(referenced_resource:Resource)

            // Check for references to other arguments
            OPTIONAL MATCH (argument)-[:REFERENCES]->(referenced_argument:Argument)<-[:HAS_ARGUMENT]-(referenced_resource_for_arg:Resource)

            RETURN 
                argument.name AS argument_name,
                CASE
                    WHEN referenced_attribute IS NOT NULL THEN referenced_resource.name
                    WHEN referenced_argument IS NOT NULL THEN referenced_resource_for_arg.name
                    ELSE null
                END AS referenced_resource_name,

                CASE
                    WHEN referenced_attribute IS NOT NULL THEN referenced_attribute.name
                    WHEN referenced_argument IS NOT NULL THEN referenced_argument.name
                    ELSE null
                END AS referenced_property_name,

                CASE
                    WHEN referenced_attribute IS NOT NULL THEN 'attribute'
                    WHEN referenced_argument IS NOT NULL THEN 'argument'
                    ELSE null
                END AS reference_type
            """
            result = session.run(references_query, block_id=block_id, arg_name=arg["name"]).single()
        else:
            # For resource arguments
            references_query = """
            MATCH (r:Resource {name: $resource_name})
            MATCH (r)-[:HAS_ARGUMENT]->(argument:Argument {name: $arg_name})

            // Check for references to attributes
            OPTIONAL MATCH (argument)-[:REFERENCES]->(referenced_attribute:Attribute)<-[:EXPORTS_ATTRIBUTE]-(referenced_resource:Resource)

            // Check for references to other arguments
            OPTIONAL MATCH (argument)-[:REFERENCES]->(referenced_argument:Argument)<-[:HAS_ARGUMENT]-(referenced_resource_for_arg:Resource)

            RETURN 
                argument.name AS argument_name,
                CASE
                    WHEN referenced_attribute IS NOT NULL THEN referenced_resource.name
                    WHEN referenced_argument IS NOT NULL THEN referenced_resource_for_arg.name
                    ELSE null
                END AS referenced_resource_name,

                CASE
                    WHEN referenced_attribute IS NOT NULL THEN referenced_attribute.name
                    WHEN referenced_argument IS NOT NULL THEN referenced_argument.name
                    ELSE null
                END AS referenced_property_name,

                CASE
                    WHEN referenced_attribute IS NOT NULL THEN 'attribute'
                    WHEN referenced_argument IS NOT NULL THEN 'argument'
                    ELSE null
                END AS reference_type
            """
            result = session.run(references_query, resource_name=resource_name, arg_name=arg["name"]).single()

        if result and result["referenced_resource_name"]:
            references_data[arg["name"]] = {
                "referenced_resource_name": result["referenced_resource_name"],
                "referenced_property_name": result["referenced_property_name"],
                "reference_type": result["reference_type"]
            }

    # Add the reference info to each argument
    for arg in argument_list:
        if arg.get("name") and arg["name"] in references_data:
            arg["reference_info"] = references_data[arg["name"]]

    return argument_list


def query_knowledge_graph(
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
        RETURN collect(DISTINCT { element_id: elementId(bb), name: bb.name, description: bb.description, resource: bb.resource, cardinality: bb.cardinality, required: (bb.cardinality[0] >= 1) }) AS nested_blocks_list
        """

    with neo4j_driver.session() as session:
        result = session.run(CYPHER_QUERY, resource_name=resource_name, example_title=example_title).single()

        if not result:
            return {"error": f"Resource '{resource_name}' not found"}

        resource_data = {
            "name": result["resource_name"],
            "description": result["resource_description"],
            "required_arguments": [arg for arg in result["required_arguments"] if arg.get("name")],
            "optional_arguments": [],
            "required_blocks": [],
            "optional_blocks": [],
            "example": result["example"],
            "referenced_resources": []
        }

        # Get reference information for required arguments
        resource_data["required_arguments"] = get_argument_references(
            session,
            resource_name,
            resource_data["required_arguments"]
        )

        for opt_arg_data in result["optional_arguments_all"]:
            if opt_arg_data.get("name"):
                opt_arg_data["is_identified"] = opt_arg_data["name"] in identified_optional_arguments_names
                resource_data["optional_arguments"].append(opt_arg_data)
        resource_data["optional_arguments"].sort(key=lambda x: (not x.get("is_identified", False), x["name"]))

        # Get reference information for ALL optional arguments (not just identified ones)
        # This is more comprehensive than the previous version
        resource_data["optional_arguments"] = get_argument_references(
            session,
            resource_name,
            resource_data["optional_arguments"]
        )

        for block_detail in result["required_blocks_raw"]:
            if block_detail["element_id"] is None: continue
            block_id = block_detail["element_id"]
            block_args_res = session.run(BLOCK_ARGUMENTS_QUERY, block_id=block_id, fetch_all_block_args=True).single()
            block_detail["required_arguments"] = [arg for arg in block_args_res["arguments"] if
                                                  arg.get("required")] if block_args_res else []
            block_detail["optional_arguments"] = [arg for arg in block_args_res["arguments"] if
                                                  not arg.get("required")] if block_args_res else []

            # Get reference information for required arguments in blocks
            block_detail["required_arguments"] = get_argument_references(
                session,
                resource_name,
                block_detail["required_arguments"],
                is_block=True,
                block_id=block_id
            )

            # Also get reference information for optional arguments in blocks
            block_detail["optional_arguments"] = get_argument_references(
                session,
                resource_name,
                block_detail["optional_arguments"],
                is_block=True,
                block_id=block_id
            )

            nested_blocks_res = session.run(NESTED_BLOCKS_QUERY, block_id=block_id,
                                            fetch_all_nested_blocks=True).single()
            block_detail["required_nested_blocks"] = []
            block_detail["optional_nested_blocks"] = []
            if nested_blocks_res and nested_blocks_res["nested_blocks_list"]:
                for nested_block_detail in nested_blocks_res["nested_blocks_list"]:
                    if nested_block_detail["element_id"] is None: continue
                    nested_id = nested_block_detail["element_id"]
                    nested_args_res = session.run(BLOCK_ARGUMENTS_QUERY, block_id=nested_id,
                                                  fetch_all_block_args=True).single()
                    nested_block_detail["required_arguments"] = [arg for arg in nested_args_res["arguments"] if
                                                                 arg.get("required")] if nested_args_res else []
                    nested_block_detail["optional_arguments"] = [arg for arg in nested_args_res["arguments"] if
                                                                 not arg.get("required")] if nested_args_res else []

                    # Get reference information for required arguments in nested blocks
                    nested_block_detail["required_arguments"] = get_argument_references(
                        session,
                        resource_name,
                        nested_block_detail["required_arguments"],
                        is_block=True,
                        block_id=nested_id
                    )

                    # Also get reference information for optional arguments in nested blocks
                    nested_block_detail["optional_arguments"] = get_argument_references(
                        session,
                        resource_name,
                        nested_block_detail["optional_arguments"],
                        is_block=True,
                        block_id=nested_id
                    )

                    if nested_block_detail.get("required"):
                        block_detail["required_nested_blocks"].append(nested_block_detail)
                    else:
                        block_detail["optional_nested_blocks"].append(nested_block_detail)
            resource_data["required_blocks"].append(block_detail)

        required_block_ids = {b["element_id"] for b in resource_data["required_blocks"] if b["element_id"]}
        for block_detail in result["all_blocks_raw"]:
            if block_detail["element_id"] is None or block_detail["element_id"] in required_block_ids: continue
            block_id = block_detail["element_id"]
            block_detail["is_identified"] = block_detail["name"] in identified_optional_blocks_names

            if block_detail["is_identified"]:
                block_args_res = session.run(BLOCK_ARGUMENTS_QUERY, block_id=block_id,
                                             fetch_all_block_args=True).single()
                block_detail["required_arguments"] = [arg for arg in block_args_res["arguments"] if
                                                      arg.get("required")] if block_args_res else []
                block_detail["optional_arguments"] = [arg for arg in block_args_res["arguments"] if
                                                      not arg.get("required")] if block_args_res else []

                # Get reference information for required arguments in identified optional blocks
                block_detail["required_arguments"] = get_argument_references(
                    session,
                    resource_name,
                    block_detail["required_arguments"],
                    is_block=True,
                    block_id=block_id
                )

                # Get reference information for optional arguments in identified optional blocks
                block_detail["optional_arguments"] = get_argument_references(
                    session,
                    resource_name,
                    block_detail["optional_arguments"],
                    is_block=True,
                    block_id=block_id
                )

                nested_blocks_res = session.run(NESTED_BLOCKS_QUERY, block_id=block_id,
                                                fetch_all_nested_blocks=True).single()
                block_detail["required_nested_blocks"] = []
                block_detail["optional_nested_blocks"] = []
                if nested_blocks_res and nested_blocks_res["nested_blocks_list"]:
                    for nested_block_detail in nested_blocks_res["nested_blocks_list"]:
                        if nested_block_detail["element_id"] is None: continue
                        nested_id = nested_block_detail["element_id"]
                        nested_args_res = session.run(BLOCK_ARGUMENTS_QUERY, block_id=nested_id,
                                                      fetch_all_block_args=True).single()
                        nested_block_detail["required_arguments"] = [arg for arg in nested_args_res["arguments"] if
                                                                     arg.get("required")] if nested_args_res else []
                        nested_block_detail["optional_arguments"] = [arg for arg in nested_args_res["arguments"] if
                                                                     not arg.get("required")] if nested_args_res else []
                        nested_block_detail["is_identified_nested"] = True

                        # Get reference information for required arguments in nested blocks within identified optional blocks
                        nested_block_detail["required_arguments"] = get_argument_references(
                            session,
                            resource_name,
                            nested_block_detail["required_arguments"],
                            is_block=True,
                            block_id=nested_id
                        )

                        # Get reference information for optional arguments in nested blocks within identified optional blocks
                        nested_block_detail["optional_arguments"] = get_argument_references(
                            session,
                            resource_name,
                            nested_block_detail["optional_arguments"],
                            is_block=True,
                            block_id=nested_id
                        )

                        if nested_block_detail.get("required"):
                            block_detail["required_nested_blocks"].append(nested_block_detail)
                        else:
                            block_detail["optional_nested_blocks"].append(nested_block_detail)
            resource_data["optional_blocks"].append(block_detail)
        resource_data["optional_blocks"].sort(key=lambda x: (not x.get("is_identified", False), x["name"]))

        # Find all referenced resources including from optional identified arguments and blocks
        referenced_resources = find_all_referenced_resources(
            resource_name,
            identified_optional_arguments_names=identified_optional_arguments_names,
            identified_optional_blocks_names=identified_optional_blocks_names
        )
        resource_data["referenced_resources"] = referenced_resources

    return resource_data


def get_resource_information2(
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