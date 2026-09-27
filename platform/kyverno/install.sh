#!/bin/sh
# install.sh - Kyverno 1.19.1 from the project's own release manifest, kept beside the repo, pinned by hash.
# Images were loaded into the node beforehand (no registry pulls on the bench).
sha256sum -c platform/kyverno/manifest.sha256 || exit 1
sh platform/k.sh create -f ../kyverno/install-1.19.1.yaml 2>&1 | grep -c ' created$' | sed 's/$/ objects created/'
sh platform/k.sh -n kyverno rollout status deploy --timeout=180s
