"""Turn the pinned Checkov sources into the JSON consumed by the KG importer."""

import ast
import hashlib
import json
from pathlib import Path
from zipfile import ZipFile


ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = ROOT / "data" / "checkov"
SCHEMA_DIR = ROOT / "notebooks_kg_construction" / "output_schemas"
RULES_FILE = SOURCE_DIR / "rules.json"
BASE_VALUE_CHECK = "checkov/terraform/checks/resource/base_resource_value_check.py"


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def verified_sources(manifest):
    raw = SOURCE_DIR / "raw"
    archive_path = raw / "aws_terraform_policies.zip"
    archived = {}
    if archive_path.exists():
        with ZipFile(archive_path) as archive:
            archived = {name: archive.read(name) for name in archive.namelist()}
    sources = {}
    for upstream_path, checksum in manifest["files"].items():
        content = archived.get(upstream_path)
        if content is None:
            content = (raw / Path(upstream_path).name).read_bytes()
        if hashlib.sha256(content).hexdigest() != checksum:
            raise ValueError(f"SHA-256 mismatch: {upstream_path}")
        sources[upstream_path] = content
    return sources


def returned_literal(method):
    if len(method.body) != 1 or not isinstance(method.body[0], ast.Return):
        raise ValueError("Method does not return a single literal")
    return ast.literal_eval(method.body[0].value)


def python_policy(source, entry, default_value):
    """Project only the literal settings of the known upstream value-check class."""
    tree = ast.parse(source, filename=entry["path"])
    classes = [node for node in tree.body if isinstance(node, ast.ClassDef)]
    if not any(isinstance(node, ast.Constant) and node.value == entry["id"] for node in ast.walk(tree)):
        raise ValueError(f"Rule ID missing in pinned Python source: {entry['id']}")
    if len(classes) != 1 or [ast.unparse(base) for base in classes[0].bases] != ["BaseResourceValueCheck"]:
        return None
    methods = {node.name: node for node in classes[0].body if isinstance(node, ast.FunctionDef)}
    if not methods.keys() <= {"__init__", "get_inspected_key", "get_expected_value"}:
        return None
    if "__init__" not in methods or "get_inspected_key" not in methods:
        return None
    constructor = methods["__init__"]
    if not all(isinstance(node, (ast.Assign, ast.Expr)) for node in constructor.body):
        return None
    calls = [node for node in ast.walk(constructor) if isinstance(node, ast.Call)]
    allowed_calls = {"super", "super().__init__"}
    if {ast.unparse(call.func) for call in calls} != allowed_calls:
        return None
    try:
        constants = {
            node.targets[0].id: node.value
            for node in constructor.body
            if isinstance(node, ast.Assign) and len(node.targets) == 1 and isinstance(node.targets[0], ast.Name)
        }
        resources = ast.literal_eval(constants["supported_resources"])
        attribute = returned_literal(methods["get_inspected_key"])
        expected = returned_literal(methods["get_expected_value"]) if "get_expected_value" in methods else default_value
        json.dumps(expected, allow_nan=False)
    except (KeyError, TypeError, ValueError):
        return None
    if not isinstance(attribute, str) or not isinstance(resources, (list, tuple)):
        return None
    if set(resources) != {target.removeprefix("resource:") for target in entry["indexed_targets"]}:
        return None
    return {
        "cond_type": "attribute",
        "resource_types": sorted(resources),
        "attribute": attribute,
        "operator": "equals",
        "value": expected,
    }


