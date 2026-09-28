#!/usr/bin/env python3
"""checks/threats.py - is the Threat Dragon model a threat model yet?
FAIL: a diagram with no elements; an element or flow whose name is not in model/workspace.dsl;
      a flow crossing a trust boundary unencrypted; a threat with no mitigation.
OPEN: a boundary-crossing flow with no threat recorded; a threat whose status is Open."""
import glob, json, sys
DSL = open("model/workspace.dsl").read()
fail = opn = 0


def say(tag, msg):
    global fail, opn
    fail += tag == "FAIL"; opn += tag == "OPEN"
    print(f"{tag:5} {msg}")


def zone(c, boxes):
    p, s = c["position"], c["size"]
    for b in boxes:
        bp, bs = b["position"], b["size"]
        if bp["x"] <= p["x"] and p["x"] + s["width"] <= bp["x"] + bs["width"] and \
           bp["y"] <= p["y"] and p["y"] + s["height"] <= bp["y"] + bs["height"]:
            return b["data"]["name"]
    return "outside"


for f in sorted(glob.glob("threat-models/*.json")):
    m = json.load(open(f))
    print(f"model {f}: '{m['summary']['title']}' saved by Threat Dragon {m['version']}")
    for d in m["detail"]["diagrams"]:
        cells = d["cells"]
        boxes = [c for c in cells if c["shape"] == "trust-boundary-box"]
        nodes = {c["id"]: c for c in cells if c["shape"] in ("actor", "process", "store")}
        flows = [c for c in cells if c["shape"] == "flow"]
        print(f"diagram '{d['title']}' ({d['diagramType']}): {len(nodes)} elements, "
              f"{len(boxes)} trust boundaries, {len(flows)} flows")
        if not nodes:
            say("FAIL", "no elements - an empty diagram is not a threat model")
        for n in nodes.values():            # capstone: a retired container must leave the diagram too
            if f'"{n["data"]["name"]}"' not in DSL:
                say("FAIL", f"element '{n['data']['name']}' is not in model/workspace.dsl")
        threats = [(c["data"]["name"], t) for c in cells for t in c["data"].get("threats", [])]
        for fl in flows:
            name = fl["data"]["name"]
            za, zb = (zone(nodes[fl[e]["cell"]], boxes) for e in ("source", "target"))
            if f'"{name}"' not in DSL:
                say("FAIL", f"flow '{name}' is not a relationship in model/workspace.dsl")
            if za != zb:
                if not fl["data"].get("isEncrypted"):
                    say("FAIL", f"flow '{name}' crosses {za} -> {zb} unencrypted")
                if not fl["data"].get("threats"):
                    say("OPEN", f"flow '{name}' crosses {za} -> {zb}: no threat recorded")
        for where, t in threats:
            if not t.get("mitigation", "").strip():
                say("FAIL", f"threat '{t.get('title')}' on {where} has no mitigation")
            elif t.get("status") == "Open":
                say("OPEN", f"threat '{t.get('title')}' on {where} is Open ({t.get('type')})")
        print(f"threats: {len(threats)}   failing: {fail}   open: {opn}")
sys.exit(1 if fail else 0)
