#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
K8S_DIR="${PROJECT_ROOT}/kubernetes"
CLUSTER_NAME="${CLUSTER_NAME:-muchtodo}"
IMAGE_NAME="${IMAGE_NAME:-muchtodo-backend}"
IMAGE_TAG="${IMAGE_TAG:-latest}"

create_kind_cluster() {
    if kind get clusters 2>/dev/null | grep -q "^${CLUSTER_NAME}$"; then
        echo "Kind cluster '${CLUSTER_NAME}' already exists."
    else
        echo "Creating Kind cluster '${CLUSTER_NAME}'..."
        kind create cluster --name "${CLUSTER_NAME}" --image kindest/node:v1.31.4 --config "${K8S_DIR}/kind-config.yaml" --wait 10m
    fi
}

install_ingress() {
    echo "Installing NGINX Ingress Controller..."
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
    kubectl wait --namespace ingress-nginx \
        --for=condition=ready pod \
        --selector=app.kubernetes.io/component=controller \
        --timeout=120s
}

load_image() {
    echo "Building and loading Docker images into Kind..."
    docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" "${PROJECT_ROOT}"
    kind load docker-image "${IMAGE_NAME}:${IMAGE_TAG}" --name "${CLUSTER_NAME}"
    docker pull mongo:8.0
    kind load docker-image mongo:8.0 --name "${CLUSTER_NAME}" || true
}

deploy_mongodb() {
    echo "Deploying MongoDB..."
    kubectl apply -f "${K8S_DIR}/namespace.yaml"
    kubectl apply -f "${K8S_DIR}/mongodb/"
    kubectl rollout status deployment/mongodb -n muchtodo --timeout=120s
}

deploy_backend() {
    echo "Deploying Backend..."
    kubectl apply -f "${K8S_DIR}/backend/"
    kubectl rollout status deployment/backend -n muchtodo --timeout=120s
}

deploy_ingress() {
    echo "Deploying Ingress..."
    kubectl apply -f "${K8S_DIR}/ingress.yaml"
}

create_kind_cluster
install_ingress
load_image
deploy_mongodb
deploy_backend
deploy_ingress

echo ""
echo "Deployment complete."
echo ""
kubectl get pods -n muchtodo
kubectl get svc -n muchtodo
kubectl get ingress -n muchtodo
echo ""
echo "Access the API:"
echo "  NodePort:  http://localhost:30080/health"
echo "  Ingress:   http://muchtodo.local/health  (add '127.0.0.1 muchtodo.local' to /etc/hosts)"
