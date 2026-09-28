#!/bin/sh
# trestle.sh - compliance-trestle 5.1.0 from a local pinned image; its workspace is oscal/.
cd "$(dirname "$0")/.." || exit 2
exec docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD:/work" -w /work/oscal \
  sa-trestle:5.1.0 "$@"
