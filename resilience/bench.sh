#!/bin/sh
# bench.sh up|store|down - the recovery bench (Kestrel Freight, fictional): sa-ship-db
# (MariaDB, generated shipments) and sa-backup-store (restic REST server, options from
# store.conf) on the internal network sa-backup-net. Keys live in .keys/ (git-ignored).
cd "$(dirname "$0")" || exit 2
. ./lib.sh
store() {
  . ./store.conf; opt=""; [ "$APPEND_ONLY" = yes ] && opt="--append-only"
  docker rm -f sa-backup-store >/dev/null 2>&1
  docker run -d --name sa-backup-store --network $NET -v sa-backup-data:/data \
    -e DISABLE_AUTHENTICATION=1 -e OPTIONS="$opt" $STORE >/dev/null || exit 1
  sleep 2; echo "backup store up       append-only: $APPEND_ONLY"
}
case "$1" in
up)
  mkdir -p .keys
  [ -s .keys/db.pass ] || head -c 18 /dev/urandom | base64 > .keys/db.pass
  [ -s .keys/restic.pass ] || head -c 24 /dev/urandom | base64 > .keys/restic.pass
  docker network create --internal $NET >/dev/null 2>&1
  docker run -d --name sa-ship-db --network $NET -v "$K:/keys:ro" -e MARIADB_DATABASE=kestrel \
    -e MARIADB_ROOT_PASSWORD_FILE=/keys/db.pass $DB >/dev/null || exit 1
  until q 'select 1' >/dev/null 2>&1; do sleep 1; done
  sql sa-ship-db < seed.sql || exit 1
  echo "shipment database up  rows: $(q 'select count(*) from shipments')"
  store ;;
store) store ;;
down)
  docker rm -f sa-ship-db sa-backup-store sa-restore-db >/dev/null 2>&1
  docker volume rm sa-backup-data >/dev/null 2>&1; docker network rm $NET >/dev/null 2>&1
  echo "bench down" ;;
esac
