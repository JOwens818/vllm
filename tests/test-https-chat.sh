#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

echo "Testing HTTPS chat completion"
resp="$(curl "${CURL_TLS_ARGS[@]}" -fsS "$HTTPS_CHAT_URL" \
  -H "Authorization: Bearer ${VLLM_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{"model":"'"$VLLM_MODEL"'","messages":[{"role":"user","content":"Reply with exactly: ok"}],"max_tokens":16}')"

python3 - "$resp" <<'PY'
import json
import sys

obj = json.loads(sys.argv[1])
choices = obj.get("choices")
if not choices:
    raise SystemExit("missing or empty choices")
text = choices[0].get("message", {}).get("content", "")
if not text.strip():
    raise SystemExit("empty completion content")
print("completion:", text.strip())
PY

print_ok "https /v1/chat/completions returned non-empty completion"
