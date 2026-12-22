# 0001 Modular monolith and pinned stack

Status: Accepted (recorded from plan v1.0; no change)
Date: 2026-12-22

## Context
The product is a commercial multi-tenant CRM with Flutter mobile, React web and a Spring Boot API on PostgreSQL. Scale target: up to 100 users and 200,000 leads per business (A4). One owner operates it and must be able to move it between hosting providers.

## Decision
- Modular monolith with modules `identity`, `tenant`, `lead`, `pipeline`, `task`, `visit`, `property`, `report`, `audit`, `file`, `notification`, `shared` (plan 2, 11).
- Stack from plan 2.1: Java 25 LTS, Spring Boot 4.2.x, Spring Data JPA, PostgreSQL 18, Flyway Community (Hibernate `validate` only), OpenAPI 3.1 via springdoc, React 19 + TypeScript + Vite 8 on Node 26 LTS, Flutter 3.50.x / Dart 3.14, Nginx, Docker Compose, GitHub Actions.
- Licence rule: MIT, Apache 2.0, BSD, ISC, PostgreSQL allowed; LGPL/MPL/EPL case by case; no AGPL or unclear licences; CI enforced (plan 2.2).

## Verified at Phase 0 (22 Dec 2026)
- Spring Boot 4.2.1 released 18 Dec 2026 (current 4.2 line).
- Vite 8.4.5 released 21 Dec 2026; Node 26.15.1 LTS (active LTS, EOL Apr 2029); React 19.3.1.
- Flutter 3.50.3 (10 Dec 2026); Dart 3.14.3 (8 Dec 2026).
- TypeScript 7.1.2 exists; plan rule stands: use TypeScript 7 only if ESLint, Vite and type tooling support it, else pin 6.x. Decide and pin exact versions in Phase 1.
- Java 25 LTS and PostgreSQL 18 are unchanged plan choices (no conflicting information found).
- SeaweedFS open-source edition is Apache 2.0 (confirmed). MinIO repository is marked no longer maintained and is AGPL-3.0 (confirmed).
- ClamAV is GPLv2; it runs as a separate service. Legal review is required before distributing containers to customers (recorded as a risk, not a blocker for Phase 1 development).

## Consequences
- Positive: simple deployment, one database, clear module boundaries enforced by Spring Modulith/ArchUnit.
- Negative: reports need careful SQL (jOOQ open-source or native queries per plan).
- Follow-up: Phase 1 pins exact versions in build files and records a dependency register (purpose, licence, maintenance status) as required by the agent rules.
