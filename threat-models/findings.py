#!/usr/bin/env python3
"""threat-models/findings.py - read pytm's JSON output: how many findings, on which element, and why.
usage: findings.py [--why ELEMENT]"""
import collections, json, sys
d = json.load(open("threat-models/build/pytm.json"))
f, x = d["findings"], d["excluded_findings"]
if len(sys.argv) == 3 and sys.argv[1] == "--why":
    for t in (t for t in f if t["target"] == sys.argv[2]):
        c = t["condition"].replace("target.controls.", "")
        print(f"{t['threat_id']:6}{t['description'][:28]:30}if {c if len(c) < 60 else c[:56] + ' ...'}")
    sys.exit(0)
print(f"findings: {len(f)}   excluded by an assumption: {len(x)}")
for name, n in collections.Counter(t["target"] for t in f).most_common():
    print(f"{n:5}  {name}")
