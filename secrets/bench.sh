#!/bin/sh
# secrets/bench.sh up|down|restart|ps - OpenBao 2.7.0 in DEVELOPMENT MODE, never production:
# in-memory storage, already unsealed, a fixed root token, no TLS. It forgets everything on
# restart, so secrets/apply.sh rebuilds it from this repository.
# Since the dynamic credentials lab: a stand-in shipments database (MariaDB 10.11) on an
# internal network that only OpenBao and the database share.
cd "$(dirname "$0")/.." || exit 1
IMG=quay.io/openbao/openbao:2.7.0
db() {
  docker network inspect sa-bao-net >/dev/null 2>&1 || docker network create --internal sa-bao-net >/dev/null
  mkdir -p secrets/.bench
  head -c 18 /dev/urandom | base64 | tr -d '/+=' > secrets/.bench/db-root
  head -c 18 /dev/urandom | base64 | tr -d '/+=' > secrets/.bench/db-setup
  docker run -d --name sa-bao-db --network sa-bao-net -e MARIADB_DATABASE=shipments \
    -e MARIADB_ROOT_PASSWORD="$(cat secrets/.bench/db-root)" mariadb:10.11 >/dev/null || exit 1
  for i in $(seq 90); do
    docker exec -e MYSQL_PWD="$(cat secrets/.bench/db-root)" sa-bao-db \
      mariadb -h sa-bao-db -u root -e "select 1" >/dev/null 2>&1 && break
    sleep 1
  done
  sh secrets/db.sh root "create table shipment (id varchar(12) primary key, status varchar(20));
    insert into shipment values ('KF-1001','in transit'), ('KF-1002','delivered');
    create user 'bao-admin'@'%' identified by '$(cat secrets/.bench/db-setup)';
    grant all privileges on *.* to 'bao-admin'@'%' with grant option;" || exit 1
  echo "sa-bao-db up on sa-bao-net only (no published port)"
}
up() {
  CONF=""
  [ -f secrets/bao.hcl ] && CONF="-config=/bench/bao.hcl"
  docker run -d --name sa-bao --cap-add IPC_LOCK -p 127.0.0.1:8200:8200 \
    -v "$PWD/secrets:/bench:ro" $IMG server -dev -dev-root-token-id=dev-only-root \
    -dev-listen-address=0.0.0.0:8200 $CONF >/dev/null || exit 1
  docker network connect sa-bao-net sa-bao
  for i in $(seq 30); do sh secrets/bao.sh admin status >/dev/null 2>&1 && break; sleep 1; done
  echo "sa-bao up on 127.0.0.1:8200 (development mode)"
}
down() { docker rm -f sa-bao sa-bao-db >/dev/null 2>&1; docker network rm sa-bao-net >/dev/null 2>&1; }
case "$1" in
  up) db && up ;;
  down) down; echo "sa-bao and sa-bao-db removed" ;;
  restart) down; db && up ;;
  ps) docker ps --filter name=^sa-bao --format '{{.Names}}  {{.Ports}}' ;;
esac
