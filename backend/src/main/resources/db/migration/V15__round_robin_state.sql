-- Phase 10 follow-up: round-robin assignment pointer for new leads (LEAD-09, P0-A5).
-- One row per organisation and scope. scope_key is 'ORGANIZATION' or 'SOURCE:<source id>'.
-- The pointer stores the last user chosen so the next pick can continue after it.

CREATE TABLE round_robin_state (
    organization_id uuid NOT NULL REFERENCES organization (id),
    scope_key text NOT NULL CHECK (char_length(scope_key) BETWEEN 1 AND 200),
    last_user_id uuid NULL,
    updated_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (organization_id, scope_key),
    CONSTRAINT round_robin_state_user_fk FOREIGN KEY (organization_id, last_user_id)
        REFERENCES user_account (organization_id, id)
);

ALTER TABLE round_robin_state ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON round_robin_state
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

GRANT SELECT, INSERT, UPDATE ON round_robin_state TO crm_app;
