---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Customer Service Lead, security-team (fictional)
informed: platform-team (fictional)
---

# The assistant's decision records go to the central log architecture

## Context and Problem Statement

ADR-0035 left one question open: on the bench, OPA's decision log lives in a container's
console. Where do the assistant's gateway records and decision log live in production?
Scored in `decisions/options/0036.yaml` by `checks/options.sh`.

## Decision Drivers

* M1 survives the assistant being rebuilt.
* M2 not administered by the team that runs the assistant (Section 17 rule).
* M3 retention set per log class, with an owner.
* M4 `ai/review.py` can join the two logs there.

## Considered Options

* OPA console only - out: fails M1, M2, M3
* Support team's own store - out: fails M2
* Central log architecture
* Dedicated decision-log database

## Decision Outcome

Chosen option: "Central log architecture", because it meets all four must-haves and
dominates the dedicated database: no worse on build, run, people and exceptions, and better
on three of them. No weights were needed, so none were invented.

### Consequences

* Good, because the assistant's records get the same owner, retention and readers as every
  other log class, and whoever runs the assistant cannot edit them.
* Good, because no new store needs its own recovery objectives and restore test.
* Bad, because the log architecture is still a design (Section 17): until the capstone
  builds it, the decision log stays on the bench console and R09 stays open.
* Bad, because a second customer of the log pipeline raises the cost of it failing: the
  missing-source alert now covers the assistant too.

### Confirmation

`sh checks/options.sh decisions/options/0036.yaml` passes, and the
matrix row for C13 carries AU-9 and AU-11.
