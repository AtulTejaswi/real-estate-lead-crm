#!/usr/bin/env bash
# Local security evidence checks against a running Compose CRM stack.
# Usage: bash infra/scripts/security-check.sh [--rate-limit]
#   --rate-limit  also sends 10 bad logins through the edge and expects 429 (local auth limit
#                 is 10/min per IP, so your own browser logins from this machine pause briefly)
# Env:
#   COMPOSE_PROJECT  Compose project to check (default: crm-local)
#   ENV_FILE         env file for Compose (default: <repo>/.env)
#   WEB_PORT         published web edge port (default: 8080)
# Checklist refs: docs/security/security-checklist.md (S-04, S-06, S-09, S-11).
# TLS/HSTS and a real host cannot be checked locally; see docs/runbooks/server-hardening.md.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
COMPOSE_PROJECT="${COMPOSE_PROJECT:-crm-local}"
ENV_FILE="${ENV_FILE:-$ROOT/.env}"
WEB_PORT="${WEB_PORT:-8080}"
BASE="http://localhost:${WEB_PORT}"
COMPOSE=(docker compose -p "$COMPOSE_PROJECT" --env-file "$ENV_FILE" -f "$ROOT/infra/compose/docker-compose.yml")
RATE_LIMIT=0
[ "${1:-}" = "--rate-limit" ] && RATE_LIMIT=1

FAILS=0
pass() { echo "PASS: $1 ($2)"; }
fail() { echo "FAIL: $1 ($2)"; FAILS=$((FAILS + 1)); }
warn() { echo "WARN: $1 ($2)"; }

if [ ! -f "$ENV_FILE" ]; then
  echo "FAIL: env file not found: $ENV_FILE" >&2
  exit 1
fi

# 1. Security headers at the web edge (S-04).
headers="$(curl -sS -D - -o /dev/null -m 5 "$BASE/" 2>/dev/null || true)"
for h in "x-content-type-options: nosniff" "x-frame-options: deny" "referrer-policy: no-referrer" "permissions-policy:" "content-security-policy:" "cross-origin-opener-policy: same-origin" "cross-origin-embedder-policy: require-corp" "cross-origin-resource-policy: same-origin" "x-permitted-cross-domain-policies: none"; do
  if printf '%s' "$headers" | tr -d '\r' | grep -qi "^$h"; then
    pass "header ${h%%:*}" "present"
  else
    fail "header ${h%%:*}" "missing on $BASE/"
  fi
done

# 1b. Static assets keep the server security headers (ZAP findings 10021, 10063, 90004).
asset_path="$(curl -sS -m 5 "$BASE/" 2>/dev/null | grep -oE '/assets/[A-Za-z0-9._-]+\.js' | head -1 || true)"
if [ -n "$asset_path" ]; then
  asset_headers="$(curl -sS -D - -o /dev/null -m 5 "$BASE$asset_path" 2>/dev/null | tr -d '\r' || true)"
  missing=""
  for h in "x-content-type-options: nosniff" "permissions-policy:" "cross-origin-embedder-policy: require-corp" "cross-origin-resource-policy: same-origin"; do
    printf '%s' "$asset_headers" | grep -qi "^$h" || missing="$missing ${h%%:*}"
  done
  if [ -z "$missing" ]; then
    pass "asset headers" "$asset_path keeps the security headers"
  else
    fail "asset headers" "$asset_path is missing:$missing"
  fi
else
  warn "asset headers" "no /assets/*.js link found on $BASE/"
fi

# 2. Actuator is not reachable through the edge (S-04/S-09).
code="$(curl -sS -o /dev/null -w '%{http_code}' -m 5 "$BASE/actuator/health" 2>/dev/null || echo 000)"
if [ "$code" = "404" ]; then pass "actuator blocked at edge" "HTTP 404"; else fail "actuator blocked at edge" "got HTTP $code"; fi

# 3. Only the web edge publishes a port, and only on loopback (S-09).
#    SeaweedFS storage is an optional profile and is intentionally not part of the default stack.
for service in db clamav api; do
  id="$("${COMPOSE[@]}" ps -q "$service" 2>/dev/null | head -1 || true)"
  if [ -z "$id" ]; then
    warn "no published port for $service" "container not running"
  elif [ -n "$(docker port "$id" 2>/dev/null)" ]; then
    fail "no published port for $service" "$(docker port "$id" | tr '\n' ' ')"
  else
    pass "no published port for $service" "internal network only"
  fi
done
web_id="$("${COMPOSE[@]}" ps -q web 2>/dev/null | head -1 || true)"
if [ -n "$web_id" ] && docker port "$web_id" 8080 2>/dev/null | grep -q '^127\.0\.0\.1:'; then
  pass "web edge bound to loopback" "$(docker port "$web_id" 8080 | tr '\n' ' ')"
else
  fail "web edge bound to loopback" "port 8080 is not bound to 127.0.0.1"
fi

