---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Customer Service Lead, platform-team (fictional)
informed: Partner Manager (fictional)
---

# Customers may look a shipment up by their own order reference

## Context and Problem Statement

Customers quote their own order reference, not Kestrel's `KF-` number.
Customer Service asked for a lookup by reference in the Shipment API.

## Considered Options

* Search endpoint across all shipments - out: one query could list others' shipments (R04)
* Lookup by reference inside the caller's own shipments
* No change - customer service keeps translating references by hand

## Decision Outcome

Chosen option: "Lookup by reference inside the caller's own shipments", because
it answers the request without a query that can reach another customer's data.
The path meets the API standard (checks/api.sh) and is limited like `/shipments/{id}`.
