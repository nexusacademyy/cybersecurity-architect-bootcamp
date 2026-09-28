---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Customer Service Lead, security-team (fictional)
informed: Head of Operations (fictional)
---

# The support assistant's tools have an off switch in the policy engine

## Context and Problem Statement

Section 17 said every containment switch needs an owner, a last test date and
its own logged event. Section 19 left the assistant with no incident procedure.
If the assistant shows a customer another account's shipment (R09), what stops it?

## Considered Options

* Stop the model container - out: every customer loses the assistant, evidence in memory goes with it
* Revoke the gateway key - out: same, and the key is the customer's session in production
* A switch in the tool policy: tools off, answers without tools continue

## Decision Outcome

Chosen option: "A switch in the tool policy", because the tools are where the
harm is. ai/switch.sh sets it, reads it back and logs it; ai/INCIDENT.md holds
the procedure; checks/ai.py AI08 fails when the last test is not on the log or
is older than thirty days.

### Consequences

* Good, because containment is one command, tested monthly, and logged.
* Bad, because on the bench the switch lives in the policy engine's memory: a
  restart turns the tools back on. Production keeps it in a bundle the engine loads.
