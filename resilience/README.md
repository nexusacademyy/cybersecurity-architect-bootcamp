# resilience

Recovery objectives and the proof that a backup can be restored. Kestrel Freight (fictional).

| File | What it is |
|---|---|
| `objectives.conf` | per service: RPO, RTO, how often a restore is tested, owner (fictional targets) |
| `store.conf` | how the backup store runs: append-only, so the backup client cannot delete |
| `bench.sh` | the bench: shipment database (generated rows, no people) + restic REST store |
| `backup.sh` | dump -> restic snapshot, tagged with the row count and checksum at dump time |
| `restore-test.sh` | restore into a NEW empty database with no network; compare; append to the log |
| `restore-tests.log` | every restore test: date, snapshot, rows, checksum, time, verdict |

Checked by `checks/restore.py` (R01-R05, `--today`). Bench only: no TLS, no authentication on
the store. Production adds both, a separate account and credentials for the store, and a copy
off site. The restic password is the only way to read a backup: hold it apart from the database
(ADR-0024: backups are key backups).
