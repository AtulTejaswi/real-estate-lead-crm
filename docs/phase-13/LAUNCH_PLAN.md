# Phase 13: Commercial launch and operation plan

Status: prepared 26 Dec 2026. These are business and operations steps for the owner.

## 1. Legal and business

- [ ] Company registration complete; trademark search and registration; domain and business email.
- [ ] Written ownership of code, design and contractor work.
- [ ] Customer contract / terms of service, privacy notice and DPA reviewed by a lawyer.
- [ ] Sub-processor list kept current (hosting, storage, email/SMS provider if any, backup target).
- [ ] Support policy, service levels and incident contact published.
- [ ] Data retention default (36 months) and exit process confirmed with the lawyer.

## 2. Customer onboarding

- [ ] Onboarding checklist for each new business: organisation name/slug, timezone, currency, first Admin, team structure, sources, stages, lost reasons, retention setting, support contact, help text.
- [ ] Each customer gets an isolated organisation and a dedicated database schema context through row-level security; verify with a new-tenant smoke test after every release.
- [ ] Seed configuration lists (sources, stages, lost reasons, tags, property types) with the customer.
- [ ] Train admins on users, import, export, reports, privacy requests and settings.
- [ ] Confirm customer data export and exit process in writing.

## 3. Customer exit process

- [ ] On written request, export the customer's leads, follow-ups, visits and property records as CSV.
- [ ] Agree a deletion date and complete after the contractually required period.
- [ ] Delete the organisation data from database, file storage, backups per retention schedule and record the deletion certificate.
- [ ] Return or destroy the customer's files per the contract.

## 4. Support and patch schedule

- [ ] Publish support hours and a contact channel; track requests in one queue.
- [ ] Security patches: review dependency and container alerts at least monthly; critical fixes within 7 days.
- [ ] Release cadence: monthly maintenance release, with emergency releases for S1 fixes.
- [ ] Every release repeats: CI gates, image scan, SBOM, backup before deploy, smoke test, rollback plan.
- [ ] Rotate secrets according to `docs/runbooks/key-rotation.md`; record dates and owners.
- [ ] Monthly restore drill from an offsite backup with the time recorded.
- [ ] Quarterly review of access, sub-processors and retention settings.

## 5. Operations log template

| Date | Event | Owner | Result / evidence |
|------|-------|-------|-------------------|
| | Release v1.0.0 | | |
| | Restore drill | | |
| | Secret rotation | | |
| | Incident | | |
