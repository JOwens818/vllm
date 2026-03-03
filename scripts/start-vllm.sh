#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/.env}"
if [[ -f "$ENV_FILE" ]]; then
  # shellcheck source=/dev/null
  set -a; source "$ENV_FILE"; set +a
fi

: "${VLLM_CONTAINER_NAME:=vllm-server}"
: "${VLLM_IMAGE:=docker.io/vllm/vllm-openai:latest}"
: "${VLLM_MODEL:=Qwen/Qwen2.5-14B-Instruct-AWQ}"
: "${VLLM_API_KEY:?VLLM_API_KEY is required}"
: "${VLLM_HOST_BIND:=127.0.0.1}"
: "${VLLM_HOST_PORT:=8000}"
: "${MODEL_CACHE_HOST_PATH:=/opt/vllm-cache}"
: "${VLLM_NETWORK_NAME:=vllm-net}"
: "${GPU_MEMORY_UTILIZATION:=0.85}"
: "${MAX_MODEL_LEN:=8192}"
: "${MAX_NUM_SEQS:=16}"
: "${CONTAINER_GPU_ARGS:=}"
: "${VLLM_LD_LIBRARY_PATH:=}"

if ! command -v docker >/dev/null 2>&1; then
  echo "docker command not found" >&2
  exit 1
fi

mkdir -p "$MODEL_CACHE_HOST_PATH"
if ! docker network inspect "$VLLM_NETWORK_NAME" >/dev/null 2>&1; then
  docker network create "$VLLM_NETWORK_NAME" >/dev/null
fi

DOCKER_VERSION="$(docker --version 2>/dev/null || true)"
GPU_ARGS=()
ENV_ARGS=()
if [[ -n "$CONTAINER_GPU_ARGS" ]]; then
  # Allow explicit override from .env, e.g.:
  # CONTAINER_GPU_ARGS="--device nvidia.com/gpu=all --security-opt=label=disable"
  # shellcheck disable=SC2206
  GPU_ARGS=($CONTAINER_GPU_ARGS)
elif [[ "$DOCKER_VERSION" == *"podman"* || "$DOCKER_VERSION" == *"Podman"* ]]; then
  # Podman commonly uses CDI-based GPU wiring.
  GPU_ARGS=(--device nvidia.com/gpu=all --security-opt=label=disable)
  # Prefer host driver libraries over container CUDA compat stubs.
  if [[ -n "$VLLM_LD_LIBRARY_PATH" ]]; then
    ENV_ARGS=(-e "LD_LIBRARY_PATH=$VLLM_LD_LIBRARY_PATH")
  else
    ENV_ARGS=(-e "LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu:/usr/lib64")
  fi
else
  GPU_ARGS=(--gpus all)
  if [[ -n "$VLLM_LD_LIBRARY_PATH" ]]; then
    ENV_ARGS=(-e "LD_LIBRARY_PATH=$VLLM_LD_LIBRARY_PATH")
  fi
fi

if docker ps -a --format '{{.Names}}' | grep -Fxq "$VLLM_CONTAINER_NAME"; then
  if [[ "$(docker inspect -f '{{.State.Running}}' "$VLLM_CONTAINER_NAME")" == "true" ]]; then
    echo "$VLLM_CONTAINER_NAME is already running"
    exit 0
  fi
  docker rm "$VLLM_CONTAINER_NAME" >/dev/null
fi

echo "Starting $VLLM_CONTAINER_NAME with model $VLLM_MODEL"
docker run -d \
  --name "$VLLM_CONTAINER_NAME" \
  --restart unless-stopped \
  --network "$VLLM_NETWORK_NAME" \
  "${GPU_ARGS[@]}" \
  "${ENV_ARGS[@]}" \
  -p "${VLLM_HOST_BIND}:${VLLM_HOST_PORT}:8000" \
  -v "${MODEL_CACHE_HOST_PATH}:/root/.cache/huggingface" \
  "$VLLM_IMAGE" \
  --model "$VLLM_MODEL" \
  --api-key "$VLLM_API_KEY" \
  --dtype auto \
  --gpu-memory-utilization "$GPU_MEMORY_UTILIZATION" \
  --max-model-len "$MAX_MODEL_LEN" \
  --max-num-seqs "$MAX_NUM_SEQS" \
  --host 0.0.0.0 \
  --port 8000

echo "$VLLM_CONTAINER_NAME started"
