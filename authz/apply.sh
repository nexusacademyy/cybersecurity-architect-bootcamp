#!/bin/sh
# apply.sh - the model is code. Replace the bench store with one built from
# model.fga and the bench tuples. (Deleting a store is a bench move only.)
set -e
d=$(dirname "$0"); mkdir -p "$d/.bench"
[ -f "$d/.bench/store.id" ] && sh "$d/fga.sh" store delete --force >/dev/null 2>&1 || true
rm -f "$d/.bench/store.id"
sh "$d/fga.sh" store create --name kestrel-shipments --model model.fga > "$d/.bench/store.json"
jq -r .store.id "$d/.bench/store.json" > "$d/.bench/store.id"
echo "store kestrel-shipments created, model from model.fga"
sh "$d/fga.sh" tuple write --file tuples.yaml | jq -r '"tuples written: \(.successful_count)  failed: \(.failed_count)"'
