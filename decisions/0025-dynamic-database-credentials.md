---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Shipment API team, database administrators (fictional)
informed: operations (fictional)
---

# The Shipment API gets short-lived database credentials from OpenBao

## Context and Problem Statement

ADR-0023 moved the Shipment API's database password into OpenBao, but it is
still one static password: shared by every instance, valid for months, and
rotated by hand after a leak. Can the credential itself be short-lived?

## Decision Drivers

* Each request for a credential gets its own database user.
* The credential can read shipments and nothing more.
* It expires on its own; it can be revoked early, one at a time or all at once.
* Nobody keeps the account OpenBao uses to create users.

## Considered Options

* OpenBao database engine, role `shipment-reader`, SELECT only, 5 minutes default, 1 hour max
* Static password in OpenBao, rotated on a schedule
* Static password in configuration (today's state before ADR-0023)

## Decision Outcome

Chosen option: "OpenBao database engine". The setup password for `bao-admin`
is rotated by OpenBao at connection time, so only OpenBao knows it. Lifetimes
in `secrets/db-role.env`. Pattern: [P04 Vault](../patterns/P04-vault.md).

### Consequences

* Good, because a leaked credential dies on its own within the hour.
* Good, because an incident can revoke every credential of the role in one call.
* Bad, because OpenBao now holds an account that can create database users:
  that account and its audit trail are high-value (Section 17).
* Bad, because the static password from ADR-0023 stays until the Shipment API's
  code switches over; deleting it is the migration's last step.
