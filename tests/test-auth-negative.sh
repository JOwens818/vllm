#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

echo "Testing missing token returns 401"
assert_http_status 401 "${CURL_TLS_ARGS[@]}" "$HTTPS_MODELS_URL"
print_ok "missing token rejected"

echo "Testing wrong token returns 401"
assert_http_status 401 "${CURL_TLS_ARGS[@]}" "$HTTPS_MODELS_URL" -H "Authorization: Bearer wrong-token"
print_ok "wrong token rejected"
