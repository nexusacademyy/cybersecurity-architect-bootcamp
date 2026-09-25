#!/usr/bin/env python3
"""patterns.py - every pattern entry is complete, names containers that are
in the model and controls that are in the register, and its decision
records link back to it. In use means an ACCEPTED decision record."""
import os, re, sys
from glob import glob
FIELDS = ("id", "name", "status", "problem", "solution")
dsl = open("model/workspace.dsl").read()
model = set(re.findall(r'container "([^"]+)"', dsl))
register = set(re.findall(r"id: (C\d+)", open("controls/register.yaml").read()))
def front(p):
    m = re.match(r"---\n(.*?)\n---\n", open(p).read(), re.S)
    return dict(l.split(": ", 1) for l in m.group(1).splitlines()) if m else {}
def items(v):
    return [x.strip() for x in v.strip("[]").split(",") if x.strip()]
def adr_status(f):
    m = re.search(r"^status: (.*)$", open(f"decisions/{f}").read(), re.M)
    return m.group(1) if m else ""
bad = opened = 0
entries = sorted(glob("patterns/P[0-9]*.md"))
for p in entries:
    f, name = front(p), os.path.basename(p)
    errs, notes = [], []
    errs += [f"no {k}" for k in FIELDS if not f.get(k)]
    st = f.get("status", "")
    decs = [d for d in items(f.get("decisions", "")) if os.path.exists(f"decisions/{d}")]
    errs += [f"decision {d} does not exist" for d in items(f.get("decisions", "")) if d not in decs]
    errs += [f"control {c} not in the register" for c in items(f.get("controls", ""))
             if c not in register]
    for d in decs:
        if f"../patterns/{name})" not in open(f"decisions/{d}").read():
            errs.append(f"{d[:4]} does not link back to {name}")
    missing = [w for w in items(f.get("where", "")) if w not in model]
    if st == "in-use":
        errs += [f"'{w}' is not in the model" for w in missing]
        if not any(adr_status(d) == "accepted" for d in decs):
            errs.append("in use, but no accepted decision record")
    elif st == "proposed":
        if not any(adr_status(d) in ("proposed", "accepted") for d in decs):
            errs.append("proposed, but no decision record")
        notes += [f"'{w}' not in the model yet" for w in missing]
    elif st == "planned":
        notes.append("planned: " + f.get("revisit", "")) if f.get("revisit") else errs.append("no revisit")
    elif st == "not-used":
        errs += [] if f.get("reason") else ["not used, but no reason"]
    else:
        errs.append(f"status '{st}' is unknown")
    print(f"      {f.get('id', name)}  {st:<9} {f.get('name', '')}")
    for e in errs:
        print(f"FAIL        {e}")
    for n in notes:
        print(f"OPEN        {n}")
    bad += bool(errs)
    opened += bool(notes)
for a in sorted(glob("decisions/[0-9]*.md")):
    for name in re.findall(r"\]\(\.\./patterns/([^)]+)\)", open(a).read()):
        p = f"patterns/{name}"
        if p not in entries or os.path.basename(a) not in items(front(p).get("decisions", "")):
            print(f"FAIL  {a[10:14]} links to {name}, which does not list it")
            bad += 1
print(f"{'OK  ' if not bad else 'FAIL'}  patterns: {len(entries)}   failing: {bad}   open: {opened}")
sys.exit(1 if bad else 0)
