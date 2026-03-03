#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  set -a; source "$ENV_FILE"; set +a
fi

: "${VLLM_CONTAINER_NAME:=vllm-server}"

if docker ps -a --format '{{.Names}}' | grep -Fxq "$VLLM_CONTAINER_NAME"; then
  docker rm -f "$VLLM_CONTAINER_NAME" >/dev/null
  echo "$VLLM_CONTAINER_NAME stopped and removed"
else
  echo "$VLLM_CONTAINER_NAME not found"
fi
