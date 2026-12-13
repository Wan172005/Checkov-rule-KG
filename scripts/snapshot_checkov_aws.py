"""Package AWS Terraform policies from a Checkov index and matching source checkout."""

import argparse
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
import re
import sys
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

from bs4 import BeautifulSoup

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from iac_research.checkov_source import SOURCE_DIR, read_json


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("index", type=Path, help="Saved Terraform Policy Index HTML")
    parser.add_argument("checkout", type=Path, help="Root containing the pinned Checkov source files")
    args = parser.parse_args()
    raw = SOURCE_DIR / "raw"
    manifest_path = SOURCE_DIR / "manifest.json"
    manifest = read_json(manifest_path)
    previous = {entry["id"]: entry for entry in manifest["rules"]}
    rules = defaultdict(dict)
    index = args.index.read_bytes()
    for row in BeautifulSoup(index, "html.parser").select("tr"):
        cells = row.find_all("td", recursive=False)
        if len(cells) != 7:
            continue
        _, rule_id, kind, name, title, framework, _ = (cell.get_text(strip=True) for cell in cells)
        if framework != "Terraform" or not re.fullmatch(r"CKV2?_AWS_\d+", rule_id):
            continue
        url = cells[6].find("a")["href"]
        path = url.split("/blob/main/", 1)[1]
        entry = rules[rule_id]
        if entry and entry["path"] != path:
            raise ValueError(f"{rule_id} points to more than one implementation")
        entry.update(id=rule_id, path=path, title=title)
        entry.setdefault("indexed_targets", set()).add(f"{kind}:{name}")

    if not previous.keys() <= rules.keys():
        raise ValueError(f"Index missing previously imported rules: {sorted(previous.keys() - rules.keys())}")
    files = {entry["path"]: (args.checkout / entry["path"]).read_bytes() for entry in rules.values()}
    for path, content in files.items():
        previous_hash = manifest["files"].get(path)
        if previous_hash is not None and sha256(content).hexdigest() != previous_hash:
            raise ValueError(f"File changed within pinned revision: {path}")
    for rule_id, entry in rules.items():
        entry["indexed_targets"] = sorted(entry["indexed_targets"])
        for key in ("applies_to", "reviewed_python"):
            if key in previous.get(rule_id, {}):
                entry[key] = previous[rule_id][key]

    with ZipFile(raw / "aws_terraform_policies.zip", "w") as archive:
        for path, content in sorted(files.items()):
            archive.writestr(ZipInfo(path), content, compress_type=ZIP_DEFLATED)
    manifest["files"].update({path: sha256(data).hexdigest() for path, data in sorted(files.items())})
    manifest["policy_index"] = "https://www.checkov.io/5.Policy%20Index/terraform.html"
    manifest["policy_index_sha256"] = sha256(index).hexdigest()
    manifest["rules"] = sorted(rules.values(), key=lambda rule: rule["id"])
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Packaged {len(rules)} rules and {len(files)} source files from {manifest['revision']}")


if __name__ == "__main__":
    main()
