#!/bin/sh
# heat.sh - the heat table is GENERATED from the register and the board's appetite.
#   sh checks/heat.sh --write   write risk/heat-table.md
#   sh checks/heat.sh --check   fail if risk/heat-table.md is not what the register gives now
YQ=mikefarah/yq:4.53.6; reg=risk/register.yaml
[ "$1" = "--register" ] && { reg=$2; shift 2; }
y() { docker run --rm -i --network none $YQ -o=json . < "$1"; }
r=$(y "$reg") || exit 2; a=$(y risk/appetite.yaml) || exit 2
exec python3 checks/heat.py "$r" "$a" "$@"
