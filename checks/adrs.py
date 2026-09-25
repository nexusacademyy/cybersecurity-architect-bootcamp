#!/usr/bin/env python3
"""adrs.py - decision records are numbered, have a known status, and their
supersede chain holds BOTH ways: 'superseded by ADR-X' needs X to say
'Supersedes ADR-this', and the other way round. Every local link resolves."""
import os, re, sys
from glob import glob
STATUS = re.compile(r"^(proposed|rejected|accepted|deprecated|superseded by ADR-(\d{4}))$")
recs = {}
for p in sorted(glob("decisions/[0-9]*.md")):
    t = open(p).read()
    m = re.search(r"^status: (.*)$", t, re.M)
    recs[os.path.basename(p)[:4]] = (p, t, m.group(1).strip('"') if m else "")
bad = 0
def fail(msg):
    global bad
    bad += 1
    print(f"FAIL  {msg}")
nums = sorted(int(k) for k in recs)
if nums != list(range(1, len(nums) + 1)):
    fail(f"numbers are not 1..{len(nums)}: {nums}")
for k, (p, t, st) in recs.items():
    m = STATUS.match(st)
    if not m:
        fail(f"{k} status '{st}' is not a MADR status")
        continue
    if m.group(2) and f"Supersedes [ADR-{k}]" not in recs.get(m.group(2), ("", "", ""))[1]:
        fail(f"{k} is superseded by ADR-{m.group(2)}, which does not say so")
    for x in re.findall(r"Supersedes \[ADR-(\d{4})\]", t):
        if recs.get(x, ("", "", ""))[2] != f"superseded by ADR-{k}":
            fail(f"{k} supersedes ADR-{x}, but ADR-{x} still says '{recs.get(x, ('', '', 'missing'))[2]}'")
    for link in re.findall(r"\]\(([^)#]+\.md)\)", t):
        if not os.path.exists(os.path.join("decisions", link)):
            fail(f"{k} links to {link}, which does not exist")
    print(f"      {k}  {st}")
print(f"{'OK  ' if not bad else 'FAIL'}  records: {len(recs)}   failing: {bad}")
sys.exit(1 if bad else 0)
