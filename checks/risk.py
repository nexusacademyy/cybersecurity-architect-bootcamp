#!/usr/bin/env python3
"""risk.py - judges risk/register.yaml (called by checks/risk.sh).
FAIL: a schema error, an attribute or control that does not exist,
      mitigate with no control and no plan, an acceptance past its date.
OPEN: a control still proposed, or a control planned for a later section."""
import datetime, json, re, sys
reg, res = json.loads(sys.argv[1]), json.loads(sys.argv[2])
attrs = {a["id"] for a in json.loads(sys.argv[3])["attributes"]}
ctl = {c["id"]: c for c in json.loads(sys.argv[4])["controls"]}
ok, errs = res["result"][0]["expressions"][0]["value"]
risks = reg.get("risks") or []
issues = {}
for e in errs:
    if e["type"] == "condition_then":
        continue
    m = re.match(r"risks\.(\d+)\.?(\S*)", e["field"])
    rid = risks[int(m.group(1))].get("id", "?") if m else "register"
    what = e["desc"].replace(e["field"] + " ", "").replace('"', "")
    issues.setdefault(rid, []).append((m.group(2) + ": " if m and m.group(2) else "") + what)
fail = opn = 0
today = datetime.date.today().isoformat()
for r in risks:
    i, bad, note = r.get("id", "?"), issues.pop(r.get("id", "?"), []), []
    bad += [f"serves {a} - no such attribute" for a in r.get("serves", []) if a not in attrs]
    bad += [f"control {c} - not in controls/register.yaml" for c in r.get("controls", []) if c not in ctl]
    note += [f"{c} {ctl[c]['status']}" for c in r.get("controls", []) if c in ctl and ctl[c].get("status")]
    if r.get("response") == "mitigate" and not r.get("controls"):
        (note if r.get("planned") else bad).append("no control yet" + (f" - planned: {r['planned']}" if r.get("planned") else ""))
    if r.get("response") == "accept" and str(r.get("accepted_until", "9")) < today:
        bad.append(f"accepted until {r['accepted_until']} - expired")
    for b in bad:
        print(f"FAIL  {i}  {b}"); fail += 1
    if bad:
        continue
    lvl = f"{r['likelihood']} x {r['impact']}"
    if note:
        print(f"OPEN  {i}  {r['title']:<40}  " + "; ".join(note)); opn += 1
    else:
        print(f"OK    {i}  {r['title']:<40}  {lvl:<20} {r['response']:<8} " + " ".join(r.get("controls", [])))
for i, bs in issues.items():
    for b in bs:
        print(f"FAIL  {i}  {b}"); fail += 1
print(f"register {reg.get('register')}   risks: {len(risks)}   failing: {fail}   open: {opn}")
sys.exit(1 if fail else 0)
