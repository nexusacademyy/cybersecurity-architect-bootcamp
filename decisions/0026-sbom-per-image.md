---
status: accepted
date: 2026-09-27
decision-makers: Kestrel Freight security architecture (fictional)
consulted: platform team (fictional)
informed: customers who ask for an SBOM (fictional)
---

# Every image ships with a CycloneDX SBOM generated from the built image

## Context and Problem Statement

When a vulnerability is announced in a library, can Kestrel say within minutes which
running images contain it, at which version? Today nobody can, because nothing
records what went into an image.

## Decision Drivers

* The inventory describes what was BUILT, not what a requirements file hoped for.
* It names the exact image it describes, so a stale inventory is detectable.
* It is machine-readable and in a format customers and scanners accept.

## Considered Options

* Syft on the built image, CycloneDX 1.7, committed per image
* Syft on the source folder before the build
* No SBOM; scan images directly when needed

## Decision Outcome

Chosen option: "Syft on the built image, CycloneDX 1.7", because the base image's
packages only exist after the build, and the SBOM records the image ID it describes.
Checked by `checks/sbom.py`.

### Consequences

* Good, because base-image packages, our pinned libraries and the interpreter are all listed.
* Good, because `checks/sbom.py` fails when an image is rebuilt and its SBOM is not.
* Bad, because our own code is not a package: the SBOM does not list it.
* Bad, because the Syft we use writes SPDX 2.3, not SPDX 3.0; a customer who needs 3.0 waits for tools.
