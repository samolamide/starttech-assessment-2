#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "${PROJECT_ROOT}"

echo "Starting services with docker-compose..."
docker compose up -d --build

echo "Waiting for services to become healthy..."
sleep 10

echo "Checking backend health..."
curl -sf http://localhost:8080/health || {
    echo "Health check failed. Showing logs:"
    docker compose logs backend
    exit 1
}

echo "Services are running."
echo "Backend API: http://localhost:8080"
echo "Health:      http://localhost:8080/health"
