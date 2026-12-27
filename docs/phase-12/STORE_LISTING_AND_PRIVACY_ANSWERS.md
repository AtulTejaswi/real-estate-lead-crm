# Store listing and privacy answer drafts (Phase 12)

Status: draft prepared 2026-12-27. This is not a submission. It needs the product name and
identifiers (D2), the store accounts, screenshots from signed device builds, and a lawyer's
review of the privacy policy and Data Processing Agreement before it is used.

## 1. Store listing

- **App name**: `[Product name]` (D2 pending; placeholder package id `com.example.crm_mobile`
  must not be published).
- **Short description (80 characters or fewer)**: `Lead CRM for real-estate teams: follow-ups, visits and reports.`
- **Category**: Business (Productivity on iOS).
- **Contact email**: `[support email]`
- **Website**: `[product domain]`
- **Privacy policy URL**: `https://[product domain]/privacy` (draft needs lawyer review).
- **Account deletion URL**: `https://[product domain]/account-deletion` (public page exists
  in the web app).

### Full description (draft)

> Manage every property enquiry from first contact to a converted client. This app keeps
> your team's leads, follow-ups and site visits in one place so no enquiry is left without a
> next action.
>
> - Capture leads with contact details, requirements, source and consent status.
> - See today's work on Home: overdue follow-ups, tasks due today and upcoming visits.
> - Move leads through the pipeline, log calls and meetings, and record lost reasons.
> - Schedule site visits, link properties and store documents securely.
> - Work with your team's roles: Admin, Manager and Agent permissions come from the server.
>
> Your business data is isolated by organisation. Sign-in uses your organisation code,
> email and password; Admins also protect their account with two-factor authentication.
>
> Requires an account created by your real-estate business. There are no in-app purchases
> or subscriptions in this version.

### Screenshot checklist (capture on signed builds later)

1. Sign-in screen (organisation code, email, password).
2. Home screen with overdue, due-today and upcoming items (fictional data).
3. Leads list with search and filters.
4. Lead detail with timeline and follow-up action.
5. Add or edit lead form with duplicate warning.
6. Follow-ups list and complete dialog.
7. Site visit scheduling and outcome.
8. Reports or team view (Admin/Manager).
9. Settings/help or account-deletion request (Agent).

Do not show real customer names, phone numbers, emails or files in screenshots.

### App identifiers and signing notes

- Replace the placeholder application id (D2) before any store build.
- Release builds need the company signing key; keep the key offline and backed up.
- Android target API 36 or higher is set in the platform folder; check 16 KB page size on
  the first device build. iOS builds need Xcode 26+ / iOS 27 SDK from April 2027.

## 2. Google Play Data Safety answers (from actual behaviour)

Review these against the final build and update if a feature changes.

| Question | Answer | Evidence in this repo |
|---|---|---|
| Does your app collect or share any required user data types? | **Yes (collects; does not share with third parties except service providers configured by the customer)** | Leads, staff accounts, uploaded files and server logs exist in the backend |
| Data types collected | Personal info: name, phone number, email address, approximate work location (lead city/location field, optional). User content: notes, call/meeting outcomes, uploaded files. App activity: sign-in and change events in the audit log. Identifiers: internal user and organisation ids | `docs/privacy/data-inventory.md`, migrations V6-V13 |
| Is all data collected encrypted in transit? | **Yes** (HTTPS at the edge; staging config sends HSTS and secure cookies) | `infra/nginx/staging-web.conf`, `infra/tls/Caddyfile.example` |
| Can users request that their data be deleted? | **Yes** — Admin erasure requests and an in-app account deletion request from Help; public web page `/account-deletion` | `PrivacyRequestController`, `/account-deletion`, Help screen |
| Is data shared with third parties? | No advertising or analytics SDKs. Hosting, storage and backup sub-processors only when the customer configures them | `docs/privacy/data-inventory.md` section 4 |
| Is data used for tracking? | **No** | No third-party analytics or crash SDK in `pubspec.yaml` / `package.json` |
| Is the app directed at children? | **No** | Real-estate staff product |
| Security practices | Data encrypted in transit; account deletion path; staff access controlled by roles and two-factor authentication for Admins | `docs/security/security-checklist.md` |

Notes:
- Budget figures are lead preference data, not payment or financial-account data. Answer
  "No" to financial info unless the final form collects payment data.
- We do not collect the device's precise location, contacts, SMS or call logs. Call and
  WhatsApp actions open the dialer or messaging app; the app only logs the outcome the user
  confirms.

## 3. Apple App Privacy answers

| Category | Collected / linked to the user? | Purpose |
|---|---|---|
| Contact Info (name, email, phone) | Yes — staff account and lead details entered by the business | App functionality |
| User Content (notes, files, photos/documents uploaded by staff) | Yes | App functionality |
| Identifiers (account id, organisation id) | Yes | App functionality, account management |
| Usage Data / Diagnostics (server access and security logs) | Yes, server-side only; no third-party crash or analytics SDK | Security and operations |
| Location, Contacts, Health, Financial Info, Browsing History, Advertising Data | No | — |
| Tracking across apps/websites by other companies | No | — |

Data is retained per the customer's organisation setting (default 36 months after a lead
is lost or inactive), then erased by the retention job. Security logs are kept at least 12
months.

## 4. Reviewer demo account setup

Before submitting, create a fictional review organisation on staging:

1. Bootstrap the first Admin for the review organisation with fictional details.
2. Sign in as Admin, enrol MFA, and record the recovery code for the reviewer notes.
3. Use Settings to set the support contact and help text.
4. Create a Manager and an Agent in a team (an Agent does not need MFA).
5. Seed fictional sources, stages, lost reasons, tags, property types, a property and a few
   leads with obviously fake names and numbers (for example `Review Buyer 1`, a reserved
   fictional phone range, `example.test` emails).
6. Put the organisation slug, Agent email/password, Admin email/password, MFA recovery code
   and a short walkthrough in the store reviewer notes. Never use real customer data.

Reviewer notes text (fill the values):

> Sign in with organisation code `[slug]`, email `[reviewer-agent@example.test]` and
> password `[password]`. Admin access: `[admin email]` and `[password]`; use recovery code
> `[code]` at the two-factor prompt. Home shows today's work, Leads shows the list and
> detail, Follow-ups and Visits show scheduled work, Help shows the account-deletion request.

## 5. Release notes template

```
Version 1.0.0 — [Product name]
- Lead capture, search and duplicate warning
- Pipeline stages, notes, call and meeting log, timeline
- Follow-ups and site visits with Home reminders
- Properties and private attachments
- CSV import/export, saved views, bulk actions and merge
- Dashboard and reports for Admin and Manager
- Privacy requests, retention, settings and help
- Two-factor authentication for Admins
```

## 6. Still needed before submission

- Owner decision D2 (name, domain, application ids) and store accounts.
- Device screenshots and signed builds.
- Lawyer-reviewed privacy policy, DPA and sub-processor list.
- Confirmation that the public `/account-deletion` URL is on the production domain.
