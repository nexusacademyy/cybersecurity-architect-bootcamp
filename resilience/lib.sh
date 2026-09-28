# lib.sh - sourced by the resilience scripts. Bench only: no TLS, no auth on the store.
DB=mariadb:10.11; STORE=restic/rest-server:0.14.0; RESTIC=restic/restic:0.19.1; NET=sa-backup-net
K="$PWD/.keys"
sql() { docker exec -i "$1" sh -c 'mariadb -N -B -uroot -p"$(cat /keys/db.pass)" kestrel'; }
q() { echo "$1" | sql sa-ship-db; }
rx() { echo "$1" | sql sa-restore-db; }
rs() { docker run --rm -i --network $NET --hostname backup-runner -v "$K:/keys:ro" \
  -e RESTIC_REPOSITORY=rest:http://sa-backup-store:8000/kestrel \
  -e RESTIC_PASSWORD_FILE=/keys/restic.pass $RESTIC "$@"; }
