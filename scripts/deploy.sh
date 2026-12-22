#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/deploy.sh [compose|minikube]
MODE="${1:-compose}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$MODE" in
  compose)
    echo "[deploy] Starting CloudDeploy stack with Docker Compose..."
    docker compose -f "$ROOT_DIR/docker/docker-compose.yml" up --build -d
    "$ROOT_DIR/scripts/health-check.sh" "http://127.0.0.1:${NGINX_PORT:-8080}"
    ;;
  minikube)
    echo "[deploy] Building image inside Minikube Docker daemon..."
    eval "$(minikube -p minikube docker-env)"
    docker build -t clouddeploy-backend:local "$ROOT_DIR/application/backend"
    echo "[deploy] Applying Kubernetes manifests..."
    kubectl apply -f "$ROOT_DIR/kubernetes/configmap.yaml"
    kubectl apply -f "$ROOT_DIR/kubernetes/service.yaml"
    kubectl apply -f "$ROOT_DIR/kubernetes/deployment.yaml"
    kubectl apply -f "$ROOT_DIR/kubernetes/ingress.yaml"
    kubectl apply -f "$ROOT_DIR/kubernetes/hpa.yaml"
    kubectl rollout status deployment/postgres -n clouddeploy --timeout=120s
    kubectl rollout status deployment/clouddeploy-backend -n clouddeploy --timeout=180s
    kubectl get pods,svc,hpa -n clouddeploy
    ;;
  *)
    echo "Usage: $0 [compose|minikube]" >&2
    exit 1
    ;;
esac
