"""Score one-file-at-a-time Terraform findings against reviewed rule/resource labels."""

import argparse
from collections import Counter
import json
from pathlib import Path
import sys


REVIEWED = Path(__file__).resolve().parents[1] / "ground_truth/checkov_cross_resource/reviewed.json"


def finding_key(case, finding):
    return case, finding["rule_id"], finding["resource"]


def score(ground_truth, findings):
    known = {}
    for case in ground_truth["cases"]:
        for check in case["checks"]:
            key = finding_key(case["case"], check)
            if key in known or check["expected"] not in {"pass", "fail"}:
                raise ValueError(f"Invalid or duplicate ground-truth label: {key}")
            known[key] = check["expected"]
    predicted = {finding_key(item["case"], item) for item in findings}
    expected_failures = {key for key, label in known.items() if label == "fail"}
    expected_passes = known.keys() - expected_failures
    mistakes = {
        "false_negatives": expected_failures - predicted,
        "false_positives": expected_passes & predicted,
        "unscored_findings": predicted - known.keys(),
    }
    counts = Counter({name: len(items) for name, items in mistakes.items()})
    true_positive = len(expected_failures & predicted)
    precision_denominator = true_positive + counts["false_positives"]
    precision = true_positive / precision_denominator if precision_denominator else None
    recall = true_positive / len(expected_failures) if expected_failures else None
    return {
        "labeled_pairs": len(known),
        "true_positives": true_positive,
        "true_negatives": len(expected_passes - predicted),
        "false_positives": counts["false_positives"],
        "false_negatives": counts["false_negatives"],
        "unscored_findings": counts["unscored_findings"],
        "precision": precision,
        "recall": recall,
        "details": {kind: [dict(zip(("case", "rule_id", "resource"), key)) for key in sorted(items)]
                    for kind, items in mistakes.items()},
    }


def format_text(result, ground_truth, findings_path, ground_truth_path):
    evidence = {
        finding_key(case["case"], check): check["evidence"]
        for case in ground_truth["cases"]
        for check in case["checks"]
        if check.get("evidence")
    }
    true_positives = result["true_positives"]
    precision_total = true_positives + result["false_positives"]
    recall_total = true_positives + result["false_negatives"]

    def fraction(total, rate):
        if rate is None:
            return "không tính được vì mẫu số bằng 0"
        return f"{true_positives}/{total} ({rate:.1%})"

    lines = [
        "KẾT QUẢ KIỂM TRA BẢO MẬT TERRAFORM",
        f"File phát hiện     {findings_path.name}",
        f"Bộ nhãn đối chiếu  {ground_truth_path.name}",
        f"Số cặp được chấm   {result['labeled_pairs']} (theo file, rule và resource)",
        "",
        f"Phát hiện đúng  {true_positives} — Có sai cấu hình và đã báo.",
        f"Đạt đúng        {result['true_negatives']} — Cấu hình đạt và không bị báo.",
        f"Báo nhầm        {result['false_positives']} — Cấu hình đạt nhưng bị báo.",
        f"Bỏ sót          {result['false_negatives']} — Có sai cấu hình nhưng không được báo.",
        "",
        f"Trong các báo cáo được chấm, tỷ lệ báo đúng (precision)  {fraction(precision_total, result['precision'])}",
        f"Trong các sai cấu hình có nhãn, tỷ lệ phát hiện (recall)  {fraction(recall_total, result['recall'])}",
    ]
    for kind, title in (
        ("false_negatives", "TRƯỜNG HỢP BỎ SÓT"),
        ("false_positives", "TRƯỜNG HỢP BÁO NHẦM"),
    ):
        if not result["details"][kind]:
            continue
        lines.extend(["", title])
        for item in result["details"][kind]:
            lines.append(f"- Case {item['case']} | {item['rule_id']} | {item['resource']}")
            note = evidence.get(finding_key(item["case"], item))
            if note:
                lines.append(f"  Ghi chú từ bộ nhãn — {note}")
    if result["unscored_findings"]:
        lines.extend([
            "",
            f"Ngoài phạm vi chấm  {result['unscored_findings']} báo cáo chưa có nhãn đối chiếu.",
        ])
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("findings", type=Path, help="JSON array of findings with case, rule_id and resource")
    parser.add_argument("--ground-truth", type=Path, default=REVIEWED)
    parser.add_argument("--format", choices=("text", "json"), default="text",
                        help="Use plain Vietnamese text or machine-readable JSON (default: text)")
    args = parser.parse_args()
    ground_truth = json.loads(args.ground_truth.read_text(encoding="utf-8"))
    findings = json.loads(args.findings.read_text(encoding="utf-8"))
    result = score(ground_truth, findings)
    if args.format == "json":
        print(json.dumps(result, indent=2))
    else:
        sys.stdout.reconfigure(encoding="utf-8")
        print(format_text(result, ground_truth, args.findings, args.ground_truth))


if __name__ == "__main__":
    main()
