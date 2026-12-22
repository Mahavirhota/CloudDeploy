#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://127.0.0.1:8080}"
RETRIES="${RETRIES:-15}"
DELAY="${DELAY:-3}"

check_endpoint() {
  local path="$1"
  local label="$2"
  for ((i = 1; i <= RETRIES; i++)); do
    if curl -fsS --max-time 5 "${BASE_URL}${path}" >/dev/null 2>&1; then
      echo "[health] OK: ${label} (${BASE_URL}${path})"
      return 0
    fi
    echo "[health] Waiting for ${label} (${i}/${RETRIES})..."
    sleep "$DELAY"
  done
  echo "[health] FAIL: ${label} did not respond at ${BASE_URL}${path}" >&2
  return 1
}

check_endpoint "/health" "liveness"
check_endpoint "/ready" "readiness (database)"
echo "[health] CloudDeploy API is healthy."
