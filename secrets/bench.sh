#!/bin/sh
# secrets/bench.sh up|down|restart|ps - OpenBao 2.7.0 in DEVELOPMENT MODE, never production:
# in-memory storage, already unsealed, a fixed root token, no TLS. It forgets everything on
# restart, so secrets/apply.sh rebuilds it from this repository.
cd "$(dirname "$0")/.." || exit 1
IMG=quay.io/openbao/openbao:2.7.0
up() {
  CONF=""
  [ -f secrets/bao.hcl ] && CONF="-config=/bench/bao.hcl"
  docker run -d --name sa-bao --cap-add IPC_LOCK -p 127.0.0.1:8200:8200 \
    -v "$PWD/secrets:/bench:ro" $IMG server -dev -dev-root-token-id=dev-only-root \
    -dev-listen-address=0.0.0.0:8200 $CONF >/dev/null || exit 1
  for i in $(seq 30); do sh secrets/bao.sh admin status >/dev/null 2>&1 && break; sleep 1; done
  echo "sa-bao up on 127.0.0.1:8200 (development mode)"
}
case "$1" in
  up) up ;;
  down) docker rm -f sa-bao >/dev/null 2>&1; echo "sa-bao removed" ;;
  restart) docker rm -f sa-bao >/dev/null 2>&1; up ;;
  ps) docker ps --filter name=^sa-bao --format '{{.Names}}  {{.Ports}}' ;;
esac
