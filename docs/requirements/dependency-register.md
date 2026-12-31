# Dependency register

Plan rule (section 2.2): every dependency is listed with its purpose, licence and maintenance status. No AGPL, no unclear licence. LGPL, MPL and EPL are reviewed case by case. Versions were verified on the package registries on 22 December 2026; Phase 2 additions were checked on 23 December 2026.

Allowed default licences: MIT, Apache-2.0, BSD, ISC, PostgreSQL. Review set: LGPL, MPL, EPL, CC-BY, Python-2.0. Forbidden: AGPL, GPL, SSPL, BUSL, Commons Clause, unclear.

"Active" means the upstream project is maintained and publishing releases. Exact versions are pinned (exact versions in `web/package.json`, `mobile/pubspec.yaml`, `backend/pom.xml`; lockfiles committed).

## 1. Backend (`backend/pom.xml`)

| Dependency | Version | Purpose | Licence (SPDX) | Maintenance | Notes |
|---|---|---|---|---|---|
| Spring Boot parent + starters: `webmvc`, `validation`, `actuator`, `data-jpa`, `flyway` | 4.2.1 | REST API, bean validation, health probes, ORM, migrations | Apache-2.0 | Active (current 4.2 line, released Dec 2026) | Parent manages versions |
| `spring-boot-starter-mail` (`spring-boot-mail`, `jakarta.mail-api`, `angus-mail`, `angus-activation`) | 4.2.1 / 2.1.5 / 2.0.5 / 2.0.3 | SMTP delivery for invitations and password resets | Apache-2.0; Jakarta Mail EPL-2.0 OR GPL-2.0-with-Classpath-Exception OR EDL-1.0; Angus Mail EDL-1.0/EPL-2.0 | Active | Review: unmodified EPL/EDL runtime libraries; EDL is BSD-3-Clause-like; added Dec 2026 |
| Flyway (`flyway-core` via starter, `flyway-database-postgresql`) | 12.11.0 | SQL schema migrations | Apache-2.0 | Active | Community edition features only |
| PostgreSQL JDBC driver | Boot BOM | Database access | BSD-2-Clause | Active | — |
| Hibernate ORM (transitive) | Boot BOM (7.4.x) | JPA implementation | LGPL-2.1-or-later | Active | Review: LGPL library, unmodified, dynamically linked |
| Spring Framework, Tomcat embed (transitive), Jackson (transitive) | Boot BOM | Web, JSON, servlet container | Apache-2.0 | Active | — |
| Logback (transitive) | Boot BOM | Logging; ECS JSON in production profile | EPL-1.0 OR LGPL-2.1 | Active | Review: dual EPL/LGPL |
| `spring-boot-starter-test`, `spring-boot-starter-webmvc-test` | 4.2.1 | JUnit 5, AssertJ, Mockito, MockMvc tests | Apache-2.0 (starter); JUnit Jupiter EPL-2.0; AssertJ Apache-2.0 / Mockito MIT | Active | Review: JUnit EPL-2.0 (test scope only) |
| `spring-boot-testcontainers`, `testcontainers-junit-jupiter`, `testcontainers-postgresql` | 2.0.5 (BOM) | Real PostgreSQL in tests | MIT | Active | Test scope only |
| ArchUnit `archunit-junit5` | 1.5.1 | Module boundary tests | Apache-2.0 | Active | Test scope only |
| Atlassian `openapi-request-validator-core` (formerly `swagger-request-validator-core`) | 3.0.0 | Validate real HTTP responses against `contracts/openapi.yaml` (`ContractTest`) | Apache-2.0 | Active | Test scope only; added in Phase 2 S7 |
| Error Prone `error_prone_core` | 2.54.0 | Compile-time bug checks, `-Werror` | Apache-2.0 | Active | Compiler plugin, build only |
| Spotless `spotless-maven-plugin` + Palantir Java Format | 3.12.0 | Format check in `verify` | Apache-2.0 | Active | Build only |
| Maven Wrapper (`backend/mvnw`, `mvnw.cmd`) | Maven 3.9.16 | Pinned build tool | Apache-2.0 | Active | Wrapper scripts Apache-2.0 |
| Spring Security `spring-security-crypto` | 7.2.1 (Boot BOM) | Argon2id password hashing (`Argon2PasswordEncoder`) | Apache-2.0 | Active | Phase 2 (S1); full Spring Security web starter comes in S2 |
| Bouncy Castle `bcprov-jdk18on` | 1.87 | Cryptographic provider required by Spring Security Argon2id | Bouncy Castle Licence (MIT-style) | Active (1.87 released Nov 2026) | Phase 2 (S1); version pinned in `backend/pom.xml` |
| SecLists common-password list (bundled data file `backend/src/main/resources/security/common-passwords.txt`) | `10k-most-common.txt`, commit `0aa4d39c6516e68840ed1c0a10a763d2710a7c1d` | AUTH-05 common-password blocklist | MIT | Active (pinned snapshot; source SHA-256 in the file header) | Data file, not a package; no runtime update |

