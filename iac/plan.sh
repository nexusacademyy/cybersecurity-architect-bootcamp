#!/bin/sh
# The plan as JSON, made OFFLINE (no network, placeholder keys, never
# applied). The binary plan never leaves the container; the JSON lands in
# scanners/out/plan.json, which is not committed.
mkdir -p scanners/out
docker run --rm --network none -u "$(id -u):$(id -g)" -e HOME=/tmp \
  -e TF_PLUGIN_CACHE_DIR=/plugins -v "$HOME/sa-lab/tofu-plugins:/plugins" \
  -e AWS_ACCESS_KEY_ID=placeholder -e AWS_SECRET_ACCESS_KEY=placeholder \
  -v "$PWD/iac:/iac" -w /iac/envs/prod --entrypoint sh ghcr.io/opentofu/opentofu:1.12.6 \
  -c 'tofu plan -no-color -out=/tmp/p > /dev/null && tofu show -json /tmp/p' > scanners/out/plan.json
python3 scanners/plan.py
