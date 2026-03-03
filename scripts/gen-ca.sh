#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  set -a; source "$ENV_FILE"; set +a
fi

CA_DIR="${CA_DIR:-$ROOT_DIR/certs/ca}"
CA_KEY="$CA_DIR/rootCA.key"
CA_CERT="$CA_DIR/rootCA.pem"
CA_DAYS="${CA_DAYS:-3650}"
CA_SUBJECT="${CA_SUBJECT:-/CN=vLLM Internal Root CA/O=Local AI/C=US}"

mkdir -p "$CA_DIR"
chmod 700 "$CA_DIR"

if [[ -f "$CA_KEY" || -f "$CA_CERT" ]]; then
  echo "CA artifacts already exist at $CA_DIR; refusing to overwrite" >&2
  exit 1
fi

openssl genrsa -out "$CA_KEY" 4096
chmod 600 "$CA_KEY"
openssl req -x509 -new -nodes -key "$CA_KEY" -sha256 -days "$CA_DAYS" -out "$CA_CERT" -subj "$CA_SUBJECT"
chmod 644 "$CA_CERT"

echo "Created CA cert: $CA_CERT"
echo "Created CA key:  $CA_KEY"
