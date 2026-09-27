#!/bin/sh
# gate.sh <name> [reference] [check] - the platform's deploy path. DENY BY DEFAULT.
# It asks the ARTEFACT, never the repository's copy of anything:
#  0  which digest does the requested reference point at NOW? (asked of the registry)
#  1  does a signature on THAT digest verify with the committed public key?
#  2  does a signed CycloneDX attestation verify, and does its SBOM name that digest?
# Both yes -> start the container BY DIGEST. Any no -> start nothing, exit 1.
# "check" answers the questions and deploys nothing (used by checks/deploygate.py).
cd "$(dirname "$0")/.."
repo=$(grep "^$1|" supply-chain/images.conf | cut -d'|' -f4)
tag=$(grep "^$1|" supply-chain/images.conf | cut -d'|' -f3)
ref=${2:-$repo:${tag#*:}}
case $ref in
  *@sha256:*) digest=${ref#*@} ;;
  *) host=${ref%%/*}; path=${ref#*/}; path=${path%:*}
     digest=$(curl -s -I -H 'Accept: application/vnd.oci.image.index.v1+json' \
       -H 'Accept: application/vnd.oci.image.manifest.v1+json' \
       -H 'Accept: application/vnd.docker.distribution.manifest.v2+json' \
       "http://$host/v2/$path/manifests/${ref##*:}" | tr -d '\r' \
       | awk -F': ' 'tolower($1)=="docker-content-digest"{print $2}') ;;
esac
short=$(echo "$digest" | cut -c1-19)
echo "request      $ref"
[ -n "$digest" ] || { echo "resolves     nothing - the registry does not know it"; echo "decision     DENY"; exit 1; }
echo "resolves     $short... (asked the registry)"
pin="$repo@$digest"
mkdir -p supply-chain/out
sh supply-chain/cosign.sh verify --key supply-chain/cosign.pub --insecure-ignore-tlog=true "$pin" \
  > supply-chain/out/gate-sig.txt 2>&1
if [ $? -eq 0 ]; then s=PASS; sw="verified with supply-chain/cosign.pub"
else s=FAIL; sw=$(grep -m1 -i 'error' supply-chain/out/gate-sig.txt | sed 's/^Error: //; s/.*could not verify envelope: //; s/: *$//' | cut -c1-70); fi
sh supply-chain/cosign.sh verify-attestation --key supply-chain/cosign.pub --type cyclonedx \
  --insecure-ignore-tlog=true "$pin" > supply-chain/out/gate-att.txt 2>&1
arc=$?
names=$(grep -m1 '^{' supply-chain/out/gate-att.txt | jq -r .payload 2>/dev/null | base64 -d 2>/dev/null \
  | jq -r .predicate.metadata.component.version 2>/dev/null)
if [ $arc -eq 0 ] && [ "$names" = "$digest" ]; then a=PASS; aw="CycloneDX SBOM names $short"
elif [ $arc -eq 0 ]; then a=FAIL; aw="SBOM names a different image: $(echo "$names" | cut -c1-19)"
else a=FAIL; aw=$(grep -m1 -i 'error' supply-chain/out/gate-att.txt | sed 's/^Error: //; s/.*could not verify envelope: //; s/: *$//' | cut -c1-70); fi
echo "1 signature   $s  $sw"
echo "2 attestation $a  $aw"
if [ $s != PASS ] || [ $a != PASS ]; then echo "decision     DENY - nothing started, exit 1"; exit 1; fi
[ "$3" = check ] && { echo "decision     ALLOW (check only - nothing started)"; exit 0; }
line=$(grep "^$1|" deploy/deploy.conf); name=$(echo "$line" | cut -d'|' -f2); port=$(echo "$line" | cut -d'|' -f3)
docker rm -f "$name" >/dev/null 2>&1
id=$(docker run -d --name "$name" -p "$port" "$pin" | cut -c1-12)
echo "decision     ALLOW - started $name by digest (container $id)"
