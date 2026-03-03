#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

echo "Testing local vLLM models endpoint"
resp="$(curl -fsS "$LOCAL_MODELS_URL" -H "Authorization: Bearer ${VLLM_API_KEY}")"
printf '%s' "$resp" | assert_json_has_key data
print_ok "local /v1/models returned JSON with data key"
