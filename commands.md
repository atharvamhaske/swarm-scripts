# Demo Commands

**Initialize Docker Swarm (if needed)**

```bash
docker swarm init
```

**Run the full demo setup**

```bash
bash ./setup-demo.sh
```

**Rotate the secret to the default next value**

```bash
bash ./secret-rotation.sh
```

**Rotate the secret to a custom value**

```bash
bash ./secret-rotation.sh pass-v3
```

**Check plugin status**

```bash
docker plugin ls
```

**Check deployed services**

```bash
docker service ls
```

**Check the demo app task state**

```bash
docker service ps demo_demo-app
```

**Follow demo app logs**

```bash
docker service logs -f demo_demo-app
```

**Check the health endpoint**

```bash
curl -s http://localhost:8080/health
```

**Check the metrics endpoint**

```bash
curl -s http://localhost:8080/api/metrics | head -40
```

**Run setup with Docker Desktop host routing**

```bash
VAULT_ADDR_PLUGIN="http://host.docker.internal:8200" bash ./setup-demo.sh
```

**Run with optional environment overrides**

```bash
PLUGIN_NAME="swarm-external-secrets:latest" \
STACK_NAME="demo" \
VAULT_CONTAINER="vault-dev" \
VAULT_TOKEN="root-token" \
VAULT_ADDR_LOCAL="http://127.0.0.1:8200" \
VAULT_ADDR_PLUGIN="http://127.0.0.1:8200" \
ROTATION_INTERVAL="10s" \
MONITORING_PORT="8080" \
bash ./setup-demo.sh
```

**Clean up demo resources**

```bash
docker stack rm demo
docker plugin disable swarm-external-secrets:latest --force
docker rm -f vault-dev
```
