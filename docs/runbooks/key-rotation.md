# Key and secret rotation runbook

Status: written 26 Dec 2026 for Phase 10. Local rotation is safe to practise; production keys must be generated and rotated by a human with access to the hosting secret store.

## Secrets the app uses

| Secret | Env var / setting | What happens if it leaks | Rotate how |
|--------|-------------------|--------------------------|------------|
| JWT signing key | `AUTH_JWT_SECRET` | Anyone can forge access tokens | Change secret, restart API; all access tokens and refresh sessions become invalid (users sign in again) |
| File download signing key | `FILES_SIGNING_KEY` | Old signed download links can be forged | Change key, restart API; existing 15-minute links stop working |
| MFA encryption key | `MFA_ENCRYPTION_KEY`, `MFA_ENCRYPTION_KEY_VERSION`, `MFA_ENCRYPTION_OLD_KEYS` | Stored TOTP secrets can be decrypted | Versioned rotation: add the new key, keep the old key in `MFA_ENCRYPTION_OLD_KEYS`, bump `MFA_ENCRYPTION_KEY_VERSION`, restart. Existing secrets still decrypt with their stored `key_version`. |
| Database passwords | `POSTGRES_PASSWORD`, `CRM_APP_DB_PASSWORD`, `CRM_PLATFORM_DB_PASSWORD` | Direct database access | `ALTER ROLE ... PASSWORD`, update the env/secret store, restart API and any job |
| Storage keys | `STORAGE_ACCESS_KEY`, `STORAGE_SECRET_KEY` | Access to the object store | Create a new key in SeaweedFS/S3, update env, remove the old key |
| Backup passphrase | `BACKUP_PASSPHRASE` | Backups can be decrypted | Re-encrypt existing backups with the new passphrase, then destroy the old copies |
| Alert webhook URL | `ALERT_WEBHOOK_URL` | Someone can post fake alerts | Revoke the webhook in the chat tool and create a new one |

## Local practice rotation

On the local Compose stack, changing the signing keys is easy:
1. Edit `.env` (or your shell) with a new random value: `openssl rand -base64 48`.
2. Run `docker compose --env-file .env -f infra/compose/docker-compose.yml up -d api`.
3. Existing browser/mobile sessions sign in again; old download links fail. Run the E2E suite (`bash infra/scripts/run-e2e.sh`) to confirm nothing else broke.
4. Database passwords on a fresh volume come from `infra/postgres/init/01-roles.sh` at first start. To change them on an existing volume, run `ALTER ROLE crm_app PASSWORD '...'` in the db container as `crm_owner` and update `.env`.

## Production rotation procedure (human)

- [ ] Store all production secrets in the hosting secret store (not in git, not in `.env` on disk).
- [ ] Rotate `AUTH_JWT_SECRET` and `FILES_SIGNING_KEY` at least every 12 months, and immediately after any suspected exposure. Accept that users sign in again and in-progress download links expire.
- [ ] Rotate database and storage passwords every 12 months and after any staff change.
- [ ] Keep `MFA_ENCRYPTION_KEY` (and any old keys still in use) in an offline backup; follow the MFA rotation steps below.
- [ ] Run `bash infra/scripts/check-planted-secret.sh` with gitleaks before each release and after changing CI secrets.
- [ ] Revoke and replace any credential that ever appeared in a log, ticket, screenshot or chat.
- [ ] Record each rotation date and owner in a small operations log.

## MFA encryption key rotation (versioned)

Each `mfa_credential` row stores `key_version` (migration `V14__mfa_key_version.sql`). New writes use the current key version; decryption uses the version stored on the row.

1. Generate a new 32-byte key: `openssl rand -base64 32`.
2. Set the secret store values:
   - `MFA_ENCRYPTION_KEY` = new key
   - `MFA_ENCRYPTION_KEY_VERSION` = old version + 1 (for example `2`)
   - `MFA_ENCRYPTION_OLD_KEYS` = old entries plus the previous current key, as `version:base64` separated by commas (for example `1:<old key>`). Keep the old key until every admin has re-enrolled or a re-encryption has run.
3. Restart the API. Check `/actuator/health/readiness` through the internal network and sign in with MFA as an admin.
4. Watch for `Cannot decrypt secret` errors for at least one full sign-in window. If none occur, the old keys are configured correctly.
5. Optional clean-up: ask admins to re-enrol MFA, or later run a controlled re-encryption with a developer script; then remove old entries from `MFA_ENCRYPTION_OLD_KEYS` and restart again.

Invalid rotation settings fail at startup with a clear message (unknown format, duplicate version, same version as current, or a key that is not 32 bytes).

## Known follow-ups before release

- Existing rows are not re-encrypted automatically. They keep working through `MFA_ENCRYPTION_OLD_KEYS`; removing an old key needs a re-encryption step or admin re-enrolment.
