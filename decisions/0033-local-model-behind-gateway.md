---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: platform team, Customer Service Lead (fictional)
informed: data protection lead (fictional)
---

# The assistant's model runs locally with no route out; a gateway is the only way in

## Context and Problem Statement

The planned support assistant will read customers' questions, which can hold names and
addresses. Where does the model run, what can reach it, and what can it reach?

## Decision Drivers

* A4 need-to-know: customers' questions do not leave Kestrel's own infrastructure.
* LLM03 supply chain: we run one model file we can name by hash, nothing downloaded at start.
* LLM10 unbounded consumption: every call is attributable and capped.

## Considered Options

* A local model on an internal network, a gateway with a key per caller and a token cap
* A hosted model API called directly from the portal
* The same local model with its own port open "for debugging"

## Decision Outcome

Chosen option: "a local model on an internal network behind a gateway", because it is the only
option where the design, not a contract, keeps the questions in. `checks/ai.py` fails a bench
that publishes the model's port or puts it on a network with a route out.

### Consequences

* Good, because the model cannot send anything anywhere: its network has no route out.
* Good, because every call carries a key, and a call above the token cap is refused.
* Bad, because a small local model answers worse than a large hosted one; quality is a
  separate decision we have not made.
* Bad, because this is a bench on one machine; production needs the same properties proven
  on the platform (Section 13) before the assistant ships.
