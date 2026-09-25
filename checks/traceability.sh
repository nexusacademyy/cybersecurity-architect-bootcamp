#!/bin/sh
# traceability.sh - every control must trace to a business attribute, and back.
# yq (pinned) reads both YAML files with no network; traceability.py judges them.
YQ=mikefarah/yq:4.53.6
p=$(docker run --rm -i --network none $YQ -o=json . < attributes/profile.yaml) || exit 2
c=$(docker run --rm -i --network none $YQ -o=json . < controls/register.yaml) || exit 2
exec python3 checks/traceability.py "$p" "$c" "$@"
