# Customer onboarding and exit runbook (Phase 13)

Status: prepared 2026-12-27 from the launch plan. These steps need the owner, a hosting
operator and the customer. This document is a working checklist, not a contract.

## 1. Before onboarding

- [ ] Signed customer contract, privacy notice and data processing agreement (lawyer
      reviewed) are in place.
- [ ] Sub-processor list is current (hosting, object storage, backup target, email/SMS if
      any).
- [ ] Support policy, hours, contact channel and incident contact are agreed.
- [ ] Data retention period is agreed (default 36 months after loss or inactivity; D7).
- [ ] Customer gives the business name, slug, timezone, currency and first Admin details.
- [ ] Data import spreadsheet is anonymised or handled under the signed agreement.
- [ ] Production secret store, backups and monitoring are ready for this organisation.

## 2. Organisation setup

- [ ] Create the organisation (dedicated install: one organisation per deployment; hosted:
      new organisation row) and confirm the slug.
- [ ] Bootstrap the first Admin and invite them. Ask them to enrol MFA and store recovery
      codes offline.
- [ ] Set in Settings: business name, timezone, currency, retention months, lost-reason
      requirement, round-robin scope (Off / Organisation / By source), support contact and
      help text.
- [ ] Create teams and users. Assign roles: Admin, Manager, Agent. Do not share accounts.
- [ ] Seed configuration lists with the customer: lead sources, pipeline stages and their
      order, lost reasons, tags and property types. Check that each stage category (OPEN,
      WON, LOST) is correct.
- [ ] Record the agreed retention setting and the round-robin choice in the customer file.

## 3. Data and training

- [ ] Import a small sample first, using the CSV import mapping and validation preview.
      Fix bad rows before importing the full file.
- [ ] Check a sample of imported leads for names, phones, sources, assignees and duplicates.
- [ ] Train Admins on users, teams, import, export, reports, privacy requests, settings and
      help.
- [ ] Train Managers on team scope, pipeline, follow-ups, visits, reports and reassignment.
- [ ] Train Agents on Home, leads, follow-ups, visits, call logging and the properties tab.
- [ ] Show the Help page and the account deletion request path.
- [ ] Give the support channel and incident contact in writing.

## 4. Acceptance checks

- [ ] Sign in with each role and confirm the visible scope.
- [ ] Create a lead, schedule a follow-up, complete it and see the timeline.
- [ ] Upload a file and download it through a signed link; delete the test file.
- [ ] Run one CSV export and check the signed link works.
- [ ] Check reports against a hand count of the sample leads.
- [ ] Confirm backup completed after onboarding and the last restore drill date.
- [ ] Record the onboarding date, trainer and open issues in the operations log.

## 5. Customer exit process

On a written request from the customer:

- [ ] Confirm the requester's authority and the agreed export scope.
- [ ] Export the customer's leads, follow-ups, visits, properties and configuration lists
      as CSV (or an agreed machine-readable format). Use the Admin export where it covers
      the data; provide the remaining tables in the agreed format.
- [ ] Agree the deletion date and the period required by contract and tax law.
- [ ] Take a final backup if required by the contract, then delete the organisation's data:
      database rows, file storage objects and organisation attachments, following the
      backup schedule.
- [ ] Confirm deletion from backups as they expire; do not keep copies beyond the agreed
      schedule.
- [ ] Return or destroy the customer's files per the contract.
- [ ] Issue a deletion certificate with date, scope, operator and evidence.
- [ ] Record the exit in the operations log and remove the customer from the active list.

## 6. Operations log template

| Date | Customer | Event | Owner | Result / evidence |
|------|----------|-------|-------|-------------------|
| | | Onboarding complete | | |
| | | Import accepted | | |
| | | Restore drill | | |
| | | Release upgrade | | |
| | | Secret rotation | | |
| | | Incident | | |
| | | Customer exit / deletion certificate | | |

## 7. Recurring operation

- Monthly maintenance release; emergency release for S1 fixes.
- Security patches: review dependency and container alerts at least monthly; critical fixes
  within 7 days.
- Rotate secrets per `docs/runbooks/key-rotation.md` and record dates and owners.
- Monthly restore drill from an offsite backup; record the restore time.
- Quarterly review of access, sub-processors and retention settings.
