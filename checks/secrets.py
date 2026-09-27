#!/usr/bin/env python3
"""checks/secrets.py - asks the LIVE secrets bench (secrets/bench.sh up + apply.sh) whether
the design holds: each service reads only its own secrets, values never reach git, and every
read is audited without the value in clear."""
import subprocess, sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent


def bao(who, *a):
    r = subprocess.run(["sh", str(R / "secrets/bao.sh"), who, *a], capture_output=True, text=True)
    return r.returncode, r.stdout.strip() + r.stderr


def value(svc):
    return bao("admin", "kv", "get", "-field=password", f"secret/{svc}/db")[1].strip()


def in_repo(v):
    r = subprocess.run(["git", "grep", "-l", "--untracked", "-F", v], cwd=R, capture_output=True, text=True)
    return bool(v) and r.returncode == 0


def audit():
    r = subprocess.run(["docker", "exec", "sa-bao", "cat", "/openbao/logs/audit.log"], capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""


checks = [
    ("S01", "shipment-api reads its own secret", lambda: bao("shipment-api", "kv", "get", "secret/shipment-api/db")[0] == 0),
    ("S02", "shipment-api cannot read dispatch's secret",
     lambda: "permission denied" in bao("shipment-api", "kv", "get", "secret/dispatch/db")[1]),
    ("S03", "shipment-api cannot change its own secret",
     lambda: "permission denied" in bao("shipment-api", "kv", "patch", "secret/shipment-api/db", "password=x")[1]),
    ("S04", "no secret value from the bench is in the repository",
     lambda: not any(in_repo(value(s)) for s in ("shipment-api", "dispatch"))),
    ("S05", "an audit device is enabled", lambda: "file/" in bao("admin", "audit", "list")[1]),
    ("S06", "reads are audited, values never in clear",
     lambda: "secret/data/shipment-api/db" in audit() and not any(value(s) in audit() for s in ("shipment-api", "dispatch"))),
]
bad = 0
for cid, what, fn in checks:
    try:
        ok = fn()
    except Exception:
        ok = False
    bad += not ok
    print(f"{'PASS' if ok else 'FAIL'}  {cid}  {what}")
print(f"secrets: {len(checks)} checks, failing {bad}")
sys.exit(1 if bad else 0)
