#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="${BACKUP_DIR:-$ROOT_DIR/backups}"
DB_CONTAINER="${DB_CONTAINER:-clouddeploy-postgres}"
POSTGRES_DB="${POSTGRES_DB:-clouddeploy}"
POSTGRES_USER="${POSTGRES_USER:-clouddeploy}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="$BACKUP_DIR/${POSTGRES_DB}_${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

echo "[backup] Dumping database '$POSTGRES_DB' from container '$DB_CONTAINER'..."
docker exec "$DB_CONTAINER" pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" | gzip > "$OUT_FILE"

echo "[backup] Saved backup to $OUT_FILE"
# Retain the 7 most recent backups
find "$BACKUP_DIR" -name "${POSTGRES_DB}_*.sql.gz" -type f -print0 \
  | xargs -0 ls -1t 2>/dev/null \
  | tail -n +8 \
  | xargs -r rm -f
