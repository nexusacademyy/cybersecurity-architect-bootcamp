#!/bin/sh
# bench.sh up|down|ps - the zero trust bench for Kestrel Freight (fictional).
# PEP = Envoy, PDP = OPA with its Envoy plugin, and a STAND-IN for the
# Shipment API. The stand-in has no published port: the only way in is the PEP.
P=$(cd "$(dirname "$0")" && pwd)
L="--label sa.bench=zt"
case "$1" in
up)
  sh "$P/keys.sh" || exit 1
  docker network create $L sa-zt-front >/dev/null
  docker network create $L --internal sa-zt-back >/dev/null
  docker run -d $L --name sa-shipment-api --network sa-zt-back \
    -v "$P/pep/upstream.py:/app.py:ro" python:3.12-alpine python3 /app.py >/dev/null
  docker run -d $L --name sa-pdp --network sa-zt-back -v "$P:/policy:ro" \
    openpolicyagent/opa:1.21.0-envoy run --server --addr=127.0.0.1:8181 \
    --config-file=/policy/pdp/opa.yaml --watch /policy/zt /policy/.bench/idp.json >/dev/null
  docker run -d $L --name sa-pep --network sa-zt-front -p 127.0.0.1:9480:8000 \
    -p 127.0.0.1:9443:8443 -v "$P/pep:/etc/pep:ro" -v "$P/.bench/pki:/etc/pki:ro" \
    envoyproxy/envoy:v1.39.1 -c /etc/pep/envoy.yaml --log-level warn >/dev/null
  docker network connect sa-zt-back sa-pep
  sleep 3; sh "$0" ps ;;
down)
  docker rm -f sa-pep sa-pdp sa-shipment-api >/dev/null 2>&1
  docker network rm sa-zt-front sa-zt-back >/dev/null 2>&1
  echo "bench down" ;;
ps)
  docker ps --filter label=sa.bench=zt --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' ;;
*) echo "usage: bench.sh up|down|ps"; exit 2 ;;
esac
