#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

"$ROOT_DIR/tests/test-local-models.sh"
"$ROOT_DIR/tests/test-https-models.sh"
"$ROOT_DIR/tests/test-auth-negative.sh"
"$ROOT_DIR/tests/test-https-chat.sh"

echo "All tests passed"
