#!/usr/bin/env bash

set -euo pipefail

STACK_NAME="${STACK_NAME:-demo}"
VAULT_CONTAINER="${VAULT_CONTAINER:-vault-dev}"
VAULT_TOKEN="${VAULT_TOKEN:-root-token}"
VAULT_ADDR_LOCAL="${VAULT_ADDR_LOCAL:-http://127.0.0.1:8200}"
NEW_VALUE="${1:-pass-v2}"
WAIT_SECONDS="${WAIT_SECONDS:-20}"
MONITORING_PORT="${MONITORING_PORT:-8080}"

echo "==> Rotating Vault secret to: ${NEW_VALUE}"
docker exec "${VAULT_CONTAINER}" sh -lc \
  "VAULT_ADDR=${VAULT_ADDR_LOCAL} VAULT_TOKEN=${VAULT_TOKEN} vault kv put secret/demo/app password=${NEW_VALUE}"

echo "==> Verifying Vault value"
docker exec "${VAULT_CONTAINER}" sh -lc \
  "VAULT_ADDR=${VAULT_ADDR_LOCAL} VAULT_TOKEN=${VAULT_TOKEN} vault kv get secret/demo/app"

echo "==> Waiting ${WAIT_SECONDS}s for plugin rotation loop"
sleep "${WAIT_SECONDS}"

echo "==> Checking Docker secret versions"
docker secret ls | grep demo_secret || true

echo "==> Checking service rollout"
docker service ps "${STACK_NAME}_demo-app"

echo "==> Recent service logs"
docker service logs "${STACK_NAME}_demo-app" --since 5m || true

echo "==> Monitoring endpoints"
curl -s "http://localhost:${MONITORING_PORT}/health" || true
echo
curl -s "http://localhost:${MONITORING_PORT}/api/metrics" | sed -n '1,40p' || true
echo

echo "==> Rotation check complete"
