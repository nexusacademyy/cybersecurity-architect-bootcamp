#!/bin/sh
# bench.sh up|down|ps - the egress proxy for Kestrel Freight (fictional).
# Envoy in the edge zone; the Partner Exchange reaches it over its own conduit.
# sa-outside STANDS IN for the internet: it holds stand-ins WE run, named like
# a partner carrier, a customs broker and one host nobody allowed. Bench only.
P=$(cd "$(dirname "$0")" && pwd)
L="--label sa.bench=egress"
case "$1" in
up)
  sh "$0" down >/dev/null
  docker network create $L sa-outside >/dev/null
  for s in kite:carrier.kite-haulage.example harbour:api.harbour-brokers.example \
           unlisted:files.unlisted.example; do
    docker run -d $L --name "sa-${s%%:*}" --network sa-outside --network-alias "${s#*:}" \
      -v "$P/../network:/n:ro" python:3.12-alpine python3 /n/standin.py "${s#*:}" >/dev/null
  done
  docker run -d $L --name sa-egress --network sa-edge -v "$P:/etc/egress:ro" \
    envoyproxy/envoy:v1.39.1 -c /etc/egress/envoy.yaml --log-level warn --file-flush-interval-msec 200 >/dev/null
  docker network connect sa-c-exchange-egress sa-egress
  docker network connect sa-outside sa-egress
  sleep 2; sh "$0" ps ;;
down)
  docker rm -f sa-egress sa-kite sa-harbour sa-unlisted >/dev/null 2>&1
  docker network rm sa-outside >/dev/null 2>&1
  echo "egress bench down" ;;
ps)
  docker ps --filter label=sa.bench=egress --format '{{.Names}}\t{{.Networks}}' ;;
*) echo "usage: bench.sh up|down|ps"; exit 2 ;;
esac
