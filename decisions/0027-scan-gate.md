---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: platform team, Shipment API team (fictional)
informed: operations (fictional)
---

# Images are scanned from their SBOM; the gate blocks High findings that have a fix

## Context and Problem Statement

A first scan of the Shipment API image returned more findings than anyone can read.
Most came from the base image and have no fix. Which findings should stop a build,
and who owns the rest?

## Decision Drivers

* A gate that fails on things nobody can fix gets switched off.
* A finding with a fix in our own pins is ours to fix now.
* Nothing is hidden: every ignored finding is counted, every exception is owned and dated.

## Considered Options

* Scan the SBOM; block High or worse where a fix exists; exceptions owned and dated
* Block on any High, fixed or not
* Report only, never block

## Decision Outcome

Chosen option: "Scan the SBOM; block High or worse where a fix exists", in
`supply-chain/grype.yaml`, checked by `checks/vulns.py`.

### Consequences

* Good, because the application team's own pins are fixed before the image ships.
* Good, because the database is refreshed on purpose, so a result can be repeated.
* Bad, because High findings with no fix still ship; they belong to the base image
  choice, which the platform team owns and must revisit.
* Bad, because "a fix exists" can mean a newer release line, not a patch: that needs
  an exception with an owner and a date, not an upgrade by reflex.
