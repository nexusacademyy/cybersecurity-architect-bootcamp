---
id: P03
name: Sidecar
status: in-use
problem: Every service would build mutual TLS in its own way.
solution: A proxy beside each service handles its identity and TLS.
where: [Shipment API, Dispatch Service]
controls: [C03]
decisions: [0011-internal-mtls-sidecars.md]
---

# P03 Sidecar

See `README.md` for the fields. Our own wording.
