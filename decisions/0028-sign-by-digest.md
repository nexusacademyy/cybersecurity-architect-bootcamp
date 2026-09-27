---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: platform team (fictional)
informed: operations (fictional)
---

# Images are signed by digest, and their SBOM travels as a signed attestation

## Context and Problem Statement

The platform pulls the Shipment API image by tag. Anyone who can push to the registry
can move that tag to a different image, and nothing downstream would notice. How does a
consumer prove that the image in front of it is the one Kestrel built and scanned?

## Decision Drivers

* Proof travels with the artefact, in the registry, not in a wiki.
* A moved tag is detected, not trusted.
* The inventory a consumer reads is the one that was scanned, and it is signed.

## Considered Options

* cosign with a key pair: sign the digest, attach the SBOM as a CycloneDX attestation
* cosign keyless signing with a public transparency log
* No signing; trust the registry's access control

## Decision Outcome

Chosen option: "cosign with a key pair". The public key is committed; the private key
never is. Checked by `checks/signing.py`, which asks the live registry.

### Consequences

* Good, because a consumer verifies the digest and the SBOM with one public key.
* Good, because a moved tag fails a check instead of reaching production.
* Bad, because the bench key is a file with a password; production needs the key in a
  KMS, or keyless signing, and a transparency log. Section 17 designs who watches signing.
* Bad, because signing proves who signed, not that the build was clean: that is SLSA's
  question, the next lecture's.
