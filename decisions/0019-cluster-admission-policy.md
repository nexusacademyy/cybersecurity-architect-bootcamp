---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: shipments and dispatch teams, service owners (fictional)
---

# A cluster-wide admission policy refuses privileged pods in every namespace

## Context and Problem Statement

Pod Security admission judges a namespace only by its labels. A new
namespace with no label admits a privileged pod. How is "no privileged
pod" made true for every namespace, including ones nobody has labelled yet?

## Decision Drivers

* The rule must not depend on someone remembering a label.
* The same rule must run in CI, before a manifest reaches the cluster.
* A failure of the guardrail itself must be visible.

## Considered Options

* Kyverno ValidatingPolicy `disallow-privileged`, Deny, all namespaces
  except kube-system and kyverno, plus Pod Security labels on tenants
* Pod Security labels only, applied to every namespace by process
* OPA Gatekeeper constraint

## Decision Outcome

Chosen option: "Kyverno ValidatingPolicy plus Pod Security labels".
`platform/kyverno/disallow-privileged.yaml` (Kyverno 1.19.1, CEL; the
kyverno.io/v1 ClusterPolicy is deprecated in this release). The same file
runs offline with `platform/kyverno/cli.sh apply` against `platform/probes/`.
`checks/platform.py` FAILS when the policy has no webhook sending pods to it.

### Consequences

* Good, because an unlabelled namespace now refuses a privileged pod.
* Good, because one policy file is the CI test and the admission rule.
* Bad, because kube-system and kyverno are excluded - a stated hole.
* Bad, because the webhook guardrail is only there while its controller
  runs: on the bench, with the admission controller at zero replicas, the
  webhook was gone and a privileged pod was admitted in an unlabelled
  namespace. Pod Security labels stay in place for that reason.
