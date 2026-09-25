#!/bin/sh
# Trivy misconfiguration scan of this repository's IaC. The checks bundle is
# pinned: fetched once into the cache, never updated during a scan.
run() {
  docker run --rm -u "$(id -u):$(id -g)" -v "$HOME/sa-lab/trivy-cache:/cache" -v "$PWD:/w" \
    -w /w aquasec/trivy:0.74.0 --cache-dir /cache config --skip-check-update -q "$@" iac
}
if [ "$1" = table ]; then shift; run "$@"; exit 0; fi
mkdir -p scanners/out
run -f json "$@" > scanners/out/trivy.json
python3 scanners/summary.py trivy scanners/out/trivy.json
