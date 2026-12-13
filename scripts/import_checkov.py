"""Prepare the Checkov data source or import it into the Terraform KG."""

import argparse
import json
import os
import sys
from getpass import getpass
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from iac_research import checkov_kg, checkov_source


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("prepare", help="Verify the raw files and regenerate rules.json")
    load = commands.add_parser("import", help="Add the prepared rules to an existing Neo4j KG")
    load.add_argument("--uri", default=os.getenv("NEO4J_URI", "bolt://localhost:7687"))
    load.add_argument("--user", default=os.getenv("NEO4J_USER", "neo4j"))
    load.add_argument("--database", default=os.getenv("NEO4J_DATABASE", "neo4j"))
    args = parser.parse_args()

    if args.command == "prepare":
        rules = checkov_source.prepare_rules()
        schemas = checkov_source.schema_index()
        targets = {pair for rule in rules for pair in checkov_source.rule_targets(rule)}
        matched = sum(checkov_source.schema_path(schemas, *pair) is not None for pair in targets)
        output = checkov_source.RULES_FILE
        output.write_text(json.dumps(rules, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"Prepared {len(rules)} rules. Schema matches: {matched}/{len(targets)} targets. {output}")
        return

    from neo4j import GraphDatabase

    rules = checkov_source.read_json(checkov_source.RULES_FILE)
    password = os.getenv("NEO4J_PASSWORD") or getpass("Neo4j password: ")
    with GraphDatabase.driver(args.uri, auth=(args.user, password)) as driver:
        driver.verify_connectivity()
        rule_count, condition_count, unmatched = checkov_kg.import_rules(driver, args.database, rules)
    print(f"Imported {rule_count} Checkov rules and {condition_count} condition nodes into {args.database}.")
    print(f"Preserved {unmatched} targets without an exact Neo4j schema match as CheckovTarget nodes.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, ImportError) as error:
        sys.exit(f"Checkov import: {error}")
