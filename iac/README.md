# iac

OpenTofu modules for Kestrel Freight (FICTIONAL). Plan only - nothing here is
ever applied, and no cloud credentials exist on the bench (ADR-0013).

- `modules/kestrel-storage/` - one bucket for one kind of record; names start
  with `kestrel-`, classification is `internal` or `confidential`, owner named.
- `envs/prod/` - platform-prod: customs documents, delivery photos.
- `tofu.sh` - OpenTofu 1.12.6 in a container, run as you, placeholder keys;
  `sh iac/tofu.sh offline plan` runs with no network at all.

## Open

- Draft 1 is versioned and encrypted, nothing more. Scanners come next.
