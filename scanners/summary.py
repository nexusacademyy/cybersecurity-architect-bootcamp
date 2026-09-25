#!/usr/bin/env python3
"""summary.py checkov|trivy|kics FILE [--by-check] - one line per finding, short
enough for a terminal. The full JSON stays in scanners/out/."""
import json, sys
from collections import Counter
tool, path = sys.argv[1], sys.argv[2]
by = "--by-check" in sys.argv
show = sys.argv[sys.argv.index("--show") + 1] if "--show" in sys.argv else None
d = json.load(open(path))
rows = []
if tool == "checkov":
    s = d["summary"]
    print(f"checkov {s['checkov_version']} on iac/: {s['passed']} passed, {s['failed']} failed")
    for f in d["results"]["failed_checks"]:
        if show == f["check_id"]:
            a, b = f["file_line_range"]
            print(f"check:    {f['check_id']}  {f['check_name']}"[:98])
            print(f"resource: {f['resource']}")
            print(f"file:     {f['file_path']} lines {a}-{b}")
            print(f"guide:    docs.prismacloud.io .../{f['guideline'].rsplit('/', 1)[1]}"[:98])
            sys.exit(0)
        rows.append(("FAIL", f["check_id"], f["resource"].split(".")[1], f["check_name"]))
elif tool == "kics":
    print(f"kics {d['kics_version']} on iac/: {d['queries_total']} queries, {d['total_counter']} results")
    for q in d["queries"]:
        for f in q["files"]:
            if show == q["query_id"][:8]:
                print(f"query:  {q['query_id'][:8]}  {q['query_name']}  {q['severity']}")
                print(f"file:   {f['file_name']} line {f['line']}")
                print(f"key:    {f['search_key']}")
                print(f"actual: {f['actual_value']}"[:98])
                sys.exit(0)
            where = f"{f['file_name'].rsplit('/', 1)[1]}:{f['line']}"
            rows.append((q["severity"], q["query_id"][:8], where, q["query_name"]))
else:
    for r in d.get("Results", []):
        m = r.get("MisconfSummary", {})
        print(f"trivy {r['Target']}: {m.get('Successes', 0)} passed, {m.get('Failures', 0)} failed")
        for f in r.get("Misconfigurations", []):
            rows.append((f["Severity"], f["ID"], f["CauseMetadata"]["Resource"].split(".")[1], f["Title"]))
if by:
    n = Counter((r[0], r[1], r[3]) for r in rows)
    for (sev, cid, title), k in n.items():
        print(f"{sev:<5} {cid:<12} x{k}  {title}"[:98])
else:
    for sev, cid, res, title in rows:
        print(f"{sev:<5} {cid:<12} {res:<18} {title}"[:98])
