---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: service owners (fictional)
---

# A change to infrastructure ships only through checks/gate.sh

## Context and Problem Statement

Kestrel judges infrastructure three ways: its own rules on source and
plan, three scanners, and a register of decisions on their findings.
Checks that only run when someone remembers them are advice. What stops
a change that fails them?

## Decision Drivers

* A failed check must stop the change, not just print a warning.
* Every exception must be visible to a reviewer, never hidden in code.
* The same script must give the same answer on a laptop and in a pipeline.

## Considered Options

* One gate script; the pipeline fails the build on its exit code
* Each scanner's own exit code, wired into the pipeline one by one
* Checks run by hand before release

## Decision Outcome

Chosen option: "One gate script; the pipeline fails the build on its
exit code". A local pre-commit hook runs the same script as a courtesy.

### Consequences

* Good, because an undecided, expired or inline suppression fails the build.
* Bad, because the gate adds the scanners' run time to every change.
* Bad, because a local hook can be skipped - the pipeline is the control.
