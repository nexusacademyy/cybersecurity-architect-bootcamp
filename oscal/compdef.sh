#!/bin/sh
# compdef.sh - write the OSCAL component definition from the register, the matrix and params.yaml.
YQ=mikefarah/yq:4.53.6
y() { docker run --rm -i --network none $YQ -o=json . < "$1"; }
r=$(y controls/register.yaml) && m=$(y controls/matrix.yaml) && p=$(y controls/params.yaml) || exit 2
t=$(git log -1 --format=%cI -- controls/matrix.yaml)
exec python3 oscal/compdef.py "$r" "$m" "$p" "$t"
