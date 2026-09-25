#!/usr/bin/env python3
"""deployment.py - a zone must exist outside the diagram. Every container is
deployed into a node of ITS OWN zone, and every node's network is real:
it exists on this bench, and the internal zone's network has no route out.
OPEN = a call to an outside system from that network: a decision still owed."""
import json, shutil, subprocess, sys
subprocess.run(["toolchain/structurizr.sh", "export", "-w", "model/workspace.dsl",
                "-f", "json", "-o", ".sa-out"], check=True, capture_output=True)
ws = json.load(open(".sa-out/workspace.json"))
shutil.rmtree(".sa-out")
model = ws["model"]
els = {c["id"]: c for s in model["softwareSystems"] for c in s.get("containers", [])}
bad = total = 0
def say(ok, msg):
    global bad, total
    total += 1
    bad += not ok
    print(f"{'OK  ' if ok else 'FAIL'}  {msg}")
placed = {}
def walk(node, zone, net):
    zone = node.get("properties", {}).get("zone", zone)
    net = node.get("properties", {}).get("network", net)
    for i in node.get("containerInstances", []):
        c = els[i["containerId"]]
        placed[c["name"]] = (node["name"], zone, net)
    for child in node.get("children", []):
        walk(child, zone, net)
for top in model.get("deploymentNodes", []):
    walk(top, None, None)
for c in els.values():
    if c["name"] not in placed:
        say(False, f"{c['name']}: not deployed anywhere")
        continue
    node, zone, net = placed[c["name"]]
    say(zone == c.get("group"), f"{c['name']}: design zone {c.get('group')}, runs in {node}")
nets = sorted({(n, z) for _, z, n in placed.values() if n})
for net, zone in nets:
    r = subprocess.run(["docker", "network", "inspect", "-f", "{{.Internal}}", net],
                       capture_output=True, text=True)
    if r.returncode:
        say(False, f"network {net}: does not exist - {zone} is only a drawing")
    else:
        internal = r.stdout.strip() == "true"
        say(internal == (zone == "Internal zone"), f"network {net}: exists, internal={internal}")
systems = {s["id"]: s["name"] for s in model["softwareSystems"]}
opened = 0
for c in els.values():
    for r in c.get("relationships", []):
        if r["destinationId"] in systems and "linkedRelationshipId" not in r \
                and placed.get(c["name"], (0, 0, 0))[1] == "Internal zone":
            opened += 1
            print(f"OPEN  {c['name']} -> {systems[r['destinationId']]}: no route out")
print(f"{'OK  ' if not bad else 'FAIL'}  checks: {total}   failing: {bad}   open: {opened}")
sys.exit(1 if bad else 0)
