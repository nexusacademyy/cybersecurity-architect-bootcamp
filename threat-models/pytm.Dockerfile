# threat-models/pytm.Dockerfile - OWASP pytm and Graphviz, pinned. The host needs only Docker.
FROM python:3.12-slim
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends graphviz >/dev/null \
 && rm -rf /var/lib/apt/lists/*
RUN pip install -q --no-cache-dir pytm==1.4.0
WORKDIR /repo
