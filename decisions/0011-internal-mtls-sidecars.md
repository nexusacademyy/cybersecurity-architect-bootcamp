---
status: accepted
date: 2026-09-25
decision-makers: Kestrel Freight security architecture (fictional)
consulted: Kestrel platform team (fictional)
informed: service owners (fictional)
---

# Internal calls use mutual TLS through a sidecar, one trust domain

## Context and Problem Statement

The network (`checks/segments.py`) proves which service can KNOCK on which,
but inside a zone every service can still reach every other, and a conduit
is two-way. The model marks three internal crossings "mTLS service
identity" (C03). How does a service prove who it is, and who checks it?

## Decision Drivers

* Identity-tier policy on top of the network tier (NIST SP 800-207A).
* No service writes its own TLS code; one way, reviewed once.
* An identity is a name the model can use: a SPIFFE ID, one trust domain.

## Considered Options

* An Envoy sidecar beside each service, certificates with SPIFFE IDs
* Each service terminates mutual TLS in its own code
* Network rules only, no workload identity

## Decision Outcome

Chosen option: "An Envoy sidecar beside each service", because the
identity check lives in configuration we can read and test, and the
service listens on its own loopback only.

### Consequences

* Good, because Dispatch now names its one allowed caller.
* Bad, because every service runs a second process, and every call pays a handshake.
* Bad, because whoever holds a key IS that workload: issuing and
  rotating keys to attested workloads is still to be built.

### Confirmation

`sh mtls/try.sh` refuses no certificate, the wrong identity and the wrong
authority; the API's own call arrives carrying its SPIFFE ID.

## More Information

Bench: [mtls/README.md](../mtls/README.md).
Pattern: [P03 Sidecar](../patterns/P03-sidecar.md).
