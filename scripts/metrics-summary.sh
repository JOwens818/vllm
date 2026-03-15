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

echo "Fetching vLLM metrics summary from ${URL}" >&2
RAW_METRICS="$(curl -fsS "$URL")"

echo "== Throughput and Request Snapshot =="
awk '
  /^#/ { next }
  $1 ~ /^vllm:(prompt_tokens(_total)?|generation_tokens(_total)?|num_requests_running|num_requests_waiting|request_success_total|request_failure_total)(\{|$)/ { print }
  $1 ~ /^vllm:(time_to_first_token_seconds|inter_token_latency_seconds|request_queue_time_seconds|e2e_request_latency_seconds)_(sum|count)(\{|$)/ { print }
' <<< "$RAW_METRICS"
