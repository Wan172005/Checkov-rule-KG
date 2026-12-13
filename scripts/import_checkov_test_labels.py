"""Import explicit Checkov AWS Terraform test expectations without executing tests."""

import argparse
import ast
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path, PurePosixPath
import re
import sys
from zipfile import ZipFile

import yaml

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from iac_research.checkov_source import ROOT, RULES_FILE, SOURCE_DIR, conditions, read_json


OUTPUT = ROOT / "ground_truth" / "checkov_cross_resource" / "checkov_upstream_tests.json"
TEST_ROOT = "tests/terraform/"
GRAPH_TEST_ROOT = TEST_ROOT + "graph/checks/resources/"


def fixture_paths(paths, directory):
    return sorted(path for path in paths if path.startswith(directory + "/") and path.endswith((".tf", ".tf.json")))


def graph_cases(paths, path, data):
    document = yaml.safe_load(data)
    checks = [{"resource": address, "expected": label}
              for label in ("pass", "fail") for address in document.get(label, [])]
    excluded = [{"resource": address, "outcome": label}
                for label in ("skip", "ignore") for address in document.get(label, [])]
    return [{"selector": "expected", "input_paths": fixture_paths(paths, str(PurePosixPath(path).parent)),
             "checks": checks, "excluded": excluded}]


def literal_strings(node):
    try:
        values = ast.literal_eval(node)
    except (TypeError, ValueError):
        return None
    if isinstance(values, (list, set, tuple)) and all(isinstance(value, str) for value in values):
        return sorted(set(values))
    return None


def test_assignments(method):
    return {
        statement.targets[0].id: statement.value
        for statement in method.body if isinstance(statement, ast.Assign)
        and len(statement.targets) == 1 and isinstance(statement.targets[0], ast.Name)
    }


def assertions(method):
    for statement in method.body:
        if isinstance(statement, ast.Expr) and isinstance(statement.value, ast.Call):
            call = statement.value
            if isinstance(call.func, ast.Attribute) and call.func.attr in {"assertEqual", "assertSetEqual"} and len(call.args) >= 2:
                yield call.args[:2]
                yield call.args[1], call.args[0]


def report_labels(method, assignments, aliases):
    selectors = {f"{alias}.id" for alias in aliases}
    expected_reports = {}
    for name, node in assignments.items():
        if not isinstance(node, ast.Call) or not isinstance(node.func, ast.Attribute) or node.func.attr != "run":
            continue
        runner_filter = next((kw.value for kw in node.keywords if kw.arg == "runner_filter"), None)
        if isinstance(runner_filter, ast.Name):
            runner_filter = assignments.get(runner_filter.id)
        if not isinstance(runner_filter, ast.Call) or ast.unparse(runner_filter.func) != "RunnerFilter":
            continue
        checks = next((kw.value for kw in runner_filter.keywords if kw.arg == "checks"), None)
        if isinstance(checks, ast.List) and len(checks.elts) == 1 and ast.unparse(checks.elts[0]) in selectors:
            expected_reports[name] = node

    results = []
    for expected, actual in assertions(method):
        actual = assignments.get(actual.id) if isinstance(actual, ast.Name) else actual
        if not isinstance(actual, (ast.SetComp, ast.ListComp)) or len(actual.generators) != 1:
            continue
        generator = actual.generators[0]
        if generator.ifs or ast.unparse(actual.elt) != f"{ast.unparse(generator.target)}.resource":
            continue
        source = generator.iter
        if not isinstance(source, ast.Attribute) or not isinstance(source.value, ast.Name):
            continue
        if source.value.id not in expected_reports:
            continue
        label = {"passed_checks": "pass", "failed_checks": "fail"}.get(source.attr)
        addresses = literal_strings(assignments.get(expected.id) if isinstance(expected, ast.Name) else expected)
        if label and addresses:
            results.append((expected_reports[source.value.id], label, addresses))
    return results


def report_inputs(paths, file, run, assignments):
    location = next((kw.value for kw in run.keywords if kw.arg == "root_folder"), None)
    if isinstance(location, ast.Call) and ast.unparse(location.func) == "str" and len(location.args) == 1:
        location = location.args[0]
    if isinstance(location, ast.Name):
        location = assignments.get(location.id)
    if isinstance(location, ast.BinOp) and isinstance(location.op, ast.Div):
        if ast.unparse(location.left) == "Path(__file__).parent":
            if isinstance(location.right, ast.Constant) and isinstance(location.right.value, str):
                return fixture_paths(paths, str(PurePosixPath(file).parent / location.right.value))
    return []


def inline_labels(method, assignments, aliases):
    """Read expectations for a directly tested resource with an explicit parsed HCL address."""
    for expected, actual in assertions(method):
        label = {"CheckResult.PASSED": "pass", "CheckResult.FAILED": "fail"}.get(ast.unparse(expected))
        if not label:
            continue
        invocation = assignments.get(actual.id) if isinstance(actual, ast.Name) else actual
        if not isinstance(invocation, ast.Call) or ast.unparse(invocation.func) not in {
            f"{alias}.scan_resource_conf" for alias in aliases
        }:
            continue
        conf = invocation.args[0] if len(invocation.args) == 1 else next(
            (kw.value for kw in invocation.keywords if kw.arg == "conf"), None
        )
        if isinstance(conf, ast.Name):
            conf = assignments.get(conf.id)
        if conf is None:
            continue
        path = re.fullmatch(r"""(\w+)\[['"]resource['"]\]\[0\]\[['"]([\w-]+)['"]\]\[['"]([\w-]+)['"]\]""",
                            ast.unparse(conf))
        if not path:
            continue
        variable, resource_type, name = path.groups()
        parsed = assignments.get(variable)
        if isinstance(parsed, ast.Call) and ast.unparse(parsed.func) == "hcl2.loads":
            snippet = parsed.args[0] if len(parsed.args) == 1 else None
            if isinstance(snippet, ast.Constant) and isinstance(snippet.value, str):
                yield {"resource": f"{resource_type}.{name}", "expected": label}


