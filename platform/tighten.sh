#!/bin/sh
# tighten.sh NAMESPACE - would enforcing restricted break pods already running there?
# A server dry run of the label change: the API server checks the pods, changes nothing.
sh platform/k.sh label --dry-run=server --overwrite ns "$1" \
  pod-security.kubernetes.io/enforce=restricted 2>&1 | fold -s -w 99
