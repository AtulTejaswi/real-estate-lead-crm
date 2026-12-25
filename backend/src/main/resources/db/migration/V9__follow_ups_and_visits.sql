-- Phase 5: follow-up tasks, site visits and in-app notifications (TASK-01..05, VISIT-01..02).

CREATE TABLE follow_up_task (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    lead_id uuid NOT NULL,
    assignee_id uuid NOT NULL,
    type text NOT NULL CHECK (type IN ('CALL','WHATSAPP','MEETING','SITE_VISIT','EMAIL','OTHER')),
    due_at timestamptz NOT NULL,
    status text NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN','COMPLETED','CANCELLED')),
    notes text NULL CHECK (notes IS NULL OR char_length(notes) <= 5000),
    outcome text NULL CHECK (outcome IS NULL OR char_length(outcome) BETWEEN 1 AND 500),
    completed_at timestamptz NULL,
    completed_by uuid NULL,
    cancelled_reason text NULL CHECK (cancelled_reason IS NULL OR char_length(cancelled_reason) BETWEEN 1 AND 500),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT follow_up_task_lead_fk FOREIGN KEY (organization_id, lead_id)
        REFERENCES lead (organization_id, id) ON DELETE CASCADE,
    CONSTRAINT follow_up_task_assignee_fk FOREIGN KEY (organization_id, assignee_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT follow_up_task_completed_by_fk FOREIGN KEY (organization_id, completed_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT follow_up_task_created_by_fk FOREIGN KEY (organization_id, created_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT follow_up_task_updated_by_fk FOREIGN KEY (organization_id, updated_by)
        REFERENCES user_account (organization_id, id)
);
CREATE INDEX follow_up_task_open_due_idx ON follow_up_task (organization_id, assignee_id, due_at)
    WHERE status = 'OPEN';
CREATE INDEX follow_up_task_lead_idx ON follow_up_task (organization_id, lead_id, due_at);

CREATE TABLE site_visit (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    lead_id uuid NOT NULL,
    property_id uuid NULL,
    agent_id uuid NOT NULL,
    scheduled_at timestamptz NOT NULL,
    location text NOT NULL CHECK (char_length(location) BETWEEN 1 AND 300),
    status text NOT NULL DEFAULT 'SCHEDULED'
        CHECK (status IN ('SCHEDULED','COMPLETED','NO_SHOW','CANCELLED','RESCHEDULED')),
    notes text NULL CHECK (notes IS NULL OR char_length(notes) <= 5000),
    feedback text NULL CHECK (feedback IS NULL OR char_length(feedback) <= 5000),
    outcome_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT site_visit_lead_fk FOREIGN KEY (organization_id, lead_id)
        REFERENCES lead (organization_id, id) ON DELETE CASCADE,
    CONSTRAINT site_visit_agent_fk FOREIGN KEY (organization_id, agent_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT site_visit_created_by_fk FOREIGN KEY (organization_id, created_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT site_visit_updated_by_fk FOREIGN KEY (organization_id, updated_by)
        REFERENCES user_account (organization_id, id)
);
CREATE INDEX site_visit_agent_time_idx ON site_visit (organization_id, agent_id, scheduled_at);
CREATE INDEX site_visit_lead_idx ON site_visit (organization_id, lead_id, scheduled_at);

CREATE TABLE notification (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    user_id uuid NOT NULL,
    type text NOT NULL CHECK (type IN (
        'FOLLOW_UP_DUE', 'FOLLOW_UP_OVERDUE', 'VISIT_REMINDER', 'ASSIGNMENT',
        'IMPORT_COMPLETED', 'EXPORT_READY')),
    title text NOT NULL CHECK (char_length(title) BETWEEN 1 AND 200),
    body text NOT NULL CHECK (char_length(body) BETWEEN 1 AND 500),
    entity_type text NULL CHECK (entity_type IS NULL OR char_length(entity_type) <= 50),
    entity_id uuid NULL,
    dedupe_key text NULL CHECK (dedupe_key IS NULL OR char_length(dedupe_key) <= 200),
    read_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, id),
    CONSTRAINT notification_user_fk FOREIGN KEY (organization_id, user_id)
        REFERENCES user_account (organization_id, id) ON DELETE CASCADE
);
CREATE INDEX notification_user_idx ON notification (organization_id, user_id, created_at DESC);
CREATE UNIQUE INDEX notification_user_dedupe_key ON notification (organization_id, user_id, dedupe_key)
    WHERE dedupe_key IS NOT NULL;

-- Row-level security on every new tenant table.
ALTER TABLE follow_up_task ENABLE ROW LEVEL SECURITY;
ALTER TABLE site_visit ENABLE ROW LEVEL SECURITY;
ALTER TABLE notification ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON follow_up_task
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON site_visit
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON notification
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

-- Grants for the runtime login.
GRANT SELECT, INSERT, UPDATE, DELETE ON follow_up_task TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON site_visit TO crm_app;
GRANT SELECT, INSERT, UPDATE ON notification TO crm_app;

UPDATE app_metadata
SET value = '5', updated_at = now()
WHERE key = 'schema_phase';
