# vLLM GPU Host Service

Standalone inference service for a local network:

- `vLLM` container on GPU, bound to localhost only
- `nginx` reverse proxy exposing HTTPS externally
- Bearer-token auth enforced at proxy
- Internal CA certificate workflow for local workstation + k3s clients

## Prerequisites

- NVIDIA driver + GPU runtime support
- Docker-compatible CLI with GPU support (`docker run --gpus all`)
- `curl`, `openssl`, `envsubst` (`gettext` package)

If your `docker` command is Podman-backed, ensure NVIDIA CDI is configured:

```bash
sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml
```

This repo also auto-sets `LD_LIBRARY_PATH` for Podman launches to prefer host
driver libraries and avoid CUDA Error 803. You can override via
`VLLM_LD_LIBRARY_PATH` in `.env`.

## Hardware Backends

The default configuration is NVIDIA-oriented:

- `VLLM_IMAGE=docker.io/vllm/vllm-openai:latest`
- Auto GPU args (`--gpus all` on Docker, `nvidia.com/gpu=all` on Podman)

The HTTPS proxy is GPU-agnostic; only the `vLLM` container settings are
hardware-specific.

For AMD Strix Halo / Ryzen AI MAX systems (Ubuntu + unified memory), use ROCm:

```bash
VLLM_IMAGE=vllm/vllm-openai-rocm:latest
CONTAINER_GPU_ARGS=--group-add=video --cap-add=SYS_PTRACE --security-opt=seccomp=unconfined --device=/dev/kfd --device=/dev/dri --ipc=host
```

Notes:
- ROCm support depends on your exact kernel/ROCm stack for Strix Halo.
- If GPU acceleration is unavailable, vLLM can run on CPU, but performance is
  much lower for large models.

## Quickstart

1. Copy env template:

```bash
cp config/env/.env.example .env
```

2. Edit `.env` with your values (`VLLM_API_KEY`, `VLLM_PUBLIC_FQDN`, paths, etc).
   If your `docker` command is Podman-backed, keep `VLLM_IMAGE` fully qualified
   (for example `docker.io/vllm/vllm-openai:latest`).

3. Generate CA and server cert:

```bash
make gen-ca
make gen-server-cert
```

4. Install generated certs to your configured cert root (`TLS_CERT_ROOT_PATH`):

```bash
make install-certs
```

5. Start services:

```bash
make start
```

Both containers join `VLLM_NETWORK_NAME` (default `vllm-net`) and nginx proxies
to `VLLM_UPSTREAM_HOST` (default `vllm-server`) on that network.

6. Verify health:

```bash
make health
```

## Common Commands

```bash
make status
make logs
make metrics
make metrics-summary
make stop
make rotate-server-cert
make install-certs
```

## Tests

Run only the checks you need:

```bash
make test-local          # local loopback /v1/models
make test-https-models   # HTTPS /v1/models
make test-auth           # 401 checks for missing/wrong token
make test-chat           # HTTPS chat completion call
make test                # run all tests
```

Detailed test descriptions are in [`tests/README.md`](tests/README.md).

## API Endpoints

- `GET /v1/models`
- `POST /v1/chat/completions`
- `POST /v1/completions`

All endpoints require:

```text
Authorization: Bearer <VLLM_API_KEY>
```

See detailed docs in [`docs/`](docs).
