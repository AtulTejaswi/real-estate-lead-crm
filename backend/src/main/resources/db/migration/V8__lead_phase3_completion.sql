-- Phase 3 completion: configuration lists, timeline, history and durable idempotency.

-- Stage flags used by PIPE-02 and PIPE-05.
ALTER TABLE pipeline_stage
    ADD COLUMN requires_lost_reason boolean NOT NULL DEFAULT false;

-- LEAD-05: a duplicate phone or email is a warning, not an error. Families and brokers share
-- numbers and addresses, so these columns are indexed but not unique.
DROP INDEX IF EXISTS lead_organization_email_key;
CREATE INDEX lead_organization_email_idx ON lead (organization_id, lower(email));
CREATE INDEX lead_organization_phone_idx ON lead (organization_id, phone_e164);

-- Composite key so child tables can carry a tenant-safe foreign key to the lead.
ALTER TABLE lead ADD CONSTRAINT lead_organization_id_key UNIQUE (organization_id, id);

-- LEAD-04: trigram search on name and location.
CREATE INDEX lead_name_trgm_idx ON lead USING gin (name gin_trgm_ops);
CREATE INDEX lead_location_trgm_idx ON lead USING gin (location gin_trgm_ops);

-- Human-readable lead number sequence (L-000001).
CREATE SEQUENCE lead_number_seq AS bigint START 1;
GRANT USAGE, SELECT ON SEQUENCE lead_number_seq TO crm_app;

-- Configuration lists.
CREATE TABLE lost_reason (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    active boolean NOT NULL DEFAULT true,
    sort_order integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT lost_reason_created_by_fk FOREIGN KEY (organization_id, created_by) REFERENCES user_account (organization_id, id),
    CONSTRAINT lost_reason_updated_by_fk FOREIGN KEY (organization_id, updated_by) REFERENCES user_account (organization_id, id)
);
CREATE UNIQUE INDEX lost_reason_organization_name_key ON lost_reason (organization_id, lower(name));

CREATE TABLE tag (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    active boolean NOT NULL DEFAULT true,
    sort_order integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT tag_created_by_fk FOREIGN KEY (organization_id, created_by) REFERENCES user_account (organization_id, id),
    CONSTRAINT tag_updated_by_fk FOREIGN KEY (organization_id, updated_by) REFERENCES user_account (organization_id, id)
);
CREATE UNIQUE INDEX tag_organization_name_key ON tag (organization_id, lower(name));

CREATE TABLE property_type (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    active boolean NOT NULL DEFAULT true,
    sort_order integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT property_type_created_by_fk FOREIGN KEY (organization_id, created_by) REFERENCES user_account (organization_id, id),
    CONSTRAINT property_type_updated_by_fk FOREIGN KEY (organization_id, updated_by) REFERENCES user_account (organization_id, id)
);
CREATE UNIQUE INDEX property_type_organization_name_key ON property_type (organization_id, lower(name));

ALTER TABLE lead_source ADD COLUMN sort_order integer NOT NULL DEFAULT 0;

ALTER TABLE lead
    ADD CONSTRAINT lead_lost_reason_fk FOREIGN KEY (organization_id, lost_reason_id) REFERENCES lost_reason (organization_id, id);

-- ACT-01: append-only lead timeline.
CREATE TABLE lead_activity (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    lead_id uuid NOT NULL,
    type text NOT NULL CHECK (type IN (
        'CREATED', 'ASSIGNED', 'CONTACT_LOGGED', 'NOTE', 'NOTE_CORRECTED', 'STAGE_CHANGED',
        'FOLLOW_UP_CREATED', 'FOLLOW_UP_COMPLETED', 'FOLLOW_UP_RESCHEDULED', 'FOLLOW_UP_CANCELLED',
        'VISIT_SCHEDULED', 'VISIT_OUTCOME', 'ATTACHMENT_ADDED', 'CONSENT_CHANGED',
        'DUPLICATE_MERGED', 'REOPENED', 'ARCHIVED', 'RESTORED')),
    actor_user_id uuid NULL,
    occurred_at timestamptz NOT NULL DEFAULT now(),
    summary text NOT NULL CHECK (char_length(summary) BETWEEN 1 AND 500),
    details jsonb NOT NULL DEFAULT '{}'::jsonb,
    prior_activity_id uuid NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, id),
    CONSTRAINT lead_activity_lead_fk FOREIGN KEY (organization_id, lead_id)
        REFERENCES lead (organization_id, id) ON DELETE CASCADE,
    CONSTRAINT lead_activity_actor_fk FOREIGN KEY (organization_id, actor_user_id)
        REFERENCES user_account (organization_id, id)
);
CREATE INDEX lead_activity_lead_idx ON lead_activity (organization_id, lead_id, occurred_at DESC, id DESC);

-- PIPE-04: stage history, append-only.
CREATE TABLE lead_stage_history (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    lead_id uuid NOT NULL,
    from_stage_id uuid NULL,
    to_stage_id uuid NOT NULL,
    reason text NULL CHECK (reason IS NULL OR char_length(reason) <= 500),
    lost_reason_id uuid NULL,
    changed_by uuid NULL,
    changed_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, id),
    CONSTRAINT lead_stage_history_lead_fk FOREIGN KEY (organization_id, lead_id)
        REFERENCES lead (organization_id, id) ON DELETE CASCADE,
    CONSTRAINT lead_stage_history_changed_by_fk FOREIGN KEY (organization_id, changed_by)
        REFERENCES user_account (organization_id, id)
);
CREATE INDEX lead_stage_history_lead_idx ON lead_stage_history (organization_id, lead_id, changed_at DESC);

