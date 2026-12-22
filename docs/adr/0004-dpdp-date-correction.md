# 0004 Correct DPDP main compliance date to 13 May 2027

Status: Accepted (owner approved 22 Dec 2026)
Date: 2026-12-22

## Context
Plan section 8.2 says the main duties under India's DPDP Rules 2025 apply from **14 May 2027**. Phase 0 rechecked the Gazette instruments and recent reporting.

## Findings (checked 22 December 2026)
- DPDP Rules 2025 (G.S.R. 846(E), 13 Nov 2025), Rule 1: Rules 3, 5-16, 22 and 23 come into force eighteen months after publication: **13 May 2027**.
- Commencement notification G.S.R. 843(E): Act sections 3-17 and related provisions come into force on **13 May 2027**.
- Rule 4 (Consent Managers) came into force 13 Nov 2026.
- Corrigendum G.S.R. 892(E) (10 Dec 2025) changed wording only; dates unchanged.
- No Gazette amendment to the 18-month period found as of 19 December 2026. MeitY Secretary restated the May 2027 deadline on 18 December 2026.
- Sources: dcomply.in/dpdp-rules/rule-1 (19 Dec 2026), dpdpr.in/deadlines, dpdpfoundation.org/learn/rules, egazette.gov.in G.S.R. 846(E), Hindustan Times (18 Dec 2026).

## Decision
Change "14 May 2027" to "13 May 2027" in section 8.2 of `docs/MASTER_PLAN.md` (and in `docs/MASTER_PLAN.md` only; the original root file stays untouched as received). Keep: security logs at least 12 months, breach report to the Board within 72 hours, assessment of CERT-In 6-hour reporting. Record that a lawyer must confirm all dates and duties (not legal advice).

## Consequences
- No functional change. Reports and retention jobs are not tied to this date.
- Recheck the date and the Rules each phase (plan 14.1).
- Approved 22 December 2026: plan 8.2 is updated to 13 May 2027 and this ADR is Accepted.
