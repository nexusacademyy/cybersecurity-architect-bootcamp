---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: driver operations (fictional)
---

# The driver app reaches the platform only through the Driver Gateway

## Context and Problem Statement

The Driver Gateway has been in the model since Section 2, but no
record said why. The pattern catalogue found it: P01 in use, with no
decision behind it. This record writes down a decision already made.

## Decision Drivers

* Every driver call carries a driver token and a device certificate (C02).
* Phones never call a service in the internal zone.

## Considered Options

* One gateway for the driver app, in the edge network
* The driver app calls the Shipment API

## Decision Outcome

Chosen option: "One gateway for the driver app, in the edge network",
because C02 is then checked in one place, before any service.

### Consequences

* Good, because driver identity is enforced and logged in one place.
* Bad, because drivers cannot sync while the gateway is down.

### Confirmation

`checks/patterns.py` passes with P01 in use.

## More Information

Pattern: [P01 Gateway](../patterns/P01-gateway.md).
