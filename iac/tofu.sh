#!/bin/sh
# OpenTofu in a container, run as you. No cloud: placeholder keys only.
# "offline" runs it with no network at all, so no provider API can be reached.
NET=bridge; [ "$1" = offline ] && { NET=none; shift; }
exec docker run --rm --network "$NET" -u "$(id -u):$(id -g)" -e HOME=/tmp \
  -e TF_PLUGIN_CACHE_DIR=/plugins -v "$HOME/sa-lab/tofu-plugins:/plugins" \
  -e AWS_ACCESS_KEY_ID=placeholder -e AWS_SECRET_ACCESS_KEY=placeholder \
  -v "$PWD/iac:/iac" -w /iac/envs/prod ghcr.io/opentofu/opentofu:1.12.6 "$@"
