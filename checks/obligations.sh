#!/bin/sh
# obligations.sh - controls/obligations.yaml, and driver D5 in the attribute profile.
cd "$(dirname "$0")/.." || exit 2
y() { docker run --rm -i --network none mikefarah/yq:4.53.6 -o=json . < "$1"; }
o=$(y controls/obligations.yaml) && p=$(y attributes/profile.yaml) || exit 2
exec python3 checks/obligations.py "$o" "$p"
