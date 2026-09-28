#!/bin/sh
# review.sh [--base BRANCH] | carried - the review checklist, run on a design branch.
cd "$(dirname "$0")/.." || exit 2
j=$(docker run --rm -i --network none mikefarah/yq:4.53.6 -o=json . < review/checklist.yaml) || exit 2
exec python3 review/review.py "$j" "$@"
