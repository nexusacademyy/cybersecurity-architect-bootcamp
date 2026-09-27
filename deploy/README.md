# deploy

How Kestrel Freight's (fictional) platform starts a service - and what it refuses to start.

- `deploy.conf` - each service: name, container name, published port (bench: loopback only).
- `gate.sh <name> [reference] [check]` - THE deploy path. Resolves the reference to a digest at the
  registry, verifies the digest's signature and its signed CycloneDX attestation with
  `supply-chain/cosign.pub`, and only then starts the container BY DIGEST. Deny by default (ADR-0029).
- `checks/deploygate.py` - detects the path around the gate: any running container of our images
  started from a tag, or running a digest that fails the gate.

Rules
- Nothing is deployed by tag. The gate resolves the tag once and runs the digest it verified.
- A refused deploy starts nothing and leaves the last good release running.
- On this bench anyone with the Docker socket can go around the gate; the check catches it.
  In a cluster the same questions belong in admission control, where there is no path around.
