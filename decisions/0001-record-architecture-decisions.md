---
status: superseded by ADR-0004
date: 2026-09-24
decision-makers: Kestrel Freight security architecture (fictional)
---

# Record architecture decisions as MADR files in this repository

## Context and Problem Statement

Kestrel's security decisions live in slide decks, chat threads and
people's heads. Later, nobody can say what was decided, why, or what
was given up. Where should a decision live so it can be found?

## Considered Options

* Decision records in the architecture repository, MADR style
* A wiki page per decision
* Meeting minutes

## Decision Outcome

Chosen option: "Decision records in the architecture repository, MADR
style", because a decision then sits next to the model and the checks
it affects, and a change to it is reviewed like any other change.

### Consequences

* Good, because every decision has a status, a date and an owner.
* Bad, because writing one takes time that a meeting did not.
