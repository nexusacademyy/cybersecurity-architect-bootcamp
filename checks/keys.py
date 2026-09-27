#!/usr/bin/env python3
"""checks/keys.py - asks the LIVE secrets bench who holds which power over the shipment-pii key.
The application uses the key by name; the custodian manages it; nobody can take it out."""
import json, subprocess, sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent


def bao(who, *a):
    r = subprocess.run(["sh", str(R / "secrets/bao.sh"), who, *a], capture_output=True, text=True)
    return r.returncode, r.stdout.strip() + r.stderr


def key():
    return json.loads(bao("admin", "read", "-format=json", "transit/keys/shipment-pii")[1].split("\n{")[0])["data"]


def roundtrip():
    rc, c = bao("pii-app", "write", "-field=ciphertext", "transit/encrypt/shipment-pii", "plaintext=a2VzdHJlbA==")
    return rc == 0 and bao("pii-app", "write", "-field=plaintext", "transit/decrypt/shipment-pii", f"ciphertext={c}")[1].strip() == "a2VzdHJlbA=="


DENIED = "permission denied"
checks = [
    ("K01", "pii-app encrypts and decrypts by key name", roundtrip),
    ("K02", "pii-app cannot read, rotate or export the key",
     lambda: all(DENIED in bao("pii-app", *a)[1] for a in (("read", "transit/keys/shipment-pii"),
         ("write", "-f", "transit/keys/shipment-pii/rotate"), ("read", "transit/export/encryption-key/shipment-pii")))),
    ("K03", "key-custodian cannot decrypt data",
     lambda: DENIED in bao("key-custodian", "write", "transit/decrypt/shipment-pii", "ciphertext=vault:v1:x")[1]),
    ("K04", "the key is not exportable and cannot be deleted",
     lambda: not key()["exportable"] and not key()["deletion_allowed"]),
    ("K05", "the key rotates on a schedule", lambda: key()["auto_rotate_period"] > 0),
]
bad = 0
for cid, what, fn in checks:
    try:
        ok = fn()
    except Exception:
        ok = False
    bad += not ok
    print(f"{'PASS' if ok else 'FAIL'}  {cid}  {what}")
print(f"keys: {len(checks)} checks, failing {bad}")
sys.exit(1 if bad else 0)
