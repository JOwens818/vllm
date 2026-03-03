# Architecture

## Components

1. `vllm-server` container
- Runs OpenAI-compatible vLLM server on port `8000`
- Bound to host loopback (`127.0.0.1`) only
- Uses persistent Hugging Face cache mount

2. `vllm-proxy` container
- Nginx terminates TLS on `443`
- Enforces static bearer token
- Proxies only allowlisted `/v1/*` endpoints to vLLM

## Data flow

Client (local workstation or k3s app) -> HTTPS (Nginx) -> localhost vLLM

## Security model

- vLLM is not publicly bound
- TLS cert signed by internal CA
- Bearer token required for all served API paths
- Private CA key remains off client systems
