---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: platform-team, security-team (fictional)
informed: Head of Operations (fictional)
---

# Organisation guardrails are service control policies kept as files and checked

## Context and Problem Statement

Section 12 checks the infrastructure code before it ships. Nothing stops a
change made outside that code: a console click, another tool, a new account.
Section 12 promised the organisation's own guardrails for the capstone.

## Considered Options

* Rely on the plan checks alone - out: they see only what is in the code
* Allow-list SCPs (replace FullAWSAccess) - out: every new service needs an SCP change first
* Deny-list SCPs, kept in cloud/scps/, attached in cloud/org.yaml, checked by policy

## Decision Outcome

Chosen option: "Deny-list SCPs", adapted from the AWS sample repository
(MIT-0). Three: no account leaves the organisation, work stays in the region
the infrastructure code uses, security services cannot be switched off except
by the security admin role. checks/cloud.sh proves: an SCP never grants,
nothing attached to the management account, every account reached, and the
region guard matches iac/envs/.

### Consequences

* Good, because a guardrail now holds for changes that never pass the gate.
* Bad, because these files are a design: no organisation exists to attach them to,
  and the effect of an SCP is proven only in a test organisation or OU.
* Bad, because the management account is outside every SCP: it stays limited by who may sign in to it.
