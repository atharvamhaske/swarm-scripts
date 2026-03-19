# Demo Scripts

This folder contains simple scripts for local end-to-end demo of:

- plugin setup
- secret retrieval
- secret rotation
- monitoring checks

## Scripts

- `setup-demo.sh`
  - Builds plugin
  - Starts Vault dev server
  - Writes initial secret (`pass-v1`)
  - Configures/enables plugin
  - Deploys demo stack

- `secret-rotation.sh`
  - Rotates `secret/demo/app` password to `pass-v2` (or custom value)
  - Waits for rotation interval
  - Prints secret/service/metrics checks

## Run

From repo root:

```bash
bash setup-demo.sh
```

Then:

```bash
bash secret-rotation.sh
```

Custom value:

```bash
bash secret-rotation.sh pass-v3
```

## Optional env overrides

```bash
PLUGIN_NAME="swarm-external-secrets:latest" \
STACK_NAME="demo" \
VAULT_CONTAINER="vault-dev" \
VAULT_TOKEN="root-token" \
VAULT_ADDR_LOCAL="http://127.0.0.1:8200" \
VAULT_ADDR_PLUGIN="http://127.0.0.1:8200" \
ROTATION_INTERVAL="10s" \
MONITORING_PORT="8080" \
bash secret-demo.sh
```

For Docker Desktop routing:

```bash
VAULT_ADDR_PLUGIN="http://host.docker.internal:8200" bash secret-demo.sh
```
