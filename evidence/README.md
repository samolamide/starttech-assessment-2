# Deployment Evidence — Screenshot Guide

Save PNG screenshots in this folder using the names below.

**How to screenshot on Windows:** `Win + Shift + S` → drag to select → paste into Paint → Save As PNG.

Open **PowerShell** or **Git Bash** in the project root:
`C:\Users\TURF\Desktop\assessment-2\much-to-do`

---

## 1. `01-docker-build.png`

Run:
```powershell
docker build -t muchtodo-backend:latest .
```

Screenshot when you see the final line:
```
naming to docker.io/library/muchtodo-backend:latest done
```

---

## 2. `02-docker-compose-running.png`

Run:
```powershell
docker compose up -d
docker compose ps
```

Screenshot `docker compose ps` showing both containers **healthy**:
- muchtodo-backend
- muchtodo-mongodb

---

## 3. `03-app-health-docker.png`

Run:
```powershell
Invoke-RestMethod http://localhost:8080/health | ConvertTo-Json
```

Screenshot the output:
```json
{
  "cache": "disabled",
  "database": "ok"
}
```

---

## 4. `04-kind-cluster.png`

Run (skip if cluster already exists):
```powershell
kind get clusters
```

If no cluster yet:
```powershell
kind create cluster --name muchtodo --image kindest/node:v1.31.4 --config kubernetes/kind-config.yaml --wait 10m
```

Screenshot showing `muchtodo` in the cluster list, or the "You can now use your cluster" success message.

---

## 5. `05-k8s-pods.png`

If not deployed yet:
```powershell
./scripts/k8s-deploy.sh
```
(Git Bash) — or deploy manually using README steps.

Run:
```powershell
kubectl get pods -n muchtodo
```

Screenshot showing:
- 2 backend pods → `Running` / `1/1`
- 1 mongodb pod → `Running` / `1/1`

---

## 6. `06-k8s-services.png`

Run:
```powershell
kubectl get svc -n muchtodo
```

Screenshot showing `backend` (NodePort **30080**) and `mongodb` (ClusterIP).

---

## 7. `07-k8s-ingress.png`

Run:
```powershell
kubectl get ingress -n muchtodo
```

Screenshot showing `backend-ingress` with host `muchtodo.local`.

---

## 8. `08-app-health-k8s.png`

Run:
```powershell
Invoke-RestMethod http://localhost:30080/health | ConvertTo-Json
```

Screenshot the NodePort health response (`database: ok`).

Optional second screenshot for Ingress:
```powershell
Invoke-WebRequest http://localhost:8088/health -Headers @{Host="muchtodo.local"} -UseBasicParsing
```

---

## Quick checklist

- [ ] 01-docker-build.png
- [ ] 02-docker-compose-running.png
- [ ] 03-app-health-docker.png
- [ ] 04-kind-cluster.png
- [ ] 05-k8s-pods.png
- [ ] 06-k8s-services.png
- [ ] 07-k8s-ingress.png
- [ ] 08-app-health-k8s.png

## If something is not running

**Docker:**
```powershell
docker compose up -d --build
```

**Kubernetes (already set up on this machine):**
```powershell
kind get clusters
kubectl get pods -n muchtodo
```

If pods are missing, run `./scripts/k8s-deploy.sh` in Git Bash.
