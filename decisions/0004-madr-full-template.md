---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: everyone who commits to this repository
---

# Record decisions with the MADR 4.0 full template; never rewrite an accepted record

## Context and Problem Statement

ADR-0001 chose MADR files, starting from the minimal template.
Three records later we need two things it lacks: who was consulted,
and how we will confirm a decision holds. And when a decision
changes, editing the accepted record erases what was decided before.

## Considered Options

* MADR 4.0 full template; accepted records are superseded, not edited
* Keep the minimal template and edit records in place
* Nygard's five-part format

## Decision Outcome

Chosen option: "MADR 4.0 full template; accepted records are
superseded, not edited", because it names the people and the proof,
and it keeps the history of every decision readable.

### Consequences

* Good, because every record says how it is confirmed.
* Bad, because a changed decision costs a new file and a status edit.

### Confirmation

`checks/adrs.py` fails on a broken supersede chain or a dead link.

## More Information

Supersedes [ADR-0001](0001-record-architecture-decisions.md).
