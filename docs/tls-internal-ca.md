# Internal CA and TLS

## Generate internal CA

```bash
make gen-ca
```

Artifacts:
- `certs/ca/rootCA.pem` (public, distribute to clients)
- `certs/ca/rootCA.key` (private, keep secure)

## Generate server certificate

Set `.env` values:
- `VLLM_PUBLIC_FQDN` (required)
- `VLLM_PUBLIC_IP` (optional)

Then run:

```bash
make gen-server-cert
```

Artifacts:
- `certs/server/privkey.pem`
- `certs/server/fullchain.pem`

## Install certs to host path used by proxy

Set `TLS_CERT_ROOT_PATH` in `.env` (default `/opt/vllm-certs`) and run:

```bash
make install-certs
```

## SAN guidance

Include every client connection identity in SAN:
- DNS name used by local workstation and k3s app (recommended primary)
- Optional IP if any client connects by IP
- `localhost` and `127.0.0.1` included for local testing

## Security notes

- Never share `rootCA.key`
- Restrict key file permissions (`600`)
- Keep CA key on controlled admin host(s)
