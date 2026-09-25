#!/bin/sh
# decisions.sh - the PDP's decision log, one line per decision, then a count.
# Reads OPA's console decision log from the sa-pdp container.
docker logs sa-pdp 2>&1 | grep '"msg":"Decision Log"' | python3 -c '
import json, sys
rows = [json.loads(line) for line in sys.stdin]
allowed = 0
for r in rows:
    h, res = r["input"]["attributes"]["request"]["http"], r["result"]
    allowed += res["allowed"]
    code = 200 if res["allowed"] else res["http_status"]
    why = "" if res["allowed"] else res["body"].strip().replace("denied: ", "")
    sub = r["input"].get("subject", "?")
    print(r["decision_id"][:8], h["method"].ljust(4), h["path"].ljust(18),
          ("sub=" + sub).ljust(12), code, why)
print(len(rows), "decisions:", allowed, "allowed,", len(rows) - allowed, "denied")
'
