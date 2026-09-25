#!/bin/sh
# adm.sh - every ADM phase must point at real, current files here,
# and every top-level directory must belong to at least one phase.
YQ=mikefarah/yq:4.53.6
m=$(docker run --rm -i --network none $YQ -o=json . < adm/map.yaml) || exit 2
exec python3 checks/adm.py "$m" "$@"
