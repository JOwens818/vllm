#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck source=/dev/null
  set -a; source "$ENV_FILE"; set +a
else
  echo "Missing env file: $ENV_FILE" >&2
  echo "Create it from config/env/.env.example" >&2
  exit 1
fi

: "${VLLM_API_KEY:?VLLM_API_KEY is required}"
: "${VLLM_HOST_BIND:=127.0.0.1}"
: "${VLLM_HOST_PORT:=8000}"
: "${PROXY_HTTPS_PORT:=443}"
: "${VLLM_PUBLIC_FQDN:?VLLM_PUBLIC_FQDN is required}"
: "${VLLM_MODEL:?VLLM_MODEL is required}"

LOCAL_MODELS_URL="http://${VLLM_HOST_BIND}:${VLLM_HOST_PORT}/v1/models"
HTTPS_MODELS_URL="https://${VLLM_PUBLIC_FQDN}:${PROXY_HTTPS_PORT}/v1/models"
HTTPS_CHAT_URL="https://${VLLM_PUBLIC_FQDN}:${PROXY_HTTPS_PORT}/v1/chat/completions"

CURL_TLS_ARGS=()
if [[ -n "${TLS_CA_CERT_PATH:-}" && -f "${TLS_CA_CERT_PATH}" ]]; then
  CURL_TLS_ARGS+=(--cacert "$TLS_CA_CERT_PATH")
else
  CURL_TLS_ARGS+=(-k)
fi

require_cmd() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Required command missing: $cmd" >&2
    exit 1
  fi
}

require_cmd curl
require_cmd python3

print_ok() {
  echo "[OK] $1"
}

print_fail() {
  echo "[FAIL] $1" >&2
}

assert_http_status() {
  local expected="$1"
  shift
  local got
  got="$(curl -sS -o /tmp/vllm_test_resp.$$ -w '%{http_code}' "$@")"
  if [[ "$got" != "$expected" ]]; then
    print_fail "expected HTTP ${expected}, got ${got}"
    echo "Response body:" >&2
    cat /tmp/vllm_test_resp.$$ >&2 || true
    rm -f /tmp/vllm_test_resp.$$ || true
    exit 1
  fi
  rm -f /tmp/vllm_test_resp.$$ || true
}

assert_json_has_key() {
  local key="$1"
  local payload
  payload="$(cat)"
  python3 - "$key" "$payload" <<'PY'
import json
import sys

key = sys.argv[1]
payload = sys.argv[2]
obj = json.loads(payload)
if key not in obj:
    raise SystemExit(f"missing key: {key}")
PY
}
