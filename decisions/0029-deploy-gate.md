---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: platform team (fictional)
informed: operations (fictional)
---

# The platform deploys only a verified digest, and refuses everything else

## Context and Problem Statement

ADR-0028 signs the release digest and attests its SBOM, but a signature nobody checks at
deploy time changes nothing. A moved tag, or an image signed by a key we never trusted,
would still start. Where is the proof checked, and what happens when it fails?

## Decision Drivers

* The check happens at the last moment before the software runs, against the registry.
* Deny by default: a missing answer is a refusal, not a warning.
* A refusal must leave the last good release running.

## Considered Options

* A deploy gate that verifies signature and attestation, then runs the digest it verified
* Verify once in the build pipeline and trust the tag afterwards
* Admission control in a cluster (the production placement of the same questions)

## Decision Outcome

Chosen option: "a deploy gate" (`deploy/gate.sh`) on this bench, designed so its questions
move unchanged into admission control. Checked by `checks/deploygate.py`, which asks the
live engine about every running container of our images.

### Consequences

* Good, because a moved tag and a stranger's signature are both refused, and nothing starts.
* Good, because what runs is the digest that was verified, not a tag resolved again later.
* Bad, because on this bench anyone with the Docker socket can go around the gate; the check
  detects that after the fact, it does not prevent it. Open until admission control.
* Bad, because the gate fails closed: no registry, no deploys. That is deliberate.
