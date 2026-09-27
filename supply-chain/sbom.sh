#!/bin/sh
# sbom.sh <name> [spdx] - inventory the BUILT image with the pinned Syft.
# The CycloneDX SBOM records the image ID it describes, so a rebuild makes it stale.
set -e
cd "$(dirname "$0")/.."
line=$(grep "^$1|" supply-chain/images.conf) || { echo "no image '$1' in images.conf"; exit 1; }
tag=$(echo "$line" | cut -d'|' -f3)
id=$(docker image inspect -f '{{.Id}}' "$tag")
SYFT="docker run --rm -e SYFT_FILE_METADATA_SELECTION=none"
SYFT="$SYFT -v /var/run/docker.sock:/var/run/docker.sock anchore/syft:v1.52.0 scan docker:$tag -q"
if [ "$2" = spdx ]; then
  mkdir -p supply-chain/out
  $SYFT -o spdx-json > "supply-chain/out/$1.spdx.json"
  echo "wrote supply-chain/out/$1.spdx.json (out/ is not committed)"
  exit 0
fi
mkdir -p supply-chain/sbom
$SYFT --source-name "$1" --source-version "$id" -o cyclonedx-json > "supply-chain/sbom/$1.cdx.json"
echo "wrote supply-chain/sbom/$1.cdx.json for $tag"
echo "image $(echo "$id" | cut -c1-19)  components: $(jq '.components|length' "supply-chain/sbom/$1.cdx.json")"
