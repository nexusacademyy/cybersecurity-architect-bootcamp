#!/usr/bin/env python3
"""platform.py - what the sa-k8s design bench is, measured from the cluster, not remembered.
FAIL = the bench contradicts its design. OPEN = a control the design needs and the bench lacks."""
import json, re, subprocess, sys

N, T = "sa-k8s-control-plane", "kestrel.example/tenant"
res = {"OK": 0, "FAIL": 0, "OPEN": 0}


def k(*a):
    r = subprocess.run(["docker", "exec", N, "kubectl", *a], capture_output=True, text=True)
    return r.stdout


def say(kind, text):
    res[kind] += 1
    print(f"{kind:5} {text}")


pin = re.search(r"image: kindest/node:(v[\d.]+)", open("platform/kind/sa-k8s.yaml").read()).group(1)
nodes = json.loads(k("get", "nodes", "-o", "json"))["items"]
ready = [n for n in nodes if any(c["type"] == "Ready" and c["status"] == "True" for c in n["status"]["conditions"])]
ver = {n["status"]["nodeInfo"]["kubeletVersion"] for n in nodes}
say("OK" if ready and ver == {pin} else "FAIL", f"nodes ready: {len(ready)} of {len(nodes)}, version {','.join(ver)}, pinned {pin}")
port = subprocess.run(["docker", "port", N, "6443"], capture_output=True, text=True).stdout.split()
say("OK" if port and all(p.startswith("127.0.0.1:") for p in port) else "FAIL",
    "API server published on loopback only" if port and all(p.startswith("127.0.0.1:") for p in port)
    else f"API server published on {port}")
man = subprocess.run(["docker", "exec", N, "cat", "/etc/kubernetes/manifests/kube-apiserver.yaml"],
                     capture_output=True, text=True).stdout
mode = re.search(r"--authorization-mode=(\S+)", man)
say("OK" if mode and "RBAC" in mode.group(1).split(",") else "FAIL",
    f"authorization mode: {mode.group(1) if mode else 'not set'}")
ns = json.loads(k("get", "ns", "-o", "json"))["items"]
ten = sorted(n["metadata"]["name"] for n in ns if T in n["metadata"].get("labels", {}))
if not ten:
    say("OPEN", "tenant namespaces: 0 - no tenant has a namespace yet")
for n in ns:
    name, lab = n["metadata"]["name"], n["metadata"].get("labels", {})
    if name not in ten:
        continue
    lvl = lab.get("pod-security.kubernetes.io/enforce")
    if lvl == "restricted":
        say("OK", f"{name}: pod security enforce restricted")
    else:
        say("OPEN", f"{name}: pod security enforce {lvl or 'not set'}, target restricted")
    pols = json.loads(k("get", "networkpolicies", "-n", name, "-o", "json"))["items"]
    deny = [p for p in pols if p["spec"].get("podSelector") in ({}, None)
            and set(p["spec"].get("policyTypes", [])) == {"Ingress", "Egress"}
            and not p["spec"].get("ingress") and not p["spec"].get("egress")]
    if not pols:
        say("OPEN", f"{name}: no network policy - every pod can reach every pod")
    elif not deny:
        say("OPEN", f"{name}: {len(pols)} network policies but no default deny - unlisted flows allowed")
    else:
        say("OK", f"{name}: default deny in and out, {len(pols) - len(deny)} allow policies")
vp = json.loads(k("get", "validatingpolicies.policies.kyverno.io", "-o", "json") or '{"items": []}')["items"]
g = [p for p in vp if p["metadata"]["name"] == "disallow-privileged"]
if not g:
    say("OPEN", "no cluster-wide guardrail against privileged pods")
elif "Deny" not in g[0]["spec"].get("validationActions", []) or not g[0].get("status", {}).get("conditionStatus", {}).get("ready"):
    say("FAIL", "guardrail disallow-privileged is present but not denying")
else:
    hooks = k("get", "validatingwebhookconfigurations", "-o", "name")
    wired = "kyverno-resource-validating-webhook-cfg" in hooks
    say("OK" if wired else "FAIL", "guardrail disallow-privileged: Deny, webhook registered" if wired
        else "guardrail disallow-privileged: policy present, NO webhook sends pods to it")
print(f"{'FAIL' if res['FAIL'] else 'OK':5} platform: tenants {len(ten)}  failing {res['FAIL']}  open {res['OPEN']}")
sys.exit(1 if res["FAIL"] else 0)
