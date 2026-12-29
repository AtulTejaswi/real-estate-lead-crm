# CRM security parity

Date: 2026-12-29

This note compares the CRM with common controls in leading CRM products:
Salesforce, HubSpot, Zoho CRM, Pipedrive and Microsoft Dynamics 365. It
records what this app already has, what changed on 2026-12-29, and what is
still missing.

## Benchmark controls

| Control | Market practice (examples) | Our app |
|---|---|---|
| Password policy and hashing | Strong passwords, breach and reuse checks | Argon2id hashes; 12-128 character policy with common-password checks |
| Brute-force protection | Login limits, lockout, CAPTCHA or step-up | Per-account and per-IP throttle with temporary lockout |
| Multi-factor authentication (MFA) | TOTP, recovery codes, enforcement for admins or all users | TOTP with encrypted secret, recovery codes, admin accounts must enrol; per-user `mfa_required`; org-wide enforcement is not yet a setting |
| Session lifetime | Short access tokens, refresh rotation, idle timeout (Salesforce recommends 15 minutes or less) | Access token 10 minutes; rotating refresh token with reuse detection; 30-day maximum refresh lifetime; **new:** refresh sessions expire after 15 minutes idle (configurable) |
| Automatic sign-out | Web and mobile lock after inactivity | **New:** web signs out after 15 minutes without mouse, key, touch or scroll activity; mobile clears the session after 15 minutes in the background; server rejects idle refresh tokens |
| Device and session list | Users see active sessions and can sign out one device or all devices | **New:** Security page on web and Devices and sessions screen on mobile list device, user agent, IP, last used, sign-in and expiry time; users can revoke another device or sign out all devices |
| Token storage | No tokens in web storage; OS keystore on mobile | Web access token in memory only; refresh token in HttpOnly, Secure, SameSite=Strict cookie; CSRF token bound to refresh token; mobile tokens in Android Keystore / iOS Keychain |
| Tenant isolation | Role and record-level sharing | PostgreSQL row-level security on tenant tables; composite foreign keys; server-side scope checks; 404 outside scope |
| Audit trail | Admin-visible audit log, login events | Append-only audit log; admin-only viewer; authentication failures are throttled and logged by the API |
| Encryption | TLS, encryption at rest, encrypted files | TLS at proxy; AES-256-GCM for stored files and MFA secrets; file keys separate from database |
| File security | Malware scanning, signed links, expiry | ClamAV scan, type check by content, image metadata strip, 15-minute signed download links, encrypted storage, expired export clean-up |
| Web hardening | CSP, security headers, CSRF protection | Strict CSP, HSTS on TLS hosts, COOP/CORP/COEP, CSRF on web refresh and logout, deny-by-default API, rate limit |
| SSO and SAML | SAML/OIDC single sign-on, optionally enforced | Not implemented (roadmap) |
| IP allowlist or trusted locations | Login IP ranges, office-only access | Not implemented (roadmap) |
| Login history and new-device alerts | User-visible sign-in history and alerts | Current sessions are visible; a full login history page and alerts are not implemented (roadmap) |
| Step-up approval for exports | Re-authentication or approval for bulk export | Not implemented; exports are permission-checked, audited and expire after 7 days (roadmap) |
| Mobile app lock | Biometric or PIN unlock, background privacy shield | Session clears after 15 minutes in background; Android FLAG_SECURE blocks screenshots and app-switcher previews; biometric lock is not implemented (roadmap) |

## What changed on 2026-12-29

- Server: `AuthService.refreshToken` rejects and revokes a refresh session when
  `last_used_at` is older than `crm.auth.refresh-idle-timeout-minutes`
  (default 15, env `AUTH_REFRESH_IDLE_TIMEOUT_MINUTES`, `0` disables). The
  existing access token still ends at its own 10-minute expiry.
- Web: new Security page at `/security` (sidebar Organisation > Security)
  lists active sessions, marks the current device, signs out another session,
  and signs out all devices. `AppLayout` signs out after 15 minutes of no
  keyboard, mouse, touch, pointer or scroll activity.
- Mobile: new Devices and sessions screen at `/sessions` (Profile > Devices
  and sessions) with the same list, single-device revoke and sign out all
  devices. `CrmApp` clears the session when the app resumes after 15 minutes
  in the background.
- Tests: backend `SecurityS6HttpTest.idleRefreshSessionExpiresAndCannotRefresh`;
  web `SecurityPage.test.tsx` and idle timer test in `App.test.tsx`; mobile
  pure idle helper test in `session_test.dart` and
  `sessions_screen_test.dart`.

## Evidence and limits

- Backend focused test and compile were run on 2026-12-29.
- Web lint, typecheck, tests and build were run on 2026-12-29.
- Mobile checks were not run on this PC: Flutter and Dart are not installed.
  Run `flutter analyze` and `flutter test` on a Flutter machine before release.
- Real host TLS/HSTS, external penetration test, SSO, IP allowlist, enforced
  MFA for all users, login alerts and biometric app lock remain open items.

## Sources

- Salesforce Help: Modify Session Security Settings
  https://help.salesforce.com/s/articleView?id=sf.admin_sessions.htm&language=en_US&type=5
- Salesforce Help: Session Timeout Settings Control
  https://help.salesforce.com/s/articleView?id=xcloud.shr_session_timeout_settings.htm&language=en_US&type=5
- Salesforce Help: Restrict Login IP Addresses in Profiles
  https://help.salesforce.com/s/articleView?id=platform.login_ip_ranges.htm&language=en_US&type=5
- HubSpot Knowledge Base: Set up single sign-on (SSO)
  https://knowledge.hubspot.com/account-security/set-up-single-sign-on-sso
- HubSpot Knowledge Base: Manage login and account access settings
  https://knowledge.hubspot.com/account-security/limit-logins-to-trusted-ip-addresses
- Zoho CRM Help: Configure Allowed IPs
  https://help.zoho.com/portal/en/kb/crm/security-control/configure-allowed-ips/articles/configure-allowed-ips
- Pipedrive Knowledge Base: Security rules
  https://support.pipedrive.com/en/article/security-rules
- Pipedrive Knowledge Base: 2FA: two-factor authentication
  https://support.pipedrive.com/en/article/2fa-two-factor-authentication
- Pipedrive Knowledge Base: Single sign-on (SSO)
  https://support.pipedrive.com/en/article/single-sign-on
