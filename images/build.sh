#!/bin/sh
# build.sh <name> <tag> - build an image REPEATABLY: the same inputs give the same image ID.
# SOURCE_DATE_EPOCH=0 fixes the creation time; --provenance=false drops BuildKit's automatic
# provenance record, whose timestamp makes every build a new image. Provenance: see SLSA.
cd "$(dirname "$0")/.."
docker build -q --provenance=false --build-arg SOURCE_DATE_EPOCH=0 -t "$2" "images/$1"
