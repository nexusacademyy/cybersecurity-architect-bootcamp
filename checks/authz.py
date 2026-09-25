#!/usr/bin/env python3
"""authz.py - Kestrel's shipment access model: valid, tested, and the one the bench runs.
The tests need no server. A03 asks the LIVE store which model it answers with, so a model
written by hand on the server fails here even when the file and its tests are fine."""
import json, re, subprocess, sys

def fga(*args):
    return subprocess.run(["sh", "authz/fga.sh", *args], capture_output=True, text=True)

def norm(text):
    return [l.strip() for l in text.splitlines() if l.strip() and not l.strip().startswith("#")]

v = fga("model", "validate", "--file", "model.fga")
t = fga("model", "test", "--tests", "model.fga.yaml")
checks = re.search(r"Checks (\d+)/(\d+) passing", t.stdout + t.stderr)
live = fga("model", "get", "--format", "fga")
rules = [
    ("A01", "model.fga is a valid model                 (OpenFGA)",
     v.returncode == 0 and json.loads(v.stdout or "{}").get("is_valid") is True),
    ("A02", f"{'tests pass: ' + checks.group(1) + ' of ' + checks.group(2) + ' checks' if checks else 'tests did not run':<42} (Kestrel rules)",
     t.returncode == 0 and checks is not None),
    ("A03", "the bench store runs model.fga, nothing else (drift)",
     live.returncode == 0 and sorted(norm(live.stdout)) == sorted(norm(open("authz/model.fga").read()))),
]
bad = [r for r in rules if not r[2]]
for rid, text, ok in rules:
    print(f"{'PASS' if ok else 'FAIL'}  {rid}  {text}")
print(f"{'OK  ' if not bad else 'FAIL'}  rules: {len(rules)}   failing: {len(bad)}")
sys.exit(1 if bad else 0)
