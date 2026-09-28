#!/usr/bin/env python3
"""ai/switch.py off|on [who] - runs INSIDE sa-ai-gw (the only container that can reach the
policy engine). Sets data.switch.tools, reads it back, and logs the switch as its own event."""
import json, sys, time, urllib.request
OPA = "http://sa-ai-opa:8181/v1/data/switch"
state, who = sys.argv[1], (sys.argv[2:] or ["security-team"])[0]
req = urllib.request.Request(OPA, json.dumps({"tools": state}).encode(), method="PUT",
                             headers={"Content-Type": "application/json"})
urllib.request.urlopen(req, timeout=5)
now = json.load(urllib.request.urlopen(OPA, timeout=5))["result"]["tools"]
with open("/log/audit.jsonl", "a") as f:
    f.write(json.dumps({"time": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
                        "event": "tools switch", "state": now, "by": who}) + "\n")
print(f"tools switch: {now}  (read back from the policy engine, logged)")
