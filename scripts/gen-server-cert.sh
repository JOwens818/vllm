#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  set -a; source "$ENV_FILE"; set +a
fi

: "${VLLM_PUBLIC_FQDN:?VLLM_PUBLIC_FQDN is required}"

CA_DIR="${CA_DIR:-$ROOT_DIR/certs/ca}"
SERVER_DIR="${SERVER_DIR:-$ROOT_DIR/certs/server}"
CA_KEY="$CA_DIR/rootCA.key"
CA_CERT="$CA_DIR/rootCA.pem"
SERVER_KEY="$SERVER_DIR/privkey.pem"
SERVER_CSR="$SERVER_DIR/server.csr"
SERVER_CERT="$SERVER_DIR/server.crt"
FULLCHAIN="$SERVER_DIR/fullchain.pem"
EXTFILE="$SERVER_DIR/server.ext"
CERT_DAYS="${SERVER_CERT_DAYS:-825}"

mkdir -p "$SERVER_DIR"
chmod 700 "$SERVER_DIR"

if [[ ! -f "$CA_KEY" || ! -f "$CA_CERT" ]]; then
  echo "CA files not found. Run scripts/gen-ca.sh first." >&2
  exit 1
fi

SAN_LIST="DNS:${VLLM_PUBLIC_FQDN},DNS:localhost,IP:127.0.0.1"
if [[ -n "${VLLM_PUBLIC_IP:-}" ]]; then
  SAN_LIST="${SAN_LIST},IP:${VLLM_PUBLIC_IP}"
fi

cat > "$EXTFILE" <<EOT
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = ${SAN_LIST}
EOT

openssl genrsa -out "$SERVER_KEY" 2048
chmod 600 "$SERVER_KEY"
openssl req -new -key "$SERVER_KEY" -out "$SERVER_CSR" -subj "/CN=${VLLM_PUBLIC_FQDN}/O=Local AI/C=US"
openssl x509 -req -in "$SERVER_CSR" -CA "$CA_CERT" -CAkey "$CA_KEY" -CAcreateserial \
  -out "$SERVER_CERT" -days "$CERT_DAYS" -sha256 -extfile "$EXTFILE"
cat "$SERVER_CERT" "$CA_CERT" > "$FULLCHAIN"
chmod 644 "$SERVER_CERT" "$FULLCHAIN"

echo "Created server cert:  $SERVER_CERT"
echo "Created full chain:   $FULLCHAIN"
echo "Created server key:   $SERVER_KEY"
echo "SANs: $SAN_LIST"
