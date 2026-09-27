#!/usr/bin/env python3
"""checks/dbcreds.py - asks the LIVE secrets bench whether the Shipment API's database access
is dynamic: a fresh, read-only, short-lived credential per request, revocable, and a setup
password nobody knows any more."""
import json, subprocess, sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent


def bao(who, *a):
    r = subprocess.run(["sh", str(R / "secrets/bao.sh"), who, *a], capture_output=True, text=True)
    return r.returncode, r.stdout


def creds():
    return json.loads(bao("shipment-api", "read", "-format=json", "database/creds/shipment-reader")[1])


def sql(user, pw, q):
    r = subprocess.run(["docker", "exec", "-e", f"MYSQL_PWD={pw}", "sa-bao-db", "mariadb", "-h", "sa-bao-db", "-u", user,
                        "shipments", "-N", "-e", q], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def ttl(field):
    role = json.loads(bao("admin", "read", "-format=json", "database/roles/shipment-reader")[1])["data"]
    return role[field]


def revoked_user_gone():
    c = creds()
    bao("admin", "lease", "revoke", c["lease_id"])
    return "Access denied" in sql(c["data"]["username"], c["data"]["password"], "select 1")[1]


def read_only():
    c = creds()["data"]
    u, p = c["username"], c["password"]
    return sql(u, p, "select count(*) from shipment")[0] == 0 and "denied" in sql(u, p, "delete from shipment")[1]


checks = [
    ("D01", "every request gets a different database user", lambda: creds()["data"]["username"] != creds()["data"]["username"]),
    ("D02", "the credential reads shipments and cannot change them", read_only),
    ("D03", "a credential lives one hour at most", lambda: 0 < ttl("max_ttl") <= 3600),
    ("D04", "revoking a lease removes its database user", revoked_user_gone),
    ("D05", "the setup password no longer opens the database",
     lambda: "Access denied" in sql("bao-admin", (R / "secrets/.bench/db-setup").read_text().strip(), "select 1")[1]),
]
bad = 0
for cid, what, fn in checks:
    try:
        ok = fn()
    except Exception:
        ok = False
    bad += not ok
    print(f"{'PASS' if ok else 'FAIL'}  {cid}  {what}")
print(f"dbcreds: {len(checks)} checks, failing {bad}")
sys.exit(1 if bad else 0)
