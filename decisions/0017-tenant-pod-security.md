---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team, shipments and dispatch teams (fictional)
informed: service owners (fictional)
---

# Tenant namespaces enforce Pod Security restricted, reached through baseline

## Context and Problem Statement

With no label, a namespace admits any pod, privileged included. Which
Pod Security level does each tenant namespace enforce, and how does a
team with running workloads get there without an outage?

## Decision Drivers

* No tenant pod may run privileged, on any day.
* The target is the restricted profile for every tenant.
* Tightening must be tested against running pods before it is enforced.

## Considered Options

* Enforce baseline, warn and audit restricted; raise each tenant to
  restricted when a server dry run of the label shows no violations
* Enforce restricted everywhere at once
* No labels; rely on review of manifests

## Decision Outcome

Chosen option: "Enforce baseline, warn and audit restricted; raise each
tenant to restricted when a server dry run shows no violations". Every
label pins its policy version (v1.34). shipments enforces restricted.
dispatch stays at baseline - OPEN in `checks/platform.py` until its pod is fixed.

### Consequences

* Good, because privileged pods are refused in every tenant namespace now.
* Bad, because baseline still admits root containers until each tenant moves.
* Bad, because a pinned policy version must be raised deliberately on upgrade.
