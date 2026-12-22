-- Phase 2, slice S0: identity, sessions, MFA, throttling and audit tables.
-- Every tenant table carries organization_id and uses composite foreign keys that include it,
-- so a row can never point into another organisation.

CREATE TABLE user_account (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    email text NOT NULL CHECK (char_length(email) BETWEEN 3 AND 254 AND email = btrim(email)),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 200),
    phone_e164 text NULL CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{6,14}$'),
    phone_raw text NULL CHECK (phone_raw IS NULL OR char_length(phone_raw) <= 64),
    password_hash text NULL,
    status text NOT NULL DEFAULT 'INVITED' CHECK (status IN ('INVITED', 'ACTIVE', 'DEACTIVATED')),
    team_id uuid NULL,
    token_version integer NOT NULL DEFAULT 0 CHECK (token_version >= 0),
    mfa_required boolean NOT NULL DEFAULT false,
    last_login_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id),
    CONSTRAINT user_account_team_fk FOREIGN KEY (organization_id, team_id) REFERENCES team (organization_id, id),
    CONSTRAINT user_account_created_by_fk FOREIGN KEY (organization_id, created_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT user_account_updated_by_fk FOREIGN KEY (organization_id, updated_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT user_account_invited_has_no_password CHECK (status <> 'INVITED' OR password_hash IS NULL),
    CONSTRAINT user_account_active_has_password CHECK (status <> 'ACTIVE' OR password_hash IS NOT NULL)
);

CREATE UNIQUE INDEX user_account_organization_email_key ON user_account (organization_id, lower(email));
CREATE INDEX user_account_organization_team_idx ON user_account (organization_id, team_id);
CREATE INDEX user_account_organization_status_idx ON user_account (organization_id, status);

ALTER TABLE team
    ADD CONSTRAINT team_created_by_fk FOREIGN KEY (organization_id, created_by)
        REFERENCES user_account (organization_id, id),
    ADD CONSTRAINT team_updated_by_fk FOREIGN KEY (organization_id, updated_by)
        REFERENCES user_account (organization_id, id);

CREATE TABLE user_role (
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role_id uuid NOT NULL REFERENCES role (id),
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT user_role_user_fk FOREIGN KEY (organization_id, user_id)
        REFERENCES user_account (organization_id, id)
);

CREATE INDEX user_role_organization_user_idx ON user_role (organization_id, user_id);
CREATE INDEX user_role_organization_role_idx ON user_role (organization_id, role_id);

CREATE TABLE refresh_session (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    family_id uuid NOT NULL,
    token_hash text NOT NULL UNIQUE CHECK (token_hash ~ '^[0-9a-f]{64}$'),
    device_name text NULL CHECK (device_name IS NULL OR char_length(device_name) <= 200),
    user_agent text NULL CHECK (user_agent IS NULL OR char_length(user_agent) <= 500),
    ip inet NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    last_used_at timestamptz NULL,
    expires_at timestamptz NOT NULL,
    rotated_at timestamptz NULL,
    revoked_at timestamptz NULL,
    replaced_by_id uuid NULL,
    UNIQUE (organization_id, id),
    CONSTRAINT refresh_session_user_fk FOREIGN KEY (organization_id, user_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT refresh_session_replaced_by_fk FOREIGN KEY (organization_id, replaced_by_id)
        REFERENCES refresh_session (organization_id, id),
    CONSTRAINT refresh_session_expiry_check CHECK (expires_at > created_at)
);

CREATE INDEX refresh_session_organization_user_idx ON refresh_session (organization_id, user_id);
CREATE INDEX refresh_session_family_idx ON refresh_session (family_id);

CREATE TABLE one_time_token (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    purpose text NOT NULL CHECK (purpose IN ('INVITATION', 'PASSWORD_RESET', 'ADMIN_RESET')),
    token_hash text NOT NULL UNIQUE CHECK (token_hash ~ '^[0-9a-f]{64}$'),
    expires_at timestamptz NOT NULL,
    used_at timestamptz NULL,
    created_by uuid NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT one_time_token_user_fk FOREIGN KEY (organization_id, user_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT one_time_token_created_by_fk FOREIGN KEY (organization_id, created_by)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT one_time_token_expiry_check CHECK (expires_at > created_at)
);

CREATE INDEX one_time_token_organization_user_purpose_idx ON one_time_token (organization_id, user_id, purpose);

CREATE TABLE mfa_credential (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    secret_encrypted bytea NOT NULL CHECK (octet_length(secret_encrypted) > 0),
    status text NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'ACTIVE')),
    last_used_step bigint NULL,
    confirmed_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, user_id),
    UNIQUE (organization_id, id),
    CONSTRAINT mfa_credential_user_fk FOREIGN KEY (organization_id, user_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT mfa_credential_active_is_confirmed CHECK (status <> 'ACTIVE' OR confirmed_at IS NOT NULL)
);

CREATE TABLE mfa_recovery_code (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    mfa_credential_id uuid NOT NULL,
    -- Salted hash (Argon2id in the application); values differ for the same input, so not unique.
    code_hash text NOT NULL CHECK (char_length(code_hash) > 0),
    used_at timestamptz NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT mfa_recovery_code_credential_fk FOREIGN KEY (organization_id, mfa_credential_id)
        REFERENCES mfa_credential (organization_id, id)
);

CREATE INDEX mfa_recovery_code_organization_credential_idx ON mfa_recovery_code (organization_id, mfa_credential_id);

-- Global throttling counters (no tenant RLS, no raw identifiers: keys are hashed).
CREATE TABLE auth_throttle (
    scope text NOT NULL CHECK (scope IN ('ACCOUNT', 'IP')),
    key_hash text NOT NULL CHECK (key_hash ~ '^[0-9a-f]{64}$'),
    failure_count integer NOT NULL DEFAULT 0 CHECK (failure_count >= 0),
    locked_until timestamptz NULL,
    window_started_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (scope, key_hash)
);

-- Append-only audit log. Platform events have organization_id NULL; the app login can only
-- read and insert rows for its own organisation.
CREATE TABLE audit_event (
    id uuid PRIMARY KEY,
    organization_id uuid NULL REFERENCES organization (id),
    actor_user_id uuid NULL,
    actor_type text NOT NULL CHECK (actor_type IN ('USER', 'PLATFORM', 'SYSTEM')),
    action text NOT NULL CHECK (char_length(action) BETWEEN 1 AND 100),
    entity_type text NULL CHECK (entity_type IS NULL OR char_length(entity_type) <= 50),
    entity_id uuid NULL,
    occurred_at timestamptz NOT NULL DEFAULT now(),
    ip inet NULL,
    user_agent text NULL CHECK (user_agent IS NULL OR char_length(user_agent) <= 500),
    trace_id text NOT NULL CHECK (char_length(trace_id) BETWEEN 1 AND 64),
    details jsonb NOT NULL DEFAULT '{}'::jsonb,
    CONSTRAINT audit_event_actor_fk FOREIGN KEY (organization_id, actor_user_id)
        REFERENCES user_account (organization_id, id),
    CONSTRAINT audit_event_actor_consistency CHECK (
        (actor_type = 'USER' AND actor_user_id IS NOT NULL AND organization_id IS NOT NULL)
        OR (actor_type <> 'USER' AND actor_user_id IS NULL)
    )
);

CREATE INDEX audit_event_organization_occurred_idx ON audit_event (organization_id, occurred_at DESC);
CREATE INDEX audit_event_organization_action_occurred_idx ON audit_event (organization_id, action, occurred_at DESC);
