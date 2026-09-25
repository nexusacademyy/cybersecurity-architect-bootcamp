#!/bin/sh
# Structurizr local mode on model/. Local mode has NO login: loopback only.
# decisions/ is mounted read-only beside it, so the model can import our ADRs.
docker run -d --name sa-structurizr -u "$(id -u):$(id -g)" -p 127.0.0.1:8093:8080 \
  -v "$PWD/model":/usr/local/structurizr -v "$PWD/decisions":/usr/local/decisions:ro \
  structurizr/structurizr:2026.09.19 local >/dev/null || exit 1
until curl -sf -o /dev/null http://127.0.0.1:8093/workspace/1; do sleep 1; done
echo "sa-structurizr: model/ on http://127.0.0.1:8093 (loopback only)"
