-- Test database setup. Runs as the Testcontainers superuser before Flyway.
-- Mirrors infra/postgres/init/01-roles.sh: migrations run as crm_owner (non-superuser, table
-- owner), the API runs as crm_app, and crm_platform is reserved for the Phase 3 platform surface.
CREATE ROLE crm_owner LOGIN PASSWORD 'crm_owner_test'
    NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS;
CREATE ROLE crm_app LOGIN PASSWORD 'crm_app_test'
    NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS;
CREATE ROLE crm_platform LOGIN PASSWORD 'crm_platform_test'
    NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS;

ALTER DATABASE test OWNER TO crm_owner;
ALTER SCHEMA public OWNER TO crm_owner;
