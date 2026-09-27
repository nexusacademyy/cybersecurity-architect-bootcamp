---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Shipment API team, Dispatch team, platform team (fictional)
informed: operations (fictional)
---

# Services read secrets from OpenBao under a per-service policy

## Context and Problem Statement

Pattern P04 has been planned since Section 7. Database passwords sit in
configuration, and any service that can read one file can read them all.
Where do secrets live, and who may read which?

## Decision Drivers

* A service reads only its own secrets; nobody writes them from a service.
* No secret value is ever committed to this repository.
* Every read is recorded, without the value in clear.

## Considered Options

* OpenBao (MPL-2.0), one policy per service, audit device on
* HashiCorp Vault (BUSL-1.1 since 2023-08-10), same design
* Secrets in each platform's own store (Kubernetes Secrets, cloud parameter stores)

## Decision Outcome

Chosen option: "OpenBao, one policy per service". A licence choice, not a
quality claim. Policies live in `secrets/policies/`; values are generated on
the bench; tokens are issued per service for one hour; the audit device is
declared in `secrets/bao.hcl`. Pattern: [P04 Vault](../patterns/P04-vault.md).

### Consequences

* Good, because a stolen Shipment API token opens one path, read only.
* Good, because the audit log can answer "who read this secret" (Section 17).
* Bad, because the store is now on every service's start-up path: it needs
  more than one node and an unseal procedure with named people.
* Bad, because the bench runs in development mode; production is designed here,
  not proven.
