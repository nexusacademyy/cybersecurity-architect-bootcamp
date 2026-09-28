#!/bin/sh
# carried.sh - review items every controls/ change carries: the open parameters.
YQ=mikefarah/yq:4.53.6
y() { docker run --rm -i --network none $YQ -o=json . < "$1"; }
m=$(y controls/matrix.yaml) && p=$(y controls/params.yaml) || exit 2
exec python3 review/carried.py "$m" "$p"
