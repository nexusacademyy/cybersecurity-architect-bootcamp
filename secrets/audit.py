#!/usr/bin/env python3
"""secrets/audit.py [who] - who asked for which secret, and the answer. Reads sa-bao's audit log."""
import json, subprocess, sys

log = subprocess.run(["docker", "exec", "sa-bao", "cat", "/openbao/logs/audit.log"],
                     capture_output=True, text=True).stdout
for line in log.splitlines():
    e = json.loads(line)
    path = e.get("request", {}).get("path", "")
    if e.get("type") != "response" or not path.startswith(("secret/", "transit/", "database/")):
        continue
    a = e.get("auth", {})
    who = "admin (root, bench)" if "root" in a.get("policies", []) else a.get("display_name", "?")
    if sys.argv[1:] and not who.endswith(sys.argv[1]):
        continue
    op = e["request"]["operation"]
    print(f"{who:<22} {op:<7} {path:<34} {'DENIED' if e.get('error') else 'ok'}")
