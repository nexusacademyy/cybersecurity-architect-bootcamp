#!/bin/sh
# csf2.sh - Kestrel's controls against CSF 2.0 outcomes, through the matrix and NIST's references.
YQ=mikefarah/yq:4.53.6
y() { docker run --rm -i --network none $YQ -o=json . < "$1"; }
r=$(y controls/register.yaml) && m=$(y controls/matrix.yaml) || exit 2
c='{"controls": {}}'; [ -f controls/csf2/mapping.yaml ] && { c=$(y controls/csf2/mapping.yaml) || exit 2; }
exec python3 checks/csf2.py "$r" "$m" "$c" "$@"