-- LEAD-09: assignment history.
CREATE TABLE lead_assignment_history (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    lead_id uuid NOT NULL,
    from_user_id uuid NULL,
    to_user_id uuid NULL,
    reason text NULL CHECK (reason IS NULL OR char_length(reason) <= 500),
    assigned_by uuid NULL,
    assigned_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, id),
    CONSTRAINT lead_assignment_history_lead_fk FOREIGN KEY (organization_id, lead_id)
        REFERENCES lead (organization_id, id) ON DELETE CASCADE,
    CONSTRAINT lead_assignment_history_from_fk FOREIGN KEY (organization_id, from_user_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT lead_assignment_history_to_fk FOREIGN KEY (organization_id, to_user_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT lead_assignment_history_by_fk FOREIGN KEY (organization_id, assigned_by)
        REFERENCES user_account (organization_id, id)
);
CREATE INDEX lead_assignment_history_lead_idx ON lead_assignment_history (organization_id, lead_id, assigned_at DESC);

-- Durable idempotency records (create lead, and later imports).
CREATE TABLE idempotency_record (
    organization_id uuid NOT NULL REFERENCES organization (id),
    scope text NOT NULL CHECK (char_length(scope) BETWEEN 1 AND 50),
    idempotency_key text NOT NULL CHECK (char_length(idempotency_key) BETWEEN 1 AND 100),
    response_body jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (organization_id, scope, idempotency_key)
);

-- Row-level security on every new tenant table.
ALTER TABLE lost_reason ENABLE ROW LEVEL SECURITY;
ALTER TABLE tag ENABLE ROW LEVEL SECURITY;
ALTER TABLE property_type ENABLE ROW LEVEL SECURITY;
ALTER TABLE lead_activity ENABLE ROW LEVEL SECURITY;
ALTER TABLE lead_stage_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE lead_assignment_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE idempotency_record ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON lost_reason
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON tag
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON property_type
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON lead_activity
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON lead_stage_history
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON lead_assignment_history
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON idempotency_record
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

-- Grants for the runtime login. Timeline and history tables stay append-only.
GRANT SELECT, INSERT, UPDATE, DELETE ON lost_reason TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON tag TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON property_type TO crm_app;
GRANT SELECT, INSERT ON lead_activity TO crm_app;
GRANT SELECT, INSERT ON lead_stage_history TO crm_app;
GRANT SELECT, INSERT ON lead_assignment_history TO crm_app;
GRANT SELECT, INSERT, DELETE ON idempotency_record TO crm_app;

-- PIPE-01: default stages and standard lists for every existing organisation.
DO $$
DECLARE
    org record;
BEGIN
    FOR org IN SELECT id FROM organization LOOP
        INSERT INTO pipeline_stage (id, organization_id, name, category, position, active, requires_lost_reason)
        VALUES
            (gen_random_uuid(), org.id, 'New', 'OPEN', 0, true, false),
            (gen_random_uuid(), org.id, 'Contacted', 'OPEN', 1, true, false),
            (gen_random_uuid(), org.id, 'Interested', 'OPEN', 2, true, false),
            (gen_random_uuid(), org.id, 'Follow-up Required', 'OPEN', 3, true, false),
            (gen_random_uuid(), org.id, 'Site Visit Scheduled', 'OPEN', 4, true, false),
            (gen_random_uuid(), org.id, 'Site Visit Completed', 'OPEN', 5, true, false),
            (gen_random_uuid(), org.id, 'Negotiation', 'OPEN', 6, true, false),
            (gen_random_uuid(), org.id, 'Converted', 'WON', 7, true, false),
            (gen_random_uuid(), org.id, 'Lost', 'LOST', 8, true, true)
        ON CONFLICT DO NOTHING;

        INSERT INTO lead_source (id, organization_id, name, sort_order, active)
        VALUES
            (gen_random_uuid(), org.id, 'Website', 0, true),
            (gen_random_uuid(), org.id, 'Referral', 1, true),
            (gen_random_uuid(), org.id, 'Walk-in', 2, true),
            (gen_random_uuid(), org.id, 'Phone', 3, true),
            (gen_random_uuid(), org.id, 'Social Media', 4, true)
        ON CONFLICT DO NOTHING;

        INSERT INTO lost_reason (id, organization_id, name, sort_order, active)
        VALUES
            (gen_random_uuid(), org.id, 'Budget mismatch', 0, true),
            (gen_random_uuid(), org.id, 'Not ready yet', 1, true),
            (gen_random_uuid(), org.id, 'Bought elsewhere', 2, true),
            (gen_random_uuid(), org.id, 'No response', 3, true),
            (gen_random_uuid(), org.id, 'Other', 4, true)
        ON CONFLICT DO NOTHING;

        INSERT INTO property_type (id, organization_id, name, sort_order, active)
        VALUES
            (gen_random_uuid(), org.id, 'Apartment', 0, true),
            (gen_random_uuid(), org.id, 'Villa', 1, true),
            (gen_random_uuid(), org.id, 'Independent House', 2, true),
            (gen_random_uuid(), org.id, 'Plot', 3, true),
            (gen_random_uuid(), org.id, 'Commercial', 4, true)
        ON CONFLICT DO NOTHING;
    END LOOP;
END $$;

UPDATE app_metadata
SET value = '3', updated_at = now()
WHERE key = 'schema_phase';