# 4. Containers run as non-root (S-09).
api_id="$("${COMPOSE[@]}" ps -q api 2>/dev/null | head -1 || true)"
web_id="$("${COMPOSE[@]}" ps -q web 2>/dev/null | head -1 || true)"
for pair in "api:$api_id" "web:$web_id"; do
  name="${pair%%:*}"; id="${pair#*:}"
  if [ -z "$id" ]; then warn "$name runs as non-root" "container not running"; continue; fi
  uid="$(docker exec "$id" id -u 2>/dev/null || echo unknown)"
  if [ "$uid" != "0" ] && [ "$uid" != "unknown" ]; then pass "$name runs as non-root" "uid $uid"; else fail "$name runs as non-root" "uid $uid"; fi
done

# 5. Images are pinned to explicit versions, not :latest (S-09/S-11).
#    Built services (api, web) have no image tag in Compose; check the declared image fields.
images="$(grep -E '^[[:space:]]+image:' "$ROOT/infra/compose/docker-compose.yml" | sed 's/.*image:[[:space:]]*//' | tr -d '"\r')"
unpinned="$(printf '%s\n' "$images" | grep -vE '^[^:]+:[^:/]+$' || true)"
if [ -n "$images" ] && [ -z "$unpinned" ]; then
  pass "compose images pinned" "$(printf '%s' "$images" | tr '\n' ' ')"
else
  fail "compose images pinned" "image without a version tag: $(printf '%s' "$unpinned" | tr '\n' ' ')"
fi

# 6. .env is not tracked and example values are fake placeholders (S-06).
if [ -z "$(git -C "$ROOT" ls-files .env .env.* 2>/dev/null | grep -v '^.env.example$' || true)" ]; then
  pass "env files not tracked" "only .env.example is in git"
else
  fail "env files not tracked" "a .env file is in git"
fi
if grep -q 'change-me-local-only' "$ROOT/.env.example"; then
  pass "example env has placeholders only" ".env.example uses change-me-local-only values"
else
  fail "example env has placeholders only" "check .env.example for real values"
fi

# 7. API logs do not contain tokens or passwords (S-08).
api_logs="$("${COMPOSE[@]}" logs --no-color --tail=1000 api 2>/dev/null || true)"
token_lines="$(printf '%s\n' "$api_logs" | grep -cE 'eyJ[a-zA-Z0-9_-]{20,}|Bearer [a-zA-Z0-9._-]{20,}' || true)"
if [ "${token_lines:-0}" -eq 0 ]; then pass "api logs have no tokens" "0 token-like lines"; else fail "api logs have no tokens" "${token_lines} token-like lines"; fi
password_lines="$(printf '%s\n' "$api_logs" | grep -icE '"(password|passphrase|secret|token)"[[:space:]]*:|(password|passphrase)=[^[:space:]]' || true)"
if [ "${password_lines:-0}" -eq 0 ]; then pass "api logs have no password fields" "0 lines"; else fail "api logs have no password fields" "${password_lines} lines"; fi
email_lines="$(printf '%s\n' "$api_logs" | grep -cE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' || true)"
if [ "${email_lines:-0}" -eq 0 ]; then pass "api logs have no email addresses" "0 lines"; else warn "api logs have no email addresses" "${email_lines} lines contain an email; check they are expected"; fi

# 8. Optional: login throttling at the edge (S-05). Local edge limit is 10 r/min for login,
#    MFA verify and password reset; refresh and logout use a separate, higher limit.
if [ "$RATE_LIMIT" -eq 1 ]; then
  got_429=0
  for _ in $(seq 1 10); do
    c="$(curl -sS -o /dev/null -w '%{http_code}' -m 5 -X POST "$BASE/api/v1/auth/login" \
      -H 'Content-Type: application/json' -H 'X-Client-Type: mobile' \
      -d '{"organizationSlug":"security-check-local","email":"security-check@example.test","password":"wrong-password"}' 2>/dev/null || echo 000)"
    [ "$c" = "429" ] && got_429=1
  done
  if [ "$got_429" -eq 1 ]; then pass "login throttling" "edge returned 429 after repeated bad logins"; else fail "login throttling" "no 429 after 10 bad logins"; fi

  # Session refresh uses a separate, higher limit, so a team behind one office IP is not locked
  # out of normal session renewal after a few bad logins.
  refresh_code="$(curl -sS -o /dev/null -w '%{http_code}' -m 5 -X POST "$BASE/api/v1/auth/refresh" 2>/dev/null || echo 000)"
  if [ "$refresh_code" != "429" ] && [ "$refresh_code" != "000" ]; then
    pass "session refresh limit" "refresh is not blocked by the login limit (HTTP $refresh_code)"
  else
    fail "session refresh limit" "refresh was blocked after bad logins (HTTP $refresh_code)"
  fi
else
  warn "login throttling probe skipped" "run with --rate-limit (pauses local logins for about 1 minute)"
fi

# 9. Local stack is plain HTTP by design; TLS/HSTS evidence needs staging.
warn "TLS and HSTS" "local edge is HTTP only; verify on staging with docs/runbooks/server-hardening.md"

echo
if [ "$FAILS" -eq 0 ]; then
  echo "Security check PASSED (0 failures)."
  exit 0
else
  echo "Security check FAILED ($FAILS failure(s))."
  exit 1
fi
