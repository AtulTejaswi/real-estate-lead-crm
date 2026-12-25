-- -----------------------------------------------------
-- 10 – Import, export, bulk actions (Phase 7)
-- -----------------------------------------------------

-- 1️⃣  Export job table – tracks bulk export jobs
CREATE TABLE IF NOT EXISTS export_job (
    id               UUID PRIMARY KEY,
    organization_id  UUID NOT NULL,
    lead_id          UUID,
    report_def_id    UUID,
    file_path        VARCHAR(500) NOT NULL,
    file_type        VARCHAR(50) NOT NULL DEFAULT 'CSV',
    status           VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by       UUID NOT NULL,
    completed_at     TIMESTAMPTZ,
    error_message    TEXT,
    CONSTRAINT fk_export_org FOREIGN KEY (organization_id) REFERENCES organizations(id),
    CONSTRAINT fk_export_lead FOREIGN KEY (lead_id) REFERENCES leads(id) ON DELETE SET NULL,
    CONSTRAINT fk_export_report FOREIGN KEY (report_def_id) REFERENCES report_def(id) ON DELETE SET NULL
);

-- 2️⃣  Report definition table – stores reusable report templates
CREATE TABLE IF NOT EXISTS report_def (
    id               UUID PRIMARY KEY,
    organization_id  UUID NOT NULL,
    name             VARCHAR(255) NOT NULL,
    description      TEXT,
    type             VARCHAR(50) NOT NULL DEFAULT 'CHART',   -- CHART, TABLE, PDF
    definition_json  JSONB NOT NULL,                         -- free‑form schema for the UI
    is_public        BOOLEAN NOT NULL DEFAULT FALSE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by       UUID NOT NULL,
    updated_at       TIMESTAMPTZ,
    updated_by       UUID,
    CONSTRAINT fk_report_org FOREIGN KEY (organization_id) REFERENCES organizations(id)
);

-- 3️⃣  Privacy request table – GDPR / CCPA style requests
CREATE TABLE IF NOT EXISTS privacy_request (
    id               UUID PRIMARY KEY,
    organization_id  UUID NOT NULL,
    request_type     VARCHAR(30) NOT NULL,   -- ACCESS, DELETE, EXPORT
    subject_type     VARCHAR(20) NOT NULL,   -- LEAD, ORGANIZATION, CONTACT
    subject_id       UUID NOT NULL,
    status           VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    requested_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    resolved_at      TIMESTAMPTZ,
    resolved_by      UUID,
    request_data     JSONB,                    -- free‑form user data
    CONSTRAINT fk_privacy_org FOREIGN KEY (organization_id) REFERENCES organizations(id)
);

-- 4️⃣  Retention job table – scheduled purge / archival jobs
CREATE TABLE IF NOT EXISTS retention_job (
    id               UUID PRIMARY KEY,
    organization_id  UUID NOT NULL,
    table_name       VARCHAR(100) NOT NULL,   -- e.g. leads, visits, properties
    filter_json      JSONB NOT NULL,          -- optional WHERE clause
    scheduled_at     TIMESTAMPTZ NOT NULL,
    run_at           TIMESTAMPTZ,
    status           VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    completed_at     TIMESTAMPTZ,
    error_message    TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by       UUID NOT NULL,
    CONSTRAINT fk_retention_org FOREIGN KEY (organization_id) REFERENCES organizations(id)
);

-- 5️⃣  Indexes for tenant‑scoped performance
CREATE INDEX IF NOT EXISTS idx_export_org_status ON export_job(organization_id, status);
CREATE INDEX IF NOT EXISTS idx_export_lead ON export_job(lead_id);
CREATE INDEX IF NOT EXISTS idx_report_def_org ON report_def(organization_id, is_public);
CREATE INDEX IF NOT EXISTS idx_privacy_org_status ON privacy_request(organization_id, status);
CREATE INDEX IF NOT EXISTS idx_retention_org_table ON retention_job(organization_id, table_name);
CREATE INDEX IF NOT EXISTS idx_retention_status ON retention_job(status);

-- 6️⃣  Sample audit‑event entries (add to existing audit_event table if not already present)
-- We'll just comment these out; they can be inserted by a bootstrap script later.
-- INSERT INTO audit_event (action, details_template) VALUES
--     ('EXPORT_JOB_CREATED',   'Export job ~id~ created by ~actor~'),
--     ('REPORT_DEF_CREATED',   'Report definition ~id~ created by ~actor~'),
--     ('PRIVACY_REQUEST_CREATED', 'Privacy request ~id~ created by ~actor~'),
--     ('RETENTION_JOB_CREATED', 'Retention job ~id~ created by ~actor~');
