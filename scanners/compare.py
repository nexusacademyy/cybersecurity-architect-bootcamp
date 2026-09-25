#!/usr/bin/env python3
"""compare.py - which scanner saw which gap, from the JSON in scanners/out/.
The scanners share no ids, so the GAPS table below is Kestrel's own mapping."""
import json
GAPS = [  # gap, checkov, trivy, kics (first 8 of the query id)
    ("access logging", "CKV_AWS_18", "AWS-0089", "f861041c"),
    ("customer managed key", "CKV_AWS_145", "AWS-0132", None),
    ("public ACLs allowed", "CKV_AWS_53", None, "d0cc8694"),
    ("restrict public buckets", "CKV_AWS_56", "AWS-0093", None),
    ("cross-region replication", "CKV_AWS_144", None, None),
    ("lifecycle configuration", "CKV2_AWS_61", None, None),
    ("event notifications", "CKV2_AWS_62", None, None),
    ("MFA delete", None, None, "c5b31ab9"),
    ("IAM Access Analyzer", None, None, "e592a0c5"),
    ("output description", None, None, "59312e8a"),
    ("tags (local.tags)", None, None, "e38a8e0a"),
]
out = "scanners/out/"
ck = {f["check_id"] for f in json.load(open(out + "checkov.json"))["results"]["failed_checks"]}
tv = {m["ID"] for r in json.load(open(out + "trivy.json")).get("Results", [])
      for m in r.get("Misconfigurations", [])}
kx = {q["query_id"][:8] for q in json.load(open(out + "kics.json"))["queries"]}
print(f"{'gap':<26}{'checkov':<13}{'trivy':<10}{'kics':<10}seen by")
seen = set()
for gap, c, t, k in GAPS:
    hit = [c if c in ck else "", t if t in tv else "", k if k in kx else ""]
    n = sum(1 for h in hit if h)
    seen |= {h for h in hit if h}
    if n:
        print(f"{gap:<26}{hit[0] or '-':<13}{hit[1] or '-':<10}{hit[2] or '-':<10}{n} of 3")
left = (ck | tv | kx) - seen
print("unmapped: " + (", ".join(sorted(left)) if left else "none"))
