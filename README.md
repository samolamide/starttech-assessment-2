# MuchToDo Container Assessment

DevOps containerization and Kubernetes deployment for the MuchToDo Golang API backend.

## Project Structure

```
much-to-do/
├── Server/MuchToDo/          # Application source code
├── Dockerfile
├── docker-compose.yml
├── .dockerignore
├── kubernetes/
│   ├── namespace.yaml
│   ├── kind-config.yaml
│   ├── mongodb/
│   ├── backend/
│   └── ingress.yaml
├── scripts/
│   ├── docker-build.sh
│   ├── docker-run.sh
│   ├── k8s-deploy.sh
│   └── k8s-cleanup.sh
├── evidence/
└── README.md
```

## Prerequisites

- Docker Desktop (or Docker Engine + Docker Compose)
- kubectl
- Kind (Kubernetes in Docker)
- curl
- bash (Git Bash on Windows)

## Phase 1: Docker Setup

### Build the Image

```bash
chmod +x scripts/*.sh
./scripts/docker-build.sh
```

Or manually:

```bash
docker build -t muchtodo-backend:latest .
```

### Run with Docker Compose

```bash
./scripts/docker-run.sh
```

Or manually:

```bash
docker compose up -d --build
```

### Verify

```bash
curl http://localhost:8080/health
curl http://localhost:8080/
```

Expected health response:

```json
{"cache":"disabled","database":"ok"}
```

### Stop Services

```bash
docker compose down
```

## Phase 2: Kubernetes Deployment

### Deploy to Kind

```bash
./scripts/k8s-deploy.sh
```

This script:

1. Creates a Kind cluster named `muchtodo`
2. Installs the NGINX Ingress Controller
3. Builds and loads the backend image into Kind
4. Deploys MongoDB and backend (2 replicas)
5. Creates Ingress and NodePort service

### Access the Application

**NodePort (direct access):**

```bash
curl http://localhost:30080/health
```

**Ingress:**

Add to your hosts file:

```
127.0.0.1 muchtodo.local
```

Then (ingress mapped to host port 8088):

```bash
curl http://muchtodo.local:8088/health
```

### Verify Deployment

```bash
kubectl get pods -n muchtodo
kubectl get svc -n muchtodo
kubectl get ingress -n muchtodo
kubectl describe deployment backend -n muchtodo
```

### Cleanup

```bash
./scripts/k8s-cleanup.sh
```

Delete the Kind cluster entirely:

```bash
DELETE_CLUSTER=true ./scripts/k8s-cleanup.sh
```

## Configuration

| Variable | Default | Description |
|----------|---------|-------------|
| `PORT` | `8080` | API server port |
| `MONGO_URI` | — | MongoDB connection string |
| `DB_NAME` | `much_todo_db` | Database name |
| `JWT_SECRET_KEY` | — | JWT signing key |
| `ENABLE_CACHE` | `false` | Enable Redis caching |
| `LOG_LEVEL` | `INFO` | Log level |
| `LOG_FORMAT` | `json` | Log format |

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| GET | `/health` | Health check |
| GET | `/ping` | Ping endpoint |
| GET | `/` | Welcome message |
| POST | `/users/register` | Register user |
| POST | `/users/login` | Login user |
| GET | `/users` | List users |
| GET | `/swagger/index.html` | API documentation |

## Evidence

Screenshots for submission are stored in the `evidence/` folder:

- Docker build completion
- Docker Compose running
- Application health response
- Kind cluster creation
- Kubernetes pods and services
- Application access via NodePort/Ingress
