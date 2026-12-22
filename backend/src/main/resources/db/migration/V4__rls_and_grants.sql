-- Phase 2, slice S0: tenant context helpers, row-level security and privileges.
-- Prerequisites: the logins crm_app and crm_platform must exist before this migration runs.
--   Compose: infra/postgres/init/01-roles.sh runs on a fresh data volume.
--   Tests:   backend/src/test/resources/db/test-roles.sql.
--   Installed deployments: a DBA runs the same role creation script before the first start.
-- Tables are owned by the migration login (crm_owner). crm_app is not an owner, is not a
-- superuser and has no BYPASSRLS, so the policies below always apply to it.

CREATE SCHEMA app;

-- Returns the tenant id set for the current transaction with
--   SELECT set_config('app.organization_id', '<uuid>', true);
-- Returns NULL (fail closed) when the setting is missing or malformed.
CREATE FUNCTION app.current_organization_id() RETURNS uuid
LANGUAGE sql STABLE
AS $$
    SELECT CASE
        WHEN current_setting('app.organization_id', true) ~
            '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
            THEN current_setting('app.organization_id', true)::uuid
        ELSE NULL
    END
$$;

-- Narrow cross-tenant lookups for calls that arrive before a tenant is known (refresh, invite,
-- password reset). They return only the key fields needed to set the tenant context.
-- They are owned by the migration login, which is the table owner and therefore bypasses RLS.
CREATE FUNCTION app.lookup_refresh_token(p_hash text)
RETURNS TABLE (organization_id uuid, session_id uuid, user_id uuid, family_id uuid)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
    SELECT s.organization_id, s.id, s.user_id, s.family_id
    FROM public.refresh_session s
    WHERE s.token_hash = p_hash
$$;

CREATE FUNCTION app.lookup_one_time_token(p_hash text)
RETURNS TABLE (
    organization_id uuid,
    token_id uuid,
    user_id uuid,
    purpose text,
    expires_at timestamptz,
    used_at timestamptz
)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
    SELECT t.organization_id, t.id, t.user_id, t.purpose, t.expires_at, t.used_at
    FROM public.one_time_token t
    WHERE t.token_hash = p_hash
$$;

-- Row-level security on every tenant table.
ALTER TABLE team ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_account ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_role ENABLE ROW LEVEL SECURITY;
ALTER TABLE refresh_session ENABLE ROW LEVEL SECURITY;
ALTER TABLE one_time_token ENABLE ROW LEVEL SECURITY;
ALTER TABLE mfa_credential ENABLE ROW LEVEL SECURITY;
ALTER TABLE mfa_recovery_code ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_event ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON team
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON user_account
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON user_role
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON refresh_session
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON one_time_token
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON mfa_credential
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON mfa_recovery_code
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON audit_event
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

-- Privileges: no object creation for the runtime logins; no UPDATE or DELETE on audit_event.
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO crm_app, crm_platform;
GRANT USAGE ON SCHEMA app TO crm_app;

REVOKE ALL ON FUNCTION app.current_organization_id() FROM PUBLIC;
REVOKE ALL ON FUNCTION app.lookup_refresh_token(text) FROM PUBLIC;
REVOKE ALL ON FUNCTION app.lookup_one_time_token(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION app.current_organization_id() TO crm_app;
GRANT EXECUTE ON FUNCTION app.lookup_refresh_token(text) TO crm_app;
GRANT EXECUTE ON FUNCTION app.lookup_one_time_token(text) TO crm_app;

-- Reference tables: read-only for the app login.
GRANT SELECT ON organization, role, permission, role_permission TO crm_app;

-- Tenant tables: least privilege for the operations each feature needs.
GRANT SELECT, INSERT, UPDATE, DELETE ON team TO crm_app;
GRANT SELECT, INSERT, UPDATE ON user_account TO crm_app;
GRANT SELECT, INSERT, DELETE ON user_role TO crm_app;
GRANT SELECT, INSERT, UPDATE ON refresh_session TO crm_app;
GRANT SELECT, INSERT, UPDATE ON one_time_token TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON mfa_credential TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON mfa_recovery_code TO crm_app;

-- Audit log: append-only for the app login.
GRANT SELECT, INSERT ON audit_event TO crm_app;
REVOKE UPDATE, DELETE, TRUNCATE ON audit_event FROM crm_app;

-- Internal throttling counters (no tenant data).
GRANT SELECT, INSERT, UPDATE, DELETE ON auth_throttle TO crm_app;

-- crm_platform has no table grants in Phase 2. Platform tables and policies arrive in Phase 3 (PLAT-01).
