#!/usr/bin/env python3
"""params.py - controls/params.yaml: Kestrel's values for the organization-defined parameters
of the ids in controls/matrix.yaml. FAIL: an id not in the matrix, a parameter id that control
does not have, a selection value that is not one of the catalogue's choices. Unset = open."""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nist import load, key
mx, pa = (json.loads(a) for a in sys.argv[1:3])
ver, idx, base = load()
ids = {i for r in mx["rows"] for i in r["nist"]}
ALT = {x["value"]: p["id"] for c in idx.values() for p in c.get("params", [])
       for x in p.get("props", []) if x["name"] == "alt-identifier"}
total = setn = fail = 0
for i in sorted(ids, key=lambda i: (i[:2], key(i))):
    total += sum(1 for p in idx[key(i)].get("params", []) if not re.search(r"_prm_\d", p["id"]))
for i, given in pa["params"].items():
    ps = {p["id"]: p for p in idx.get(key(i) or "", {}).get("params", [])}
    bad = [] if i in ids else [f"{i} is not in controls/matrix.yaml"]
    for pid, v in given.items():
        if pid not in ps:
            hint = f" - that is the alt-identifier of {ALT[pid]}" if pid in ALT else ""
            bad.append(f"{pid} is not a parameter of {i}{hint}"); continue
        ch = ps[pid].get("select", {}).get("choice")
        for x in (v if isinstance(v, list) else [v]) if ch else []:
            if x not in ch:
                bad.append(f"{pid}: '{x}' is not one of the catalogue's choices")
        setn += not any(pid in b for b in bad)
    fail += bool(bad)
    print(f"{'FAIL' if bad else 'PASS'}  {i:<9} {' '.join(given)}")
    for b in bad:
        print(f"        {b}")
print(f"parameters: {total}   set: {setn}   open: {total - setn}   failing: {fail}")
sys.exit(1 if fail else 0)
