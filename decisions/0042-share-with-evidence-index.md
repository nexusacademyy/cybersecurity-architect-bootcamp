---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Head of Operations (fictional)
informed: platform-team (fictional)
---

# Share the repository as committed files with a checked evidence index

## Context and Problem Statement

This repository is going to be shown to people outside it: a hiring manager,
an interview panel. What do we share, and how does a reader find the proof
behind each thing we say we can do?

## Considered Options

* Share the working directory as it is - out: bench state, .bench/ passwords, drafts
* Screenshots of passing checks - out: a reader cannot run a screenshot
* Committed files only, with EVIDENCE.md generated from review/claims.yaml and checked

## Decision Outcome

Chosen option: "Committed files only", because every claim then points at a file
the reader receives and a check the reader can run. checks/evidence.py fails a claim
whose files are not tracked, whose check is unknown, or whose check did not pass in
the last full run. checks/share.sh refuses to package anything uncommitted, a
private key or bench state.

### Consequences

* Good, because a claim without evidence fails before anyone reads it.
* Bad, because a claim whose checks need a bench (E08, the registry) can only be
  shown as design only until someone starts that bench and runs every check again.
