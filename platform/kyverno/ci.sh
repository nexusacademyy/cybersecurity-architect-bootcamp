#!/bin/sh
# ci.sh - the CI gate: the probe manifests against the Kyverno policy, offline. No cluster needed.
sh platform/kyverno/cli.sh apply platform/kyverno/disallow-privileged.yaml --resource platform/probes/
rc=$?; echo "kyverno gate exit code: $rc"; exit $rc
