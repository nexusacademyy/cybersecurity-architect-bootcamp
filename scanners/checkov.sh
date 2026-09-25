#!/bin/sh
# Checkov on this repository's own IaC, nothing else. Full JSON: scanners/out/.
mkdir -p scanners/out
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/w" -w /w bridgecrew/checkov:3.3.19 \
  -d iac --quiet -o json "$@" > scanners/out/checkov.json
python3 scanners/summary.py checkov scanners/out/checkov.json
