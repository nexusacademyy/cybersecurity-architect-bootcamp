#!/bin/sh
# k.sh - kubectl for the sa-k8s bench, with no kubectl on the host.
# Runs the node image's own kubectl; a file given with -f goes in on stdin.
N=sa-k8s-control-plane
f=""; prev=""
for a in "$@"; do
  shift
  if [ "$prev" = "-f" ]; then f=$a; set -- "$@" -; else set -- "$@" "$a"; fi
  prev=$a
done
[ -n "$f" ] && exec docker exec -i "$N" kubectl "$@" < "$f"
exec docker exec "$N" kubectl "$@"
