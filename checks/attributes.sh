#!/bin/sh
# attributes.sh - the attribute profile must be complete, traced and versioned.
# yq (pinned) turns the YAML into JSON with no network; attributes.py judges it.
YQ=mikefarah/yq:4.53.6; f=attributes/profile.yaml
now=$(docker run --rm -i --network none $YQ -o=json . < $f) || exit 2
old=$(git show HEAD:$f 2>/dev/null | docker run --rm -i --network none $YQ -o=json . 2>/dev/null)
exec python3 checks/attributes.py "$now" "${old:-null}"
