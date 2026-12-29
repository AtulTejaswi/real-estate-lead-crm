-- Phase 10 follow-up: track removal of uploaded import source files, and index the document
-- retention clean-up (LEAD-06, LEAD-07). Export files expire after the configured retention days.
-- Import source files are removed after the job finishes or fails; import error files and row
-- errors are removed after the configured error retention period.

ALTER TABLE import_job ADD COLUMN source_deleted_at timestamptz NULL;

CREATE INDEX export_job_retention_idx ON export_job (finished_at)
    WHERE status = 'COMPLETED' AND storage_key IS NOT NULL;

CREATE INDEX import_job_retention_idx ON import_job (finished_at)
    WHERE status IN ('COMPLETED', 'FAILED', 'CANCELLED');
