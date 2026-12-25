-- Phase 6: properties and private file attachments (PROP-01..02, FILE-01..02).

CREATE TABLE property (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 200),
    property_type_id uuid NULL,
    location text NULL CHECK (location IS NULL OR char_length(location) <= 300),
    price_min numeric(14, 2) NULL CHECK (price_min IS NULL OR price_min >= 0),
    price_max numeric(14, 2) NULL CHECK (price_max IS NULL OR price_max >= 0),
    currency text NOT NULL DEFAULT 'INR' CHECK (currency ~ '^[A-Z]{3}$'),
    status text NOT NULL DEFAULT 'PLANNED'
        CHECK (status IN ('PLANNED', 'UNDER_CONSTRUCTION', 'READY', 'SOLD_OUT', 'INACTIVE')),
    rera_registration_number text NULL
        CHECK (rera_registration_number IS NULL OR char_length(rera_registration_number) <= 100),
    notes text NULL CHECK (notes IS NULL OR char_length(notes) <= 20000),
    archived_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT property_type_fk FOREIGN KEY (organization_id, property_type_id)
        REFERENCES property_type (organization_id, id),
    CONSTRAINT property_created_by_fk FOREIGN KEY (organization_id, created_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT property_updated_by_fk FOREIGN KEY (organization_id, updated_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT property_price_range_check
        CHECK (price_min IS NULL OR price_max IS NULL OR price_min <= price_max)
);
CREATE INDEX property_org_status_idx ON property (organization_id, status) WHERE archived_at IS NULL;
CREATE INDEX property_org_name_trgm_idx ON property USING gin (name gin_trgm_ops);

-- PROP-02: visits now reference a real property. Legacy placeholder ids are cleared first so the
-- tenant-safe foreign key can be added.
UPDATE site_visit v
SET property_id = NULL
WHERE v.property_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM property p
      WHERE p.organization_id = v.organization_id AND p.id = v.property_id
  );
ALTER TABLE site_visit
    ADD CONSTRAINT site_visit_property_fk FOREIGN KEY (organization_id, property_id)
        REFERENCES property (organization_id, id);
CREATE INDEX site_visit_property_idx ON site_visit (organization_id, property_id);

-- FILE-01, FILE-02: attachment metadata. Bytes live in private storage under storage_key.
CREATE TABLE attachment (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    parent_type text NOT NULL CHECK (parent_type IN ('LEAD', 'PROPERTY', 'ORGANIZATION_LOGO')),
    parent_id uuid NOT NULL,
    file_name text NOT NULL CHECK (char_length(file_name) BETWEEN 1 AND 255),
    content_type text NOT NULL CHECK (char_length(content_type) BETWEEN 1 AND 100),
    size_bytes bigint NOT NULL CHECK (size_bytes >= 0),
    storage_key text NOT NULL CHECK (char_length(storage_key) BETWEEN 1 AND 200),
    sha256 text NOT NULL CHECK (char_length(sha256) = 64),
    scan_status text NOT NULL DEFAULT 'PENDING'
        CHECK (scan_status IN ('PENDING', 'CLEAN', 'INFECTED', 'FAILED')),
    uploaded_by uuid NULL,
    deleted_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (organization_id, id),
    CONSTRAINT attachment_uploaded_by_fk FOREIGN KEY (organization_id, uploaded_by)
        REFERENCES user_account (organization_id, id)
);
CREATE INDEX attachment_parent_idx
    ON attachment (organization_id, parent_type, parent_id, created_at DESC)
    WHERE deleted_at IS NULL;

-- Row-level security on the new tenant tables.
ALTER TABLE property ENABLE ROW LEVEL SECURITY;
ALTER TABLE attachment ENABLE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON property
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());
CREATE POLICY tenant_isolation ON attachment
    USING (organization_id = app.current_organization_id())
    WITH CHECK (organization_id = app.current_organization_id());

-- Grants for the runtime login. Attachments are soft-deleted, so DELETE is not granted.
GRANT SELECT, INSERT, UPDATE, DELETE ON property TO crm_app;
GRANT SELECT, INSERT, UPDATE ON attachment TO crm_app;

UPDATE app_metadata
SET value = '6', updated_at = now()
WHERE key = 'schema_phase';
