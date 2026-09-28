---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: security operations, platform team (fictional)
informed: service owners (fictional)
---

# Detection coverage is a mapped, checked file, not a slide

## Context and Problem Statement

Twenty-nine decisions prevent things. Almost nothing says who would notice when prevention
fails, and a coverage picture drawn once goes stale when ATT&CK changes. Where does coverage
live, and how do we know it is still true?

## Decision Drivers

* Every row names the threat, the preventive evidence in this repository, and a detection with an owner.
* Written against pinned ATT&CK and D3FEND releases; a revoked id fails.
* A gap is allowed only when it is owned and dated.

## Considered Options

* `coverage/map.yaml` checked by `checks/coverage.py` against pinned releases
* A coverage heat map in a spreadsheet or the ATT&CK Navigator, updated by hand
* No map; rely on the detection team's own rule list

## Decision Outcome

Chosen option: "a mapped, checked file". Ten techniques mapped: covered 3, partial 4, gap 3,
each gap owned and expiring 2026-12-31.

### Consequences

* Good, because a technique ATT&CK has revoked, a missing control or an unowned gap fails the check.
* Good, because detections are listed with owners and status, so "designed" cannot pass for "built".
* Bad, because a map says a control exists, not that it works; coverage is not detection quality.
* Bad, because most detections are still designed, not built. Open until the log architecture exists.
