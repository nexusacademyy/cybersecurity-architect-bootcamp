---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: Head of Operations (fictional)
---

# Booking and delivery events go through the Event Queue

## Context and Problem Statement

The Shipment API and the Driver Gateway publish events that the
Dispatch Service consumes. The model shows it; no record said why.
The pattern catalogue found it: P02 in use, with no decision behind it.

## Decision Drivers

* Bookings are held while dispatch is down (C08).
* Every publisher proves a service identity (C03).

## Considered Options

* An event queue between the publishers and dispatch
* The Shipment API calls dispatch directly for every booking

## Decision Outcome

Chosen option: "An event queue between the publishers and dispatch",
because a booking is accepted even when dispatch is not answering.

### Consequences

* Good, because bookings survive a dispatch outage.
* Bad, because the queue holds personal data; protect it like the database.
* Bad, because tracking reads still call dispatch directly (R01).

### Confirmation

`checks/patterns.py` passes with P02 in use.

## More Information

Pattern: [P02 Broker](../patterns/P02-broker.md).
