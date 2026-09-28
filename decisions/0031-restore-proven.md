---
status: accepted
date: 2026-09-28
decision-makers: Kestrel Freight security architecture (fictional)
consulted: platform team, Head of Operations (fictional)
informed: service owners (fictional)
---

# A backup counts only when a restore has been proven, on a schedule

## Context and Problem Statement

A backup job that reports success says a file was written, not that the service can come back.
The client that writes backups could also delete them. What must be true before we call the
shipment database recoverable?

## Decision Drivers

* Recovery objectives are written down per service, with an owner.
* The backup client cannot delete what it wrote.
* A restore into an empty, isolated database proves rows and checksum, inside the RTO.

## Considered Options

* Append-only store + scheduled restore test, checked by `checks/restore.py`
* Trust the backup job's exit code and alert on failure
* Database replication only, no separate backup

## Decision Outcome

Chosen option: "append-only store + scheduled restore test". Restore test every 30 days.

### Consequences

* Good, because a deleted or unreadable backup is found by a test, not during an incident.
* Good, because the backup client's own access cannot delete snapshots (T1490).
* Bad, because append-only means old snapshots are only pruned by a separate, more trusted role.
* Bad, because this bench has no TLS, no store authentication and no off-site copy. Open.
* Bad, because replication (D03) copies a mistake as fast as it copies data; it is not a backup.
