-- Phase 9: settings, privacy requests and retention (SET-01..SET-08, STORE-01).

-- SET-01..SET-04: organisation settings. Business name, logo, timezone and currency already exist.
ALTER TABLE organization
    ADD COLUMN retention_months integer NOT NULL DEFAULT 36
        CHECK (retention_months BETWEEN 1 AND 120),
    ADD COLUMN round_robin_scope text NOT NULL DEFAULT 'OFF'
        CHECK (round_robin_scope IN ('OFF', 'ORGANIZATION', 'BY_SOURCE')),
    ADD COLUMN lost_requires_reason boolean NOT NULL DEFAULT false,
    ADD COLUMN support_contact text NULL
        CHECK (support_contact IS NULL OR char_length(support_contact) <= 500),
    ADD COLUMN help_text text NULL
        CHECK (help_text IS NULL OR char_length(help_text) <= 20000);

-- The runtime login may now update settings for its own organisation (no INSERT or DELETE).
GRANT UPDATE ON organization TO crm_app;

-- SET-05, STORE-01: privacy requests (access, export, correction, erasure, do-not-contact,
-- grievance, nomination). Admin handles them; a user can open an erasure request for themselves.
CREATE TABLE privacy_request (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    type text NOT NULL
        CHECK (type IN ('ACCESS', 'EXPORT', 'CORRECTION', 'ERASURE', 'DO_NOT_CONTACT', 'GRIEVANCE', 'NOMINATION')),
    status text NOT NULL DEFAULT 'RECEIVED'
        CHECK (status IN ('RECEIVED', 'IN_PROGRESS', 'COMPLETED', 'REJECTED')),
    subject_name text NOT NULL CHECK (char_length(subject_name) BETWEEN 1 AND 200),
    subject_phone text NULL CHECK (subject_phone IS NULL OR char_length(subject_phone) <= 32),
    subject_email text NULL CHECK (subject_email IS NULL OR char_length(subject_email) <= 254),
    details text NULL CHECK (details IS NULL OR char_length(details) <= 5000),
    outcome text NULL CHECK (outcome IS NULL OR char_length(outcome) <= 5000),
    handled_by uuid NULL,
    due_at timestamptz NULL,
    completed_at timestamptz NULL,
    created_by uuid NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT privacy_request_handled_by_fk FOREIGN KEY (organization_id, handled_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT privacy_request_created_by_fk FOREIGN KEY (organization_id, created_by)
        REFERENCES user_account (organization_id, id)
);
CREATE INDEX privacy_request_org_idx ON privacy_request (organization_id, created_at DESC, id DESC);
CREATE INDEX privacy_request_open_idx ON privacy_request (organization_id, type)
    WHERE status IN ('RECEIVED', 'IN_PROGRESS');

ALTER TABLE privacy_request ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON privacy_request
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

-- Requests are never deleted through the runtime login; they stay as a handling record.
GRANT SELECT, INSERT, UPDATE ON privacy_request TO crm_app;

-- SET-04, SET-05: erasure removes the file bytes and metadata, so the runtime login needs DELETE
-- on lead attachments. Attachment routes still soft-delete as before.
GRANT DELETE ON attachment TO crm_app;

UPDATE app_metadata
SET value = '9', updated_at = now()
WHERE key = 'schema_phase';
