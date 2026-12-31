# Staging server setup (short copy-paste list)

Status: prepared 26 Dec 2026 for a fresh Ubuntu 24.04 LTS host. Run the steps as the user named in each block. Full background is in `docs/runbooks/server-hardening.md` and `docs/runbooks/staging-deploy.md`.

Replace these values before you start:

```bash
STAGING_HOST="crm-staging.example.com"   # the real staging hostname
ADMIN_EMAIL="admin@example.com"          # first Admin email
SUPPORT_EMAIL="support@example.com"      # shown in the app
OPERATOR_IP="203.0.113.10"               # your IP for SSH (optional, see step 2)
```

## 0. DNS first

Create a DNS `A` record (and `AAAA` if you use IPv6) for `$STAGING_HOST` that points to the server IP. Caddy cannot get a certificate until this resolves. Use "DNS only" (grey cloud) at Cloudflare; a proxy hides client IPs and breaks the per-client rate limits.

## 1. Host update (as root or the first sudo user)

```bash
sudo apt-get update && sudo apt-get -y upgrade
sudo apt-get install -y unattended-upgrades ufw ca-certificates curl gnupg
sudo tee /etc/apt/apt.conf.d/20auto-upgrades >/dev/null <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF
sudo timedatectl set-timezone UTC
sudo timedatectl set-ntp true
```

## 2. Deploy user, SSH keys only, firewall

Replace the public key line with the contents of your `~/.ssh/id_ed25519.pub`.

```bash
SSH_PUBKEY="ssh-ed25519 AAAA... you@laptop"
sudo adduser --disabled-password --gecos "" deploy
sudo usermod -aG sudo deploy
sudo mkdir -p /home/deploy/.ssh
echo "$SSH_PUBKEY" | sudo tee /home/deploy/.ssh/authorized_keys >/dev/null
sudo chown -R deploy:deploy /home/deploy/.ssh
sudo chmod 700 /home/deploy/.ssh && sudo chmod 600 /home/deploy/.ssh/authorized_keys

sudo tee /etc/ssh/sshd_config.d/99-hardening.conf >/dev/null <<'EOF'
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
EOF
sudo sshd -t && sudo systemctl reload ssh
```

Open a second terminal and confirm `ssh deploy@<server-ip>` works before you close the first one.

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow from "$OPERATOR_IP" to any port 22 proto tcp   # SSH only from your IP
sudo ufw --force enable
sudo ufw status verbose
```

Do not open 5432 (database), 8333 (storage), 3310 (scanner) or 8080 (web/api). The stack binds the web edge to `127.0.0.1:8080` only.

## 3. Docker Engine and Compose (as deploy)

```bash
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker deploy
```

Log out and log in again as `deploy`, then check `docker compose version`.

## 4. Caddy TLS install (as deploy)

```bash
sudo apt-get install -y debian-keyring debian-archive-keyring apt-transport-https curl
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor --yes -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list >/dev/null
sudo apt-get update && sudo apt-get install -y caddy
sudo mkdir -p /var/log/caddy && sudo chown caddy:caddy /var/log/caddy && sudo chmod 750 /var/log/caddy
```

The Caddy site config is written in step 6, after the repo is on the server.

## 5. Code and `.env.staging` (as deploy)

```bash
sudo mkdir -p /srv/crm && sudo chown deploy:deploy /srv/crm
git clone https://github.com/AtulTejaswi/real-estate-lead-crm.git /srv/crm
cd /srv/crm
git log --oneline -1          # note the commit you deploy
```

The repository is private. Use a read-only deploy key or a GitHub token for the clone. Do not store the token in the repo.

```bash
umask 077
cat > .env.staging <<EOF
POSTGRES_DB=crm
POSTGRES_USER=crm_owner
POSTGRES_PASSWORD=$(openssl rand -base64 36 | tr -d '/+=' | cut -c1-32)
CRM_APP_DB_PASSWORD=$(openssl rand -base64 36 | tr -d '/+=' | cut -c1-32)
CRM_PLATFORM_DB_PASSWORD=$(openssl rand -base64 36 | tr -d '/+=' | cut -c1-32)
AUTH_JWT_SECRET=$(openssl rand -base64 48 | tr -d '\n')
FILES_SIGNING_KEY=$(openssl rand -base64 48 | tr -d '\n')
MFA_ENCRYPTION_KEY=$(openssl rand -base64 32 | tr -d '\n')
MFA_ENCRYPTION_KEY_VERSION=1
MFA_ENCRYPTION_OLD_KEYS=
STAGING_BASE_URL=https://${STAGING_HOST}
APP_HELP_URL=https://${STAGING_HOST}/help
APP_SUPPORT_CONTACT=${SUPPORT_EMAIL}
WEB_PORT=8080
# SMTP from your email provider. The prod profile refuses to start without MAIL_HOST and MAIL_FROM.
MAIL_HOST=smtp.example.com
MAIL_PORT=587
MAIL_USERNAME=
MAIL_PASSWORD=
MAIL_FROM=no-reply@${STAGING_HOST}
MAIL_STARTTLS=true
MAIL_SSL=false
EOF
chmod 600 .env.staging
git check-ignore .env.staging    # must print .env.staging
```

Copy `.env.staging` to your secret store now. Do not lose `MFA_ENCRYPTION_KEY`: without it the MFA secrets cannot be read.

## 6. Start the stack (as deploy)

```bash
cd /srv/crm
docker compose --env-file .env.staging -f infra/compose/docker-compose.yml -f infra/compose/docker-compose.staging.yml up -d --build
docker compose --env-file .env.staging -f infra/compose/docker-compose.yml -f infra/compose/docker-compose.staging.yml ps
```

Wait until `db`, `api` and `web` are healthy. `clamav` needs 8 to 15 minutes on first start to load signatures. On a slow network you can add `CLAMAV_NO_FRESHCLAMD=true` to `.env.staging` to use the signatures in the image.

```bash
curl -fsS "https://${STAGING_HOST}/healthz"     # expect: ok
```

Now write the Caddy site config and start Caddy:

```bash
sudo cp /srv/crm/infra/tls/Caddyfile.example /etc/caddy/Caddyfile
sudo sed -i "s/^staging\.example\.com {/${STAGING_HOST} {/" /etc/caddy/Caddyfile
sudo caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
sudo systemctl enable --now caddy
sudo systemctl reload caddy
curl -sSI "https://${STAGING_HOST}/healthz" | head -n 5
```

## 7. First Admin bootstrap (one time, as deploy)

The password is typed at a hidden prompt and never put in a file or on the command line. It must be 12 to 128 characters and not in the common-password list.

```bash
cd /srv/crm
read -rsp "Admin password: " ADMIN_PASSWORD; echo
printf '%s' "$ADMIN_PASSWORD" | docker compose --env-file .env.staging \
  -f infra/compose/docker-compose.yml -f infra/compose/docker-compose.staging.yml \
  run --rm -T --no-deps api \
  --spring.profiles.active=bootstrap \
  --org-name="Staging Realty" --org-slug="staging-realty" \
  --admin-name="Staging Admin" --admin-email="${ADMIN_EMAIL}" \
  --timezone="Asia/Kolkata" --currency="INR" \
  --password-stdin
