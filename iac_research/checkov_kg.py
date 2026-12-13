"""Project the AWS Checkov catalog onto the existing Terraform knowledge graph."""

from collections import defaultdict
import json

from .checkov_source import conditions, condition_targets, rule_targets, schema_index, schema_path, target_name


GROUP_DESCRIPTIONS = {
    "and": ("AND", "All conditions in this group must match."),
    "or": ("OR", "At least one condition in this group must match."),
    "not": ("NOT", "The child condition must not match."),
}

VALUE_OPERATORS = {
    "contains": "must contain",
    "equals": "must equal",
    "equals_ignore_case": "must equal (ignoring case)",
    "not_contains": "must not contain",
    "not_equals": "must not equal",
    "not_regex_match": "must not match the pattern",
    "not_within": "must not be one of",
    "starting_with": "must start with",
    "subset": "must contain only values from",
    "within": "must be one of",
}


def readable_value(value):
    if isinstance(value, list):
        return ", ".join(readable_value(item) for item in value) or "an empty list"
    if isinstance(value, str):
        return f"“{value}”"
    return json.dumps(value, ensure_ascii=False)


def describe_condition(kind, definition):
    """Return a short graph caption and a plain-English explanation of one node."""
    if kind in GROUP_DESCRIPTIONS:
        return GROUP_DESCRIPTIONS[kind]

    operator = definition.get("operator")
    resources = ", ".join(definition.get("resource_types", []))
    if kind == "connection":
        origin = resources or "the resource"
        destination = ", ".join(definition.get("connected_resource_types", [])) or "the target resource"
        if operator == "exists":
            return "Link required", f"{origin} must have a link to {destination}."
        if operator == "not_exists":
            return "No link", f"{origin} must not have a link to {destination}."
        return "Resource link", f"Check the link from {origin} to {destination} using {operator}."

    attribute = definition.get("attribute", "the specified field")
    field = "resource type" if attribute == "resource_type" else attribute
    value = readable_value(definition["value"]) if "value" in definition else None
    if kind == "filter" and operator == "within":
        return "Resource type filter", f"This filter selects these resource types: {value}."

    subject = f"{field} on {resources}" if resources else field
    attribute_operator = (operator or "").removeprefix("jsonpath_")
    if operator and operator.startswith("jsonpath_"):
        subject = f"The value selected by JSONPath {subject}"
    if attribute_operator == "exists":
        return f"{field} exists", f"{subject} must exist."
    if attribute_operator == "not_exists":
        return f"No {field}", f"{subject} must be absent."
    if attribute_operator == "is_true":
        return f"{field} = true", f"{subject} must be true."
    phrase = VALUE_OPERATORS.get(attribute_operator)
    if phrase and value is not None:
        short_field = field.rsplit(".", 1)[-1].rsplit("/", 1)[-1]
        caption = f"{short_field} = {value}" if attribute_operator == "equals" and len(value) <= 14 else short_field
        return caption, f"{subject} {phrase} {value}."
    suffix = f" with expected value {value}" if value is not None else ""
    return field, f"Check {subject} using {operator or kind}{suffix}."


def describe_target_relationship(relation, target, condition_kind=None):
    kind = {"resource": "resource type", "data": "data source", "provider": "provider"}.get(
        target["resource_kind"], "target"
    )
    name = target["name"]
    if relation == "ON_RESOURCE":
        if condition_kind == "connection":
            return f"Start the connection check from {name}."
        if condition_kind == "filter":
            return f"This filter selects {name}."
        return f"Evaluate this condition on {name}."
    return {
        "INDEXED_FOR": f"The Checkov index lists this rule under the {kind} {name}.",
        "APPLIES_TO": f"{name} is the primary {kind} evaluated by this rule.",
        "TO_RESOURCE": f"{name} is the other end of the connection being checked.",
        "CHECKS": f"This condition checks the field {target['field']} on {name}.",
    }[relation]


def resolve_targets(tx, rules):
    schemas = schema_index()
    pairs = sorted({pair for rule in rules for pair in rule_targets(rule)},
                   key=lambda pair: (pair[0], pair[1] or ""))
    candidates = []
    for index, (target, field) in enumerate(pairs):
        path = schema_path(schemas, target, field)
        if path is not None:
            candidates.append({"index": index, "resource": target.split(":", 1)[1], "path": path})

    if not tx.run("MATCH (r:Resource) RETURN r LIMIT 1").single():
        raise ValueError("Load the Terraform KG into this database before importing Checkov.")

    resolved = {}
    for record in tx.run("""
        UNWIND $rows AS row
        MATCH (r:Resource {name: row.resource})
        CALL (r, row) {
            WITH r, row WHERE size(row.path) = 0
            RETURN r AS target
            UNION
            MATCH path = (r)-[:HAS_BLOCK*0..]->(owner)
            WHERE [block IN nodes(path)[1..] | block.name] = row.path[0..-1]
            MATCH (owner)-[:HAS_ARGUMENT]->(arg:Argument)
            WHERE arg.name = last(row.path)
            RETURN arg AS target
        }
        RETURN row.index AS index, collect(DISTINCT elementId(target)) AS ids
        """, rows=candidates):
        if len(record["ids"]) > 1:
            raise ValueError(f"Ambiguous Neo4j target: {pairs[record['index']]}. Check for duplicates.")
        resolved[record["index"]] = record["ids"][0]

    return {
        pair: {"node_id": resolved.get(index), "target_key": json.dumps(pair),
               "resource_kind": pair[0].split(":", 1)[0], "name": pair[0].split(":", 1)[1],
               "field": pair[1]}
        for index, pair in enumerate(pairs)
    }


