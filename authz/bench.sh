#!/bin/sh
# bench.sh up|down|ps - OpenFGA 1.21 in DEVELOPMENT MODE, this machine only.
# Development mode is never production: production adds a persistent
# datastore, API authentication and TLS.
case "$1" in
up)
  docker run -d --name sa-fga -m 256m -p 127.0.0.1:8280:8080 openfga/openfga:v1.21.0 run \
    --playground-enabled=false >/dev/null || exit 1
  i=0
  until curl -sf -o /dev/null http://127.0.0.1:8280/healthz; do
    i=$((i+1)); [ $i -gt 30 ] && { echo "sa-fga did not start"; exit 1; }; sleep 1
  done
  docker logs sa-fga 2>&1 | grep -o -E "using 'memory'.*|authentication is disabled|HTTP TLS is disabled"
  echo "sa-fga up: http://127.0.0.1:8280 (development mode)" ;;
down) docker rm -f sa-fga >/dev/null 2>&1; echo "sa-fga down" ;;
ps) docker ps --filter name=sa-fga --format '{{.Names}}  {{.Image}}  {{.Status}}' ;;
*) echo "usage: bench.sh up|down|ps"; exit 2 ;;
esac
