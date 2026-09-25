---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: service owners (fictional)
---

# The cloud organisation follows the SRA account layout, checked as data

## Context and Problem Statement

Kestrel's platform moves to AWS. The account the platform team opened first
became the management account, and the pilot Shipment API still runs in it.
Which accounts should exist, what runs in each, and how do we know the
layout stays that way?

## Decision Drivers

* Service control policies do not apply in the management account.
* Security services and security logs need owners apart from the workloads.
* A layout that lives only in a diagram drifts; a file can be checked.

## Considered Options

* The AWS Security Reference Architecture layout, written as data and checked by policy
* One account per environment, no security accounts
* The SRA layout on a diagram only

## Decision Outcome

Chosen option: "The AWS Security Reference Architecture layout, written as
data and checked by policy", because every rule can be watched failing.

### Consequences

* Good, because the management account runs no workload, and security
  services and logs sit in accounts the security team owns.
* Bad, because more accounts means more baselines to keep the same.
* Bad, because the file is a design: nothing here proves the real
  organisation matches it.

### Confirmation

`sh checks/cloud.sh` - no finding on `cloud/org.yaml`; the rules' tests
pass under both engines.

## More Information

Organisation: [cloud/README.md](../cloud/README.md).
