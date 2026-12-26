#!/usr/bin/env bash
# Post-deploy check for a staging or production URL behind HTTPS.
# Usage: bash infra/scripts/staging-check.sh https://crm.example.com
# Optional: CURL_TIMEOUT=10, CERT_WARN_DAYS=30
# Exit 0 means no failures. WARN lines do not fail the run.
set -euo pipefail

BASE_URL="${1:-${STAGING_BASE_URL:-}}"
if [ -z "$BASE_URL" ]; then
  echo "Usage: bash infra/scripts/staging-check.sh https://your-staging-host" >&2
  exit 2
fi
BASE_URL="${BASE_URL%/}"
CURL_TIMEOUT="${CURL_TIMEOUT:-10}"
CERT_WARN_DAYS="${CERT_WARN_DAYS:-30}"

pass=0
fail=0
warn=0

ok() { pass=$((pass + 1)); echo "PASS: $1"; }
bad() { fail=$((fail + 1)); echo "FAIL: $1"; }
note() { warn=$((warn + 1)); echo "WARN: $1"; }

case "$BASE_URL" in
  https://*) ;;
  *)
    bad "Base URL must start with https:// ($BASE_URL)"
    echo "Summary: $pass PASS, $fail FAIL, $warn WARN"
    exit 1
    ;;
esac

HEADERS="$(mktemp)"
BODY="$(mktemp)"
HTTP_BODY="$(mktemp)"
trap 'rm -f "$HEADERS" "$BODY" "$HTTP_BODY"' EXIT

fetch() {
  local url="$1"
  curl -sS --max-time "$CURL_TIMEOUT" -D "$HEADERS" -o "$BODY" -w '%{http_code}' "$url" || echo "000"
}

header_value() {
  # Case-insensitive header lookup from the saved response headers.
  tr -d '\r' <"$HEADERS" | awk -v name="$1" '
    BEGIN { IGNORECASE = 1 }
    index(tolower($0), tolower(name) ":") == 1 { sub(/^[^:]*:[ \t]*/, ""); print; exit }
  '
}

has_header() {
  # $1 header name, $2 expected substring (case-insensitive)
  local value
  value="$(header_value "$1")"
  if [ -n "$value" ] && printf '%s' "$value" | grep -qi -- "$2"; then
    return 0
  fi
  return 1
}

# 1. HTTPS edge and API health through the edge.
code="$(fetch "$BASE_URL/healthz")"
if [ "$code" = "200" ] && grep -q '^ok$' "$BODY"; then
  ok "HTTPS /healthz is 200 and returns ok"
else
  bad "HTTPS /healthz returned $code"
fi

code="$(fetch "$BASE_URL/api/v1/app-config")"
if [ "$code" = "200" ] && grep -q '"platforms"' "$BODY"; then
  ok "API through the edge: /api/v1/app-config is 200"
else
  bad "API through the edge: /api/v1/app-config returned $code"
fi

# 2. Actuator must not be exposed at the edge.
code="$(fetch "$BASE_URL/actuator/health")"
if [ "$code" = "404" ]; then
  ok "/actuator/health is not exposed (404)"
else
  bad "/actuator/health returned $code (expected 404)"
fi

# 3. Security headers.
if has_header "Strict-Transport-Security" "max-age="; then
  ok "Strict-Transport-Security header is present"
else
  bad "Strict-Transport-Security header is missing"
fi
if has_header "X-Content-Type-Options" "nosniff"; then
  ok "X-Content-Type-Options: nosniff"
else
  bad "X-Content-Type-Options header is missing or wrong"
fi
if has_header "X-Frame-Options" "DENY"; then
  ok "X-Frame-Options: DENY"
else
  bad "X-Frame-Options header is missing or wrong"
fi
if has_header "Referrer-Policy" "no-referrer"; then
  ok "Referrer-Policy: no-referrer"
else
  bad "Referrer-Policy header is missing or wrong"
fi
if has_header "Content-Security-Policy" "default-src 'self'"; then
  ok "Content-Security-Policy header is present"
else
  bad "Content-Security-Policy header is missing or wrong"
fi
if has_header "Permissions-Policy" "camera=()"; then
  ok "Permissions-Policy header is present"
else
  bad "Permissions-Policy header is missing or wrong"
fi

# 4. Server banner should not show a version.
server_value="$(header_value Server)"
if [ -z "$server_value" ]; then
  ok "Server header is absent"
elif printf '%s' "$server_value" | grep -q '/'; then
  bad "Server header shows a product/version: $server_value"
else
  note "Server header is present without a version: $server_value"
fi

# 5. Plain HTTP must redirect to HTTPS.
http_url="${BASE_URL/#https:\/\//http://}"
http_code="$(curl -sS --max-time "$CURL_TIMEOUT" -o "$HTTP_BODY" -w '%{http_code}' "$http_url/healthz" || echo "000")"
if [ "$http_code" = "301" ] || [ "$http_code" = "302" ] || [ "$http_code" = "307" ] || [ "$http_code" = "308" ]; then
  ok "Plain HTTP redirects to HTTPS ($http_code)"
else
  bad "Plain HTTP did not redirect to HTTPS (got $http_code)"
fi

# 6. API over plain HTTP must not answer with 200.
api_http_code="$(curl -sS --max-time "$CURL_TIMEOUT" -o "$HTTP_BODY" -w '%{http_code}' "${http_url}/api/v1/app-config" || echo "000")"
if [ "$api_http_code" = "200" ]; then
  bad "Plain HTTP API answered 200 (HTTPS is not enforced)"
else
  ok "Plain HTTP API is not served (got $api_http_code)"
fi

# 7. Certificate expiry (when openssl is available).
if command -v openssl >/dev/null 2>&1; then
  host="${BASE_URL#https://}"
  host="${host%%/*}"
  host="${host%%:*}"
  end_date="$(echo | openssl s_client -servername "$host" -connect "$host:443" 2>/dev/null \
    | openssl x509 -noout -enddate 2>/dev/null | sed -n 's/^notAfter=//p' || true)"
  if [ -n "$end_date" ]; then
    if end_epoch="$(date -d "$end_date" +%s 2>/dev/null || date -j -f '%b %d %H:%M:%S %Y %Z' "$end_date" +%s 2>/dev/null || true)" \
      && [ -n "$end_epoch" ]; then
      days_left=$(((end_epoch - $(date +%s)) / 86400))
      if [ "$days_left" -ge "$CERT_WARN_DAYS" ]; then
        ok "TLS certificate expires in $days_left days ($end_date)"
      else
        bad "TLS certificate expires in $days_left days (under $CERT_WARN_DAYS-day threshold)"
      fi
    else
      note "Could not parse certificate expiry date: $end_date"
    fi
  else
    bad "Could not read the TLS certificate from $host:443"
  fi
else
  note "openssl is not installed; certificate expiry was not checked"
fi

echo "Summary: $pass PASS, $fail FAIL, $warn WARN"
if [ "$fail" -gt 0 ]; then
  exit 1
fi
