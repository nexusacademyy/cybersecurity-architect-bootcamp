#!/usr/bin/env python3
"""adm.py - judges adm/map.yaml (as JSON from yq) against this repository.
FAIL: a phase missing, a path that does not exist, a superseded decision,
      a top-level directory that no phase claims.
OPEN: a phase with no file yet (its note says when)."""
import json, os, sys

PHASES = "P A B C D E F G H R".split()
m = json.loads(sys.argv[1])
ph = {p["phase"]: p for p in m["phases"]}

if len(sys.argv) > 3 and sys.argv[2] == "--file":
    f = sys.argv[3]
    hit = [f"{k} {ph[k]['name']}" for k in PHASES if k in ph and f in (ph[k].get("files") or [])]
    print(f + "  <- " + (", ".join(hit) if hit else "no phase"))
    sys.exit(0 if hit else 1)

fail = opn = nfiles = 0
claimed = set()
for k in PHASES:
    p = ph.get(k)
    if not p:
        print(f"FAIL  {k}  phase missing from adm/map.yaml"); fail += 1; continue
    files, planned = p.get("files") or [], p.get("planned") or []
    bad = []
    for f in files + planned:
        claimed.add(f.split("/")[0] if "/" in f else f)
        if not os.path.exists(f):
            bad.append(f"{f} does not exist")
        elif f.startswith("decisions/") and f.endswith(".md"):
            st = [l for l in open(f) if l.startswith("status: ")]
            if st and st[0].startswith("status: superseded"):
                bad.append(f"ADR-{f[10:14]} is {st[0][8:].strip()}")
    for b in bad:
        print(f"FAIL  {k}  {b}"); fail += 1
    nfiles += len(files)
    if not files:
        print(f"OPEN  {k}  {p['name']} - {p.get('note', 'no file yet')}"); opn += 1
    elif not bad:
        extra = f"   planned {len(planned)}" if planned else ""
        print(f"OK    {k}  {p['name']:<40} files {len(files)}{extra}")
for d in sorted(x for x in os.listdir(".") if os.path.isdir(x) and not x.startswith(".")):
    if d not in claimed:
        print(f"FAIL  {d}/ is claimed by no phase"); fail += 1
print(f"map {m['map']}   phases: {len(ph)}   files: {nfiles}   failing: {fail}   open: {opn}")
sys.exit(1 if fail else 0)
