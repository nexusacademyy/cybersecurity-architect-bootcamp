---
status: accepted
date: 2026-11-26
decision-makers: Kestrel Freight security architecture (fictional)
consulted: none
informed: everyone running controls/csf2/fetch.sh
---

# Re-pin the CSF 2.0 Core after NIST re-published the export

## Context and Problem Statement

controls/csf2/fetch.sh refused the CSF 2.0 Core: "sha256 does NOT match sources.conf".
The pin did its job. NIST's CPRT now serves a different file at the same URL, and
repeated downloads in November 2026 gave the same new sha256, so this is a
re-publication, not a broken or changing download. Do we accept the new file, and how?

## Considered Options

* Drop the pin for the core, as for the refs export - out: then nothing tells us when NIST changes it
* Keep the old pin and host our own copy of the old file - out: we would be serving a file NIST no longer publishes
* Check the new file, then pin its sha256 and record why

## Decision Outcome

Chosen option: "Check the new file, then pin it", because a pin that is changed on
purpose, with a record, is still a control. The new file was checked before pinning:
JSON from csrc.nist.gov, document CSF_2_0_0, 6 functions, 753,380 bytes.
New sha256: de36759d2f3f70a0f28ab9a95505259e568467923295a13d510a068939773e5a.
Nothing else changes: import.py reads only the refs export, and the committed
sp800-53-5.2.0.csv is still the pin for what we take from it.

### Consequences

* Good, because fetch.sh passes again and still refuses any other file.
* Bad, because NIST can re-publish again; when it does, the same check fails and
  this record is the template for the next re-pin.
