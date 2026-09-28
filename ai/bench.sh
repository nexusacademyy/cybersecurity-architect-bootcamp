#!/bin/sh
# ai/bench.sh up|down|gw - the model tier on an INTERNAL network: no route out,
# no port on the host. The gateway is the only way in (ADR-0033). Tool calls are
# decided by OPA on that same internal network (ADR-0034).
cd "$(dirname "$0")/.." || exit 2
M=/home/factory/labmodels; S=ghcr.io/ggml-org/llama.cpp:server-b11065
F=qwen2.5-1.5b-instruct-q4_k_m.gguf; P=python:3.12-slim
gw() {
  docker rm -f sa-ai-gw >/dev/null 2>&1
  docker run -d --name sa-ai-gw --network sa-ai-edge -p 127.0.0.1:8390:8390 \
    -v "$PWD/ai:/ai:ro" -v "$PWD/ai/.bench:/log" $P python3 -u /ai/gateway.py >/dev/null
  docker network connect sa-ai-net sa-ai-gw
  for i in $(seq 1 90); do curl -s -m 2 127.0.0.1:8390/health | grep -q ready && break; sleep 1; done
  echo "gateway sa-ai-gw: $(curl -s -m 2 127.0.0.1:8390/health)"
}
case "$1" in
up)
  mkdir -p ai/.bench && head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n' > ai/.bench/key
  docker network create --internal sa-ai-net >/dev/null
  docker network create sa-ai-edge >/dev/null
  docker run -d --name sa-llm --network sa-ai-net -v "$M:/models:ro" \
    $S -m /models/$F --host 0.0.0.0 --port 8080 -c 4096 -t 4 --jinja >/dev/null 2>&1
  echo "model sa-llm: started"; gw ;;
gw) gw ;;
opa)
  docker rm -f sa-ai-opa >/dev/null 2>&1
  docker run -d --name sa-ai-opa --network sa-ai-net -v "$PWD/ai/policy:/p:ro" \
    openpolicyagent/opa:1.21.0 run --server --addr 0.0.0.0:8181 \
    --set decision_logs.console=true --ignore='*_test.rego' /p >/dev/null
  sleep 2; echo "policy sa-ai-opa: $(docker inspect -f '{{.State.Status}}' sa-ai-opa)" ;;
down)
  docker rm -f sa-ai-gw sa-ai-opa sa-llm >/dev/null 2>&1
  docker network rm sa-ai-net sa-ai-edge >/dev/null 2>&1; echo "bench down" ;;
esac
