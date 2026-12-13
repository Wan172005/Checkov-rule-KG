"""Build Checkov reference labels for the repository's single-file Terraform cases."""

import argparse
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from iac_research.checkov_source import ROOT, RULES_FILE, conditions, read_json


CORPUS = ROOT / "ground_truth" / "dataset"
REFERENCE = ROOT / "ground_truth" / "checkov_cross_resource" / "checkov_reference.json"


def connection_rules():
    return [
        rule for rule in read_json(RULES_FILE)
        if any(kind == "connection" for _, _, kind, _ in conditions(rule["definition"]))
    ]


def scan_input(path, runner_filter):
    from checkov.terraform.runner import Runner

    case = {"case": path.parent.name, "sha256": sha256(path.read_bytes()).hexdigest(), "checks": []}
    report = Runner().run(root_folder=None, files=[str(path)], runner_filter=runner_filter)
    if report.parsing_errors:
        case["status"] = "parse_error"
        return case
    evidence = defaultdict(set)
    for label, records in (
        ("pass", report.passed_checks), ("fail", report.failed_checks), ("skipped", report.skipped_checks)
    ):
        for record in records:
            if record.check_id in runner_filter.checks:
                evidence[record.check_id, record.resource].add(label)
    for (rule_id, resource), labels in sorted(evidence.items()):
        if len(labels) == 1 and "skipped" not in labels:
            case["checks"].append({"rule_id": rule_id, "resource": resource, "expected": next(iter(labels))})
        else:
            case.setdefault("excluded", []).append({
                "rule_id": rule_id, "resource": resource, "outcomes": sorted(labels),
            })
    case["status"] = "scanned"
    return case


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--checkov-revision", required=True,
                        help="Commit of the Checkov installation used to build the labels")
    parser.add_argument("--case", action="append", help="Limit to a case ID; repeat for several cases")
    parser.add_argument("--output", type=Path, default=REFERENCE)
    args = parser.parse_args()

    from checkov.runner_filter import RunnerFilter
    from checkov.version import version

    rules = connection_rules()
    revisions = {rule["revision"] for rule in rules}
    if revisions != {args.checkov_revision}:
        parser.error(f"Use the Checkov source revision of the catalog: {sorted(revisions)}")
    known_inputs = {path.parent.name: path for path in CORPUS.glob("*/main.tf")}
    cases = list(dict.fromkeys(args.case)) if args.case else sorted(known_inputs, key=int)
    invalid = set(cases) - set(known_inputs)
    if invalid:
        parser.error(f"Unknown case IDs: {sorted(invalid)}")
    if args.case and args.output.resolve() == REFERENCE:
        parser.error("Use --output to save a partial run separately from the full reference.")

    rule_ids = [rule["id"] for rule in rules]
    runner_filter = RunnerFilter(
        checks=rule_ids, framework=["terraform"], download_external_modules=False, show_progress_bar=False,
    )
    results = []
    for index, case_id in enumerate(cases, 1):
        results.append(scan_input(known_inputs[case_id], runner_filter))
        if index % 50 == 0:
            print(f"Scanned {index}/{len(cases)} inputs.", file=sys.stderr, flush=True)

    reference = {
        "label_source": "checkov",
        "checkov_version": version,
        "checkov_revision": args.checkov_revision,
        "scope": "Rules with a structured connection condition in the catalog; one main.tf per case.",
        "rule_inventory": [{"id": rule["id"], "source_url": rule["source_url"]} for rule in rules],
        "cases": results,
    }
    args.output.write_text(json.dumps(reference, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    observed = {check["rule_id"] for case in results for check in case["checks"]}
    print(f"Wrote {sum(len(case['checks']) for case in results)} labels from {len(results)} inputs "
          f"for {len(observed)}/{len(rules)} rules to {args.output}")


if __name__ == "__main__":
    main()
