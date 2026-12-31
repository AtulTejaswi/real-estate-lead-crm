# Backup and restore runbook

Status: local Compose scripts and drill verified on 26 Dec 2026 (`docs/phase-10/PHASE_10_REPORT.md`). Retention pruning, the offsite-copy hook and sample systemd timers were added 31 Dec 2026.
Production (managed database, offsite copies, encrypted disks) still needs a human to set up and test.

## What a backup contains (Phase 10, local)

`infra/scripts/backup.sh` writes one folder per run under `backups/<UTC timestamp>/` (ignored by git):

| File | What it is |
|------|------------|
| `db.dump` | PostgreSQL custom-format dump (`pg_dump -Fc`) as the table owner `crm_owner` |
| `files.tar` | Private attachment volume `files-data` (uploaded files) |
| `storage.tar` | Optional SeaweedFS volume `storage-data`, only when the opt-in `storage` Compose profile has been used (the API stores attachments on `files-data`) |
| `manifest.txt` | Time, project, database name, git commit, encrypted yes/no |
| `SHA256SUMS` | Checksums of all artifacts |

If `BACKUP_PASSPHRASE` is set, every artifact is encrypted with AES-256 (openssl PBKDF2) and the plain file is deleted. Backups hold personal data: keep them private, keep the passphrase outside the backup folder, and copy them off the machine for real use.

`backup.sh` prunes timestamped backup folders older than `BACKUP_RETENTION_DAYS` (default 14; `0` disables pruning). Set `BACKUP_OFFSITE_CMD` to run an offsite copy after a successful backup; the variable is passed the backup directory as `$1`:

```bash
# Example: copy the whole encrypted backup folder to an S3-compatible bucket with rclone.
BACKUP_PASSPHRASE='choose-a-strong-passphrase' \
  BACKUP_OFFSITE_CMD='rclone copy "$1" remote:crm-backups/$(basename "$1")' \
  bash infra/scripts/backup.sh
```

The script refuses `BACKUP_OFFSITE_CMD` without `BACKUP_PASSPHRASE`, so personal data is never copied offsite in plaintext. A failed offsite command exits non-zero so monitoring alerts; the local backup is kept. Backup folders and artifacts are created with owner-only permissions (`umask 077`).

## Make a backup

```bash
# Local default stack (crm-local)
bash infra/scripts/backup.sh

# Another Compose project (for example the isolated test stack)
COMPOSE_PROJECT=crm-hardening WEB_PORT=18085 BACKUP_DIR=/tmp/crm-backups bash infra/scripts/backup.sh

# Encrypted
BACKUP_PASSPHRASE='choose-a-strong-passphrase' bash infra/scripts/backup.sh
```

## Restore drill (proves the backup works)

```bash
# Uses the newest backup in backups/ and compares it with the running crm-local stack
bash infra/scripts/restore-drill.sh

# Specific backup, specific source project
SOURCE_PROJECT=crm-hardening BACKUP_DIR=/tmp/crm-backups bash infra/scripts/restore-drill.sh /tmp/crm-backups/<timestamp>

# Encrypted backup
BACKUP_PASSPHRASE='your-passphrase' bash infra/scripts/restore-drill.sh
```

What the drill does:
1. Checks the checksums and decrypts if needed.
2. Starts a separate project `crm-restore-drill` on port 18090 with fresh volumes. It never changes the source stack.
3. Restores the database with `pg_restore --exit-on-error` and unpacks the attachment volume.
4. Starts the restored stack, waits for the API health check, and calls `GET /api/v1/app-config` through the edge.
5. Compares row counts of every public table with the source project.
6. Prints `Restore drill PASSED.` and removes the drill stack and its volumes.

If the source project is not running, the drill prints a WARN and skips the row-count compare. Do not accept a drill for release without the row-count compare.

## Restore into a real stack (manual)

For a real restore on a new host or after data loss:
1. Stop the API so nothing writes to the database.
2. Create a fresh PostgreSQL database with the same roles (`infra/postgres/init/01-roles.sh` is the local version).
3. Restore: `pg_restore -U crm_owner -d crm --exit-on-error db.dump` (decrypt first if encrypted).
4. Unpack `files.tar` into the attachment storage location (`STORAGE_DIR`).
5. Start the API. Confirm Flyway reports the same migration count and sign in as an Admin.
6. Check a sample of leads and download one attachment.

## Local drill result (26 Dec 2026)

On a fresh isolated project with an Admin and a probe file:
- plain backup + drill: PASSED, 35 tables matched, attachment entries matched;
- encrypted backup + drill with passphrase: PASSED;
- encrypted backup without passphrase: refused with `FAIL: db.dump is encrypted. Set BACKUP_PASSPHRASE.`

## Scheduling backups and monitoring on a server (systemd)

Sample units are in `infra/systemd/` (`crm-backup.service`, `crm-backup.timer`, `crm-monitor.service`, `crm-monitor.timer`). On the host, as `deploy`:

```bash
sudo cp /srv/crm/infra/systemd/crm-*.service /srv/crm/infra/systemd/crm-*.timer /etc/systemd/system/
# /srv/crm/.env.backup must be readable only by deploy and contain at least:
#   ENV_FILE=/srv/crm/.env.staging
#   BACKUP_PASSPHRASE=...            # required whenever BACKUP_OFFSITE_CMD is set
#   BACKUP_RETENTION_DAYS=14
#   BACKUP_OFFSITE_CMD='rclone copy "$1" remote:crm-backups/$(basename "$1")'
chmod 600 /srv/crm/.env.backup
sudo systemctl daemon-reload
sudo systemctl enable --now crm-backup.timer crm-monitor.timer
systemctl list-timers 'crm-*'
```

The backup timer runs daily at 01:30 UTC and the monitor every 5 minutes. The monitor's `ALERT_WEBHOOK_URL` and `BACKUP_DIR` go in `/srv/crm/.env.monitor` (see `docs/runbooks/monitoring-and-alerts.md`). Adjust the `User`, `WorkingDirectory` and paths in the unit files if the repository is not at `/srv/crm`.

## Needs a human or outside setup (production)

- [ ] Encrypted disk on the database and backup host (cloud disk encryption or LUKS).
- [ ] Schedule `backup.sh` (or the provider's snapshot tool) daily and keep at least 7 daily + 4 weekly copies offsite (use the sample `infra/systemd/crm-backup.*` units and `BACKUP_OFFSITE_CMD`).
- [ ] Encrypt offsite copies and store the passphrase in a password manager or secrets vault, not in `.env`.
- [ ] Run a restore drill on staging and record the time taken (target: under 1 hour).
- [ ] Confirm database backups also cover the DPDP requirement to dispose of expired data in backups (see `docs/privacy/data-inventory.md`).
- [ ] Restrict backup folder access (only the operator account) and monitor backup age with `monitor.sh`.
