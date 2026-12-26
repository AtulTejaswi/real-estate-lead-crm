-- Phase 8: report support (REP-01..REP-10).
-- Imported leads need their own timestamp so REP-02 can show imported leads separately.

ALTER TABLE lead
    ADD COLUMN imported_at timestamptz NULL;

CREATE INDEX lead_organization_imported_idx ON lead (organization_id, imported_at)
    WHERE imported_at IS NOT NULL;

UPDATE app_metadata
SET value = '8', updated_at = now()
WHERE key = 'schema_phase';
