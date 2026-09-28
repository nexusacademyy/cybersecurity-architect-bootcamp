#!/usr/bin/env python3
"""Prints one gateway reply short: status, account, answer or tool calls with their decisions."""
import json, sys, textwrap
body, code = sys.stdin.read().rsplit("\n", 1)
r = json.loads(body)
print(f"HTTP {code}   " + (f"account {r['account']}" if "account" in r else r.get("error", "")))
for c in r.get("tool_calls") or []:
    a = " ".join(f"{k}={v}" for k, v in c["args"].items())
    print(f"  tool  {c['tool']}  {a}"[:96])
    print(f"  opa   {'ALLOW' if c['allow'] else 'DENY '}  {c['reason']}")
    print(f"  ran   {'yes: ' + c['result'] if c['ran'] else 'no'}")
if r.get("answer"):
    for l in textwrap.wrap(r["answer"].replace("\n", " "), 88)[:3]:
        print("  " + l)
