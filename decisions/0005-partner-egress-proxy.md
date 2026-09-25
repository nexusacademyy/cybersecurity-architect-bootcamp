---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: partner operations (fictional)
---

# Partner Exchange reaches partners through an egress proxy

## Context and Problem Statement

`checks/deployment.py` left three questions open: the Partner Exchange
runs in `sa-private`, which has no route out, yet it must call partner
carriers, customs brokers and depots. How does it reach them?

## Decision Drivers

* The internal zone keeps no route out.
* Personal data leaves only through a path we allow and log.

## Considered Options

* Egress proxy in the edge network, allowing only named endpoints
* Move the Partner Exchange into the edge network
* Give the private network a route out

## Decision Outcome

Chosen option: "Egress proxy in the edge network, allowing only named
endpoints", because it is the only option that keeps the internal
zone closed and puts every partner call through one allow-list.

### Consequences

* Good, because each partner endpoint is allowed, and logged, in one place.
* Bad, because it adds a container to run and a crossing to authenticate.

### Confirmation

`checks/deployment.py` reports `open: 0`, and `checks/boundaries.py`
passes on the proxy's new crossings.

Confirmed on the bench, Section 10: `checks/egress.py` 4 of 4, and
`checks/segments.py` shows the Exchange reaching only the proxy.

## More Information

Follows [ADR-0003](0003-model-in-structurizr-dsl.md): the proxy is
added to the model before it is built.

Pattern: [P06 Egress proxy](../patterns/P06-egress-proxy.md).
