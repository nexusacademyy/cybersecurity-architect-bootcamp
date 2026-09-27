#!/bin/sh
# cli.sh - the Kyverno CLI, pinned, run in a container against this repo (read-only). No cluster needed.
exec docker run --rm -v "$PWD":/r:ro -w /r reg.kyverno.io/kyverno/kyverno-cli:v1.19.1 "$@"
