#!/bin/sh
# Creates the runtime database logins on a fresh PostgreSQL data volume.
# Runs once from /docker-entrypoint-initdb.d as the bootstrap user (POSTGRES_USER).
# Logins:
#   crm_owner - not created here in Compose: POSTGRES_USER (crm_owner) owns the database and
#               runs Flyway migrations. In installed deployments the DBA creates a non-superuser
#               owner login with the same grants.
#   crm_app   - runtime login for the tenant API. No superuser, no BYPASSRLS, not a table owner.
#   crm_platform - runtime login for the platform surface (Phase 3, PLAT-01). No table grants yet.
set -eu

: "${CRM_APP_DB_PASSWORD:?Set CRM_APP_DB_PASSWORD in .env (copy .env.example) and pass --env-file .env}"
: "${CRM_PLATFORM_DB_PASSWORD:?Set CRM_PLATFORM_DB_PASSWORD in .env (copy .env.example) and pass --env-file .env}"

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  -v app_password="$CRM_APP_DB_PASSWORD" \
  -v platform_password="$CRM_PLATFORM_DB_PASSWORD" <<'SQL'
SELECT format(
  'CREATE ROLE crm_app LOGIN PASSWORD %L NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS',
  :'app_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'crm_app')
\gexec

SELECT format(
  'CREATE ROLE crm_platform LOGIN PASSWORD %L NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS',
  :'platform_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'crm_platform')
\gexec

SELECT format('GRANT CONNECT ON DATABASE %I TO crm_app, crm_platform', current_database())
\gexec
SQL
