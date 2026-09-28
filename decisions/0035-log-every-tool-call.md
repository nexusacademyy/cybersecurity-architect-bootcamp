---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Customer Service Lead, data protection lead (fictional)
informed: security team (fictional)
---

# Every model and tool call is logged with the decision that allowed or refused it

## Context and Problem Statement

The gateway's first log said a tool ran, but not which decision let it run, so a reviewer
could not tell an allowed call from one that slipped past the policy. What goes in the record,
and what must stay out of it?

## Decision Drivers

* A3 attributable: every tool call traces to an account and to one policy decision.
* A4 need-to-know: the log is not a second copy of customers' questions and addresses.
* A review can be run by a script, not only by reading.

## Considered Options

* Gateway record with the OPA decision id, a hash of the question, masked addresses
* Log the full question and answer for every call
* Rely on OPA's decision log alone

## Decision Outcome

Chosen option: "gateway record with the decision id", because it joins the two logs without
keeping the customer's words. `ai/review.py` fails any tool call with no decision on record.

### Consequences

* Good, because every tool call joins to exactly one OPA decision, and the review proves it.
* Good, because the question is kept as a hash and a new address is masked in both logs.
* Bad, because a hash cannot answer "what exactly did the customer ask"; a complaint needs the
  portal's own record.
* Bad, because on this bench OPA's log lives in the container's console; production ships it
  to a store with its own retention.
