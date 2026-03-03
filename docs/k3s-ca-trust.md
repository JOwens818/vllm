# Trusting Internal CA in k3s

The app in k3s must trust the GPU host internal CA to validate HTTPS.

## 1) Create ConfigMap with CA cert

```bash
kubectl -n <namespace> create configmap vllm-internal-ca \
  --from-file=rootCA.pem=./certs/ca/rootCA.pem
```

## 2) Mount into app pod

Mount to a known location, for example `/usr/local/share/ca-certificates/vllm-rootCA.crt`.

## 3) Update trust store in container startup

Debian/Ubuntu-based images:

```bash
cp /mounted-ca/rootCA.pem /usr/local/share/ca-certificates/vllm-rootCA.crt
update-ca-certificates
```

Alpine-based images:

```bash
cp /mounted-ca/rootCA.pem /usr/local/share/ca-certificates/vllm-rootCA.crt
update-ca-certificates
```

RHEL/Ubi-based images:

```bash
cp /mounted-ca/rootCA.pem /etc/pki/ca-trust/source/anchors/vllm-rootCA.pem
update-ca-trust
```

## 4) Configure app endpoint

Use:
- `VLLM_BASE_URL=https://vllm.internal.lan`
- `VLLM_API_KEY=<same token configured on GPU host>`

## 5) Validate from pod

```bash
curl -fsS https://vllm.internal.lan/v1/models -H "Authorization: Bearer $VLLM_API_KEY"
```
