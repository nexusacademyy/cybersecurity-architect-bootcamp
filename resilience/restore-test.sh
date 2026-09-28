#!/bin/sh
# restore-test.sh - restore the latest snapshot into a NEW, empty database with no network,
# and prove it holds what the snapshot says it holds. Appends the result to restore-tests.log.
cd "$(dirname "$0")" || exit 2
. ./lib.sh
t0=$(date +%s)
set -- $(rs snapshots --latest 1 --json | python3 -c 'import json,sys
s = json.load(sys.stdin)[-1]; t = dict(x.split("=") for x in s["tags"])
print(s["short_id"], t["rows"], t["sum"])') || exit 1
id=$1; want_rows=$2; want_sum=$3
docker rm -f sa-restore-db >/dev/null 2>&1
docker run -d --name sa-restore-db --network none -v "$K:/keys:ro" -e MARIADB_DATABASE=kestrel \
  -e MARIADB_ROOT_PASSWORD_FILE=/keys/db.pass $DB >/dev/null || exit 1
until rx 'select 1' >/dev/null 2>&1; do sleep 1; done
echo "new empty database    tables: $(rx 'show tables' | wc -l)   network: none"
rs dump -q "$id" kestrel.sql | sql sa-restore-db || { echo "FAIL  restore did not load"; exit 1; }
rows=$(rx 'select count(*) from shipments'); sum=$(rx 'checksum table shipments' | cut -f2)
secs=$(( $(date +%s) - t0 )); m=DIFFERENT; [ "$sum" = "$want_sum" ] && m=match
v=FAIL; [ "$rows" = "$want_rows" ] && [ $m = match ] && v=PASS
echo "snapshot $id          rows: $rows of $want_rows   checksum: $m"
echo "restored and verified in $secs s"
echo "$(date -u +%F)|$id|rows $rows of $want_rows|checksum $m|${secs}s|$v" >> restore-tests.log
docker rm -f sa-restore-db >/dev/null 2>&1
echo "restore test: $v   (recorded in resilience/restore-tests.log)"
[ $v = PASS ]
