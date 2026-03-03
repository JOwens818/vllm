#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  set -a; source "$ENV_FILE"; set +a
fi

: "${VLLM_CONTAINER_NAME:=vllm-server}"
: "${PROXY_CONTAINER_NAME:=vllm-proxy}"
: "${TAIL_LINES:=100}"

echo "== $VLLM_CONTAINER_NAME =="
docker logs --tail "$TAIL_LINES" "$VLLM_CONTAINER_NAME" 2>&1 || true

echo
echo "== $PROXY_CONTAINER_NAME =="
docker logs --tail "$TAIL_LINES" "$PROXY_CONTAINER_NAME" 2>&1 || true
