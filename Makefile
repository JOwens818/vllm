SHELL := /bin/bash

.PHONY: gen-ca gen-server-cert install-certs rotate-server-cert start-vllm stop-vllm start-proxy stop-proxy start stop status health logs metrics metrics-summary test test-local test-https-models test-auth test-chat

gen-ca:
	./scripts/gen-ca.sh

gen-server-cert:
	./scripts/gen-server-cert.sh

install-certs:
	./scripts/install-certs.sh

rotate-server-cert:
	./scripts/rotate-server-cert.sh

start-vllm:
	./scripts/start-vllm.sh

stop-vllm:
	./scripts/stop-vllm.sh

start-proxy:
	./scripts/start-proxy.sh

stop-proxy:
	./scripts/stop-proxy.sh

start: start-vllm start-proxy

stop: stop-proxy stop-vllm

status:
	./scripts/status.sh

health:
	./scripts/health.sh

logs:
	./scripts/logs.sh

metrics:
	./scripts/metrics.sh

metrics-summary:
	./scripts/metrics-summary.sh

test:
	./tests/test-all.sh

test-local:
	./tests/test-local-models.sh

test-https-models:
	./tests/test-https-models.sh

test-auth:
	./tests/test-auth-negative.sh

test-chat:
	./tests/test-https-chat.sh
