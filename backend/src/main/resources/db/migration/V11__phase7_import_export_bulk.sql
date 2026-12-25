-- Phase 7: saved views, CSV import, CSV export and duplicate merge (LEAD-06, 07, 08, 10, 13).

-- LEAD-10: saved views are private to one user.
CREATE TABLE saved_view (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    user_id uuid NOT NULL,
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    resource text NOT NULL CHECK (resource IN ('LEADS', 'FOLLOW_UPS', 'SITE_VISITS')),
    filters jsonb NOT NULL DEFAULT '{}'::jsonb,
    sort text NULL CHECK (sort IS NULL OR char_length(sort) <= 64),
    is_default boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, id),
    CONSTRAINT saved_view_user_fk FOREIGN KEY (organization_id, user_id)
        REFERENCES user_account (organization_id, id) ON DELETE CASCADE
);
CREATE UNIQUE INDEX saved_view_name_key
    ON saved_view (organization_id, user_id, resource, lower(name));
CREATE UNIQUE INDEX saved_view_default_key
    ON saved_view (organization_id, user_id, resource) WHERE is_default;

-- LEAD-06: CSV import job. The uploaded file and the error file are private storage objects.
CREATE TABLE import_job (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    created_by uuid NOT NULL,
    status text NOT NULL
        CHECK (status IN ('UPLOADED', 'MAPPED', 'VALIDATED', 'COMMITTING', 'COMPLETED', 'FAILED', 'CANCELLED')),
    file_name text NOT NULL CHECK (char_length(file_name) BETWEEN 1 AND 255),
    storage_key text NOT NULL CHECK (char_length(storage_key) BETWEEN 1 AND 200),
    column_mapping jsonb NULL,
    duplicate_strategy text NULL CHECK (duplicate_strategy IN ('SKIP', 'IMPORT_ANYWAY')),
    default_source_id uuid NULL,
    default_assignee_id uuid NULL,
    total_rows integer NULL CHECK (total_rows IS NULL OR total_rows >= 0),
    valid_rows integer NULL CHECK (valid_rows IS NULL OR valid_rows >= 0),
    error_rows integer NULL CHECK (error_rows IS NULL OR error_rows >= 0),
    duplicate_rows integer NULL CHECK (duplicate_rows IS NULL OR duplicate_rows >= 0),
    imported_rows integer NULL CHECK (imported_rows IS NULL OR imported_rows >= 0),
    -- Restart mid-way: the job resumes after the last row it finished.
    last_processed_row integer NOT NULL DEFAULT 0 CHECK (last_processed_row >= 0),
    failure_reason text NULL CHECK (failure_reason IS NULL OR char_length(failure_reason) <= 500),
    error_file_attachment_id uuid NULL,
    started_at timestamptz NULL,
    finished_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT import_job_created_by_fk FOREIGN KEY (organization_id, created_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT import_job_source_fk FOREIGN KEY (organization_id, default_source_id)
        REFERENCES lead_source (organization_id, id),
    CONSTRAINT import_job_assignee_fk FOREIGN KEY (organization_id, default_assignee_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT import_job_error_file_fk FOREIGN KEY (organization_id, error_file_attachment_id)
        REFERENCES attachment (organization_id, id)
);
CREATE INDEX import_job_org_idx ON import_job (organization_id, created_at DESC);

-- Rows that failed validation or import, with the source row number.
CREATE TABLE import_row_error (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    import_job_id uuid NOT NULL,
    row_number integer NOT NULL CHECK (row_number >= 1),
    column_name text NULL CHECK (column_name IS NULL OR char_length(column_name) <= 100),
    code text NOT NULL CHECK (char_length(code) BETWEEN 1 AND 50),
    message text NOT NULL CHECK (char_length(message) BETWEEN 1 AND 500),
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, id),
    CONSTRAINT import_row_error_job_fk FOREIGN KEY (organization_id, import_job_id)
        REFERENCES import_job (organization_id, id) ON DELETE CASCADE
);
CREATE INDEX import_row_error_job_idx ON import_row_error (organization_id, import_job_id, row_number);

-- LEAD-07: CSV export job. Bytes are written to private storage and served by a signed link.
CREATE TABLE export_job (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    requested_by uuid NOT NULL,
    resource text NOT NULL CHECK (resource IN ('LEADS', 'FOLLOW_UPS', 'SITE_VISITS')),
    filters jsonb NOT NULL DEFAULT '{}'::jsonb,
    sort text NULL CHECK (sort IS NULL OR char_length(sort) <= 64),
    status text NOT NULL CHECK (status IN ('QUEUED', 'RUNNING', 'COMPLETED', 'FAILED', 'EXPIRED')),
    row_count integer NULL CHECK (row_count IS NULL OR row_count >= 0),
    storage_key text NULL CHECK (storage_key IS NULL OR char_length(storage_key) BETWEEN 1 AND 200),
    download_expires_at timestamptz NULL,
    failure_reason text NULL CHECK (failure_reason IS NULL OR char_length(failure_reason) <= 500),
    started_at timestamptz NULL,
    finished_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, id),
    CONSTRAINT export_job_requested_by_fk FOREIGN KEY (organization_id, requested_by)
        REFERENCES user_account (organization_id, id)
);
CREATE INDEX export_job_org_idx ON export_job (organization_id, requested_by, created_at DESC);

