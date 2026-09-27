#!/bin/sh
# bench.sh up|down|restart|ps - the API gateway bench. Only the gateway publishes a port.
# The stand-in service sits on an internal network; the gateway fetches the realm's
# signing keys from sa-idp (identity/bench.sh must be up first).
d=$(cd "$(dirname "$0")" && pwd)
case "$1" in
up)
  docker network create sa-gw-front >/dev/null && docker network create --internal sa-gw-back >/dev/null || exit 1
  docker network connect sa-gw-back sa-idp || exit 1
  docker run -d --name sa-gw-api --network sa-gw-back -v "$d/service.py:/app/service.py:ro" \
    python:3.12-slim python3 -u /app/service.py >/dev/null || exit 1
  docker run -d --name sa-gw --network sa-gw-front -p 127.0.0.1:9580:8000 -p 127.0.0.1:9581:9901 \
    -v "$d/envoy.yaml:/etc/envoy/envoy.yaml:ro" envoyproxy/envoy:v1.39.1 -c /etc/envoy/envoy.yaml >/dev/null || exit 1
  docker network connect sa-gw-back sa-gw || exit 1
  i=0
  until curl -sf -o /dev/null http://127.0.0.1:9581/ready; do
    i=$((i+1)); [ $i -gt 30 ] && { echo "sa-gw did not start"; exit 1; }; sleep 1
  done
  echo "sa-gw up: http://127.0.0.1:9580 -> sa-gw-api (internal only)" ;;
down)
  docker rm -f sa-gw sa-gw-api >/dev/null 2>&1
  docker network disconnect sa-gw-back sa-idp >/dev/null 2>&1
  docker network rm sa-gw-front sa-gw-back >/dev/null 2>&1; echo "gateway bench down" ;;
restart)
  docker restart sa-gw >/dev/null || exit 1; i=0
  until curl -sf -o /dev/null http://127.0.0.1:9581/ready; do
    i=$((i+1)); [ $i -gt 30 ] && { echo "sa-gw did not restart"; exit 1; }; sleep 1
  done
  echo "sa-gw restarted with $(basename "$d")/envoy.yaml" ;;
ps) docker ps --filter name=sa-gw --format '{{.Names}}  {{.Ports}}' ;;
*) echo "usage: bench.sh up|down|restart|ps"; exit 2 ;;
esac
