---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Shipment API team, security operations (fictional)
informed: data protection officer (fictional)
---

# Consignee details are encrypted by OpenBao transit; the application never holds the key

## Context and Problem Statement

Consignee names and addresses are personal data. If the Shipment API encrypts
them with a key in its own configuration, anyone who reads that configuration
can read every address. Who holds the key, who may use it, who may change it?

## Decision Drivers

* The application uses the key by name and never sees key material.
* The people who manage the key cannot read the data.
* Rotation must not require re-deploying the application.

## Considered Options

* OpenBao transit engine, key `shipment-pii`, separate use / rewrap / manage policies
* A key in the application's configuration, encryption in the application
* Database-level encryption only (protects disks, not a stolen query)

## Decision Outcome

Chosen option: "OpenBao transit". `pii-app` may encrypt and decrypt;
`pii-rewrap` may only rewrap; `key-custodian` may rotate and configure and
cannot decrypt. The key is not exportable, cannot be deleted, and rotates
every 90 days (`secrets/keys.conf`). Pattern: [P04 Vault](../patterns/P04-vault.md).

### Consequences

* Good, because a copy of the database holds ciphertext only.
* Good, because rotation is a custodian action; old ciphertext still decrypts
  until the rewrap job moves it and the minimum version is raised.
* Bad, because every encrypt and decrypt is a network call to OpenBao: the
  Shipment API's availability now depends on it (A1).
* Bad, because a key that cannot be exported cannot be recovered outside
  OpenBao: its backups are now key backups.
