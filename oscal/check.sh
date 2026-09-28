#!/bin/sh
# check.sh - the component definition against trestle's catalogue, the register and the C4 model.
r=$(docker run --rm -i --network none mikefarah/yq:4.53.6 -o=json . < controls/register.yaml) || exit 2
exec python3 oscal/check.py "$r" "$@"
