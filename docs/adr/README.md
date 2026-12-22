# Architecture decision records

Format: one file per decision, `NNNN-short-title.md`. Status is one of Proposed, Accepted, Rejected, Superseded.
Accepted decisions from the master plan are recorded here for traceability. New decisions and changes to the plan need the owner's approval before they become Accepted; the plan is then updated in the same change.

| ADR | Title | Status | Date |
|---|---|---|---|
| [0001](0001-modular-monolith-and-stack.md) | Modular monolith and pinned stack | Accepted (from plan v1.0) | 2026-12-22 |
| [0002](0002-seaweedfs-object-storage.md) | SeaweedFS behind an S3 interface instead of MinIO | Accepted (from plan v1.0) | 2026-12-22 |
| [0003](0003-tenant-isolation-rls.md) | Two-layer tenant isolation with PostgreSQL RLS | Accepted (from plan v1.0) | 2026-12-22 |
| [0004](0004-dpdp-date-correction.md) | Correct DPDP main compliance date to 13 May 2027 | Accepted (owner approved) | 2026-12-22 |
| [0005](0005-phase-0-contract-additions.md) | Phase 0 additions to API, data model and login scope | Accepted (owner approved) | 2026-12-22 |

Template:

```markdown
# NNNN Title
Status: Proposed | Accepted | Rejected | Superseded by NNNN
Date: YYYY-MM-DD
## Context
## Decision
## Consequences (positive, negative, follow-up)
## Requirements affected
```
