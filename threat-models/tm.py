#!/usr/bin/env python3
"""threat-models/tm.py - Kestrel Shipment API, threat model as code (OWASP pytm).
Fictional Kestrel Freight. Same elements, boundaries and flow names as the Threat Dragon model.
Capstone: the customer platform - BFF, API Gateway and the support assistant's gateway."""
from pytm import (TM, Actor, Assumption, Boundary, Classification, Data, Dataflow,
                  Datastore, Process)

tm = TM("Kestrel Shipment API")
tm.description = "Fictional Kestrel Freight. Customer platform, Section 23 capstone."
tm.isOrdered = True

internet = Boundary("Internet-facing zone")
internal = Boundary("Internal zone")

customer = Actor("Business Customer")
bff = Process("Customer BFF", inBoundary=internet)
apigw = Process("API Gateway", inBoundary=internet)
api = Process("Shipment API", inBoundary=internet)
assistant = Process("Assistant Gateway", inBoundary=internal)
dispatch = Process("Dispatch Service", inBoundary=internal)
queue = Datastore("Event Queue", inBoundary=internal)

booking = Data("Booking", classification=Classification.RESTRICTED)

flows = [
    Dataflow(customer, bff, "Books and tracks shipments", protocol="HTTPS", data=booking),
    Dataflow(bff, apigw, "Calls", protocol="HTTPS", data=booking),
    Dataflow(apigw, api, "Forwards checked calls", protocol="HTTPS", data=booking),
    Dataflow(bff, assistant, "Asks the support assistant", protocol="HTTPS"),
    Dataflow(assistant, dispatch, "Reads the caller's shipment status", protocol="HTTPS"),
    Dataflow(api, queue, "Publishes booking events", protocol="AMQP", data=booking),
    Dataflow(api, dispatch, "Reads tracking status", protocol="HTTPS"),
    Dataflow(dispatch, queue, "Consumes events", protocol="AMQP"),
]
for f in flows:                      # TLS on every flow, as in the Threat Dragon model
    f.controls.isEncrypted = True

# --- controls we own (controls/register.yaml, decisions/) ---
bff.controls.authenticatesSource = True             # C01 customer login, OpenID Connect
bff.controls.implementsAuthenticationScheme = True  # C01; ADR-0038 tokens stay here
apigw.controls.authenticatesSource = True           # ADR-0020 the gateway checks every token
for p in (dispatch, queue):                         # C03 mTLS identity on internal calls
    p.controls.authenticatesSource = True
for f in flows[5:]:                                 # C03 - the internal flows, both ends
    f.controls.authenticatesSource = True
    f.controls.authenticatesDestination = True

# --- assumptions: each one names its evidence; excluded findings stay in the report ---
api.assumptions = [Assumption("Shipment API returns JSON only, no page to frame",
                              exclude=["INP20"],
                              description="workspace.dsl: HTTPS JSON, only caller the gateway")]

if __name__ == "__main__":
    tm.process()
