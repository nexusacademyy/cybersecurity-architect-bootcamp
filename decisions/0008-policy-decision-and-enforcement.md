---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: customer service, partner management (fictional)
---

# A policy engine decides every request, and a proxy in front enforces it

## Context and Problem Statement

Access rules for the Shipment API would otherwise live inside each
service, written again in every language. NIST SP 800-207 separates the
decision (policy decision point) from its enforcement (policy
enforcement point). Which components, and what happens to a request
when the decision point cannot answer?

## Decision Drivers

* One place decides every request, from identity and context (A3, A4).
* The rules are code in this repository, reviewed and tested like code.
* If no decision arrives, nothing gets through.

## Considered Options

* Envoy as PEP and OPA as PDP, failing closed
* Access checks written inside each service
* Envoy as PEP and OPA as PDP, failing open

## Decision Outcome

Chosen option: "Envoy as PEP and OPA as PDP, failing closed", because
the rules live in one reviewed policy and no request reaches a service
without an answer.

### Consequences

* Good, because every request is evaluated before the service sees it.
* Bad, because the API is down whenever the PDP is down: the PDP needs
  the same availability target as the API (A1).

### Confirmation

`policy/bench.sh up`, then `policy/ask.sh`: denied by default, the
health check allowed, and 403 for everything while the PDP is stopped.

## More Information

Bench: [policy/README.md](../policy/README.md).
