#!/usr/bin/env bash
# Run the 9 Playwright journeys (1, 2, 3, 4, 6, 7 and Phase 9 journeys 8, 9, 10) on a fresh Compose stack.
# On slow or offline networks, set CLAMAV_NO_FRESHCLAMD=true to skip the scanner database update.
# Resets the isolated crm-e2e Compose volumes, builds the stack, bootstraps the first Admin, then runs Playwright.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# Separate Compose project, volume, network and port so the local dev stack is not touched.
export WEB_PORT="${WEB_PORT:-18080}"
COMPOSE=(docker compose -p crm-e2e --env-file "$ROOT/.env" -f "$ROOT/infra/compose/docker-compose.yml")

export E2E_ORG_NAME="${E2E_ORG_NAME:-E2E Realty}"
export E2E_ORG_SLUG="${E2E_ORG_SLUG:-e2e-realty}"
export E2E_ADMIN_NAME="${E2E_ADMIN_NAME:-E2E Admin}"
export E2E_ADMIN_EMAIL="${E2E_ADMIN_EMAIL:-admin@acme-e2e.com}"
export E2E_ADMIN_PASSWORD="${E2E_ADMIN_PASSWORD:-E2E-Admin-Passphrase-2026!}"
export E2E_BASE_URL="${E2E_BASE_URL:-http://localhost:${WEB_PORT}}"
export WEB_NGINX_CONF="${WEB_NGINX_CONF:-../nginx/e2e-web.conf}"

cleanup() {
  "${COMPOSE[@]}" down -v >/dev/null 2>&1 || true
}
trap cleanup EXIT

if [ ! -f "$ROOT/.env" ]; then
  echo "Missing .env at repository root (copy .env.example first)." >&2
  exit 1
fi

"${COMPOSE[@]}" down -v >/dev/null 2>&1 || true
"${COMPOSE[@]}" up -d --build

healthy=0
for _ in $(seq 1 120); do
  if curl -fsS "$E2E_BASE_URL/healthz" >/dev/null 2>&1; then
    healthy=1
    break
  fi
  sleep 2
done
if [ "$healthy" -ne 1 ]; then
  echo "E2E web edge did not become healthy." >&2
  "${COMPOSE[@]}" logs --tail=100 api web >&2 || true
  exit 1
fi

# ClamAV loads signatures on a fresh volume. Wait for it so CSV uploads are scanned and do not fail.
clamav_healthy=0
# Loading signatures can take several minutes on a small machine; allow up to 15 minutes.
for _ in $(seq 1 360); do
  clamav_container="$("${COMPOSE[@]}" ps -q clamav 2>/dev/null || true)"
  clamav_status="$(docker inspect --format '{{.State.Health.Status}}' "$clamav_container" 2>/dev/null || true)"
  if [ "$clamav_status" = "healthy" ]; then
    clamav_healthy=1
    break
  fi
  sleep 2
done
if [ "$clamav_healthy" -ne 1 ]; then
  echo "ClamAV did not become healthy." >&2
  "${COMPOSE[@]}" logs --tail=50 clamav >&2 || true
  exit 1
fi

printf '%s' "$E2E_ADMIN_PASSWORD" | "${COMPOSE[@]}" run --rm --no-deps api \
  --spring.profiles.active=bootstrap \
  --org-name="$E2E_ORG_NAME" \
  --org-slug="$E2E_ORG_SLUG" \
  --admin-name="$E2E_ADMIN_NAME" \
  --admin-email="$E2E_ADMIN_EMAIL" \
  --password-stdin

if [ ! -d "$ROOT/web/node_modules" ]; then
  npm --prefix "$ROOT/web" ci --no-audit --no-fund
fi

(cd "$ROOT/web" && npm run test:e2e)
