#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
"$ROOT_DIR/scripts/gen-server-cert.sh"

if docker ps --format '{{.Names}}' | grep -Fxq "${PROXY_CONTAINER_NAME:-vllm-proxy}"; then
  docker restart "${PROXY_CONTAINER_NAME:-vllm-proxy}" >/dev/null
  echo "Restarted ${PROXY_CONTAINER_NAME:-vllm-proxy} to pick up rotated cert"
else
  echo "Proxy container not running; start it to use new cert"
fi
