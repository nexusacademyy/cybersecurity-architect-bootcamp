#!/usr/bin/env python3
"""identity.py - the LIVE bench realm against Kestrel's sign-in rules.
Reads what Keycloak is actually running, not realm.json, so a hand edit in the admin
console fails here too. RFC 9700 = Best Current Practice for OAuth 2.0 Security."""
import json, subprocess, sys

LEVEL = 1  # 1 = client basics, 2 = + token contents, 3 = + step-up


def kc(path):
    r = subprocess.run(["docker", "exec", "sa-idp", "/opt/keycloak/bin/kcadm.sh", "get", path, "-r", "kestrel"],
                       capture_output=True, text=True)
    if r.returncode:
        sys.exit(f"FAIL  cannot read {path} from sa-idp: {r.stderr.strip()[:80]}")
    return json.loads(r.stdout)


realm = kc("realms/kestrel")
portal = next(c for c in kc("clients") if c["clientId"] == "customer-portal")
attrs = portal.get("attributes", {})
rules = [
    ("I01", "public client must use PKCE S256          (RFC 9700 2.1.1)",
     attrs.get("pkce.code.challenge.method") == "S256"),
    ("I02", "redirect URIs match exactly, no wildcard  (RFC 9700 2.1)",
     not any("*" in u for u in portal["redirectUris"])),
    ("I03", "no implicit grant                         (RFC 9700 2.1.2)", not portal["implicitFlowEnabled"]),
    ("I04", "no password grant                         (RFC 9700 2.4)", not portal["directAccessGrantsEnabled"]),
    ("I05", "failed sign-ins are throttled             (Kestrel rule)", realm["bruteForceProtected"]),
    ("I06", "TLS required outside this machine         (Kestrel rule)", realm["sslRequired"] in ("external", "all")),
]
if LEVEL >= 2:
    mappers = portal.get("protocolMappers", [])
    org = next((a for a in kc("users/profile")["attributes"] if a["name"] == "org"), {})
    rules += [
        ("I07", "access token audience is shipment-api     (RFC 9700 2.3)",
         any(m["config"].get("included.custom.audience") == "shipment-api" for m in mappers)),
        ("I08", "token carries no profile, email or roles  (RFC 9700 2.3)",
         not portal["fullScopeAllowed"] and set(portal["defaultClientScopes"]) <= {"basic", "acr"}),
        ("I09", "org claim exists, only admins may write it (A4)",
         any(m["config"].get("claim.name") == "org" for m in mappers)
         and org.get("permissions", {}).get("edit") == ["admin"]),
    ]
if LEVEL >= 3:
    loa = json.loads(realm.get("attributes", {}).get("acr.loa.map", "{}"))
    execs = kc(f"authentication/flows/{realm['browserFlow']}/executions")
    cfgs = [kc(f"authentication/config/{e['authenticationConfig']}")["config"]
            for e in execs if e.get("authenticationConfig")]
    gold = next((c for c in cfgs if c.get("loa-condition-level") == "2"), {})
    rules += [
        ("I10", "acr gold = password + one-time code, 300 s (Kestrel rule)",
         loa.get("gold") == 2 and any(e["displayName"] == "OTP Form" for e in execs)
         and 0 < int(gold.get("loa-max-age", "0")) <= 300),
    ]
bad = [r for r in rules if not r[2]]
for rid, text, ok in rules:
    print(f"{'PASS' if ok else 'FAIL'}  {rid}  {text}")
print(f"{'OK  ' if not bad else 'FAIL'}  rules: {len(rules)}   failing: {len(bad)}")
sys.exit(1 if bad else 0)
