#!/usr/bin/env bash
# Health monitor for a running Compose CRM stack. One check per run, or repeat with --watch.
# Usage: bash infra/scripts/monitor.sh [--watch SECONDS]
# Env:
#   COMPOSE_PROJECT   Compose project to check (default: crm-local)
#   ENV_FILE          env file for Compose (default: <repo>/.env)
#   WEB_PORT          published web edge port (default: 8080)
#   SHARE_DIR         where backups are written (default: <repo>/backups)
#   BACKUP_MAX_AGE_H ours before a missing backup is an alert (default: 26; 0 disables)
#   DISK_MIN_MB       minimum free MB in the backup location (default: 2048; 0 disables)
#   ALERT_WEBHOOK_URL if set, POST {"text": "..."} to this URL on failure and recovery
# Exit code: 0 when all checks pass, 1 when any check fails.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
COMPOSE_PROJECT="${COMPOSE_PROJECT:-crm-local}"
ENV_FILE="${ENV_FILE:-$ROOT/.env}"
WEB_PORT="${WEB_PORT:-8080}"
SHARE_DIR="${BACKUP_DIR:-$ROOT/backups}"
BACKUP_MAX_AGE_H="${BACKUP_MAX_AGE_HOURS:-26}"
DISK_MIN_MB="${DISK_MIN_MB:-2048}"
ALERT_WEBHOOK_URL="${ALERT_WEBHOOK_URL:-}"
STATE_FILE="${TMPDIR:-/tmp}/crm-monitor-state-${COMPOSE_PROJECT}"
COMPOSE=(docker compose -p "$COMPOSE_PROJECT" --env-file "$ENV_FILE" -f "$ROOT/infra/compose/docker-compose.yml")

WATCH=0
if [ "${1:-}" = "--watch" ]; then
  WATCH="${2:-60}"
fi

container_health() {
  local service="$1" id
  id="$("${COMPOSE[@]}" ps -q "$service" 2>/dev/null | head -1 || true)"
  if [ -z "$id" ]; then
    echo "missing"
  else
    docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "$id" 2>/dev/null || echo unknown
  fi
}

notify() {
  local message="$1"
  if [ -n "$ALERT_WEBHOOK_URL" ]; then
    curl -fsS -m 10 -H 'Content-Type: application/json' -d "$(printf '{"text": "%s"}' "$message")" "$ALERT_WEBHOOK_URL" >/dev/null || echo "WARN: alert webhook failed." >&2
  fi
}

run_checks() {
  local fails=0
  check() {
    local name="$1" ok="$2" detail="$3"
    if [ "$ok" = "1" ]; then
      echo "PASS: $name ($detail)"
    else
      echo "FAIL: $name ($detail)"
      fails=$((fails + 1))
    fi
  }

  # Web edge is up.
  local health
  health="$(curl -fsS -m 5 "http://localhost:${WEB_PORT}/healthz" 2>/dev/null || true)"
  check "web edge /healthz" "$([ "$health" = "ok" ] && echo 1 || echo 0)" "http://localhost:${WEB_PORT}/healthz"

  # API and database answer through the edge (app-config reads the database).
  local cfg
  cfg="$(curl -fsS -m 5 "http://localhost:${WEB_PORT}/api/v1/app-config?platform=WEB&version=0.1.0" 2>/dev/null || true)"
  check "api + database" "$(printf '%s' "$cfg" | grep -q '"updateRequired"' && echo 1 || echo 0)" "app-config through edge"

  # Container health for the services that have checks.
  local dbh clamh apih webh
  dbh="$(container_health db)"
  check "container db" "$([ "$dbh" = "healthy" ] && echo 1 || echo 0)" "$dbh"
  clamh="$(container_health clamav)"
  check "container clamav" "$([ "$clamh" = "healthy" ] && echo 1 || echo 0)" "$clamh"
  apih="$(container_health api)"
  check "container api" "$([ "$apih" = "healthy" ] && echo 1 || echo 0)" "$apih"
  webh="$(container_health web)"
  check "container web" "$([ "$webh" = "healthy" ] && echo 1 || echo 0)" "$webh"

  # All expected containers are running (the optional storage profile is not part of the default stack).
  local not_running=""
  for service in db clamav api web; do
    local id state
    id="$("${COMPOSE[@]}" ps -q "$service" 2>/dev/null | head -1 || true)"
    state=""
    [ -n "$id" ] && state="$(docker inspect --format '{{.State.Status}}' "$id" 2>/dev/null || true)"
    [ "$state" = "running" ] || not_running="$not_running $service:${state:-missing}"
  done
  check "all four services running" "$([ -z "$not_running" ] && echo 1 || echo 0)" "${not_running:-db clamav api web}"

  # Free disk space where backups are written.
  if [ "${DISK_MIN_MB}" -gt 0 ] 2>/dev/null; then
    mkdir -p "$SHARE_DIR" 2>/dev/null || true
    local free_mb
    free_mb="$(df -Pk "$SHARE_DIR" 2>/dev/null | awk 'NR==2 {print int($4/1024)}')"
    free_mb="${free_mb:-0}"
    check "disk space (>= ${DISK_MIN_MB} MB free)" "$([ "$free_mb" -ge "$DISK_MIN_MB" ] && echo 1 || echo 0)" "${free_mb} MB free"
  fi

  # A recent backup exists.
  if [ "${BACKUP_MAX_AGE_H}" -gt 0 ] 2>/dev/null; then
    local newest age_h ok
    newest="$(ls -1dt "$SHARE_DIR"/*/ 2>/dev/null | head -1 || true)"
    age_h=""
    ok=0
    if [ -n "$newest" ] && [ -f "$newest/manifest.txt" ]; then
      age_h="$(( ($(date +%s) - $(date -r "$newest" +%s)) / 3600 ))"
      [ "$age_h" -le "$BACKUP_MAX_AGE_H" ] && ok=1
    fi
    local detail="${age_h:+${age_h} h old}"
    [ -n "$detail" ] || detail="none found; run infra/scripts/backup.sh"
    check "recent backup (<= ${BACKUP_MAX_AGE_H} h old)" "$ok" "$detail"
  fi

  # API log scan: tokens must not appear in logs.
  local log_hits
  log_hits="$("${COMPOSE[@]}" logs --no-color --tail=500 api 2>/dev/null | grep -cE 'eyJ[a-zA-Z0-9_-]{20,}|Bearer [a-zA-Z0-9._-]{20,}' || true)"
  check "api logs free of tokens" "$([ "${log_hits:-0}" -eq 0 ] && echo 1 || echo 0)" "${log_hits:-0} token-like lines in last 500"

  return "$fails"
}

while true; do
  echo "=== $(date -u +%Y-%m-%dT%H:%M:%SZ) project=$COMPOSE_PROJECT ==="
  run_checks
  fails=$?
  prev="$(cat "$STATE_FILE" 2>/dev/null || echo ok)"
  if [ "$fails" -ne 0 ]; then
    echo "Monitor: $fails check(s) FAILED."
    [ "$prev" != "failed" ] && notify "CRM monitor ($COMPOSE_PROJECT): $fails check(s) failed at $(date -u +%H:%MZ). See monitor output."
    echo failed > "$STATE_FILE"
  else
    echo "Monitor: all checks passed."
    [ "$prev" = "failed" ] && notify "CRM monitor ($COMPOSE_PROJECT): recovered at $(date -u +%H:%MZ)."
    echo ok > "$STATE_FILE"
  fi
  [ "$WATCH" -gt 0 ] || exit "$fails"
  sleep "$WATCH"
done
