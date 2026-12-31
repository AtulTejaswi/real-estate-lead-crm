# Monitoring and alert runbook

Status: local health monitor script verified on 26 Dec 2026. Hosting, uptime monitoring, log storage and on-call still need a human.

## What is monitored locally

`infra/scripts/monitor.sh` checks a running Compose stack once and exits non-zero on failure (or repeats with `--watch SECONDS`):

| Check | Pass means |
|-------|------------|
| Web edge `/healthz` | nginx answers `ok` |
| API + database | `GET /api/v1/app-config?platform=WEB&version=0.1.0` through the edge returns the config |
| Container db / clamav / api / web | Docker health status is `healthy` |
| All four services running | db, clamav, api, web are all `running` (the optional `storage` Compose profile is not part of the default stack) |
| Disk space | at least `DISK_MIN_MB` (default 2048 MB) free where backups are written |
| Recent backup | newest backup folder is at most `BACKUP_MAX_AGE_HOURS` (default 26) old |
| API logs free of tokens | last 500 log lines contain no `eyJ...` JWT or `Bearer ...` value |

Optional alert webhook: set `ALERT_WEBHOOK_URL`. The monitor POSTs `{"text": "..."}` to that URL when a run fails, and again when the stack recovers. It remembers the last state per project in a temp file, so a single failure sends one alert, not one every minute. Any chat tool with an incoming-webhook (Slack, Teams, Mattermost, Google Chat) or a small relay can receive it.

## Run it

```bash
# Check the local stack once
bash infra/scripts/monitor.sh

# Other project/port
COMPOSE_PROJECT=crm-hardening WEB_PORT=18085 bash infra/scripts/monitor.sh

# Every 60 seconds with an alert webhook
ALERT_WEBHOOK_URL='https://chat.example/hooks/abc' bash infra/scripts/monitor.sh --watch 60

# Tune thresholds (0 disables a check)
BACKUP_MAX_AGE_HOURS=26 DISK_MIN_MB=2048 bash infra/scripts/monitor.sh
```

Schedule it on Windows with Task Scheduler (`bash -lc "cd /a/Lead_Gen && bash infra/scripts/monitor.sh"`) every 5 minutes. On Linux use the sample `infra/systemd/crm-monitor.service` and `crm-monitor.timer` (see `docs/runbooks/backup-and-restore.md`). Back up daily with `infra/systemd/crm-backup.timer` and let the monitor alert on a stale backup.

## What to do when an alert fires

| Failing check | First response |
|---------------|----------------|
| Web edge `/healthz` | `docker compose -p crm-local ps`; restart the web container; check the nginx config mount |
| API + database | Check `docker compose logs api db`; if the database disk is full, free space, then restart |
| Container unhealthy | Read `docker inspect` health log; API readiness depends on the database |
| Disk space | Move old backups off the machine, remove unused images/volumes (`docker system df`) |
| Recent backup | Run `bash infra/scripts/backup.sh` and check the error; a failed backup is a release blocker for customer data |
| API log token found | Treat as a security incident: rotate the JWT secret (`docs/runbooks/key-rotation.md`), revoke sessions, remove the log line from any shared storage |
| A service crashed | `docker compose ... up -d`; after recovery run the restore drill if data may be damaged |

## Local verification (26 Dec 2026)

- All checks pass on a fresh isolated stack.
- With the API stopped, the monitor reported 3 failures and posted one alert; after restart it posted a recovery message and passed.
- On the old `crm-local` development stack, the API container was restarting before this work began. The monitor correctly failed it. That stack was left untouched.

## Needs a human or outside setup (production)

- [ ] Host the stack on a real server or platform and point the checks at it (the script is Compose-specific).
- [ ] Set up an external uptime monitor (for example a hosted HTTP check) for `https://<domain>/healthz`; an on-box monitor cannot alert when the machine is down.
- [ ] Ship API logs (ECS JSON from the `prod` profile) to the hosting log service and keep security logs at least 12 months (DPDP Rules).
- [ ] Add alerts for: TLS certificate expiry, API 5xx rate, login lockouts, disk/CPU, database connection failures. The local script only checks what is listed above.
- [ ] Assign who receives alerts and how fast they respond (support hours, escalation contact).
- [ ] Add synthetic login or monitoring from the mobile app before pilot use.
