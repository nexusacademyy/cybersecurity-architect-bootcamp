#!/usr/bin/env python3
"""carried.py - every parameter of a matrix id that controls/params.yaml leaves unset is an
open review item. RV05 asks which of them a controls/ change decides."""
import json, os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "checks"))
from nist import load, key
mx, pa = (json.loads(a) for a in sys.argv[1:3])
ver, idx, base = load()
ids = sorted({i for r in mx["rows"] for i in r["nist"]}, key=lambda i: (i[:2], key(i)))
n = 0
for i in ids:
    given = pa["params"].get(i, {})
    op = [p["id"] for p in idx[key(i)].get("params", [])
          if not re.search(r"_prm_\d", p["id"]) and p["id"] not in given]
    if op:
        n += len(op)
        more = f"  +{len(op) - 4} more" if len(op) > 4 else ""
        print(f"OPEN  {i:<9} {len(op):>2}  {' '.join(op[:4])}{more}")
print(f"open parameters carried as review items: {n}")