## 2. Web (`web/package.json`)

Installed packages checked by `infra/scripts/check-licences.py` (including nested `node_modules`): 317 total, 313 allowed, 0 forbidden, 0 unknown, 4 review (all transitive build/test tooling, listed in section 6).

| Dependency | Version | Purpose | Licence | Maintenance |
|---|---|---|---|---|
| `react`, `react-dom` | 19.3.1 | UI library | MIT | Active |
| `react-router` | 8.5.5 | Client routing | MIT | Active |
| `@tanstack/react-query` | 5.108.9 | Server-state fetching and caching | MIT | Active |
| `vite` | 8.4.5 | Dev server and build | MIT | Active |
| `@vitejs/plugin-react` | 6.4.0 | React plugin for Vite | MIT | Active |
| `typescript` | 6.0.3 | Type checking and build | Apache-2.0 | Active; pinned to 6.0.3 because typescript-eslint 8.77 requires `<6.1.0` (TypeScript 7.1.2 exists but is not yet supported by that tooling) |
| `eslint`, `@eslint/js`, `typescript-eslint`, `eslint-plugin-react-hooks`, `globals` | 10.17.0 / 10.0.1 / 8.77.0 / 7.1.1 / 17.15.1 | Lint | MIT | Active |
| `prettier` | 3.10.3 | Formatting | MIT | Active |
| `vitest`, `jsdom` | 5.1.2 / 31.3.0 | Test runner and DOM environment | MIT | Active |
| `msw` | 3.0.13 | HTTP mocking in tests | MIT | Active |
| `@testing-library/react`, `/dom`, `/jest-dom`, `/user-event` | 16.3.3 / 10.4.2 / 8.0.0 / 14.6.15 | Component tests | MIT | Active |
| `@types/node`, `@types/react`, `@types/react-dom` | 26.6.12 / 19.3.4 / 19.3.0 | Type definitions | MIT | Active |
| `@hey-api/openapi-ts` | 0.99.0 | Generate `web/src/api/generated` from OpenAPI | MIT | Active; dev only |
| `@playwright/test` (and `playwright-core`) | 1.66.1 | Browser journeys 1 and 7 (`web/e2e`) | Apache-2.0 | Active; dev only; added in Phase 2 S7 |

## 3. Mobile (`mobile/pubspec.yaml`, `mobile/packages/crm_api/pubspec.yaml`)

| Dependency | Version | Purpose | Licence | Maintenance |
|---|---|---|---|---|
| Flutter SDK / Dart SDK | 3.50.4 / 3.14.4 | App framework | BSD-3-Clause | Active |
| `material_ui` (+ transitive `cupertino_ui`) | 1.14.0 (1.0.0) | Official Flutter Material UI library. `package:flutter/material.dart` is deprecated in Flutter 3.50; this app imports `package:material_ui/material_ui.dart` | BSD-3-Clause | Active |
| `flutter_riverpod` | 3.5.0 | State management and dependency injection | MIT | Active |
| `go_router` | 18.2.1 | Routing; stateful bottom navigation shell | BSD-3-Clause | Active |
| `dio` | 5.11.1 | HTTP client (used by the generated client) | MIT | Active |
| `built_value` (+ `built_collection`) | 8.13.1 (5.1.1) | Immutable models and serializers in the generated client | BSD-3-Clause | Active; transitive through `crm_api` (the app does not import it directly) |
| `one_of`, `one_of_serializer` | 1.5.0 | `oneOf` support in the generated client | BSD-3-Clause | Active |
| `flutter_lints` | 6.0.0 | Lint rules | BSD-3-Clause | Active |
| `built_value_generator`, `build_runner` | 8.13.0 / 2.16.2+1 | Code generation for the Dart client serializers | BSD-3-Clause | Active; dev only; `build_runner` pinned to 2.16.2+1 (2.17.x conflicts with built_value_generator 8.13.0) |
| `crm_api` (local package) | 0.1.0 | Generated Dart client from `contracts/openapi.yaml` | Internal code; generated with OpenAPI Generator templates (Apache-2.0) | Generated; do not edit by hand |

