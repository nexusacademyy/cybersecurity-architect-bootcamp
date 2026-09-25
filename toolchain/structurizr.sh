#!/bin/bash
# Structurizr commands from the pinned image: offline, as you, on this folder.
set -o pipefail
docker run --rm --network none -u "$(id -u):$(id -g)" -v "$PWD":/w -w /w \
  structurizr/structurizr:2026.09.19 "$@" 2>&1 | sed 's/^.* -- //'
