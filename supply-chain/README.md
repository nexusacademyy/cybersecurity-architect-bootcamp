# supply-chain

What Kestrel Freight (fictional) knows about the software it did not write, and how it proves it.

- `images.conf` - the images we build: name, build context, local tag, registry repository.
- `sbom.sh <name>` - Syft (pinned in toolchain/pins.txt) inventories the BUILT image and writes
  `sbom/<name>.cdx.json`, CycloneDX. The SBOM records the image ID it describes.
- `inventory.py <name>` - reads an SBOM: summary, `pypi`, `find <text>`.
- `sbom/` - committed SBOMs, one per image. `out/` - scratch output, not committed.

Rules
- An SBOM describes one image ID. Rebuild the image, regenerate the SBOM: `checks/sbom.py` fails otherwise.
- An SBOM lists packages. Our own code is not a package: it is identified by the image, not by the inventory.
- Format: CycloneDX 1.7 (ADR-0026). SPDX can be produced on request (`sbom.sh <name> spdx`).
