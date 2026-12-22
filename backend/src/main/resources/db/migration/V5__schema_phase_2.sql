-- Phase 2, slice S0: record the schema phase.
UPDATE app_metadata
SET value = '2', updated_at = now()
WHERE key = 'schema_phase';
