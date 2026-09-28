#!/bin/sh
# options.sh - score one decision's options file; yq (pinned) reads it with no network.
[ -f "$1" ] || { echo "usage: sh checks/options.sh decisions/options/<file>.yaml"; exit 2; }
o=$(docker run --rm -i --network none mikefarah/yq:4.53.6 -o=json . < "$1") || exit 2
exec python3 checks/options.py "$o"
