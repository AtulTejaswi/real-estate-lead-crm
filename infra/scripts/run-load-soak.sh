#!/usr/bin/env bash
# Small local load and soak check for the main API endpoints on a fresh Compose stack.
# Uses its own Compose project (crm-loadtest), port (18095) and volumes, so the local dev
# stack (crm-local) is never touched. The stack and its volumes are removed when the script ends.
# Needs Docker, Node.js 20 or newer, and .env at the repo root (copy .env.example).
# Usage:
#   bash infra/scripts/run-load-soak.sh
#   RESULT_FILE=docs/phase-11/load-soak-local.json bash infra/scripts/run-load-soak.sh
# Tunable env: WEB_PORT, LOAD_CONCURRENCY, LOAD_SECONDS, SOAK_CONCURRENCY, SOAK_SECONDS, THINK_MS
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export WEB_PORT="${WEB_PORT:-18095}"
export WEB_NGINX_CONF="${WEB_NGINX_CONF:-../nginx/loadtest-web.conf}"
COMPOSE=(docker compose -p crm-loadtest --env-file "$ROOT/.env" -f "$ROOT/infra/compose/docker-compose.yml")

export BASE_URL="http://127.0.0.1:${WEB_PORT}"
export ORG_SLUG="${ORG_SLUG:-load-realty}"
export ORG_NAME="${ORG_NAME:-Load Realty}"
export ADMIN_NAME="${ADMIN_NAME:-Load Admin}"
export ADMIN_EMAIL="${ADMIN_EMAIL:-admin@load.test}"
export ADMIN_PASSWORD="${ADMIN_PASSWORD:-Load-Admin-Passphrase-2026!}"

if [ ! -f "$ROOT/.env" ]; then
  echo "Missing .env at repository root (copy .env.example first)." >&2
  exit 1
fi

cleanup() {
  "${COMPOSE[@]}" down -v >/dev/null 2>&1 || true
}
trap cleanup EXIT

"${COMPOSE[@]}" down -v >/dev/null 2>&1 || true
"${COMPOSE[@]}" up -d --build

healthy=0
for _ in $(seq 1 150); do
  if curl -fsS "$BASE_URL/healthz" >/dev/null 2>&1; then
    healthy=1
    break
  fi
  sleep 2
done
if [ "$healthy" -ne 1 ]; then
  echo "Load-test web edge did not become healthy." >&2
  "${COMPOSE[@]}" logs --tail=100 api web >&2 || true
  exit 1
fi

# Wait for API readiness through the edge path (the API itself is internal; check app-config).
api_ready=0
for _ in $(seq 1 90); do
  if curl -fsS "$BASE_URL/api/v1/app-config?platform=WEB&version=0.1.0" >/dev/null 2>&1; then
    api_ready=1
    break
  fi
  sleep 2
done
if [ "$api_ready" -ne 1 ]; then
  echo "API did not become ready." >&2
  "${COMPOSE[@]}" logs --tail=100 api >&2 || true
  exit 1
fi

printf '%s' "$ADMIN_PASSWORD" | "${COMPOSE[@]}" run --rm --no-deps api \
  --spring.profiles.active=bootstrap \
  --org-name="$ORG_NAME" \
  --org-slug="$ORG_SLUG" \
  --admin-name="$ADMIN_NAME" \
  --admin-email="$ADMIN_EMAIL" \
  --password-stdin

api_id="$("${COMPOSE[@]}" ps -q api)"
mem_log="$(mktemp)"
(
  while true; do
    mem="$(docker stats --no-stream --format '{{.MemUsage}}' "$api_id" 2>/dev/null || true)"
    if [ -n "$mem" ]; then
      printf '%s %s\n' "$(date +%H:%M:%S)" "$mem" >> "$mem_log"
    fi
    sleep 5
  done
) &
mem_pid=$!

result=0
node "$ROOT/infra/loadtest/load-soak.mjs" || result=$?

kill "$mem_pid" 2>/dev/null || true
wait "$mem_pid" 2>/dev/null || true
echo
echo "API container memory samples (time, usage / limit):"
cat "$mem_log"
rm -f "$mem_log"
exit "$result"
