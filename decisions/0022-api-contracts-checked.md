---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Shipment API team (fictional)
informed: every API team, partner managers (fictional)
---

# API contracts are OpenAPI and are checked against Kestrel's API standard

## Context and Problem Statement

The gateway (ADR-0020, ADR-0021) enforces decisions at run time. Nothing
checks a new API's contract before it is built. Where does the API standard
live, and when is it applied?

## Decision Drivers

* A design mistake is cheapest in the contract, before code exists.
* The contract must describe the refusals the gateway really sends.
* The same engines as every other policy in this repository (ADR-0002).

## Considered Options

* OpenAPI contract + the standard as Rego, run by Conftest in checks/api.sh
* A written standard, checked by a reviewer
* A dedicated OpenAPI linter with its own rule language

## Decision Outcome

Chosen option: "OpenAPI contract + the standard as Rego, run by Conftest".
`api/STANDARD.md` five rules; `policy/api/standard.rego` one deny per rule,
each message naming its rule; `checks/api.sh` runs every contract and the
policy's tests under opa test and conftest verify.

### Consequences

* Good, because the draft's five breaks were found before any code: an unowned
  public operation, a query-string key, plain http, a missing 429, an unbounded string.
* Good, because the contract and the gateway now say the same thing.
* Bad, because the check reads the contract, not the running service: a service
  that drifts from its contract is caught at the gateway or not at all.
