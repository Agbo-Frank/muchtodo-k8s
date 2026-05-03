# MuchToDo — Containerised Deployment

A Golang Todo API containerised with Docker and deployed to Kubernetes (Kind).

---

## Project Structure

```
much-to-do/
├── Server/MuchToDo/          # Application source code
├── Dockerfile                # Multi-stage build (build context: project root)
├── docker-compose.yml        # Local development stack
├── .dockerignore
├── kubernetes/
│   ├── namespace.yaml
│   ├── ingress.yaml
│   ├── kind-config.yaml      # Kind cluster config (port mappings for ingress)
│   ├── mongodb/
│   │   ├── mongodb-configmap.yaml
│   │   ├── mongodb-secret.yaml
│   │   ├── mongodb-pvc.yaml
│   │   ├── mongodb-deployment.yaml
│   │   └── mongodb-service.yaml
│   └── backend/
│       ├── backend-configmap.yaml
│       ├── backend-secret.yaml
│       ├── backend-deployment.yaml
│       └── backend-service.yaml
└── scripts/
    ├── cluster-setup.sh      # Create Kind cluster + install NGINX ingress controller
    ├── docker-build.sh       # Build muchtodo-api:latest
    ├── docker-run.sh         # Start / stop / tail docker compose
    ├── k8s-deploy.sh         # Build image, load into Kind, deploy all manifests
    └── k8s-cleanup.sh        # Tear down all Kubernetes resources and cluster
```

---

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) v24+
- [Docker Compose](https://docs.docker.com/compose/) v2+
- [kubectl](https://kubernetes.io/docs/tasks/tools/) v1.28+
- [Kind](https://kind.sigs.k8s.io/docs/user/quick-start/) v0.20+

---

## Phase 1: Docker (Local Development)

### 1. Configure environment

```bash
cp Server/MuchToDo/.env.example Server/MuchToDo/.env
# Edit .env — set JWT_SECRET_KEY and MONGO credentials
```

### 2. Start all services

```bash
bash scripts/docker-run.sh up
```

This builds the image and starts all containers. Services available at:

| Service | URL |
|---------|-----|
| API | http://localhost:8080 |
| Swagger | http://localhost:8080/swagger/index.html |
| Mongo Express | http://localhost:8081 |
| Redis Commander | http://localhost:8082 |

### 3. Verify

```bash
curl http://localhost:8080/ping
# {"message":"pong"}

curl http://localhost:8080/health
# {"database":"ok","cache":"disabled"}
```

### 4. Stop services

```bash
bash scripts/docker-run.sh down
```

---

## Phase 2: Kubernetes (Kind)

### Step 1 — Set up the cluster (run once)

```bash
bash scripts/cluster-setup.sh
```

This will:
1. Create the Kind cluster `muchtodo` using `kubernetes/kind-config.yaml` (with host port 80/443 mappings)
2. Install the NGINX ingress controller into the cluster
3. Wait for the controller to be fully ready

> If the cluster already exists, creation is skipped and NGINX is re-applied (idempotent).

### Step 2 — Update secrets before deploying

Edit `kubernetes/backend/backend-secret.yaml` and replace the base64 values with your own:

```bash
# Generate a strong JWT secret
echo -n "your-strong-secret" | base64
```

### Step 3 — Deploy the application

```bash
bash scripts/k8s-deploy.sh
```

This will:
1. Build the Docker image (`muchtodo-api:latest`)
2. Load the image into the Kind cluster
3. Apply all Kubernetes manifests in dependency order
4. Wait for MongoDB and the backend to be healthy
5. Print pod status, services, and ingress

### Step 4 — Verify

```bash
# Pod status
kubectl get pods -n muchtodo

# Services
kubectl get services -n muchtodo

# Ingress
kubectl get ingress -n muchtodo

# Test via ingress (Kind exposes on localhost)
curl http://localhost/ping
curl http://localhost/health
```

### Step 5 — Clean up

```bash
bash scripts/k8s-cleanup.sh
```

This removes all application resources, the NGINX ingress controller, and deletes the Kind cluster.

---

## Environment Variables

| Variable | Source | Description |
|----------|--------|-------------|
| `PORT` | ConfigMap | API server port (default: 8080) |
| `MONGO_URI` | Secret | Full MongoDB connection string |
| `DB_NAME` | ConfigMap | MongoDB database name |
| `JWT_SECRET_KEY` | Secret | JWT signing key |
| `JWT_EXPIRATION_HOURS` | ConfigMap | Token TTL in hours |
| `ENABLE_CACHE` | ConfigMap | Enable Redis caching (true/false) |
| `REDIS_ADDR` | ConfigMap | Redis address (host:port) |
| `LOG_LEVEL` | ConfigMap | DEBUG / INFO / WARN / ERROR |
| `LOG_FORMAT` | ConfigMap | json / text |
