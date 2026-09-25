# egress/ - the only way out, and only to names we chose

Kestrel Freight is fictional. ADR-0005: the Partner Exchange runs in a zone with no
route out; it reaches partner carriers, customs brokers and depots through ONE proxy
in the edge zone, which lets out only the names on the allowlist.

- `allowlist.json` - THE DESIGN: each allowed name and what it is for.
- `render.py` - generates `envoy.yaml` from it. Never edit `envoy.yaml` by hand.
- `bench.sh up|down|ps` - Envoy 1.39.1 as `sa-egress`. `sa-outside` STANDS IN for the
  internet and holds stand-ins WE run, named like the partners. Bench only.
- `log.sh` - one line per request the proxy let out or refused.
- `../checks/egress.py` - E01 config = allowlist, E02 allowed names answer, E03 others
  refused, E04 no way out without the proxy.

## Open (said on air, Section 10)

- The bench speaks plain HTTP so every line can be read. Production proxies TLS
  (CONNECT) and allows by the same names; partner mTLS certificates stay with the Exchange.
- The Exchange does not yet prove who it is to the proxy (the model says mTLS).
- The depot SFTP leg is in the model, not on this bench.
