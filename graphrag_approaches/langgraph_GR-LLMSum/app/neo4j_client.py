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


def query_knowledge_graph(resource_name: str) -> Dict[str, Any]:
    """
    Query the Neo4j knowledge graph for information about a specific resource.
    """
    resource_info = {
        "name": resource_name,
        "required_arguments": [],
        "optional_arguments": [],
        "blocks": [],
        "attributes": [],
        "examples": []
    }

    with neo4j_driver.session() as session:
        # Get required arguments
        required_args_query = """
        MATCH (r:Resource {name: $resource_name})-[:HAS_ARGUMENT]->(a:Argument)
        WHERE a.required = true AND a.type = 'argument'
        RETURN a.name AS name, a.description AS description
        """
        result = session.run(required_args_query, resource_name=resource_name)
        resource_info["required_arguments"] = [{"name": record["name"], "description": record["description"]}
                                               for record in result]

        # Get optional arguments
        optional_args_query = """
        MATCH (r:Resource {name: $resource_name})-[:HAS_ARGUMENT]->(a:Argument)
        WHERE a.required = false AND a.type = 'argument'
        RETURN a.name AS name, a.description AS description
        """
        result = session.run(optional_args_query, resource_name=resource_name)
        resource_info["optional_arguments"] = [{"name": record["name"], "description": record["description"]}
                                               for record in result]

        # Get blocks
        blocks_query = """
        MATCH (r:Resource {name: $resource_name})-[:HAS_ARGUMENT]->(b:Argument)
        WHERE b.type = 'block'
        OPTIONAL MATCH (b)-[:HAS_ARGUMENT]->(ba:Argument)
        WITH b, collect({name: ba.name, required: ba.required, 
                        description: ba.description, type: ba.type}) AS block_args
        RETURN b.name AS name, b.description AS description, 
               b.required AS required, block_args
        """
        result = session.run(blocks_query, resource_name=resource_name)
        resource_info["blocks"] = [{"name": record["name"],
                                    "description": record["description"],
                                    "required": record["required"],
                                    "arguments": record["block_args"]}
                                   for record in result]

        # Get attributes
        attrs_query = """
        MATCH (r:Resource {name: $resource_name})-[:EXPORTS_ATTRIBUTE]->(a:Attribute)
        RETURN a.name AS name, a.description AS description
        """
        result = session.run(attrs_query, resource_name=resource_name)
        resource_info["attributes"] = [{"name": record["name"], "description": record["description"]}
                                       for record in result]

        # Get a simple example
        example_query = """
        MATCH (r:Resource {name: $resource_name})-[:HAS_EXAMPLE]->(e:Example)
        RETURN e.title AS title, e.code AS code LIMIT 1
        """
        result = session.run(example_query, resource_name=resource_name)
        record = result.single()
        if record:
            resource_info["examples"] = [{
                "title": record["title"],
                "code": record["code"]
            }]

    return resource_info