## 4. Tools, scanners and CI

| Tool | Version | Purpose | Licence | Maintenance |
|---|---|---|---|---|
| OpenAPI Generator (`dart-dio`) | 7.28.0 | Generate Dart client | Apache-2.0 | Active |
| gitleaks | 8.30.1 | Secret scan and planted-secret test | MIT | Active |
| OSV-Scanner | 2.8.1 | Known-vulnerability scan of lockfiles | Apache-2.0 | Active |
| Trivy | 0.77.0 | Filesystem vulnerability, secret, misconfig and licence scan; CycloneDX SBOM | Apache-2.0 | Active |
| Python (local tooling) | 3.12 | Token generator, OpenAPI validator, licence checker | PSF-2.0 | Active |
| GitHub Actions: `actions/checkout@v4`, `actions/setup-java@v4`, `actions/setup-node@v4`, `actions/setup-python@v5`, `actions/upload-artifact@v4`, `subosito/flutter-action@v2` | pinned major | CI | MIT | Active |

## 5. Container images and runtime services (`infra/compose/docker-compose.yml`, Dockerfiles)

| Image | Version | Purpose | Licence | Notes |
|---|---|---|---|---|
| `postgres` | 18 | Database | PostgreSQL Licence | Permissive |
| `chrislusf/seaweedfs` | 4.59 | S3-compatible object storage (Phase 6) | Apache-2.0 | ADR-0002; community edition |
| `clamav/clamav` | 1.5.5 | Virus scanning (Phase 6) | GPL-2.0 | **Review:** separate unmodified container service, not linked into the API or distributed code. Legal review before distributing the stack to customers (open item from Phase 0) |
| `nginxinc/nginx-unprivileged` | 1.30-alpine | Web edge, TLS terminator later | BSD-2-Clause | Non-root container |
| `eclipse-temurin` | 25-jre-noble | API runtime | GPL-2.0 with Classpath Exception | Standard OpenJDK build; not linked code |
| `maven` | 3.9.16-eclipse-temurin-25 | API build stage | Apache-2.0 | Build only |
| `node` | 26.15.1-alpine | Web build stage | MIT | Build only |

## 6. Licence gate and review list

- `infra/scripts/check-licences.py` checks every package in `web/node_modules`, including nested `node_modules`. It fails on forbidden (AGPL/GPL/SSPL/BUSL/Commons Clause/UNLICENSED) or unknown licences, and lists review items.
- CI also runs Trivy (vulnerabilities, secrets, misconfiguration, licence scan) and produces a CycloneDX SBOM artifact per run.
- Reviewed and accepted, backend: Hibernate ORM (LGPL-2.1, unmodified library), Logback (EPL-1.0/LGPL-2.1), JUnit (EPL-2.0, tests only).
- Reviewed and accepted, web transitive build/test tooling: `caniuse-lite` (CC-BY-4.0, browser data), `lightningcss` and `lightningcss-win32-x64-msvc` (MPL-2.0, CSS tool used by Vite), `argparse` (Python-2.0, permissive). These are not shipped in the built web assets as separate licensed code; keep them listed here and re-check after upgrades.
- Reviewed and accepted, service: ClamAV (GPL-2.0, separate container; lawyer review still open before customer distribution, Phase 0 risk).
- No AGPL dependency is used; MinIO is excluded (archived, AGPL).
- When D2 (product name) is confirmed, update package names and identifiers; no dependency change is needed for that.
