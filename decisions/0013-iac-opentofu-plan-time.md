---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: service owners (fictional)
---

# Infrastructure is written in OpenTofu and judged at plan time

## Context and Problem Statement

Kestrel's platform team builds its AWS estate by hand today. Guardrails
that only look at a running estate find a mistake after it exists. Which
language do we write infrastructure in, and when do we judge it?

## Decision Drivers

* A misconfiguration caught in a plan never exists anywhere.
* The tool's licence must let the course and Kestrel use it freely.
* Nothing in the design lab may touch a real cloud account.

## Considered Options

* OpenTofu (MPL-2.0), modules checked at validate and plan time
* Terraform (BUSL-1.1 since 2023-08-10), same workflow
* Console changes, reviewed afterwards

## Decision Outcome

Chosen option: "OpenTofu (MPL-2.0), modules checked at validate and plan
time", as a licence choice, not a quality claim.

### Consequences

* Good, because every bucket comes from one module with its rules built in.
* Bad, because a valid plan is only well formed - it is not a safe one.
* Bad, because a plan made offline with placeholder keys proves the design,
  not what any real account holds.

### Confirmation

`sh iac/tofu.sh validate` succeeds and `sh iac/tofu.sh offline plan` plans
with no network.

## More Information

Modules: [iac/README.md](../iac/README.md).
