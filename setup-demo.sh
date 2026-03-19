#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"

PLUGIN_NAME="${PLUGIN_NAME:-swarm-external-secrets:latest}"
STACK_NAME="${STACK_NAME:-demo}"
VAULT_CONTAINER="${VAULT_CONTAINER:-vault-dev}"
VAULT_TOKEN="${VAULT_TOKEN:-root-token}"
VAULT_ADDR_LOCAL="${VAULT_ADDR_LOCAL:-http://127.0.0.1:8200}"
VAULT_ADDR_PLUGIN="${VAULT_ADDR_PLUGIN:-http://127.0.0.1:8200}"
ROTATION_INTERVAL="${ROTATION_INTERVAL:-10s}"
MONITORING_PORT="${MONITORING_PORT:-8080}"

echo "==> Cleaning old demo resources"
docker stack rm "${STACK_NAME}" 2>/dev/null || true
docker rm -f "${VAULT_CONTAINER}" 2>/dev/null || true
docker plugin disable "${PLUGIN_NAME}" --force 2>/dev/null || true

echo "==> Building plugin"
bash "${REPO_ROOT}/scripts/build.sh"

echo "==> Starting Vault dev server"
docker run -d --name "${VAULT_CONTAINER}" -p 8200:8200 \
  -e VAULT_DEV_ROOT_TOKEN_ID="${VAULT_TOKEN}" \
  hashicorp/vault:latest server -dev >/dev/null

echo "==> Waiting for Vault readiness"
until docker exec "${VAULT_CONTAINER}" sh -lc "VAULT_ADDR=${VAULT_ADDR_LOCAL} vault status >/dev/null 2>&1"; do
  echo "waiting for vault..."
  sleep 2
done

echo "==> Writing initial secret value (pass-v1)"
docker exec "${VAULT_CONTAINER}" sh -lc \
  "VAULT_ADDR=${VAULT_ADDR_LOCAL} VAULT_TOKEN=${VAULT_TOKEN} vault kv put secret/demo/app password=pass-v1"

echo "==> Configuring plugin"
docker plugin set "${PLUGIN_NAME}" \
  SECRETS_PROVIDER="vault" \
  VAULT_ADDR="${VAULT_ADDR_PLUGIN}" \
  VAULT_AUTH_METHOD="token" \
  VAULT_TOKEN="${VAULT_TOKEN}" \
  VAULT_MOUNT_PATH="secret" \
  ENABLE_MONITORING="true" \
  MONITORING_PORT="${MONITORING_PORT}" \
  ENABLE_ROTATION="true" \
  ROTATION_INTERVAL="${ROTATION_INTERVAL}"

docker plugin set "${PLUGIN_NAME}" gid=0 uid=0

echo "==> Enabling plugin"
docker plugin enable "${PLUGIN_NAME}"
docker plugin ls

echo "==> Deploying demo stack"
docker stack deploy -c "${REPO_ROOT}/scripts/demo-compose.yml" "${STACK_NAME}"
sleep 10
docker service ls
docker service ps "${STACK_NAME}_demo-app"

echo "==> Done"
echo
echo "Next commands:"
echo "  docker service logs -f ${STACK_NAME}_demo-app"
echo "  curl -s http://localhost:${MONITORING_PORT}/health"
echo "  curl -s http://localhost:${MONITORING_PORT}/api/metrics | head -40"
echo "  bash ${REPO_ROOT}/scripts/demo/02_rotate_secret.sh"
