# iac

OpenTofu modules for Kestrel Freight (FICTIONAL). Plan only - nothing here is
ever applied, and no cloud credentials exist on the bench (ADR-0013).

- `modules/kestrel-storage/` - one bucket for one kind of record; names start
  with `kestrel-`, classification is `internal` or `confidential`, owner named.
- `envs/prod/` - platform-prod: customs documents, delivery photos.
- `tofu.sh` - OpenTofu 1.12.6 in a container, run as you, placeholder keys;
  `sh iac/tofu.sh offline plan` runs with no network at all.

## Open

- Storage module draft 3: a confidential bucket gets its own key (key policy:
  security-team administers, one service role uses), access logs go to the
  log archive, old versions and unfinished uploads expire (D01, D02, D04).
- The log archive bucket and the locked backup copies (D06) belong to the
  log archive account's own code, which is not in this repository yet.
- Account ids and role names in `envs/prod` are placeholders; nothing is applied.
