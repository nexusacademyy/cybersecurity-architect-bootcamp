#!/bin/sh
# secrets/db.sh app|setup|root "<sql>" - SQL against the stand-in shipments database, over the
# network, as: app = the last dynamic credential (secrets/.bench/creds.json), setup = bao-admin's
# SETUP password, root = the bench's own database root (bench housekeeping only).
cd "$(dirname "$0")/.." || exit 1
case "$1" in
  app) U=$(jq -r .data.username secrets/.bench/creds.json); P=$(jq -r .data.password secrets/.bench/creds.json) ;;
  setup) U=bao-admin; P=$(cat secrets/.bench/db-setup) ;;
  root) U=root; P=$(cat secrets/.bench/db-root) ;;
esac
docker exec -e MYSQL_PWD="$P" sa-bao-db mariadb -h sa-bao-db -u "$U" shipments -e "$2" 2>&1 | fold -w 100 -s
