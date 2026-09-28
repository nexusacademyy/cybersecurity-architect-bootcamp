#!/usr/bin/env python3
"""triage.py - Kestrel's rule for scanner findings on iac/: a finding is
either fixed in the code or has a recorded decision with an owner, a reason
and an expiry. Suppressions written inside the code are refused - they
belong in scanners/decisions.yaml, where a reviewer can see them."""
import datetime, json, re, sys
from collections import Counter
from pathlib import Path
reg = json.loads(sys.argv[1])
args = sys.argv[2:]
today = datetime.date.fromisoformat(args[args.index("--today") + 1]) if "--today" in args \
    else datetime.date.today()
KINDS = {"accept", "false-positive", "moved"}
NEED = ("id", "gap", "ids", "decision", "owner", "reason", "expires")
decs, by_id, bad = reg.get("decisions") or [], {}, []
for d in decs:
    miss = [k for k in NEED if not d.get(k)]
    if miss or d.get("decision") not in KINDS:
        bad.append(f"INVALID  {d.get('id', '?')}  missing {', '.join(miss) or 'a known decision'}")
        continue
    for i in d["ids"]:
        by_id[str(i)] = d
if "--list" in args:
    print(f"{len(decs)} decisions in scanners/decisions.yaml")
    for d in decs:
        print(f"{d['id']}  {d['decision']:<14} {d['owner']:<14} until {d['expires']}  {d['gap']}"[:98])
    sys.exit(0)
out = Path("scanners/out")
found = Counter()
names = {}
ck = json.load(open(out / "checkov.json"))
for f in ck["results"]["failed_checks"]:
    found[("checkov", f["check_id"])] += 1
    names[f["check_id"]] = f["check_name"]
for r in json.load(open(out / "trivy.json")).get("Results", []):
    for f in r.get("Misconfigurations", []):
        found[("trivy", f["ID"])] += 1
        names[f["ID"]] = f["Title"]
for q in json.load(open(out / "kics.json"))["queries"]:
    found[("kics", q["query_id"][:8])] += len(q["files"])
    names[q["query_id"][:8]] = q["query_name"]
n = sum(found.values())
print(f"triage {today}: {n} findings from 3 scanners, {len(decs)} decisions on record")
tally = Counter()
for (tool, cid), k in sorted(found.items()):
    d = by_id.get(cid)
    if d is None:
        tally["open"] += k
        print(f"OPEN     {tool:<8} {cid:<12} x{k}  {names[cid]}"[:98])
        continue
    exp = datetime.date.fromisoformat(str(d["expires"]))
    state = "EXPIRED" if exp < today else "DECIDED"
    tally["expired" if exp < today else "decided"] += k
    print(f"{state:<8} {tool:<8} {cid:<12} x{k}  {d['id']} {d['decision']:<14} {d['owner']:<14} {exp}"[:98])
inline = re.compile(r"checkov:skip|trivy:ignore|kics-scan")
for p in sorted(Path("iac").rglob("*.tf")):
    for no, line in enumerate(p.read_text().splitlines(), 1):
        if inline.search(line):
            tally["inline"] += 1
            print(f"INLINE   {p}:{no}  {line.strip()}"[:98])
seen = {cid for (_, cid) in found}
for d in decs:                      # a decision that matches nothing would hide the next regression
    if d.get("ids") and not seen & {str(i) for i in d["ids"]}:
        tally["stale"] += 1
        print(f"STALE    {d['id']}  {d['gap']}: no finding left - close it"[:98])
for b in bad:
    tally["invalid"] += 1
    print(b)
fails = tally["open"] + tally["expired"] + tally["inline"] + tally["invalid"] + tally["stale"]
print(f"{tally['decided']} decided, {tally['open']} open, {tally['expired']} expired, "
      f"{tally['inline']} inline, {tally['invalid']} invalid, {tally['stale']} stale")
if fails:
    print("FAIL findings without a live, recorded decision")
    sys.exit(1)
print("OK every finding is fixed or has a recorded decision")
