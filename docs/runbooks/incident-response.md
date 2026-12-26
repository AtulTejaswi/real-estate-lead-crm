# Incident response runbook

Status: draft. Assign owners and contacts before pilot use.

## First 15 minutes

1. Confirm the alert. Open `docs/runbooks/monitoring-and-alerts.md` and check which check failed.
2. Tell the users. Post a short status message in the support channel.
3. Stop the bleeding. If a bad deploy caused it, roll back to the last good tag:
   ```bash
   git checkout v<last-good> && docker compose -p crm-local up -d --build
   ```
4. Preserve evidence. Copy container logs and the monitor output to a file before restarting anything.

## By symptom

| Symptom | First action |
|---|---|
| Web down, API up | Restart the web container; check the nginx config mount |
| API down | `docker compose logs api --tail 200`; check database health and disk space |
| Database down or corrupt | Stop writes, restore from the newest backup, run the restore drill steps in `docs/runbooks/backup-and-restore.md` |
| Suspected data leak or token in logs | Rotate the JWT secret (`docs/runbooks/key-rotation.md`), revoke sessions, remove the log line from shared storage |
| CVE found in a dependency | Patch via Dependabot PR or pin a fixed version, run `osv-scanner` and `trivy fs`, redeploy |

## After the incident

1. Write a short timeline: what failed, when, and how it was fixed.
2. Add one action item to prevent the same failure.
3. Update this runbook if a step was missing or wrong.
4. Close the alert and post the recovery message.