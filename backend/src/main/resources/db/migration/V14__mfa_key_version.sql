-- Phase 10: MFA encryption key rotation (docs/runbooks/key-rotation.md).
-- Each TOTP secret records the version of the key that encrypted it, so an old key can still
-- decrypt existing rows while new writes use the current key.

ALTER TABLE mfa_credential
    ADD COLUMN key_version integer NOT NULL DEFAULT 1 CHECK (key_version >= 1);

UPDATE app_metadata
SET value = '10', updated_at = now()
WHERE key = 'schema_phase';