def write_rules(tx, rules):
    targets = resolve_targets(tx, rules)
    rule_rows = []
    condition_rows = []
    edges = defaultdict(list)
    for rule in rules:
        key = f"{rule['source']}@{rule['revision']}:{rule['id']}"
        properties = {name: value for name, value in rule.items() if name != "definition"}
        properties["definition_json"] = json.dumps(rule["definition"], ensure_ascii=False)
        rule_rows.append({"key": key, "properties": properties})

        for relation, names in (
            ("INDEXED_FOR", rule["indexed_targets"]),
            ("APPLIES_TO", [target_name(name) for name in rule["applies_to"]]),
        ):
            for name in names:
                target = targets[name, None]
                edges["SecurityRule", relation].append({
                    "origin": key, **target, "description": describe_target_relationship(relation, target)
                })

        for path, parent, kind, definition in conditions(rule["definition"]):
            condition_key = f"{key}/{path}"
            name, description = describe_condition(kind, definition)
            condition_rows.append({
                "key": condition_key, "rule": key,
                "parent": f"{key}/{parent}" if parent is not None else None,
                "edge_description": (
                    "This condition is a child of the enclosing logic group."
                    if parent is not None else f"This is the root condition of rule {rule['id']}."
                ),
                "properties": {
                    "path": path,
                    "kind": kind,
                    "name": name,
                    "description": description,
                    "operator": definition.get("operator", kind.upper()),
                    "attribute": definition.get("attribute"),
                    "expected_json": json.dumps(definition["value"]) if "value" in definition else None,
                    "expression_json": json.dumps(definition, ensure_ascii=False),
                },
            })
            for relation, name, field in condition_targets(kind, definition):
                target = targets[name, field]
                edges["SecurityCondition", relation].append({
                    "origin": condition_key, **target,
                    "description": describe_target_relationship(relation, target, kind),
                })

    tx.run("""
        UNWIND $rows AS row
        MERGE (rule:SecurityRule {key: row.key})
        SET rule += row.properties
        """, rows=rule_rows).consume()
    tx.run("""
        UNWIND $rows AS row
        MERGE (condition:SecurityCondition {key: row.key})
        SET condition += row.properties
        """, rows=condition_rows).consume()
    tx.run("""
        UNWIND $rows AS row
        MATCH (condition:SecurityCondition {key: row.key})
        MATCH (parent:SecurityRule|SecurityCondition {key: coalesce(row.parent, row.rule)})
        MERGE (parent)-[edge:HAS_CONDITION]->(condition)
        SET edge.description = row.edge_description
        """, rows=condition_rows).consume()

    for (label, relation), rows in edges.items():
        # Labels and relations are hard-coded by write_rules and condition_targets.
        tx.run(f"""
            UNWIND $rows AS row
            MATCH (origin:{label} {{key: row.origin}})
            MATCH (target) WHERE elementId(target) = row.node_id
            OPTIONAL MATCH (origin)-[old:{relation}]->(:CheckovTarget {{key: row.target_key}})
            DELETE old
            MERGE (origin)-[edge:{relation}]->(target)
            SET edge.description = row.description
            """, rows=[row for row in rows if row["node_id"] is not None]).consume()
        tx.run(f"""
            UNWIND $rows AS row
            MATCH (origin:{label} {{key: row.origin}})
            MERGE (target:CheckovTarget {{key: row.target_key}})
            SET target.name = row.name, target.resource_kind = row.resource_kind, target.field = row.field
            MERGE (origin)-[edge:{relation}]->(target)
            SET edge.description = row.description
            """, rows=[row for row in rows if row["node_id"] is None]).consume()

    return len(rule_rows), len(condition_rows), sum(target["node_id"] is None for target in targets.values())


def import_rules(driver, database, rules):
    keys = {
        "SecurityRule": "checkov_rule_key",
        "SecurityCondition": "checkov_condition_key",
        "CheckovTarget": "checkov_target_key",
    }
    with driver.session(database=database) as session:
        for label, constraint in keys.items():
            session.run(f"""
                CREATE CONSTRAINT {constraint} IF NOT EXISTS
                FOR (n:{label}) REQUIRE n.key IS UNIQUE
                """).consume()
        return session.execute_write(write_rules, rules)
