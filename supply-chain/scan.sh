#!/bin/sh
# scan.sh status | <name> [gate] - the pinned Grype reads the committed SBOM, not the image.
# Its vulnerability database lives in the sa-grype-db volume and is NOT updated by a scan,
# so a scan repeats exactly until someone refreshes the database on purpose.
cd "$(dirname "$0")/.."
G="docker run --rm -v sa-grype-db:/db -e GRYPE_DB_CACHE_DIR=/db -e GRYPE_DB_AUTO_UPDATE=false"
G="$G -v $PWD:/r:ro -w /r anchore/grype:v0.119.0"
if [ "$1" = status ]; then $G db status | grep -E '^(Schema|Built|Status)'; exit 0; fi
mkdir -p supply-chain/out
if [ "$2" = gate ]; then
  $G "sbom:supply-chain/sbom/$1.cdx.json" -c supply-chain/grype.yaml -q -o json > "supply-chain/out/$1.gate.json"
  rc=$?
  python3 supply-chain/findings.py "$1" gate
  echo "gate exit code: $rc"
  exit $rc
fi
$G "sbom:supply-chain/sbom/$1.cdx.json" -q -o json > "supply-chain/out/$1.grype.json"
python3 supply-chain/findings.py "$1"
