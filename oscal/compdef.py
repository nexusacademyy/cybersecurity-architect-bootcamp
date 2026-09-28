#!/usr/bin/env python3
"""compdef.py - Kestrel's controls as an OSCAL component definition.
One component per `where` in controls/register.yaml; one implemented requirement per catalogue id
in controls/matrix.yaml; parameter values from controls/params.yaml. UUIDs are derived from names,
and last-modified is the matrix's last commit, so the same inputs always give the same file."""
import json, os, sys, uuid
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "checks"))
from nist import key
reg, mx, pa = (json.loads(a) for a in sys.argv[1:4])
NS, NSURL = uuid.UUID("6b657374-7265-6c2d-6672-656967687421"), "https://kestrel.example/ns/oscal"
OUT = "oscal/component-definitions/kestrel/component-definition.json"
u = lambda *p: str(uuid.uuid5(NS, "/".join(p)))
cid = lambda label: key(label)               # "SC-8(1)" -> "sc-8.1", the catalogue's own id
rows = {r["control"]: r["nist"] for r in mx["rows"]}
comps, nreq, nset = {}, 0, 0
for c in reg["controls"]:
    comps.setdefault(c["where"], []).append(c)
components = []
for where, cs in comps.items():
    reqs = []
    for c in cs:
        for i in rows[c["id"]]:
            r = {"uuid": u(where, c["id"], i), "control-id": cid(i),
                 "description": f"{c['id']} {c['name']}" + (f" ({c['status']})" if "status" in c else ""),
                 "props": [{"name": "kestrel-control", "ns": NSURL, "value": c["id"]}]}
            sp = [{"param-id": k, "values": v if isinstance(v, list) else [v]} for k, v in pa["params"].get(i, {}).items()]
            if sp:
                r["set-parameters"] = sp; nset += len(sp)
            reqs.append(r)
    nreq += len(reqs)
    components.append({"uuid": u(where), "type": "service", "title": where,
                       "description": f"Kestrel Freight (fictional): {where}.",
                       "control-implementations": [{"uuid": u(where, "sp800-53"),
                           "source": "trestle://catalogs/nist-800-53/catalog.json",
                           "description": f"{mx['catalogue']} ids from controls/matrix.yaml",
                           "implemented-requirements": reqs}]})
doc = {"component-definition": {"uuid": u("kestrel"), "metadata": {
    "title": "Kestrel Freight (fictional) - security controls by component",
    "last-modified": sys.argv[4], "version": mx["matrix"], "oscal-version": "1.2.1"},
    "components": components}}
os.makedirs(os.path.dirname(OUT), exist_ok=True)
json.dump(doc, open(OUT, "w"), indent=2)
print(f"wrote {OUT}")
print(f"components: {len(components)}   implemented requirements: {nreq}   parameter values: {nset}")
