#!/usr/bin/env bash
# Validate the nginx edge configs and Compose models without starting the stack.
# Usage: bash infra/scripts/validate-configs.sh
# Requires Docker (CI runs this in the security job).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
NGINX_IMAGE="nginxinc/nginx-unprivileged:alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e"

# 1. Every nginx edge config must pass `nginx -t`. `api` is a Compose service name, so map it locally.
for name in local staging e2e loadtest; do
  docker run --rm --add-host api:127.0.0.1 \
    -v "$ROOT/infra/nginx/${name}-web.conf:/etc/nginx/conf.d/default.conf:ro" \
    "$NGINX_IMAGE" nginx -t >/dev/null 2>&1
  grep -q 'real_ip_header X-Forwarded-For;' "$ROOT/infra/nginx/${name}-web.conf" \
    && grep -q 'real_ip_recursive on;' "$ROOT/infra/nginx/${name}-web.conf" \
    && grep -q 'set_real_ip_from 172.16.0.0/12;' "$ROOT/infra/nginx/${name}-web.conf" \
    && grep -q 'proxy_set_header X-Forwarded-For \$remote_addr;' "$ROOT/infra/nginx/${name}-web.conf" \
    && grep -q 'proxy_set_header X-Forwarded-Proto \$forwarded_proto;' "$ROOT/infra/nginx/${name}-web.conf" \
    && grep -q 'map \$http_x_forwarded_proto \$forwarded_proto' "$ROOT/infra/nginx/${name}-web.conf" || {
      echo "FAIL: ${name}-web.conf is missing trusted-proxy real-IP settings." >&2
      exit 1
    }
  echo "OK: nginx ${name}-web.conf"
done

TMP_ENV="$(mktemp)"
trap 'rm -f "$TMP_ENV"' EXIT

# 2. Base local model resolves with the documented example environment.
cp "$ROOT/.env.example" "$TMP_ENV"
docker compose --env-file "$TMP_ENV" -f "$ROOT/infra/compose/docker-compose.yml" config --quiet
echo "OK: docker-compose.yml"

# 3. Staging override resolves when the required production-style variables are present.
cat >>"$TMP_ENV" <<'EOF'

STAGING_BASE_URL=https://crm-staging.example.com
MAIL_HOST=smtp.example.com
MAIL_FROM=no-reply@crm-staging.example.com
AUTH_JWT_SECRET=config-validation-only-jwt-secret-not-a-real-secret-000000
FILES_SIGNING_KEY=config-validation-only-files-signing-key-not-real-0000
FILES_ENCRYPTION_KEY=config-validation-placeholder-not-secret-files-key
MFA_ENCRYPTION_KEY=config-validation-placeholder-not-secret-mfa-key
EOF
docker compose --env-file "$TMP_ENV" \
  -f "$ROOT/infra/compose/docker-compose.yml" \
  -f "$ROOT/infra/compose/docker-compose.staging.yml" config --quiet
echo "OK: docker-compose.staging.yml"
