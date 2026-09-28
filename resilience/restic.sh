#!/bin/sh
# restic.sh - run restic against the backup store with the backup runner's own access.
cd "$(dirname "$0")" || exit 2
. ./lib.sh
rs "$@"
