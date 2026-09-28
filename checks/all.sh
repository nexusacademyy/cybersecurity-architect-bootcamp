#!/bin/sh
# all.sh [design|controls|build|live ...] - every check in checks/all.conf, in one place.
cd "$(dirname "$0")/.." || exit 2
exec python3 checks/all.py "$@"