unset ADMIN_PASSWORD
```

Expected: `OK: organisation 'staging-realty' and its first Admin were created.` A second run refuses with `FAIL: Bootstrap has already run`.

## 8. Post-deploy checks (as deploy)

```bash
cd /srv/crm
bash infra/scripts/staging-check.sh "https://${STAGING_HOST}"   # expect 0 FAIL
```

Then sign in at `https://${STAGING_HOST}` with the Admin email and password and enrol MFA. Test account email once with a real invited address or the Forgot password page on a test account (`MAIL_HOST` must be reachable). Next: schedule backups after installing the sample `infra/systemd/crm-*.service` and `crm-*.timer` units, run a backup and restore drill (`docs/runbooks/backup-and-restore.md`), monitor (`docs/runbooks/monitoring-and-alerts.md`) and UAT (`docs/runbooks/staging-deploy.md` section 6).

## What I need from you before I can start

| Detail | Example | Used for |
|--------|---------|----------|
| Staging hostname | `crm-staging.yourdomain.com` | DNS, Caddy, `STAGING_BASE_URL` |
| DNS control | You add the `A` record, or I get access | Caddy certificate |
| Server IP and provider | Ubuntu 24.04, 4 vCPU, 8 GB RAM, 40 GB disk | Host setup and checks |
| SMTP provider details | Host, port, username, password, verified sender address | Account emails (invites, password resets) |
| How I reach the server | SSH as `deploy` with a key, or you run the list and send output | Who runs the commands |
| Your IP for SSH allowlist (optional) | `203.0.113.10` | Firewall port 22 |
| Repo read access on the server | Read-only deploy key or token | `git clone` / `git pull` |
| Organisation details | Name, slug, timezone, currency | Bootstrap (`--org-name`, `--org-slug`, `--timezone`, `--currency`) |
| First Admin | Name and email. You type the password yourself. | Bootstrap |
| Support contact and help URL | `support@yourdomain.com` | App help and error messages |
| TLS choice | Caddy on the host (default), or provider-managed TLS | Step 4 |
| Secret store | Where you keep `.env.staging` and the backup passphrase | Safety copy of secrets |
| Offsite backup target | S3-compatible bucket, or a second server | Backup step after deploy |
| Alert webhook (optional) | Chat webhook URL for `monitor.sh` | Monitoring step after deploy |

Do not send passwords, tokens or secret keys in chat. Put them in `.env.staging` on the server and in your secret store.
