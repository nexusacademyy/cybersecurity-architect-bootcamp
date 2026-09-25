---
status: accepted
date: 2026-09-24
decision-makers: Kestrel Freight security architecture (fictional)
---

# Keep both Rego engines, and test every policy under both

## Context and Problem Statement

checks/toolchain.sh showed that Conftest v0.70.1 carries its own
policy engine, OPA 1.20.2, while our OPA image is 1.21.0. One Rego
policy is evaluated by two engine versions. Which do we trust?

## Considered Options

* Keep both engines, and run every policy test under both
* Hold the OPA image back to 1.20.2 so the two match
* Drop Conftest and use OPA alone

## Decision Outcome

Chosen option: "Keep both engines, and run every policy test under
both", because Conftest is how our checks read configuration files,
and a difference between engines then shows up as a failing test.

### Consequences

* Good, because an engine difference cannot pass silently.
* Bad, because every policy test now runs twice.
