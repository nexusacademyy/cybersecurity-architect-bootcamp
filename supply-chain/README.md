# supply-chain

What Kestrel Freight (fictional) knows about the software it did not write, and how it proves it.

- `images.conf` - the images we build: name, build context, local tag, registry repository.
- `sbom.sh <name>` - Syft (pinned in toolchain/pins.txt) inventories the BUILT image and writes
  `sbom/<name>.cdx.json`, CycloneDX. The SBOM records the image ID it describes.
- `scan.sh <name> [gate]` - Grype (pinned) scans the committed SBOM, not the image. Its database
  is a local volume that a scan never updates; refreshing it is a deliberate act.
- `findings.py` - groups findings by ORIGIN (base image, Python packages, interpreter) and fix state.
- `grype.yaml` - the gate: High or worse, only where a fix exists. Ignore rules are exceptions.
- `inventory.py <name>` - reads an SBOM: summary, `pypi`, `find <text>`.
- `sbom/` - committed SBOMs, one per image. `out/` - scratch output, not committed.

Rules
- An SBOM describes one image ID. Rebuild the image, regenerate the SBOM: `checks/sbom.py` fails otherwise.
- Who owns a finding depends on where it came from: our pins (application team), the base image
  (platform team, by choosing and moving the base), the interpreter (the base image's release line).
- Every ignore rule carries reason, owner and review date: `checks/vulns.py` fails otherwise (ADR-0027).
