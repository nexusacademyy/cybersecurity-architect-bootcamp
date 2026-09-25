#!/usr/bin/env python3
"""threat-models/dfd.py - writes the Shipment API data-flow diagram into the Threat Dragon model.
Source of truth is model/workspace.dsl: every flow NAME must be a relationship there (checks/threats.py).
Threats recorded in Threat Dragon are kept: cell ids are stable, so a re-run never drops them."""
import json, sys, uuid
MODEL = "threat-models/shipment-api.json"
# element: (kind, name, x, y) - kind is Threat Dragon's own shape
ELEMENTS = [
    ("actor",   "Business Customer", 0, 10),
    ("process", "Customer Portal", 225, 130),
    ("process", "Shipment API", 395, 130),
    ("process", "Dispatch Service", 740, 45),
    ("store",   "Event Queue", 650, 235),
]
ZONES = [("Internet-facing zone", 180, 40, 350, 260), ("Internal zone", 610, 20, 280, 300)]
# flow: (from, to, name, protocol, encrypted, public network)
FLOWS = [
    ("Business Customer", "Customer Portal", "Books and tracks shipments", "HTTPS", True, True),
    ("Customer Portal", "Shipment API", "Calls", "HTTPS", True, False),
    ("Shipment API", "Event Queue", "Publishes booking events", "AMQP", True, False),
    ("Shipment API", "Dispatch Service", "Reads tracking status", "HTTPS", True, False),
]
TYPES = {"actor": "tm.Actor", "process": "tm.Process", "store": "tm.Store"}
SIZE = {"actor": (130, 60), "process": (95, 95), "store": (140, 60)}
PORTS = {"groups": {g: {"position": g, "attrs": {"circle": {"r": 4, "magnet": True, "stroke": "#5F95FF",
         "strokeWidth": 1, "fill": "#fff", "style": {"visibility": "hidden"}}}} for g in ("top", "right", "bottom", "left")},
         "items": [{"group": g} for g in ("top", "right", "bottom", "left")]}


def cid(name):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, "kestrel/" + name))


def build(old):
    keep = {c["id"]: c["data"].get("threats", []) for c in old}
    cells = []
    for name, x, y, w, h in ZONES:
        cells.append({"shape": "trust-boundary-box", "id": cid(name), "zIndex": -1, "position": {"x": x, "y": y},
                      "size": {"width": w, "height": h}, "attrs": {"label": {"text": name}},
                      "data": {"type": "tm.BoundaryBox", "name": name, "description": "", "isTrustBoundary": True,
                               "hasOpenThreats": False}})
    for kind, name, x, y in ELEMENTS:
        w, h = SIZE[kind]
        body = {"topLine": {"stroke": "#333333"}, "bottomLine": {"stroke": "#333333"}} if kind == "store" else \
               {"body": {"stroke": "#333333", "strokeWidth": 1.5}}
        cells.append({"shape": kind, "id": cid(name), "zIndex": 1, "position": {"x": x, "y": y},
                      "size": {"width": w, "height": h}, "attrs": {"text": {"text": name}, **body}, "ports": PORTS,
                      "data": {"type": TYPES[kind], "name": name, "description": "", "outOfScope": False,
                               "reasonOutOfScope": "", "isTrustBoundary": False, "threats": keep.get(cid(name), []),
                               "hasOpenThreats": False}})
    for a, b, name, proto, enc, pub in FLOWS:
        i = cid(a + "->" + b)
        cells.append({"shape": "flow", "id": i, "zIndex": 2, "connector": "smooth",
                      "attrs": {"line": {"stroke": "#333333", "strokeWidth": 1.5, "targetMarker": {"name": "block"}}},
                      "labels": [{"markup": [{"tagName": "ellipse", "selector": "labelBody"}, {"tagName": "text", "selector": "labelText"}],
                                  "attrs": {"labelText": {"text": name, "textAnchor": "middle", "textVerticalAnchor": "middle"},
                                            "labelBody": {"ref": "labelText", "refRx": "50%", "refRy": "60%", "fill": "#fff", "strokeWidth": 0}},
                                  "position": 0.5}],
                      "source": {"cell": cid(a)}, "target": {"cell": cid(b)},
                      "data": {"type": "tm.Flow", "name": name, "description": "", "outOfScope": False,
                               "reasonOutOfScope": "", "isTrustBoundary": False, "isBidirectional": False,
                               "isEncrypted": enc, "isPublicNetwork": pub, "protocol": proto,
                               "threats": keep.get(i, []), "hasOpenThreats": False}})
    return cells


if __name__ == "__main__":
    m = json.load(open(MODEL))
    d = m["detail"]["diagrams"][0]
    d["cells"] = build(d["cells"])
    json.dump(m, open(MODEL, "w"), indent=2)
    print(f"{MODEL}: {len(ELEMENTS)} elements, {len(ZONES)} trust boundaries, {len(FLOWS)} flows")
