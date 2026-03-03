#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  set -a; source "$ENV_FILE"; set +a
fi

: "${PROXY_CONTAINER_NAME:=vllm-proxy}"
: "${VLLM_CONTAINER_NAME:=vllm-server}"
: "${VLLM_NETWORK_NAME:=vllm-net}"
: "${VLLM_UPSTREAM_HOST:=$VLLM_CONTAINER_NAME}"
: "${PROXY_HTTPS_PORT:=443}"
: "${VLLM_HOST_PORT:=8000}"
: "${VLLM_API_KEY:?VLLM_API_KEY is required}"
: "${TLS_CERT_PATH:?TLS_CERT_PATH is required}"
: "${TLS_KEY_PATH:?TLS_KEY_PATH is required}"

TEMPLATE="$ROOT_DIR/config/nginx/conf.d/vllm.conf.template"
RENDERED="$ROOT_DIR/.generated/vllm.conf"

if ! command -v envsubst >/dev/null 2>&1; then
  echo "envsubst is required (install gettext)" >&2
  exit 1
fi

if [[ ! -f "$TLS_CERT_PATH" ]]; then
  echo "TLS certificate not found at $TLS_CERT_PATH" >&2
  exit 1
fi
if [[ ! -f "$TLS_KEY_PATH" ]]; then
  echo "TLS key not found at $TLS_KEY_PATH" >&2
  exit 1
fi

if ! docker ps --format '{{.Names}}' | grep -Fxq "$VLLM_CONTAINER_NAME"; then
  echo "$VLLM_CONTAINER_NAME is not running; start vLLM first" >&2
  exit 1
fi

mkdir -p "$ROOT_DIR/.generated"
if ! docker network inspect "$VLLM_NETWORK_NAME" >/dev/null 2>&1; then
  docker network create "$VLLM_NETWORK_NAME" >/dev/null
fi
export VLLM_API_KEY VLLM_HOST_PORT VLLM_UPSTREAM_HOST
envsubst '${VLLM_API_KEY} ${VLLM_HOST_PORT} ${VLLM_UPSTREAM_HOST}' < "$TEMPLATE" > "$RENDERED"

if docker ps -a --format '{{.Names}}' | grep -Fxq "$PROXY_CONTAINER_NAME"; then
  if [[ "$(docker inspect -f '{{.State.Running}}' "$PROXY_CONTAINER_NAME")" == "true" ]]; then
    echo "$PROXY_CONTAINER_NAME is already running"
    exit 0
  fi
  docker rm "$PROXY_CONTAINER_NAME" >/dev/null
fi

echo "Starting $PROXY_CONTAINER_NAME on https port $PROXY_HTTPS_PORT"
docker run -d \
  --name "$PROXY_CONTAINER_NAME" \
  --restart unless-stopped \
  --network "$VLLM_NETWORK_NAME" \
  -p "0.0.0.0:${PROXY_HTTPS_PORT}:443" \
  -v "$ROOT_DIR/config/nginx/nginx.conf:/etc/nginx/nginx.conf:ro" \
  -v "$RENDERED:/etc/nginx/conf.d/vllm.conf:ro" \
  -v "$TLS_CERT_PATH:/etc/nginx/certs/fullchain.pem:ro" \
  -v "$TLS_KEY_PATH:/etc/nginx/certs/privkey.pem:ro" \
  nginx:1.27-alpine

echo "$PROXY_CONTAINER_NAME started"