-- LEAD-13: a merged duplicate points at the surviving lead and leaves the active lists.
ALTER TABLE lead
    ADD COLUMN merged_into_lead_id uuid NULL,
    ADD COLUMN merged_at timestamptz NULL;
ALTER TABLE lead
    ADD CONSTRAINT lead_merged_into_fk FOREIGN KEY (organization_id, merged_into_lead_id)
        REFERENCES lead (organization_id, id);
CREATE INDEX lead_merged_into_idx ON lead (organization_id, merged_into_lead_id)
    WHERE merged_into_lead_id IS NOT NULL;

-- Row-level security on every new tenant table.
ALTER TABLE saved_view ENABLE ROW LEVEL SECURITY;
ALTER TABLE import_job ENABLE ROW LEVEL SECURITY;
ALTER TABLE import_row_error ENABLE ROW LEVEL SECURITY;
ALTER TABLE export_job ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON saved_view
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON import_job
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON import_row_error
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON export_job
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

-- Grants for the runtime login. Row errors are append-only while a job runs.
GRANT SELECT, INSERT, UPDATE, DELETE ON saved_view TO crm_app;
GRANT SELECT, INSERT, UPDATE ON import_job TO crm_app;
GRANT SELECT, INSERT, DELETE ON import_row_error TO crm_app;
GRANT SELECT, INSERT, UPDATE ON export_job TO crm_app;

-- The import error file is stored as a private attachment owned by the import job.
ALTER TABLE attachment DROP CONSTRAINT attachment_parent_type_check;
ALTER TABLE attachment ADD CONSTRAINT attachment_parent_type_check
    CHECK (parent_type IN ('LEAD', 'PROPERTY', 'ORGANIZATION_LOGO', 'IMPORT_JOB'));

-- Background job restart: the runtime login finds unfinished jobs across organisations without a
-- tenant context (the tables stay protected by row-level security for normal queries).
CREATE FUNCTION app.lookup_pending_import_jobs()
RETURNS TABLE (organization_id uuid, id uuid, created_by uuid)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
    SELECT j.organization_id, j.id, j.created_by
    FROM public.import_job j
    WHERE j.status = 'COMMITTING'
$$;

CREATE FUNCTION app.lookup_pending_export_jobs()
RETURNS TABLE (organization_id uuid, id uuid, requested_by uuid)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
    SELECT e.organization_id, e.id, e.requested_by
    FROM public.export_job e
    WHERE e.status IN ('QUEUED', 'RUNNING')
$$;

REVOKE ALL ON FUNCTION app.lookup_pending_import_jobs() FROM PUBLIC;
REVOKE ALL ON FUNCTION app.lookup_pending_export_jobs() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION app.lookup_pending_import_jobs() TO crm_app;
GRANT EXECUTE ON FUNCTION app.lookup_pending_export_jobs() TO crm_app;

UPDATE app_metadata
SET value = '7', updated_at = now()
WHERE key = 'schema_phase';
