#!/usr/bin/env python3
"""matrix.py - controls/matrix.yaml against the pinned SP 800-53 Rev.5 catalogue and the register.
FAIL: a control with no row, a row for a control not in the register, an id the catalogue
      does not have, a WITHDRAWN id, an id outside the baseline with no added_because.
risk R09 / id AC-4: trace a risk down, or a catalogue id up, through the whole chain."""
import json, sys
sys.path.insert(0, sys.path[0])
from nist import load, key, status
reg, mx, risk, prof = (json.loads(a) for a in sys.argv[1:5])
ver, idx, base = load()
ctl = {c["id"]: c for c in reg["controls"]}
rows = {r["control"]: r for r in mx["rows"]}
attr = {a["id"]: a for a in prof["attributes"]}
lv = mx["baseline"].lower()
if sys.argv[5:6] == ["risk"]:
    r = next(x for x in risk["risks"] if x["id"] == sys.argv[6])
    print(f"{r['id']} {r['title']}  (owner: {r['owner']})")
    for c in r["controls"]:
        up = " ".join(f"{a}->{attr[a]['driver']}" for a in ctl[c]["serves"])
        print(f"  {c} {ctl[c]['name']:<38} {' '.join(rows[c]['nist']):<18} {up}")
    sys.exit(0)
if sys.argv[5:6] == ["id"]:
    want = sys.argv[6]
    print(f"{want} {idx[key(want)]['title']}")
    for c, row in rows.items():
        if want in row["nist"]:
            rs = [x["id"] for x in risk["risks"] if c in x["controls"]]
            print(f"  {c} {ctl[c]['name']:<38} risks: {' '.join(rs) or '-'}")
    sys.exit(0)
fail = ids = inb = added = 0
for c in ctl:
    if c not in rows:
        fail += 1; print(f"FAIL  {c} {ctl[c]['name']} - no row in the matrix")
for c, row in rows.items():
    bad = [] if c in ctl else [f"{c} is not in controls/register.yaml"]
    why = row.get("added_because", {})
    for i in row["nist"]:
        k = key(i); x = idx.get(k or ""); ids += 1
        if not x:
            bad.append(f"{i} is not in SP 800-53 Rev.5 {ver}"); continue
        st, into = status(x)
        if st == "withdrawn":
            bad.append(f"{i} is WITHDRAWN, incorporated into {', '.join(into)}")
        elif k in base[lv]:
            inb += 1
        elif i in why:
            added += 1
        else:
            bad.append(f"{i} is not in the {mx['baseline']} baseline and has no added_because")
    fail += bool(bad)
    name = ctl.get(c, {}).get("name", "?")
    print(f"{'FAIL' if bad else 'PASS'}  {c} {name:<38} {' '.join(row['nist'])}")
    for b in bad:
        print(f"        {b}")
print(f"rows: {len(rows)}   ids: {ids}   in {mx['baseline']}: {inb}   added: {added}   failing: {fail}")
sys.exit(1 if fail else 0)