def prepare_rules():
    import yaml

    manifest = read_json(SOURCE_DIR / "manifest.json")
    revision = manifest["revision"]
    sources = verified_sources(manifest)
    base = ast.parse(sources[BASE_VALUE_CHECK])
    default = next(
        method for node in base.body if isinstance(node, ast.ClassDef) and node.name == "BaseResourceValueCheck"
        for method in node.body if isinstance(method, ast.FunctionDef) and method.name == "get_expected_value"
    )
    # The pinned method has a docstring and a literal return.
    default_value = ast.literal_eval(default.body[-1].value)

    seen = set()
    rules = []
    for entry in manifest["rules"]:
        upstream_path = entry["path"]
        source = sources[upstream_path]
        rule_id = entry["id"]
        if rule_id in seen:
            raise ValueError(f"Duplicate Checkov rule: {rule_id}")
        seen.add(rule_id)

        if upstream_path.endswith((".yaml", ".yml")):
            document = yaml.safe_load(source)
            metadata = document["metadata"]
            if metadata["id"] != rule_id:
                raise ValueError(f"Rule ID mismatch: {upstream_path}")
            title = metadata["name"]
            category = metadata["category"]
            definition = document["definition"]
            evidence = []
            extraction = "yaml"
        elif "reviewed_python" in entry:
            # A reviewed projection of pinned Python source. Never execute a rule here.
            review = entry["reviewed_python"]
            title = review["title"]
            category = review["category"]
            definition = review["definition"]
            evidence = review["evidence"]
            for path in evidence:
                if path not in sources:
                    raise ValueError(f"Unverified Python evidence: {path}")
            extraction = "reviewed_python"
        else:
            title = entry["title"]
            category = None
            definition = python_policy(source, entry, default_value)
            evidence = [BASE_VALUE_CHECK] if definition is not None else []
            extraction = "python_literal" if definition is not None else "python_source"

        base_url = f"{manifest['repository']}/blob/{revision}"
        rule = {
            "id": rule_id,
            "source": "checkov",
            "revision": revision,
            "source_url": f"{base_url}/{upstream_path}",
            "source_sha256": manifest["files"][upstream_path],
            "evidence_urls": [f"{base_url}/{path}" for path in evidence],
            "title": title,
            "category": category,
            "extraction": extraction,
            "applies_to": entry.get("applies_to", []),
            "indexed_targets": entry["indexed_targets"],
            "definition": definition,
        }
        if extraction == "python_source":
            rule["implementation"] = source.decode("utf-8")
        rules.append(rule)
    return rules


def conditions(definition, path="0", parent=None):
    """Yield every expression node with a unique path within the rule."""
    if definition is None:
        return
    groups = set(definition) & {"and", "or", "not"}
    if groups:
        if len(groups) != 1 or len(definition) != 1:
            raise ValueError(f"Ambiguous Checkov condition group at {path}")
        kind = groups.pop()
        children = definition[kind]
        if kind == "not" and isinstance(children, dict):
            children = [children]
        if not isinstance(children, list) or not children:
            raise ValueError(f"Empty or invalid Checkov condition group at {path}")
        if kind == "not" and len(children) != 1:
            raise ValueError(f"NOT requires one condition at {path}")
        yield path, parent, kind, {}
        for index, child in enumerate(children):
            yield from conditions(child, f"{path}.{index}", path)
    else:
        kind = definition.get("cond_type")
        if not isinstance(kind, str):
            raise ValueError(f"Missing Checkov condition type at {path}")
        yield path, parent, kind, definition


def target_name(name):
    for kind in ("data", "provider"):
        if name.startswith(f"{kind}."):
            return f"{kind}:{name.split('.', 1)[1]}"
    return f"resource:{name}"


def condition_targets(kind, definition):
    resources = definition.get("resource_types", [])
    if kind == "filter" and definition.get("attribute") == "resource_type":
        value = definition.get("value", [])
        resources = value if isinstance(value, list) else [value]
    for resource in resources:
        target = target_name(resource)
        yield "ON_RESOURCE", target, None
        if kind == "attribute":
            yield "CHECKS", target, definition["attribute"]
    for resource in definition.get("connected_resource_types", []):
        yield "TO_RESOURCE", target_name(resource), None


def rule_targets(rule):
    for resource in rule["indexed_targets"]:
        yield resource, None
    for resource in rule["applies_to"]:
        yield target_name(resource), None
    for _, _, kind, definition in conditions(rule["definition"]):
        for _, target, field in condition_targets(kind, definition):
            yield target, field


def schema_index(schema_dir=SCHEMA_DIR):
    schemas = {}
    for path in sorted(schema_dir.glob("aws_*.json")):
        schema = read_json(path)
        name = schema["resource"]["name"]
        if name in schemas:
            raise ValueError(f"Duplicate resource schema: {name}")
        schemas[name] = schema

    return schemas


def schema_path(schemas, target, field):
    """Return the exact argument path, [] for a resource, or None for an unresolved target."""
    kind, name = target.split(":", 1)
    parent = schemas.get(name) if kind == "resource" else None
    if parent is None:
        return None
    if field is None:
        return []
    # Checkov uses slash paths for Python checks and dot paths for many YAML checks.
    path = field.replace("/", ".").split(".")
    for block in path[:-1]:
        matches = [item for item in parent.get("blocks", []) if item["name"] == block]
        parent = matches[0] if len(matches) == 1 else {}
    if sum(item["name"] == path[-1] for item in parent.get("arguments", [])) == 1:
        return path
    return None
