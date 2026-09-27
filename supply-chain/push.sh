#!/bin/sh
# push.sh <name> - push the built image to the bench registry and RECORD ITS DIGEST in
# supply-chain/digests.conf. A tag can be moved by anyone who can push; the digest cannot.
set -e
cd "$(dirname "$0")/.."
line=$(grep "^$1|" supply-chain/images.conf)
tag=$(echo "$line" | cut -d'|' -f3); repo=$(echo "$line" | cut -d'|' -f4)
docker tag "$tag" "$repo:${tag#*:}"
docker push -q "$repo:${tag#*:}" >/dev/null
digest=$(docker image inspect -f '{{range .RepoDigests}}{{println .}}{{end}}' "$tag" | grep "^$repo@" | cut -d@ -f2)
touch supply-chain/digests.conf
grep -v "^$1|" supply-chain/digests.conf > supply-chain/digests.tmp || true
echo "$1|$repo@$digest" >> supply-chain/digests.tmp && mv supply-chain/digests.tmp supply-chain/digests.conf
echo "pushed $repo:${tag#*:}"
echo "digest $(echo "$digest" | cut -c1-19) recorded in supply-chain/digests.conf"
