#!/bin/sh
# probe.sh NAMESPACE PROBE [--real] - applies one probe pod. Default is a SERVER DRY RUN:
# the API server runs admission and stores nothing. Long lines are folded to fit the screen.
m=--dry-run=server; [ "$3" = "--real" ] && m=--dry-run=none
sh platform/k.sh apply -n "$1" $m -f "platform/probes/$2.yaml" 2>&1 | fold -s -w 99
