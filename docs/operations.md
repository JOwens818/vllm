# Operations

## Start order

```bash
make start-vllm
make start-proxy
```

## Stop order

```bash
make stop-proxy
make stop-vllm
```

## Log inspection

```bash
make logs
```

## Health checks

```bash
make health
```

## Token rotation

1. Update `VLLM_API_KEY` in `.env`
2. Restart both services:

```bash
make stop
make start
```

## Server certificate rotation

```bash
make rotate-server-cert
```

This re-issues the server cert with the same SANs and restarts proxy if running.

## Install cert artifacts to host TLS path

```bash
make install-certs
```

This copies generated certs from `certs/` into `TLS_CERT_ROOT_PATH` from `.env`.

## CA rotation

CA rotation is disruptive. If rotated, all clients must trust the new `rootCA.pem` before reconnecting.

## Common failure modes

- `401 Unauthorized`: missing/wrong bearer token
- `502 Bad Gateway`: vLLM not running or unreachable from proxy
- TLS errors: client does not trust internal CA, SAN mismatch, expired cert
- `RuntimeError: Failed to infer device type` or `No CUDA runtime is found`:
  container does not have GPU access.
  For Podman environments, configure NVIDIA CDI and retry:

```bash
sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml
```

Then restart vLLM:

```bash
make stop-vllm
make start-vllm
```

- `cudaGetDeviceCount ... Error 803: unsupported display driver / cuda driver combination`:
  container is loading incompatible CUDA compat libs before host driver libs.
  This repo auto-sets `LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu:/usr/lib64`
  for Podman launches. If needed, override via `VLLM_LD_LIBRARY_PATH` in `.env`,
  then restart vLLM:

```bash
make stop-vllm
make start-vllm
```
