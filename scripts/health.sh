#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  set -a; source "$ENV_FILE"; set +a
fi

: "${VLLM_API_KEY:?VLLM_API_KEY is required}"
: "${VLLM_HOST_BIND:=127.0.0.1}"
: "${VLLM_HOST_PORT:=8000}"
: "${PROXY_HTTPS_PORT:=443}"
: "${VLLM_PUBLIC_FQDN:=localhost}"
: "${TLS_CA_CERT_PATH:=}"

local_url="http://${VLLM_HOST_BIND}:${VLLM_HOST_PORT}/v1/models"
proxy_url="https://${VLLM_PUBLIC_FQDN}:${PROXY_HTTPS_PORT}/v1/models"

echo "Checking local vLLM: $local_url"
curl -fsS "$local_url" -H "Authorization: Bearer ${VLLM_API_KEY}" >/dev/null
echo "local vLLM: OK"

echo "Checking HTTPS proxy: $proxy_url"
if [[ -n "$TLS_CA_CERT_PATH" && -f "$TLS_CA_CERT_PATH" ]]; then
  curl --cacert "$TLS_CA_CERT_PATH" -fsS "$proxy_url" -H "Authorization: Bearer ${VLLM_API_KEY}" >/dev/null
else
  echo "TLS_CA_CERT_PATH not set or file missing; using insecure TLS check"
  curl -k -fsS "$proxy_url" -H "Authorization: Bearer ${VLLM_API_KEY}" >/dev/null
fi
echo "HTTPS proxy: OK"
