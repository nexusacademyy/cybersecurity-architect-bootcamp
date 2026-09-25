---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: service owners (fictional)
---

# Platform decisions are proven on a disposable kind cluster first

## Context and Problem Statement

Kestrel's new workloads will run on Kubernetes. The platform team will
make namespace, access, pod security and network decisions. Where do we
prove that a decision does what we claim, before it reaches a real cluster?

## Decision Drivers

* A decision must be watched refusing what it should, not just written.
* The bench must be rebuilt from a file in this repository, in seconds.
* Nothing on the bench may reach a cloud account or a real network.

## Considered Options

* A local kind cluster, pinned version, API server on loopback
* A shared test cluster run by the platform team
* Reviewing the manifests on paper only

## Decision Outcome

Chosen option: "A local kind cluster, pinned version, API server on
loopback", because it is rebuilt from `platform/kind/sa-k8s.yaml` and
`checks/platform.py` says what it is.

### Consequences

* Good, because every platform decision gets a repeatable proof.
* Bad, because one node shows no scheduling, zone or upgrade behaviour.
* Bad, because a bench is not production: high availability, cloud
  identity and the managed control plane are designed, not proven, here.
