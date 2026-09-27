#!/usr/bin/env python3
"""findings.py <name> [deb|python|binary|gate] - reads Grype's JSON in supply-chain/out/ and asks
the architect's question first: WHERE did each finding come from, and does a fix exist?"""
import json, sys
from collections import Counter
from pathlib import Path

OUT = Path(__file__).resolve().parent / "out"
ORIGIN = {"deb": "base image (Debian)", "python": "Python packages", "binary": "interpreter"}
SEV = ["Critical", "High", "Medium", "Low", "Negligible"]
name, mode = sys.argv[1], (sys.argv[2] if len(sys.argv) > 2 else "summary")
d = json.loads((OUT / f"{name}.{'gate' if mode == 'gate' else 'grype'}.json").read_text())


def rows(ms):
    w = max([len(m["artifact"]["version"]) for m in ms] + [8])
    for m in ms:
        a, v = m["artifact"], m["vulnerability"]
        fix = ", ".join(v["fix"].get("versions", [])[:2]) or "-"
        print(f"  {a['name']:<12} {a['version']:<{w}} {v['id']:<20} {v['severity']:<5} {v['fix']['state'] or 'unknown':<9} {fix}")


if mode == "summary":
    print(f"database built {d['descriptor']['db']['status']['built'][:10]}   matches: {len(d['matches'])}")
    c = Counter((m["artifact"]["type"], "fixed" if m["vulnerability"]["fix"]["state"] == "fixed" else "no fix",
                 m["vulnerability"]["severity"]) for m in d["matches"])
    print(f"  {'origin':<21} {'fix':<7}" + "".join(f"{s:>7}" for s in ("Crit", "High", "Med", "Low", "Negl")))
    for t in ORIGIN:
        for f in ("fixed", "no fix"):
            if any(c[(t, f, s)] for s in SEV):
                print(f"  {ORIGIN[t]:<21} {f:<7}" + "".join(f"{c[(t, f, s)]:>7}" for s in SEV))
elif mode == "gate":
    hits = [m for m in d["matches"] if m["vulnerability"]["severity"] in ("Critical", "High")]
    print(f"gate: fail on High or worse, only where a fix exists   blocking: {len(hits)}")
    rows(hits)
    rules = Counter(r.get("reason", "fix-state " + r.get("fix-state", "?"))
                    for m in d["ignoredMatches"] for r in m["appliedIgnoreRules"])
    for r, k in rules.items():
        print(f"  ignored {k:>3}  {r}")
else:
    ms = [m for m in d["matches"] if m["artifact"]["type"] == mode and m["vulnerability"]["severity"] == "High"]
    print(f"{ORIGIN[mode]}: {len(ms)} High")
    rows(ms[:6])
