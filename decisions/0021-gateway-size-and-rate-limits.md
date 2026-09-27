---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Shipment API team, partner managers (fictional)
informed: customer support (fictional)
---

# The gateway caps request size and rate-limits tracking, per route

## Context and Problem Statement

Nothing limits how large a request is or how often a client may call.
OWASP API4:2023 (Unrestricted Resource Consumption) names both. Which limits,
where, in which order, and who owns the numbers?

## Decision Drivers

* A limit is a product decision with an owner, not a default.
* The cheapest refusal comes first.
* The contract (api/shipment-api.yaml) documents every refusal the gateway sends.

## Considered Options

* Envoy buffer cap (all routes) + local token bucket per route, at the gateway
* Limits inside each service
* A global rate limit service with a bucket per customer

## Decision Outcome

Chosen option: "Envoy buffer cap + local token bucket per route".
Body cap 8 KiB on every route, before the token check (413).
`/shipments` 5 requests per 60 s, after the token check (429, x-ratelimit headers).
Numbers owned by the Shipment API product owner; reviewed with partner managers.

### Consequences

* Good, because an oversized body is refused before any other work is done.
* Good, because unauthenticated requests never use up the tracking bucket.
* Bad, because the bucket is per gateway instance and shared by every customer:
  one busy customer can use it up for all. A per-customer limit needs a global
  rate limit service - recorded, not built.
