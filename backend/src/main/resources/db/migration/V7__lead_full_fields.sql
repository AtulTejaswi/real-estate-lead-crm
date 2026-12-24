-- Phase 3, slice S1: full lead fields, scope and search support.
ALTER TABLE lead
    ADD COLUMN phone_raw text NULL,
    ADD COLUMN alternate_phone_e164 text NULL
        CHECK (alternate_phone_e164 IS NULL OR alternate_phone_e164 ~ '^\\+[1-9][0-9]{6,14}$'),
    ADD COLUMN location text NULL CHECK (location IS NULL OR char_length(location) <= 300),
    ADD COLUMN property_type_id uuid NULL,
    ADD COLUMN budget_min numeric(14,2) NULL CHECK (budget_min IS NULL OR budget_min >= 0),
    ADD COLUMN budget_max numeric(14,2) NULL CHECK (budget_max IS NULL OR budget_max >= 0),
    ADD COLUMN currency text NOT NULL DEFAULT 'INR' CHECK (char_length(currency) = 3),
    ADD COLUMN priority text NOT NULL DEFAULT 'MEDIUM' CHECK (priority IN ('LOW','MEDIUM','HIGH','URGENT')),
    ADD COLUMN notes text NULL CHECK (notes IS NULL OR char_length(notes) <= 20000),
    ADD COLUMN requirement_bhk text NULL CHECK (requirement_bhk IS NULL OR char_length(requirement_bhk) <= 50),
    ADD COLUMN requirement_area numeric(14,2) NULL CHECK (requirement_area IS NULL OR requirement_area > 0),
    ADD COLUMN purpose text NULL CHECK (purpose IS NULL OR purpose IN ('BUY','RENT','INVEST')),
    ADD COLUMN possession_timeline text NULL CHECK (possession_timeline IS NULL OR char_length(possession_timeline) <= 100),
    ADD COLUMN consent_status text NOT NULL DEFAULT 'UNKNOWN' CHECK (consent_status IN ('UNKNOWN','CONSENTED','REFUSED','WITHDRAWN')),
    ADD COLUMN consent_recorded_at timestamptz NULL,
    ADD COLUMN do_not_contact boolean NOT NULL DEFAULT false,
    ADD COLUMN lost_reason_id uuid NULL,
    ADD COLUMN lost_reason_note text NULL,
    ADD COLUMN converted_at timestamptz NULL,
    ADD COLUMN lost_at timestamptz NULL,
    ADD COLUMN next_follow_up_at timestamptz NULL,
    ADD COLUMN tag_ids uuid[] NULL,
    ADD COLUMN interested_property_ids uuid[] NULL;

ALTER TABLE lead
    ADD CONSTRAINT lead_budget_range_check
        CHECK (budget_min IS NULL OR budget_max IS NULL OR budget_min <= budget_max);

CREATE INDEX lead_organization_priority_idx ON lead (organization_id, priority);
CREATE INDEX lead_organization_next_followup_idx ON lead (organization_id, next_follow_up_at);

UPDATE app_metadata
SET value = '3', updated_at = now()
WHERE key = 'schema_phase';