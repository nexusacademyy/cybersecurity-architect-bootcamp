# mtls/ - internal calls carry a workload identity (C03, P03)

Kestrel Freight is fictional. The network lets a service KNOCK; mutual TLS decides
WHO is knocking. One Envoy sidecar sits beside each service, in its network
namespace; the service itself listens on its own loopback only.

- `certs.sh` - a BENCH certificate authority and one-day certificates whose URI name
  is a SPIFFE ID in one trust domain, `spiffe://kestrel.example`.
- `sidecar-dispatch.yaml` - inbound: mutual TLS required, and only
  `spiffe://kestrel.example/shipment-api` accepted.
- `sidecar-api.yaml` - outbound: the API calls its loopback; the sidecar presents the
  API's certificate and accepts only `spiffe://kestrel.example/dispatch`.
- `bench.sh up|down|ps`, `try.sh FROM [CERT]`, `stats.sh` (the sidecar's own counters).

## Open (said on air, Section 10)

- Certificates are made by a script, not issued to attested workloads; production
  uses an issuer such as SPIRE and rotates them automatically.
- Every bench key sits in one folder the stand-ins can read: a copied key IS the identity.
- One crossing is built (API to Dispatch); the queue crossings and the proxy hop are not.
