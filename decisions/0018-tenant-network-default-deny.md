---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team, shipments and dispatch teams (fictional)
informed: service owners (fictional)
---

# Tenant namespaces deny all traffic by default; each drawn flow is allowed at both ends

## Context and Problem Statement

With no network policy, every pod can reach every pod in the cluster.
The design names one flow between the tenants: Shipment API calls
Dispatch Service on TCP 8080. How is every other flow refused?

## Decision Drivers

* A flow that is not in the design must not work.
* Each tenant owns its own side of a flow.
* The bench must prove the network plugin enforces policy, not assume it.

## Considered Options

* Default deny in and out per tenant, allow DNS, allow each drawn flow at both ends
* Default deny ingress only
* No network policy; rely on the mTLS identity from ADR-0011 alone

## Decision Outcome

Chosen option: "Default deny in and out per tenant, allow DNS, allow each
drawn flow at both ends". `platform/netpol/`: default-deny and allow-dns in
both tenants; api-to-dispatch-egress (shipments) and api-to-dispatch-ingress
(dispatch). Proven on the bench with `platform/reach.sh`: the drawn flow
REACHED, the reverse and the unlisted pods BLOCKED.

### Consequences

* Good, because a new pod starts with no network until a flow is written for it.
* Good, because a flow needs both owners to allow it.
* Bad, because every new flow is two policy changes, in two namespaces.
* Bad, because policy is only as real as the network plugin enforcing it;
  a plugin change must re-run the reach tests.
