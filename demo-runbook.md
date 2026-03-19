# Local Demo Runbook (Plugin + Secrets + Rotation + Monitoring)

This runbook gives a reliable local flow to:

- Build and enable the plugin
- Start Vault in dev mode
- Inject an initial secret (`pass-v1`)
- Deploy the demo stack
- Rotate secret value (`pass-v2`)
- Verify rotation + monitoring endpoints

## Prerequisites

- Docker is running
- Swarm is initialized (`docker swarm init` if needed)
- You are in repo root

## Quick Start

Run setup:

```bash
bash setup-demo.sh
```

Then rotate:

```bash
bash secret-rotation.sh
```

## Useful Verification Commands

```bash
docker plugin ls
docker service ls
docker service ps demo_demo-app
docker service logs -f demo_demo-app
curl -s http://localhost:8080/health
curl -s http://localhost:8080/api/metrics | head -40
```

## Rotate to a custom value

```bash
bash ./secret-rotation.sh pass-v3
```

## Cleanup

```bash
docker stack rm demo
docker plugin disable swarm-external-secrets:latest --force
docker rm -f vault-dev
```

## Notes

- The setup script defaults `VAULT_ADDR` for plugin to `http://127.0.0.1:8200`.
- If your Docker environment needs a different host path, override:

```bash
VAULT_ADDR_PLUGIN="http://host.docker.internal:8200" bash ./setup-demo.sh
```

