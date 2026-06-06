#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
K8S_DIR="${PROJECT_ROOT}/kubernetes"
CLUSTER_NAME="${CLUSTER_NAME:-muchtodo}"

echo "Removing Kubernetes resources..."
kubectl delete -f "${K8S_DIR}/ingress.yaml" --ignore-not-found
kubectl delete -f "${K8S_DIR}/backend/" --ignore-not-found
kubectl delete -f "${K8S_DIR}/mongodb/" --ignore-not-found
kubectl delete -f "${K8S_DIR}/namespace.yaml" --ignore-not-found

if [[ "${DELETE_CLUSTER:-false}" == "true" ]]; then
    echo "Deleting Kind cluster '${CLUSTER_NAME}'..."
    kind delete cluster --name "${CLUSTER_NAME}"
fi

echo "Cleanup complete."
