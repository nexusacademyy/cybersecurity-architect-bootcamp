# supply-chain

What Kestrel Freight (fictional) knows about the software it did not write, and how it proves it.

- `images.conf` - the images we build: name, build context, local tag, registry repository.
- `sbom.sh <name>` - Syft (pinned) inventories the BUILT image -> `sbom/<name>.cdx.json` (CycloneDX 1.7, ADR-0026).
- `scan.sh <name> [gate]` + `findings.py` + `grype.yaml` - Grype scans the SBOM; the gate blocks High
  findings that have a fix; ignore rules are owned, dated exceptions (ADR-0027).
- `inventory.py <name>` - reads an SBOM: summary, `pypi`, `find <text>`.
- `registry.sh` - bench registry on 127.0.0.1:5000: no TLS, no authentication, never production.
- `push.sh <name>` - pushes and RECORDS THE DIGEST in `digests.conf`. We release digests, not tags.
- `keys.sh`, `cosign.sh`, `sign.sh`, `verify.sh`, `attest.sh` - cosign (pinned) signs the recorded
  digest and attaches the SBOM as a signed attestation (ADR-0028).
- `cosign.pub` - the public key verifiers trust. The private key is in `.keys/`, never committed.

Rules
- An SBOM describes one image ID. Rebuild the image, regenerate the SBOM: `checks/sbom.py` fails otherwise.
- Every ignore rule carries reason, owner and review date: `checks/vulns.py` fails otherwise.
- Sign digests, never tags. `checks/signing.py` fails when the release tag no longer points at the signed digest.
- The bench has no transparency log. Production adds one, and a KMS-held key or keyless signing.
