#!/bin/sh
# params.sh - Kestrel's parameter values, checked against the pinned catalogue.
YQ=mikefarah/yq:4.53.6
y() { docker run --rm -i --network none $YQ -o=json . < "$1"; }
m=$(y controls/matrix.yaml) && p=$(y controls/params.yaml) || exit 2
exec python3 checks/params.py "$m" "$p"
