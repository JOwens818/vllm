#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  # shellcheck source=/dev/null
  set -a; source "$ENV_FILE"; set +a
fi

: "${TLS_CERT_ROOT_PATH:?TLS_CERT_ROOT_PATH is required (set it in .env)}"
: "${SRC_CA_CERT:=$ROOT_DIR/certs/ca/rootCA.pem}"
: "${SRC_FULLCHAIN_CERT:=$ROOT_DIR/certs/server/fullchain.pem}"
: "${SRC_PRIVKEY_CERT:=$ROOT_DIR/certs/server/privkey.pem}"

DEST_CA_DIR="$TLS_CERT_ROOT_PATH/ca"
DEST_SERVER_DIR="$TLS_CERT_ROOT_PATH/server"
DEST_CA_CERT="$DEST_CA_DIR/rootCA.pem"
DEST_FULLCHAIN_CERT="$DEST_SERVER_DIR/fullchain.pem"
DEST_PRIVKEY_CERT="$DEST_SERVER_DIR/privkey.pem"

if [[ ! -f "$SRC_CA_CERT" ]]; then
  echo "Missing source CA cert: $SRC_CA_CERT" >&2
  exit 1
fi
if [[ ! -f "$SRC_FULLCHAIN_CERT" ]]; then
  echo "Missing source fullchain cert: $SRC_FULLCHAIN_CERT" >&2
  exit 1
fi
if [[ ! -f "$SRC_PRIVKEY_CERT" ]]; then
  echo "Missing source private key: $SRC_PRIVKEY_CERT" >&2
  exit 1
fi

SUDO=""
if [[ ! -w "$(dirname "$TLS_CERT_ROOT_PATH")" && "$(id -u)" -ne 0 ]]; then
  if command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
  else
    echo "Need write access to $(dirname "$TLS_CERT_ROOT_PATH") or install sudo" >&2
    exit 1
  fi
fi

$SUDO mkdir -p "$DEST_CA_DIR" "$DEST_SERVER_DIR"
$SUDO cp "$SRC_CA_CERT" "$DEST_CA_CERT"
$SUDO cp "$SRC_FULLCHAIN_CERT" "$DEST_FULLCHAIN_CERT"
$SUDO cp "$SRC_PRIVKEY_CERT" "$DEST_PRIVKEY_CERT"
$SUDO chmod 644 "$DEST_CA_CERT" "$DEST_FULLCHAIN_CERT"
$SUDO chmod 600 "$DEST_PRIVKEY_CERT"

echo "Installed certificates to: $TLS_CERT_ROOT_PATH"
echo "- CA cert:        $DEST_CA_CERT"
echo "- Full chain:     $DEST_FULLCHAIN_CERT"
echo "- Private key:    $DEST_PRIVKEY_CERT"
