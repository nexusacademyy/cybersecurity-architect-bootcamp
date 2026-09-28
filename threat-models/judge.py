#!/usr/bin/env python3
"""threat-models/judge.py - the capstone's judgements, written into the Threat Dragon model by flow name.
Fictional Kestrel Freight. One STRIDE threat per line of thinking, each with the control that answers it.
Re-running replaces a judgement with the same title; it never adds a duplicate."""
import json, uuid
MODEL = "threat-models/shipment-api.json"
J = [  # (flow, STRIDE type, title, status, severity, mitigation)
    ("Calls", "Information disclosure", "Access tokens readable by page scripts", "Mitigated", "High",
     "ADR-0038: tokens stay in the BFF; the browser holds only a session cookie."),
    ("Forwards checked calls", "Spoofing", "Calls reach the Shipment API around the gateway", "Mitigated", "High",
     "ADR-0020: the API answers only the gateway; client identity headers removed first."),
    ("Asks the support assistant", "Information disclosure", "Assistant shows others' shipments",
     "Open", "High", "C11 C12 C13 proven on the bench only. Risk R09 stays open until they run here."),
    ("Reads the caller's shipment status", "Elevation of privilege", "The model chooses whose shipment is read",
     "Mitigated", "High", "ADR-0034: Tool Policy decides every call, default deny; account from the session."),
    ("Consumes events", "Tampering", "Another reader alters events before dispatch reads them", "Mitigated",
     "High", "C03 mutual TLS: only named services connect to the queue."),
    ("Consumes events", "Denial of service", "Dispatch falls behind the queue", "Mitigated", "Medium",
     "C08: events wait in the queue and none are lost. Stale tracking stays with R01."),
]
m = json.load(open(MODEL))
flows = {c["data"]["name"]: c for c in m["detail"]["diagrams"][0]["cells"] if c["shape"] == "flow"}
for flow, typ, title, status, sev, mit in J:
    ts = flows[flow]["data"].setdefault("threats", [])
    ts[:] = [t for t in ts if t["title"] != title]
    ts.append({"id": str(uuid.uuid5(uuid.NAMESPACE_URL, "kestrel/threat/" + title)), "title": title,
               "status": status, "severity": sev, "type": typ, "description": f"Capstone judgement on '{flow}'.",
               "mitigation": mit, "modelType": "STRIDE", "new": False, "number": 0, "score": ""})
    flows[flow]["data"]["hasOpenThreats"] = any(t["status"] == "Open" for t in ts)
json.dump(m, open(MODEL, "w"), indent=2)
print(f"{MODEL}: {len(J)} judgements on {len({j[0] for j in J})} flows")
