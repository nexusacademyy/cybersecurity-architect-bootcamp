---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: customer service, partner management (fictional)
---

# Shipment access is decided by a relationship model in OpenFGA

## Context and Problem Statement

A customer must see only its own shipments, a partner carrier only the
loads it carries, and only a customer's admin may change an address.
The token (ADR-0009) says who the user is and which organisation; it
cannot say which shipment. Where is that decided, and how is it tested?

## Decision Drivers

* Partners get what they need and nothing more (Kestrel driver).
* Access follows relationships that change every day: bookings, legs.
* The rule must be code in this repository, tested, and checked live.

## Considered Options

* A relationship model in OpenFGA, relationships written by the shipment service
* Roles in the access token, checked by each service
* Each service checks ownership in its own code

## Decision Outcome

Chosen option: "A relationship model in OpenFGA", because it answers
per shipment, it is one model for every service, and it can be tested
with no server and asked who can see a shipment for an access review.

### Consequences

* Good, because a new carrier on a leg is one relationship, not a release.
* Bad, because every request now depends on one more service; its
  availability and its relationships must be kept in step with bookings.
* Bad, because a carrier keeps access until its relationship is deleted.

### Confirmation

`python3 checks/authz.py` passes: valid model, tests green, and the
bench store runs model.fga.

## More Information

Bench: [authz/README.md](../authz/README.md). The shipment API's
enforcement point (ADR-0008) does not ask this store yet.
