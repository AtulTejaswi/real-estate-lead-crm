# Phase 12: Release checklist

Status: prepared 26 Dec 2026. Do not tag or deploy until Phase 11 exit criteria are met and the owner approves production deploy.

## 1. Definition of done gate

- [ ] Phase 10: zero open S1/S2 and no critical/high penetration test findings.
- [ ] Phase 11: staging, UAT and two-week beta passed.
- [ ] Tenant isolation, authorisation matrix, contract, RLS and migration gates green on the release commit.
- [ ] Backend, web and mobile formatting, lint, type, test and build checks green.
- [ ] Trivy, OSV-Scanner, licence check and CycloneDX SBOM run on the release tag; new findings reviewed. Evidence: CI `security` job (source SBOM `sbom-cyclonedx`) and `release` job (image scans, image SBOMs and image IDs in `release-sbom-<tag>`) on the tag push.
- [ ] Backup restore drill passed on staging with the time recorded.
- [ ] Privacy policy, DPA, sub-processor list and breach runbook reviewed by a lawyer.
- [ ] Product name, domain and app identifiers (D2) confirmed; placeholder identifiers replaced.

## 2. Version and tag

- [ ] Set the release version in `backend/pom.xml`, `web/package.json`, `mobile/pubspec.yaml` and the app-config versions.
- [ ] Update `CHANGELOG.md` with the release date.
- [ ] Create a signed tag `v1.0.0` and push it.
- [ ] Build the api and web images from the tag; record image digests.

## 3. Production deployment (owner approval first)

- [ ] Production `.env` / secret store has real secrets; MFA key version recorded.
- [ ] `SPRING_PROFILES_ACTIVE=prod`; JSON logs shipped to the log service.
- [ ] Staging verified with same images by digest.
- [ ] Take a backup before deploy.
- [ ] Run the staging Compose override on production; check `/healthz`, migration logs and `staging-check.sh`.
- [ ] Smoke test: sign in, add a lead, upload a file, export CSV, check reports.
- [ ] Roll back plan: previous image digests and database restore steps from `docs/runbooks/backup-and-restore.md`.
- [ ] Staged rollout to a small group before wider access.

## 4. Mobile store release

Local Android build status (28 Dec 2026): application ID `com.realestateleadcrm.app`, label
`Real Estate CRM`, version `1.0.0+1`; release signing configured from ignored
`mobile/android/key.properties`; upload key generated at `mobile/android/app/upload-keystore.jks`;
icons, adaptive icon and Play graphics generated; signed `.aab` and `.apk` build with
`bash mobile/tool/build_android_release.sh https://<api-host>/api/v1` (verified with the
placeholder `https://crm.example.com/api/v1`). Runbook: `docs/runbooks/android-play-release.md`.
The boxes below stay open until the owner does the Play Console, device and legal steps.

- [ ] Release signing keys backed up offline; CI signing config ready.
- [ ] Release builds: Android App Bundle and iOS archive, obfuscated, no debug flag.
- [ ] No secrets in the app package; network security config allows HTTPS only.
- [ ] Store listing text, screenshots and privacy answers match actual behaviour:
  - Data collected: contact details of leads, staff account data, uploaded files, usage logs.
  - Data shared: only sub-processors actually used (hosting, storage, email if configured).
  - Encryption in transit: yes (HTTPS). Deletion request path: in-app Help screen plus privacy contact.
- [ ] Reviewer demo account created with fictional data and MFA details provided in the reviewer notes.
- [ ] Android Data Safety form and Apple App Privacy answers completed from actual behaviour.
- [ ] Rollout: internal -> closed -> production with staged percentages.

## 5. After release

- [ ] Watch monitoring, alerts and error logs for the first 24 to 72 hours.
- [ ] Keep the previous image release ready for rollback.
- [ ] Record release date, commit, image digests, operator and any incidents in the operations log.
- [ ] Backup the signing keys and secrets offline in a separate secure place.
