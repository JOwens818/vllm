# Test Scripts

These tests are intentionally modular so you can run only what you need.

## Available tests

- `tests/test-local-models.sh`
  - Verifies local loopback vLLM endpoint (`http://127.0.0.1:8000/v1/models`).

- `tests/test-https-models.sh`
  - Verifies HTTPS proxy endpoint (`/v1/models`) with bearer token and TLS.

- `tests/test-auth-negative.sh`
  - Verifies auth behavior:
  - missing token -> `401`
  - wrong token -> `401`

- `tests/test-https-chat.sh`
  - Sends a minimal chat completion request through HTTPS and checks for non-empty response.

- `tests/test-all.sh`
  - Runs the tests above in sequence.

## Usage examples

```bash
# Single checks
./tests/test-local-models.sh
./tests/test-https-models.sh
./tests/test-auth-negative.sh
./tests/test-https-chat.sh

# Everything
./tests/test-all.sh
```

Each test loads `.env` from repo root. Set `ENV_FILE=/path/to/env` to use a different file.
