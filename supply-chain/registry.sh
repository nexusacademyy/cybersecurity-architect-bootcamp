#!/bin/sh
# registry.sh up|down - bench registry sa-registry on 127.0.0.1:5000.
# registry.sh tags [repo] - list a repository's tags; for a tag named after a digest, count the
# Sigstore bundles (signatures, attestations) cosign stored there.
# No TLS and no authentication: a bench stand-in, never production.
R=http://127.0.0.1:5000/v2/${2:-kestrel/shipment-api}
case "$1" in
  up) docker rm -f sa-registry >/dev/null 2>&1
      docker run -d --name sa-registry -p 127.0.0.1:5000:5000 mirror.gcr.io/library/registry:2 >/dev/null
      sleep 2; curl -s -o /dev/null -w "registry: HTTP %{http_code}\n" http://127.0.0.1:5000/v2/ ;;
  tags) for t in $(curl -s "$R/tags/list" | jq -r '.tags[]'); do
        case $t in
          sha256-*) n=$(curl -s -H 'Accept: application/vnd.oci.image.index.v1+json' "$R/manifests/$t" \
                      | jq '[.manifests[] | select(.artifactType | test("sigstore"))] | length')
                    echo "$(echo "$t" | cut -c1-19)...  sigstore bundles: $n" ;;
          *) echo "$t" ;;
        esac
      done ;;
  down) docker rm -f sa-registry >/dev/null 2>&1; echo "registry: removed" ;;
esac