def python_cases(paths, path, data, rule_path):
    tree = ast.parse(data)
    module = rule_path.removesuffix(".py").replace("/", ".")
    aliases = {alias.asname or alias.name for node in tree.body
               if isinstance(node, ast.ImportFrom) and node.module == module
               for alias in node.names if alias.name == "check"}
    if not aliases:
        return []
    cases = []
    for test_class in (node for node in tree.body if isinstance(node, ast.ClassDef)):
        for method in (node for node in test_class.body if isinstance(node, ast.FunctionDef) and node.name.startswith("test")):
            assignments = test_assignments(method)
            reports = defaultdict(list)
            for run, label, addresses in report_labels(method, assignments, aliases):
                reports[run].extend({"resource": address, "expected": label} for address in addresses)
            selector = f"{test_class.name}.{method.name}"
            for index, (run, checks) in enumerate(reports.items(), 1):
                cases.append({"selector": f"{selector}.report{index}",
                              "input_paths": report_inputs(paths, path, run, assignments), "checks": checks})
            inline = list(inline_labels(method, assignments, aliases))
            if inline:
                cases.append({"selector": f"{selector}.inline", "input_paths": [], "checks": inline})
    return cases


def build_labels(archive_file, manifest):
    rule_definitions = {rule["id"]: rule["definition"] for rule in read_json(RULES_FILE)}
    prefix = f"checkov-{manifest['revision']}/"
    base_url = f"{manifest['repository']}/blob/{manifest['revision']}"
    cases = []
    coverage = []
    with ZipFile(archive_file) as archive:
        paths = {name.removeprefix(prefix) for name in archive.namelist() if name.startswith(prefix)}
        if "checkov/version.py" not in paths:
            raise ValueError(f"Expected the Checkov archive for {manifest['revision']}")
        manifests = defaultdict(list)
        unit_tests = defaultdict(list)
        for path in sorted(paths):
            name = PurePosixPath(path)
            if path.startswith(GRAPH_TEST_ROOT) and name.name in {"expected.yaml", "expected.yml"}:
                manifests[name.parent.name].append(path)
            if path.startswith(TEST_ROOT) and name.name.startswith("test_") and name.suffix == ".py":
                unit_tests[name.stem.removeprefix("test_").lower()].append(path)

        for entry in manifest["rules"]:
            rule_id = entry["id"]
            policy_path = entry["path"]
            policy = archive.read(prefix + policy_path)
            if sha256(policy).hexdigest() != manifest["files"][policy_path]:
                raise ValueError(f"The archive policy does not match the pinned KG source: {policy_path}")
            stem = PurePosixPath(policy_path).stem
            is_graph = policy_path.endswith((".yaml", ".yml"))
            candidates = manifests[stem] if is_graph else unit_tests[stem.lower()]
            coverage_row = {
                "id": rule_id,
                "has_connection": any(kind == "connection" for _, _, kind, _ in conditions(rule_definitions[rule_id])),
                "candidate_tests": candidates,
            }
            count = 0
            for path in candidates:
                data = archive.read(prefix + path)
                groups = graph_cases(paths, path, data) if is_graph else python_cases(paths, path, data, policy_path)
                for group in groups:
                    seen = defaultdict(set)
                    for label in group["checks"]:
                        seen[label["resource"]].add(label["expected"])
                    checks = [{"rule_id": rule_id, "resource": address, "expected": next(iter(labels))}
                              for address, labels in sorted(seen.items()) if len(labels) == 1]
                    if not checks:
                        continue
                    case = {
                        "case": f"upstream:{rule_id}:{path}:{group['selector']}",
                        "test_path": path,
                        "test_url": f"{base_url}/{path}",
                        "test_sha256": sha256(data).hexdigest(),
                        "selector": group["selector"],
                        "input_paths": group["input_paths"],
                        "checks": checks,
                    }
                    excluded = group.get("excluded", []) + [
                        {"resource": address, "outcome": "conflict", "labels": sorted(labels)}
                        for address, labels in sorted(seen.items()) if len(labels) > 1
                    ]
                    if excluded:
                        case["excluded"] = excluded
                    cases.append(case)
                    count += len(checks)
            coverage_row["labels"] = count
            coverage_row["status"] = "imported" if count else ("unsupported_test_format" if candidates else "test_not_matched")
            coverage.append(coverage_row)
    return {"label_source": "checkov_upstream_tests", "checkov_revision": manifest["revision"],
            "coverage": coverage, "cases": cases}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="GitHub source ZIP for the same commit as data/checkov/manifest.json")
    parser.add_argument("--output", type=Path, default=OUTPUT)
    args = parser.parse_args()
    labels = build_labels(args.archive, read_json(SOURCE_DIR / "manifest.json"))
    args.output.write_text(json.dumps(labels, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Imported {sum(rule['labels'] for rule in labels['coverage'])} labels "
          f"for {sum(rule['labels'] > 0 for rule in labels['coverage'])} rules into {args.output}")


if __name__ == "__main__":
    main()
