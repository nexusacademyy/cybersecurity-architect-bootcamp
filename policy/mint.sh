#!/bin/sh
# mint.sh NAME SUB ROLE ORG [SECONDS] - a TEST token signed with this bench's key,
# saved as .bench/NAME.jwt. No identity provider yet: Section 9 brings one.
B=$(cd "$(dirname "$0")" && pwd)/.bench
k=$(printf %s "$(cat "$B/key")" | base64 -w0 | tr '+/' '-_' | tr -d '=')
exp=$(( $(date +%s) + ${5:-3600} ))
c="{\"iss\":\"kestrel-bench\",\"sub\":\"$2\",\"role\":\"$3\",\"org\":\"$4\",\"exp\":$exp}"
docker run --rm --network none openpolicyagent/opa:1.21.0 eval -f raw \
  "io.jwt.encode_sign({\"alg\":\"HS256\",\"typ\":\"JWT\"},$c,{\"kty\":\"oct\",\"k\":\"$k\"})" \
  > "$B/$1.jwt" && echo "$1: sub=$2 role=$3 org=$4 expires in ${5:-3600}s"
