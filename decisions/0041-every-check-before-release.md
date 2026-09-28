---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Platform Engineering Lead, Security Engineering Lead (fictional)
informed: Head of Operations (fictional)
---

# Every check runs together before a release, and a check that did not run is not a pass

## Context and Problem Statement

The review runs only the checklist items a change fires. The capstone found
three things no review had caught: control C01 still sat in
the retired portal, the OSCAL component definition had not followed the model,
and the ADM map claimed seventeen of thirty-three directories.

## Considered Options

* Run every check in every review - out: two minutes per change, and live checks need benches
* Report a live check whose bench is down as passed - out: a green report over an untested design
* One list of every check, a full run before a release, NOT RUN said out loud

## Decision Outcome

Chosen option: "One list of every check", because a check nobody runs is not a
control. checks/all.conf lists every check with the bench it needs; checks/all.sh
runs them and writes review/evidence/checks-DATE.txt naming the commit. The
checklist gains RV11 (traceability), RV12 (the ADM map, on every change) and RV13
(the OSCAL definition), the three that drifted.

### Consequences

* Good, because drift between reviews is found before a release, not by a buyer.
* Bad, because seven live checks need benches this run did not start (egress,
  segmentation, registry, backup store, cluster). Their owners run them before a release.
