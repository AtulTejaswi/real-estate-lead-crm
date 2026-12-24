-- Phase 3, slice S0: lead records, sources, stages and search.
-- Every lead belongs to an organisation; all business rows carry organization_id.

CREATE TABLE lead_source (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT lead_source_created_by_fk FOREIGN KEY (organization_id, created_by) REFERENCES user_account (organization_id, id),
    CONSTRAINT lead_source_updated_by_fk FOREIGN KEY (organization_id, updated_by) REFERENCES user_account (organization_id, id)
);

CREATE TABLE pipeline_stage (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    category text NOT NULL CHECK (category IN ('OPEN','WON','LOST')),
    position integer NOT NULL DEFAULT 0,
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT pipeline_stage_created_by_fk FOREIGN KEY (organization_id, created_by) REFERENCES user_account (organization_id, id),
    CONSTRAINT pipeline_stage_updated_by_fk FOREIGN KEY (organization_id, updated_by) REFERENCES user_account (organization_id, id)
);

CREATE UNIQUE INDEX lead_source_organization_name_key ON lead_source (organization_id, lower(name));
CREATE UNIQUE INDEX pipeline_stage_organization_name_key ON pipeline_stage (organization_id, lower(name));

CREATE TABLE lead (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    lead_number text NOT NULL CHECK (char_length(lead_number) BETWEEN 1 AND 32),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 200),
    phone_e164 text NULL CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{6,14}$'),
    email text NULL CHECK (char_length(email) BETWEEN 3 AND 254 AND email = btrim(email)),
    source_id uuid NULL REFERENCES lead_source (id),
    stage_id uuid NULL REFERENCES pipeline_stage (id),
    status text NOT NULL DEFAULT 'NEW' CHECK (status IN ('NEW','CONTACTED','INTERESTED','FOLLOWUP_REQUIRED','SITE_VISIT_SCHEDULED','SITE_VISIT_COMPLETED','NEGOTIATION','CONVERTED','LOST')),
    assigned_user_id uuid NULL,
    archived_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, lead_number),
    CONSTRAINT lead_created_by_fk FOREIGN KEY (organization_id, created_by) REFERENCES user_account (organization_id, id),
    CONSTRAINT lead_updated_by_fk FOREIGN KEY (organization_id, updated_by) REFERENCES user_account (organization_id, id)
);

CREATE UNIQUE INDEX lead_organization_email_key ON lead (organization_id, lower(email));
CREATE INDEX lead_organization_assigned_idx ON lead (organization_id, assigned_user_id);
CREATE INDEX lead_organization_status_idx ON lead (organization_id, status);
CREATE INDEX lead_organization_created_idx ON lead (organization_id, created_at DESC);
CREATE INDEX lead_archived_idx ON lead (organization_id, archived_at);

-- Row-level security on new tenant tables.
ALTER TABLE lead_source ENABLE ROW LEVEL SECURITY;
ALTER TABLE pipeline_stage ENABLE ROW LEVEL SECURITY;
ALTER TABLE lead ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON lead_source
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON pipeline_stage
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

CREATE POLICY tenant_isolation ON lead
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

-- Grants for the runtime login.
GRANT SELECT, INSERT, UPDATE, DELETE ON lead_source TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON pipeline_stage TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON lead TO crm_app;

-- Phase 3 schema phase.
UPDATE app_metadata
SET value = '3', updated_at = now()
WHERE key = 'schema_phase';
