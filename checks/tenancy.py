#!/usr/bin/env python3
"""tenancy.py - asks the API server what each tenant's service accounts may do, in every tenant
namespace. A tenant's deployer may deploy in its own namespace and nowhere else; no tenant account
may read secrets or bind roles; no cluster-wide binding may name a tenant's account."""
import json, subprocess, sys

N, T = "sa-k8s-control-plane", "kestrel.example/tenant"
ASK = [("deploy", "create", "deployments.apps"), ("secrets", "get", "secrets"),
       ("bind", "create", "rolebindings.rbac.authorization.k8s.io")]


def k(*a):
    return subprocess.run(["docker", "exec", N, "kubectl", *a], capture_output=True, text=True).stdout


ns = json.loads(k("get", "ns", "-l", T, "-o", "json"))["items"]
ten = sorted(n["metadata"]["name"] for n in ns)
who = [(t, a) for t in ten for a in ("deployer", "default")]
cells = [(t, a, n, v, r) for t, a in who for n in ten for _, v, r in ASK]
script = "; ".join(f"kubectl auth can-i {v} {r} -n {n} --as=system:serviceaccount:{t}:{a}"
                   for t, a, n, v, r in cells)
ans = iter(subprocess.run(["docker", "exec", N, "sh", "-c", script], capture_output=True,
                          text=True).stdout.split())
fail = 0
print(f"{'account':22}{'namespace':12}{'deploy':8}{'secrets':9}{'bind':6}")
for t, a in who:
    for n in ten:
        got = [next(ans) for _ in ASK]
        want = ["yes" if (a == "deployer" and n == t) else "no", "no", "no"]
        bad = got != want
        fail += bad
        print(f"{t + ':' + a:22}{n:12}{got[0]:8}{got[1]:9}{got[2]:6}{'FAIL' if bad else 'ok'}")
for b in json.loads(k("get", "clusterrolebindings", "-o", "json"))["items"]:
    for s in b.get("subjects") or []:
        if s.get("namespace") in ten:
            fail += 1
            print(f"FAIL  clusterrolebinding {b['metadata']['name']} names {s['namespace']}:{s['name']}")
print(f"{'FAIL' if fail else 'OK':5} tenancy: tenants {len(ten)}  answers {len(cells)}  failing {fail}")
sys.exit(1 if fail else 0)
