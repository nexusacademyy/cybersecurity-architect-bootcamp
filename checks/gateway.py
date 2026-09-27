#!/usr/bin/env python3
"""checks/gateway.py - asks the LIVE gateway bench (gateway/bench.sh up) whether the
API standard holds at the edge. Every line is a real request through 127.0.0.1:9580."""
import json, subprocess, sys, urllib.request, urllib.error
from pathlib import Path

R = Path(__file__).resolve().parent.parent
GW = "http://127.0.0.1:9580"


def token(kind):
    subprocess.run(["python3", str(R / "identity/login.py"), "ana.acme"], capture_output=True, check=True)
    return (R / "identity/.bench" / ("last-token.jwt" if kind == "access" else "last-id-token.jwt")).read_text()


def ask(path, tok=None, headers=None, data=None):
    h = dict(headers or {})
    if tok:
        h["authorization"] = "Bearer " + tok
    req = urllib.request.Request(GW + path, data=data, headers=h, method="POST" if data else "GET")
    try:
        with urllib.request.urlopen(req) as r:
            return r.status, r.read().decode()
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()


def test_key():
    subprocess.run(["sh", str(R / "policy/mint.sh"), "gw", "ana", "customer", "acme-tools"], capture_output=True)
    return (R / "policy/.bench/gw.jwt").read_text().strip()


checks = [
    ("G01", "no token -> refused 401", lambda: ask("/shipments/KF-1001")[0] == 401),
    ("G02", "ID token (wrong audience) -> refused 403", lambda: ask("/shipments/KF-1001", token("id"))[0] == 403),
    ("G03", "token from another issuer -> refused 401", lambda: ask("/shipments/KF-1001", test_key())[0] == 401),
    ("G04", "realm access token -> accepted, org from the token",
     lambda: (lambda r: r[0] == 200 and json.loads(r[1])["org"] == "acme-tools")(ask("/bookings", token("access")))),
    ("G05", "client-set x-kestrel-org never reaches the service",
     lambda: json.loads(ask("/health", headers={"x-kestrel-org": "birch-supplies"})[1])["org"] == "-"),
    ("G06", "only the gateway publishes a port",
     lambda: subprocess.run(["docker", "port", "sa-gw-api"], capture_output=True, text=True).stdout.strip() == ""),
    ("G07", "booking body over 8 KiB -> refused 413", lambda: ask("/bookings", token("access"), data=b"x" * 8193)[0] == 413),
    ("G08", "tracking burst of 7 -> limited 429",
     lambda: 429 in [ask("/shipments/KF-1001", t)[0] for t in [token("access")] for _ in range(7)]),
]
fail = 0
for cid, what, fn in checks:
    try:
        ok = fn()
    except Exception as e:  # a check that cannot run is a failing check
        ok = False
    fail += not ok
    print(f"{'OK  ' if ok else 'FAIL'}  {cid}  {what}")
print(f"gateway: {len(checks)} checks, failing {fail}")
sys.exit(1 if fail else 0)
