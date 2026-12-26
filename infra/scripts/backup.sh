#!/usr/bin/env bash
# Back up a Compose CRM stack: PostgreSQL dump, private file volume and checksums.
# Usage: bash infra/scripts/backup.sh
# Env:
#   COMPOSE_PROJECT   Compose project to back up (default: crm-local)
#   ENV_FILE          env file for Compose (default: <repo>/.env)
#   BACKUP_DIR        where backups are written (default: <repo>/backups)
#   BACKUP_PASSPHRASE if set, each artifact is encrypted with AES-256 (openssl, PBKDF2)
# The backup holds personal data. Keep it private and never commit it (backups/ is ignored).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
COMPOSE_PROJECT="${COMPOSE_PROJECT:-crm-local}"
ENV_FILE="${ENV_FILE:-$ROOT/.env}"
BACKUP_ROOT="${BACKUP_DIR:-$ROOT/backups}"
BACKUP_PASSPHRASE="${BACKUP_PASSPHRASE:-}"
POSTGRES_IMAGE="${POSTGRES_IMAGE:-postgres:18}"
COMPOSE=(docker compose -p "$COMPOSE_PROJECT" --env-file "$ENV_FILE" -f "$ROOT/infra/compose/docker-compose.yml")

if [ ! -f "$ENV_FILE" ]; then
  echo "FAIL: env file not found: $ENV_FILE" >&2
  exit 1
fi

# Load the non-secret names used by the Compose stack (values are not printed).
set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a
DB_NAME="${POSTGRES_DB:-crm}"
DB_OWNER="${POSTGRES_USER:-crm_owner}"

if [ -n "$BACKUP_PASSPHRASE" ] && ! command -v openssl >/dev/null 2>&1; then
  echo "FAIL: BACKUP_PASSPHRASE is set but openssl is not on PATH." >&2
  exit 1
fi

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
DEST="$BACKUP_ROOT/$STAMP"
mkdir -p "$DEST"

echo "Back up project '$COMPOSE_PROJECT' to $DEST"

# 1. PostgreSQL dump in custom format (keeps ownership and grants).
"${COMPOSE[@]}" exec -T db pg_dump -U "$DB_OWNER" -d "$DB_NAME" -Fc > "$DEST/db.dump"
if [ ! -s "$DEST/db.dump" ]; then
  echo "FAIL: database dump is empty." >&2
  exit 1
fi
echo "OK: database dump ($(wc -c < "$DEST/db.dump" | tr -d ' ') bytes)"

# 2. Private attachment volume. The API stores uploads in files-data.
#    storage-data (SeaweedFS) is included for completeness; the API does not use it yet.
emit_volume() {
  local volume="$1" file="$2"
  if docker volume inspect "$volume" >/dev/null 2>&1; then
    MSYS_NO_PATHCONV=1 docker run --rm -v "$volume:/data:ro" "$POSTGRES_IMAGE" tar -C /data -cf - . > "$file"
    echo "OK: volume $volume ($(wc -c < "$file" | tr -d ' ') bytes)"
  else
    echo "WARN: volume $volume not found; skipped." >&2
  fi
}
emit_volume "${COMPOSE_PROJECT}_files-data" "$DEST/files.tar"
emit_volume "${COMPOSE_PROJECT}_storage-data" "$DEST/storage.tar"

# 3. Optional encryption. The plain file is removed after the encrypted file is complete.
if [ -n "$BACKUP_PASSPHRASE" ]; then
  for f in "$DEST"/*.dump "$DEST"/*.tar; do
    [ -f "$f" ] || continue
    openssl enc -aes-256-cbc -pbkdf2 -salt -pass "env:BACKUP_PASSPHRASE" -in "$f" -out "$f.enc"
    rm -f "$f"
  done
  echo "OK: artifacts encrypted (AES-256, PBKDF2). Keep the passphrase outside this machine."
fi

# 4. Manifest: what was backed up, from which commit, and the checksums.
GIT_COMMIT="$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"
{
  echo "created_utc=$STAMP"
  echo "project=$COMPOSE_PROJECT"
  echo "database=$DB_NAME"
  echo "git_commit=$GIT_COMMIT"
  echo "encrypted=$([ -n "$BACKUP_PASSPHRASE" ] && echo yes || echo no)"
} > "$DEST/manifest.txt"
(cd "$DEST" && sha256sum ./*.dump* ./*.tar* > SHA256SUMS)

# Keep permissions tight on machines that support chmod.
chmod 700 "$DEST" 2>/dev/null || true
chmod 600 "$DEST"/* 2>/dev/null || true

echo "Backup complete: $DEST"
echo "Verify checksums: (cd \"$DEST\" && sha256sum -c SHA256SUMS)"
echo "Restore drill:   bash infra/scripts/restore-drill.sh \"$DEST\""
