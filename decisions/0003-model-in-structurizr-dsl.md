---
status: accepted
date: 2026-09-24
decision-makers: Kestrel Freight security architecture (fictional)
---

# Keep the C4 model as Structurizr DSL, run in local mode

## Context and Problem Statement

We need one model of Kestrel's systems that diagrams are drawn
from, not many hand-drawn pictures. Structurizr Lite is archived
and gets no further updates. What do we run the model with?

## Considered Options

* Structurizr DSL, consolidated image, local mode, on loopback
* Structurizr Lite, as most tutorials still show
* Hand-drawn diagrams in a drawing tool

## Decision Outcome

Chosen option: "Structurizr DSL, consolidated image, local mode,
on loopback", because the DSL is text we can review and check,
and the image is maintained.

### Consequences

* Good, because every diagram comes from one reviewed file.
* Bad, because local mode has no login, so it must stay on
  127.0.0.1 and never be shared as a server.
