#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  set -a; source "$ENV_FILE"; set +a
fi

: "${VLLM_CONTAINER_NAME:=vllm-server}"
: "${PROXY_CONTAINER_NAME:=vllm-proxy}"
: "${PROXY_HTTPS_PORT:=443}"
: "${VLLM_HOST_BIND:=127.0.0.1}"
: "${VLLM_HOST_PORT:=8000}"

echo "Container status:"
docker ps -a --filter "name=^${VLLM_CONTAINER_NAME}$" --filter "name=^${PROXY_CONTAINER_NAME}$" --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'

echo
echo "Expected endpoints:"
echo "- vLLM local: http://${VLLM_HOST_BIND}:${VLLM_HOST_PORT}"
echo "- HTTPS proxy: https://<host>:${PROXY_HTTPS_PORT}"
