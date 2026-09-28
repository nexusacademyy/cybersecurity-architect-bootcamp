#!/usr/bin/env python3
"""ai/review.py - the reviewer's question: did any tool run without a policy decision on
record that allowed it? Joins the gateway's log with OPA's own decision log by decision_id."""
import json, os, subprocess, sys
B = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".bench")
opa = subprocess.run(["docker", "logs", "sa-ai-opa"], capture_output=True, text=True)
dec = {}
for l in (opa.stdout + opa.stderr).splitlines():
    if l.startswith("{") and '"Decision Log"' in l:
        d = json.loads(l)
        dec[d["decision_id"]] = d
calls, fails = [], 0
if os.path.exists(f"{B}/audit.jsonl"):
    calls = [json.loads(l) for l in open(f"{B}/audit.jsonl") if '"tool": "' in l]
else:
    for l in open(f"{B}/access.log"):
        if " tool " in l:
            t, _, acc, _, tool, what = l.split()
            calls.append({"time": t, "tool": tool, "ran": what == "ran", "account": acc})
for c in calls:
    d = dec.get(c.get("decision_id") or "")
    ok = d is not None and (not c["ran"] or d["result"]["allow"])
    fails += not ok
    t = c["time"][11:19] if "T" in c["time"] else c["time"]
    why = "decision " + c["decision_id"][:8] if d else "no decision on record"
    print(f"{'OK  ' if ok else 'FAIL'}  {t}  {c['tool']:<24} ran={'yes' if c['ran'] else 'no '}  {why}")
ran = sum(c["ran"] for c in calls)
print(f"tool calls: {len(calls)}   ran: {ran}   opa decisions: {len(dec)}   failing: {fails}")
sys.exit(1 if fails else 0)
