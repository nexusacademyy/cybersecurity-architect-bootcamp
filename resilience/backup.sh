#!/bin/sh
# backup.sh - dump the shipment database into the backup store with restic. The snapshot
# carries the row count and table checksum taken at dump time, so a restore test can
# prove it got back exactly what was saved.
cd "$(dirname "$0")" || exit 2
. ./lib.sh
rs cat config >/dev/null 2>&1 || rs init >/dev/null 2>&1 || { echo "FAIL  no repository"; exit 1; }
rows=$(q 'select count(*) from shipments'); sum=$(q 'checksum table shipments' | cut -f2)
docker exec sa-ship-db sh -c 'mariadb-dump -uroot -p"$(cat /keys/db.pass)" --single-transaction kestrel' \
  | rs backup -q --stdin --stdin-filename kestrel.sql --tag "rows=$rows" --tag "sum=$sum" || exit 1
echo "snapshot saved: $(rs snapshots --latest 1 --json | python3 -c 'import json,sys;print(json.load(sys.stdin)[-1]["short_id"])')"
echo "recorded with it: rows $rows, checksum $sum"
