# Upstream Contract for Client Apps

## Base URL

`https://<VLLM_PUBLIC_FQDN>:<PROXY_HTTPS_PORT>`

## Authentication

Header required on every request:

`Authorization: Bearer <VLLM_API_KEY>`

## Supported endpoints

- `GET /v1/models`
- `POST /v1/chat/completions`
- `POST /v1/completions`

Other paths return `404`.

## Error behavior

- `401` for missing or invalid token
- `502` when vLLM upstream is unavailable
- passthrough vLLM status/body for allowed routes when upstream responds
