---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Customer Service Lead, platform team (fictional)
informed: partner managers (fictional)
---

# The model proposes a tool call; a policy decides it, default deny

## Context and Problem Statement

The assistant can look up a shipment and could change a delivery address. The model chooses
which tool to call from the customer's words, which nobody controls (LLM01, LLM06). What
decides whether a proposed call runs?

## Decision Drivers

* A4 need-to-know: a customer sees their own shipments and nobody else's.
* LLM06 excessive agency: no change to a shipment without a person.
* The rule is code with tests, run under both Rego engines (ADR-0002).

## Considered Options

* The gateway asks OPA for every proposed call; the account comes from the key, not the model
* Tell the model in its instructions which shipments it may read
* Give the assistant read-only tools and trust the model with the arguments

## Decision Outcome

Chosen option: "the gateway asks OPA", because instructions to a model are not a control and a
read-only tool still reads another customer's shipment. `checks/aitools.sh` runs the tests.

### Consequences

* Good, because a proposed call for another account's shipment is refused whatever the model says.
* Good, because a new tool is denied until someone writes its rule and tests.
* Bad, because an address change now needs a person; the assistant only hands it over.
* Bad, because the policy trusts the account binding; if the key is wrong, so is every decision.
