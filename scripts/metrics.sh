#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  # shellcheck source=/dev/null
  set -a; source "$ENV_FILE"; set +a
fi

: "${VLLM_HOST_PORT:=8000}"
: "${VLLM_METRICS_HOST:=127.0.0.1}"

if ! command -v curl >/dev/null 2>&1; then
  echo "curl command not found" >&2
  exit 1
fi

URL="http://${VLLM_METRICS_HOST}:${VLLM_HOST_PORT}/metrics"
echo "Fetching vLLM metrics from ${URL}" >&2
curl -fsS "$URL"
