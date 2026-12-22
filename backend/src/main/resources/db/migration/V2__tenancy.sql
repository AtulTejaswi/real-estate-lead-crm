-- Phase 2, slice S0: tenancy and reference data (organisations, teams, roles, permissions).
-- PostgreSQL 18. Never edit an applied migration; add a new version instead.

CREATE TABLE organization (
    id uuid PRIMARY KEY,
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 200),
    slug text NOT NULL CHECK (slug ~ '^[a-z0-9][a-z0-9-]{1,62}[a-z0-9]$'),
    status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'SUSPENDED')),
    logo_attachment_id uuid NULL,
    timezone text NOT NULL DEFAULT 'Asia/Kolkata' CHECK (char_length(timezone) BETWEEN 1 AND 64),
    currency char(3) NOT NULL DEFAULT 'INR' CHECK (currency ~ '^[A-Z]{3}$'),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0)
);

CREATE UNIQUE INDEX organization_slug_key ON organization (lower(slug));

CREATE TABLE role (
    id uuid PRIMARY KEY,
    code text NOT NULL UNIQUE CHECK (code IN ('ADMIN', 'MANAGER', 'AGENT')),
    name text NOT NULL
);

CREATE TABLE permission (
    id uuid PRIMARY KEY,
    code text NOT NULL UNIQUE,
    description text NOT NULL
);

CREATE TABLE role_permission (
    role_id uuid NOT NULL REFERENCES role (id),
    permission_id uuid NOT NULL REFERENCES permission (id),
    PRIMARY KEY (role_id, permission_id)
);

-- Fixed role ids so tests and seeds can refer to them.
INSERT INTO role (id, code, name) VALUES
    ('01950000-0000-7000-8000-000000000001', 'ADMIN', 'Admin'),
    ('01950000-0000-7000-8000-000000000002', 'MANAGER', 'Manager'),
    ('01950000-0000-7000-8000-000000000003', 'AGENT', 'Agent');

-- Permission codes match docs/security/permission-matrix.md section 2.
INSERT INTO permission (id, code, description) VALUES
    (gen_random_uuid(), 'lead.read', 'View leads in scope'),
    (gen_random_uuid(), 'lead.create', 'Create a lead'),
    (gen_random_uuid(), 'lead.update', 'Edit a lead in scope'),
    (gen_random_uuid(), 'lead.assign', 'Assign or reassign a lead'),
    (gen_random_uuid(), 'lead.archive', 'Archive or restore a lead'),
    (gen_random_uuid(), 'lead.delete', 'Permanently delete a lead, with reason'),
    (gen_random_uuid(), 'lead.merge', 'Merge duplicate leads'),
    (gen_random_uuid(), 'lead.bulk', 'Bulk assign, stage change or tag'),
    (gen_random_uuid(), 'lead.import', 'Import leads from CSV'),
    (gen_random_uuid(), 'lead.export', 'Export leads to CSV'),
    (gen_random_uuid(), 'lead.contact', 'Log a call, message or meeting outcome'),
    (gen_random_uuid(), 'lead.consent', 'Change consent or do-not-contact'),
    (gen_random_uuid(), 'lead.reopen', 'Reopen a WON or LOST lead'),
    (gen_random_uuid(), 'lead.stage.move', 'Move a lead to an OPEN stage'),
    (gen_random_uuid(), 'task.read', 'View follow-up tasks in scope'),
    (gen_random_uuid(), 'task.manage', 'Create, reschedule, complete or cancel follow-up tasks'),
    (gen_random_uuid(), 'visit.read', 'View site visits in scope'),
    (gen_random_uuid(), 'visit.manage', 'Schedule site visits and record outcomes'),
    (gen_random_uuid(), 'property.read', 'View properties'),
    (gen_random_uuid(), 'property.write', 'Create, edit or delete properties and link them to leads'),
    (gen_random_uuid(), 'attachment.read', 'Download files on records in scope'),
    (gen_random_uuid(), 'attachment.write', 'Upload or delete files on records in scope'),
    (gen_random_uuid(), 'config.read', 'Read stages, sources, lost reasons, tags and property types'),
    (gen_random_uuid(), 'config.write', 'Manage stages, sources, lost reasons, tags and property types'),
    (gen_random_uuid(), 'settings.read', 'Read organisation settings'),
    (gen_random_uuid(), 'settings.write', 'Change organisation settings'),
    (gen_random_uuid(), 'user.read', 'View users and teams'),
    (gen_random_uuid(), 'user.manage', 'Invite, edit, activate or deactivate users; issue reset links'),
    (gen_random_uuid(), 'team.manage', 'Create, rename and delete teams'),
    (gen_random_uuid(), 'report.read', 'View dashboard and reports in scope'),
    (gen_random_uuid(), 'audit.read', 'Read the audit log'),
    (gen_random_uuid(), 'privacy.manage', 'Handle privacy requests'),
    (gen_random_uuid(), 'saved_view.manage', 'Manage own saved views'),
    (gen_random_uuid(), 'notification.read', 'Read own notifications'),
    (gen_random_uuid(), 'platform.manage', 'Create and suspend organisations on the platform surface');

-- ADMIN: every tenant permission except platform.manage (separate platform surface).
INSERT INTO role_permission (role_id, permission_id)
SELECT r.id, p.id
FROM role r
JOIN permission p ON p.code <> 'platform.manage'
WHERE r.code = 'ADMIN';

-- MANAGER: team-scoped permissions, lead.export granted by default (P0-A4).
INSERT INTO role_permission (role_id, permission_id)
SELECT r.id, p.id
FROM role r
JOIN permission p ON p.code = ANY (ARRAY[
    'lead.read', 'lead.create', 'lead.update', 'lead.assign', 'lead.archive',
    'lead.merge', 'lead.bulk', 'lead.export', 'lead.contact', 'lead.consent',
    'lead.reopen', 'lead.stage.move', 'task.read', 'task.manage', 'visit.read',
    'visit.manage', 'property.read', 'property.write', 'attachment.read',
    'attachment.write', 'config.read', 'user.read', 'report.read',
    'saved_view.manage', 'notification.read'
])
WHERE r.code = 'MANAGER';

-- AGENT: own-work permissions (D5, D6). No assign, export, archive, delete or user management.
INSERT INTO role_permission (role_id, permission_id)
SELECT r.id, p.id
FROM role r
JOIN permission p ON p.code = ANY (ARRAY[
    'lead.read', 'lead.create', 'lead.update', 'lead.contact', 'lead.consent',
    'lead.stage.move', 'task.read', 'task.manage', 'visit.read', 'visit.manage',
    'property.read', 'attachment.read', 'attachment.write', 'config.read',
    'report.read', 'saved_view.manage', 'notification.read'
])
WHERE r.code = 'AGENT';

CREATE TABLE team (
    id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES organization (id),
    name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NULL,
    updated_by uuid NULL,
    version integer NOT NULL DEFAULT 0 CHECK (version >= 0),
    UNIQUE (organization_id, id)
);

CREATE UNIQUE INDEX team_organization_name_key ON team (organization_id, lower(name));
