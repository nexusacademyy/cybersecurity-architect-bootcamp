#!/usr/bin/env python3
"""threat-models/tm.py - Kestrel Shipment API, threat model as code (OWASP pytm).
Fictional Kestrel Freight. Same elements, boundaries and flow names as the Threat Dragon model."""
from pytm import (TM, Actor, Assumption, Boundary, Classification, Data, Dataflow,
                  Datastore, Process)

tm = TM("Kestrel Shipment API")
tm.description = "Fictional Kestrel Freight. Booking and tracking API, Section 6 labs."
tm.isOrdered = True

internet = Boundary("Internet-facing zone")
internal = Boundary("Internal zone")

customer = Actor("Business Customer")
portal = Process("Customer Portal", inBoundary=internet)
api = Process("Shipment API", inBoundary=internet)
dispatch = Process("Dispatch Service", inBoundary=internal)
queue = Datastore("Event Queue", inBoundary=internal)

booking = Data("Booking", classification=Classification.RESTRICTED)

flows = [
    Dataflow(customer, portal, "Books and tracks shipments", protocol="HTTPS", data=booking),
    Dataflow(portal, api, "Calls", protocol="HTTPS", data=booking),
    Dataflow(api, queue, "Publishes booking events", protocol="AMQP", data=booking),
    Dataflow(api, dispatch, "Reads tracking status", protocol="HTTPS"),
    Dataflow(dispatch, queue, "Consumes events", protocol="AMQP"),
]
for f in flows:                      # TLS on every flow, as in the Threat Dragon model
    f.controls.isEncrypted = True

# --- controls we own (controls/register.yaml) ---
portal.controls.authenticatesSource = True          # C01 customer login, OpenID Connect
portal.controls.implementsAuthenticationScheme = True  # C01
for p in (dispatch, queue):                         # C03 mTLS identity on internal calls
    p.controls.authenticatesSource = True
for f in flows[2:]:                                 # C03 - both internal flows, both ends
    f.controls.authenticatesSource = True
    f.controls.authenticatesDestination = True

# --- assumptions: each one names its evidence; excluded findings stay in the report ---
api.assumptions = [Assumption("Shipment API returns JSON only, no page to frame",
                              exclude=["INP20"],
                              description="workspace.dsl: HTTPS JSON, only caller the portal")]

if __name__ == "__main__":
    tm.process()
