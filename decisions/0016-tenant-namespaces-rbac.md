---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team, shipments and dispatch teams (fictional)
informed: service owners (fictional)
---

# One namespace per tenant team, rights granted only by RoleBinding

## Context and Problem Statement

Two teams share Kestrel's platform: shipments and dispatch. Each needs a
pipeline identity that can deploy its own services. How do we keep one
team's identity out of the other team's namespace, and out of secrets?

## Decision Drivers

* A team's deployer deploys in its own namespace and nowhere else.
* No tenant identity reads secrets or grants rights to anyone.
* The rule is checked by asking the API server, not by reading YAML.

## Considered Options

* Namespace per team; a namespaced Role and RoleBinding per deployer
* Namespace per team; the built-in edit role bound cluster-wide
* One shared namespace for both teams

## Decision Outcome

Chosen option: "Namespace per team; a namespaced Role and RoleBinding
per deployer". `checks/tenancy.py` fails on any other answer, and on any
ClusterRoleBinding that names a tenant's account.

### Consequences

* Good, because a cluster-wide grant to a tenant fails the check.
* Bad, because each new resource a team needs is a Role change we review.
* Bad, because a namespace is a soft boundary: pods still share nodes and,
  until network policy (next labs), the network.
