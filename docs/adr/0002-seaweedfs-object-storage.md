# 0002 SeaweedFS behind an S3 interface instead of MinIO

Status: Accepted (recorded from plan v1.0; no change)
Date: 2026-12-22

## Context
Attachments (FILE-01, FILE-02) need private object storage with pre-signed expiring links. The original brief named MinIO.

## Decision
Use SeaweedFS (Apache 2.0) behind the S3 API through an application-owned storage interface. Private server storage is the fallback for very small installs (plan 2.2). MinIO is not used.

## Evidence rechecked at Phase 0 (22 Dec 2026)
- MinIO community edition: repository states it is no longer maintained; MinIO ceased development on 25 April 2026; community edition is source-only; licence is AGPL-3.0 or commercial. AGPL would complicate resale (plan licence rule).
- SeaweedFS open-source repository: Apache License 2.0; the enterprise edition is a separate commercial offering and is not used.

## Consequences
- Positive: permissive licence, S3-compatible interface allows swapping the store.
- Negative: less familiar to operators; must document backup/restore of both the S3 data and the filer metadata in Phase 6 and Phase 10.
- Constraint: storage must never be publicly exposed; the app issues pre-signed URLs of 15 minutes or less.
