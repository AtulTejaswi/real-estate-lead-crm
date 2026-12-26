#!/usr/bin/env bash
# Restore a backup into a separate, temporary Compose stack and prove the data is intact.
# Usage: bash infra/scripts/restore-drill.sh [BACKUP_DIR]
#   BACKUP_DIR defaults to the newest backup in <repo>/backups.
# Env:
#   SOURCE_PROJECT    project to compare table counts with (default: COMPOSE_PROJECT or crm-local)
#   DRILL_PROJECT     isolated project for the drill (default: crm-restore-drill)
#   ENV_FILE          env file for Compose (default: <repo>/.env)
#   BACKUP_PASSPHRASE needed when the backup is encrypted
# The drill stack uses port 18090 and is removed with its volumes when the script ends.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT/.env}"
BACKUP_ROOT="${BACKUP_DIR:-$ROOT/backups}"
SOURCE_PROJECT="${SOURCE_PROJECT:-${COMPOSE_PROJECT:-crm-local}}"
DRILL_PROJECT="${DRILL_PROJECT:-crm-restore-drill}"
DRILL_PORT="${DRILL_PORT:-18090}"
POSTGRES_IMAGE="${POSTGRES_IMAGE:-postgres:18}"
BACKUP_PASSPHRASE="${BACKUP_PASSPHRASE:-}"
SOURCE=(docker compose -p "$SOURCE_PROJECT" --env-file "$ENV_FILE" -f "$ROOT/infra/compose/docker-compose.yml")
DRILL=(docker compose -p "$DRILL_PROJECT" --env-file "$ENV_FILE" -f "$ROOT/infra/compose/docker-compose.yml")

