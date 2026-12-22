#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/cleanup.sh [compose|minikube|all] [--volumes]
MODE="${1:-compose}"
REMOVE_VOLUMES="${2:-}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cleanup_compose() {
  echo "[cleanup] Stopping Docker Compose stack..."
  if [[ "$REMOVE_VOLUMES" == "--volumes" ]]; then
    docker compose -f "$ROOT_DIR/docker/docker-compose.yml" down -v --remove-orphans
  else
    docker compose -f "$ROOT_DIR/docker/docker-compose.yml" down --remove-orphans
  fi
}

cleanup_minikube() {
  echo "[cleanup] Deleting Kubernetes namespace 'clouddeploy'..."
  kubectl delete namespace clouddeploy --ignore-not-found=true
}

case "$MODE" in
  compose) cleanup_compose ;;
  minikube) cleanup_minikube ;;
  all)
    cleanup_compose
    cleanup_minikube
    ;;
  *)
    echo "Usage: $0 [compose|minikube|all] [--volumes]" >&2
    exit 1
    ;;
esac
