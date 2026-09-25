#!/bin/sh
# bench.sh up|down|ps - mutual TLS between the Shipment API and Dispatch, one Envoy
# sidecar beside each, sharing its network namespace. Needs the network bench up.
P=$(cd "$(dirname "$0")" && pwd)
L="--label sa.bench=mtls"
case "$1" in
up)
  sh "$0" down >/dev/null
  sh "$P/certs.sh" || exit 1
  for s in dispatch api; do
    docker run -d $L --name "sa-$s-sidecar" --network "container:sa-$s" -v "$P:/etc/mtls:ro" \
      -v "$P/.bench:/pki:ro" envoyproxy/envoy:v1.39.1 -c "/etc/mtls/sidecar-$s.yaml" \
      --log-level warn >/dev/null
  done
  sleep 2; sh "$0" ps ;;
down)
  docker rm -f sa-dispatch-sidecar sa-api-sidecar >/dev/null 2>&1
  echo "mtls bench down" ;;
ps)
  docker ps --filter label=sa.bench=mtls --format '{{.Names}}\t{{.Status}}' ;;
*) echo "usage: bench.sh up|down|ps"; exit 2 ;;
esac
