# 0003 Two-layer tenant isolation with PostgreSQL RLS

Status: Accepted (recorded from plan v1.0; no change)
Date: 2026-12-22

## Context
The product is sold to many real-estate businesses (A3). A cross-customer data leak is the worst possible failure (plan 2.2, 14.1). Microservices or application-only filtering are not acceptable as the sole control.

## Decision
- `organization_id` on every business row; every business query is tenant-scoped and permission-scoped in the service layer.
- PostgreSQL row-level security as the second layer: policy `USING (organization_id = current_setting('app.organization_id')::uuid)`; the application DB role is not the table owner and cannot bypass RLS.
- Composite foreign keys include `organization_id` so a row cannot reference another tenant's row.
- Roles: migration role (DDL), application role (DML with RLS, no UPDATE/DELETE on append-only tables), retention role (purges). Platform operator lives in separate tables without nullable tenant columns (P0-A6).
- Out-of-scope and other-tenant records return 404 (existence not revealed).

## Consequences
- Positive: defence in depth; tenant suite and RLS tests in CI from Phase 2; architecture test enforces repository patterns.
- Negative: more test setup per phase; every new table needs a migration with policy and composite FKs; performance must be checked with `EXPLAIN ANALYZE` because RLS predicates must use the composite indexes.
- Verification: authorisation matrix test, tenant isolation suite, RLS tests (plan 9).