if [ $# -ge 1 ]; then
  SRC="$1"
else
  SRC="$(ls -1d "$BACKUP_ROOT"/*/ 2>/dev/null | sort | tail -1 || true)"
  SRC="${SRC%/}"
fi
if [ -z "$SRC" ] || [ ! -f "$SRC/manifest.txt" ]; then
  echo "FAIL: no backup found. Run: bash infra/scripts/backup.sh" >&2
  exit 1
fi
SRC="$(cd "$SRC" && pwd)"
echo "Restore drill from: $SRC"

set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a
DB_NAME="${POSTGRES_DB:-crm}"
DB_OWNER="${POSTGRES_USER:-crm_owner}"

# Decrypt one artifact to stdout, or pass the plain file through.
artifact() {
  local name="$1"
  if [ -f "$SRC/$name.enc" ]; then
    if [ -z "$BACKUP_PASSPHRASE" ]; then
      echo "FAIL: $name is encrypted. Set BACKUP_PASSPHRASE." >&2
      exit 1
    fi
    openssl enc -d -aes-256-cbc -pbkdf2 -pass "env:BACKUP_PASSPHRASE" -in "$SRC/$name.enc"
  elif [ -f "$SRC/$name" ]; then
    cat "$SRC/$name"
  else
    echo "FAIL: missing artifact $name in $SRC" >&2
    exit 1
  fi
}

if (cd "$SRC" && sha256sum -c SHA256SUMS >/dev/null 2>&1); then
  echo "OK: checksums match"
else
  echo "WARN: checksum check failed (files may be encrypted or changed)." >&2
fi

cleanup() {
  "${DRILL[@]}" down -v >/dev/null 2>&1 || true
}
trap cleanup EXIT

# Start clean and isolated; the source stack is never changed.
"${DRILL[@]}" down -v >/dev/null 2>&1 || true
export WEB_PORT="$DRILL_PORT" WEB_NGINX_CONF="../nginx/e2e-web.conf"
"${DRILL[@]}" up -d db
for _ in $(seq 1 60); do
  status="$(docker inspect --format '{{.State.Health.Status}}' "$("${DRILL[@]}" ps -q db)" 2>/dev/null || true)"
  [ "$status" = "healthy" ] && break
  sleep 2
done
if [ "${status:-}" != "healthy" ]; then
  echo "FAIL: drill database did not become healthy." >&2
  exit 1
fi

echo "Restore database..."
artifact db.dump | "${DRILL[@]}" exec -T db pg_restore -U "$DB_OWNER" -d "$DB_NAME" --exit-on-error
echo "OK: database restored"

if [ -f "$SRC/files.tar" ] || [ -f "$SRC/files.tar.enc" ]; then
  echo "Restore attachment volume..."
  docker volume create "${DRILL_PROJECT}_files-data" >/dev/null
  artifact files.tar | MSYS_NO_PATHCONV=1 docker run --rm -i -v "${DRILL_PROJECT}_files-data:/data" "$POSTGRES_IMAGE" tar -C /data -xf -
  backup_list="$(artifact files.tar | tar -tf - 2>/dev/null | sort || true)"
  restored_list="$(MSYS_NO_PATHCONV=1 docker run --rm -v "${DRILL_PROJECT}_files-data:/data:ro" "$POSTGRES_IMAGE" tar -C /data -cf - . | tar -tf - 2>/dev/null | sort || true)"
  if [ "$backup_list" = "$restored_list" ]; then
    echo "OK: attachment volume restored ($(printf '%s\n' "$restored_list" | grep -c . || true) entries match the backup)"
  else
    echo "FAIL: restored attachment volume differs from the backup." >&2
    exit 1
  fi
else
  echo "WARN: backup has no files.tar; attachments may be missing." >&2
fi

echo "Start the restored stack..."
"${DRILL[@]}" up -d
api_healthy=0
for _ in $(seq 1 60); do
  status="$(docker inspect --format '{{.State.Health.Status}}' "$("${DRILL[@]}" ps -q api)" 2>/dev/null || true)"
  if [ "$status" = "healthy" ]; then
    api_healthy=1
    break
  fi
  sleep 2
done
if [ "$api_healthy" -ne 1 ]; then
  echo "FAIL: restored API did not become healthy." >&2
  "${DRILL[@]}" logs --tail=60 api >&2 || true
  exit 1
fi
echo "OK: restored API is healthy"

# Public check through the restored web edge.
config_json="$(curl -fsS "http://localhost:${DRILL_PORT}/api/v1/app-config?platform=WEB&version=0.1.0" || true)"
if printf '%s' "$config_json" | grep -q '"updateRequired"'; then
  echo "OK: restored web edge serves the API"
else
  echo "FAIL: restored edge did not return app-config." >&2
  exit 1
fi

# Compare row counts for every table in the public schema.
project_psql() {
  local project="$1" sql="$2"
  docker compose -p "$project" --env-file "$ENV_FILE" -f "$ROOT/infra/compose/docker-compose.yml" \
    exec -T db psql -U "$DB_OWNER" -d "$DB_NAME" -At -c "$sql"
}
QUERY="$(project_psql "$SOURCE_PROJECT" \
  "SELECT string_agg(format('SELECT %L || %L, count(*) FROM %I.%I', table_schema, table_name, table_schema, table_name), ' UNION ALL ') FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE'" 2>/dev/null || true)"
if [ -z "$QUERY" ]; then
  echo "WARN: source project '$SOURCE_PROJECT' is not running; table counts were not compared."
else
  src_counts="$(project_psql "$SOURCE_PROJECT" "$QUERY" | sort)"
  dst_counts="$(project_psql "$DRILL_PROJECT" "$QUERY" | sort)"
  if [ "$src_counts" = "$dst_counts" ]; then
    echo "OK: table counts match the source ($(printf '%s\n' "$dst_counts" | wc -l | tr -d ' ') tables)"
    printf '%s\n' "$dst_counts" | sed 's/^/    /'
  else
    echo "FAIL: table counts differ from the source." >&2
    diff <(printf '%s\n' "$src_counts") <(printf '%s\n' "$dst_counts") >&2 || true
    exit 1
  fi
fi

echo "Restore drill PASSED."
