#!/bin/sh
# ai/switch.sh off|on - the assistant's tools switch (ADR-0040, ai/INCIDENT.md).
# Off: every tool call is denied by policy; the assistant still answers without tools.
cd "$(dirname "$0")/.." || exit 2
case "$1" in off|on) ;; *) echo "usage: sh ai/switch.sh off|on"; exit 2 ;; esac
exec docker exec sa-ai-gw python3 /ai/switch.py "$1" security-team
