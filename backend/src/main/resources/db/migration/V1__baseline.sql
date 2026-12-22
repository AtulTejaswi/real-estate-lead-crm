-- Phase 1 baseline (plan section 12, Phase 1: Flyway baseline).
-- PostgreSQL 18. Never edit an applied migration; add a new version instead.
-- Phase 2 adds tenancy, identity and RLS tables in later migrations.

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE app_metadata (
    key text PRIMARY KEY,
    value text NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO app_metadata (key, value) VALUES ('schema_phase', '1');
