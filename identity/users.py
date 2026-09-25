#!/usr/bin/env python3
"""users.py - the bench users, as a Keycloak import. Each one gets a password and a
one-time-code secret, made ONCE and kept in .bench/users.json (never committed).
OTP = False: the one-time-code authenticator is not registered with Keycloak yet."""
import base64, json, os
from pathlib import Path

OTP = False

# ana.acme: a FICTIONAL customer at the fictional acme-tools
USERS = {"ana.acme": {"firstName": "Ana", "lastName": "Acme", "org": "acme-tools"}}
bench = Path(__file__).resolve().parent / ".bench"
bench.mkdir(exist_ok=True)
f = bench / "users.json"
secrets = json.loads(f.read_text()) if f.exists() else {}
for u in USERS:
    secrets.setdefault(u, {"password": base64.urlsafe_b64encode(os.urandom(15)).decode(),
                           "otp": base64.b32encode(os.urandom(20)).decode()})
f.write_text(json.dumps(secrets))
totp = json.dumps({"subType": "totp", "digits": 6, "counter": 0, "period": 30, "algorithm": "HmacSHA1"})
print(json.dumps({"ifResourceExists": "OVERWRITE", "users": [
    {"username": u, "enabled": True, "firstName": p["firstName"], "lastName": p["lastName"],
     "email": f"{u}@example.invalid", "emailVerified": True, "attributes": {"org": [p["org"]]},
     "credentials": [{"type": "password", "value": secrets[u]["password"], "temporary": False}]
     + ([{"type": "otp", "userLabel": "bench authenticator", "credentialData": totp,
          "secretData": json.dumps({"value": secrets[u]["otp"]})}] if OTP else [])}
    for u, p in USERS.items()]}))
