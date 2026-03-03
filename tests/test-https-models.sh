#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

echo "Testing HTTPS proxy models endpoint"
resp="$(curl "${CURL_TLS_ARGS[@]}" -fsS "$HTTPS_MODELS_URL" -H "Authorization: Bearer ${VLLM_API_KEY}")"
printf '%s' "$resp" | assert_json_has_key data
print_ok "https /v1/models returned JSON with data key"
