---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Depot Operations Lead, platform team, Head of Operations (fictional)
informed: depot managers (fictional)
---

# Nothing on the platform reaches a sorting line; OT zones are data checked by policy

## Context and Problem Statement

A6 says nothing on the platform can send a command to a sorting conveyor; R07 had no control.
The draft model gave dispatch a live conduit to the line controllers for re-routes. How do
re-routes reach the line, and how do we keep the next draft from adding that conduit again?

## Decision Drivers

* Depot safety first (D4): the line keeps running, or stops safely, whatever the platform does.
* Every path into the line ends at the depot's OT boundary, and the line opens it.
* The rules run on every change to the model, under both Rego engines.

## Considered Options

* Re-routes ride the sort plan file the line pulls from the boundary; the model is checked
* A live conduit from dispatch to the controllers, behind a firewall rule
* Re-routes phoned or keyed in at the depot

## Decision Outcome

Chosen option: "re-routes ride the sort plan file". The model lives in `ot/model.yaml` and
`checks/ot.sh` fails any conduit from an enterprise zone to the line.

### Consequences

* Good, because a platform compromise cannot reach a controller through any modelled conduit.
* Good, because every conduit into the OT side names an owner and who can cut it.
* Bad, because a re-route waits for the line's next pull: dispatch loses "live".
* Bad, because this is a model: a depot's plant can differ from it until that depot is assessed.
* Bad, because the controllers are below their target level; the gap is owned and dated.
