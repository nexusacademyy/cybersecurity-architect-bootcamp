#!/usr/bin/env python3
"""ai/decision.py [decision_id|last] - one record from OPA's own decision log, short."""
import json, subprocess, sys
opa = subprocess.run(["docker", "logs", "sa-ai-opa"], capture_output=True, text=True)
recs = [json.loads(l) for l in (opa.stdout + opa.stderr).splitlines()
        if l.startswith("{") and '"Decision Log"' in l]
want = sys.argv[1] if len(sys.argv) > 1 else "last"
d = recs[-1] if want == "last" else [r for r in recs if r["decision_id"].startswith(want)][0]
for k in ("decision_id", "path", "timestamp"):
    print(f"{k:<12} {d[k]}")
print(f"{'input':<12} {json.dumps(d['input'])}"[:96])
print(f"{'result':<12} {json.dumps(d['result'])}")
print(f"{'erased':<12} {d.get('erased', [])}")
