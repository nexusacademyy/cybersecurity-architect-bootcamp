#!/usr/bin/env python3
"""boundaries.py - a relationship whose ends sit in different zones crosses a
trust boundary. It must be TAGGED so, and say how the caller is authenticated.
A zone is an element's group; anything with no group is 'outside'."""
import json, shutil, subprocess, sys
subprocess.run(["toolchain/structurizr.sh", "export", "-w", "model/workspace.dsl",
                "-f", "json", "-o", ".sa-out"], check=True, capture_output=True)
ws = json.load(open(".sa-out/workspace.json"))
shutil.rmtree(".sa-out")
els = {}
def walk(e):
    els[e["id"]] = e
    for c in e.get("containers", []):
        walk(c)
for e in ws["model"].get("people", []) + ws["model"].get("softwareSystems", []):
    walk(e)
zone = lambda e: e.get("group", "outside")
n = bad = 0
for e in els.values():
    for r in e.get("relationships", []):
        if "linkedRelationshipId" in r:      # implied by Structurizr, not written by us
            continue
        s, d = els[r["sourceId"]], els[r["destinationId"]]
        if zone(s) == zone(d):
            continue
        n += 1
        tagged = "Crosses trust boundary" in r.get("tags", "")
        authn = r.get("properties", {}).get("authn")
        ok = tagged and authn
        bad += not ok
        why = authn if ok else ("UNTAGGED" if not tagged else "NO AUTHN")
        print(f"{'OK  ' if ok else 'FAIL'}  {s['name']} -> {d['name']}: {why}")
print(f"{'OK  ' if not bad else 'FAIL'}  crossings: {n}   failing: {bad}")
sys.exit(1 if bad else 0)
