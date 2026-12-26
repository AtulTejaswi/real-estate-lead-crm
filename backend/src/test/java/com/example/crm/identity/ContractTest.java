package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.fail;

import com.atlassian.oai.validator.OpenApiInteractionValidator;
import com.atlassian.oai.validator.model.Request;
import com.atlassian.oai.validator.model.SimpleResponse;
import com.atlassian.oai.validator.report.ValidationReport;
import com.example.crm.shared.security.JwtService;
import java.io.ByteArrayOutputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/**
 * Phase 2 S7 contract validation gate. Real HTTP responses from every implemented route are
 * validated against contracts/openapi.yaml with the Atlassian OpenAPI request/response validator.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class ContractTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final String NEW_PASSWORD = "another long unique passphrase 77";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111131");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777791");
    private static final UUID EMPTY_TEAM = UUID.fromString("77777777-7777-7777-8777-777777777792");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222401");
    private static final UUID MANAGER_ID = UUID.fromString("22222222-2222-7222-8222-222222222402");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222403");
    private static final UUID PATCH_TARGET = UUID.fromString("22222222-2222-7222-8222-222222222404");
    private static final UUID ACTIVATE_TARGET = UUID.fromString("22222222-2222-7222-8222-222222222405");
    private static final UUID DEACTIVATE_TARGET = UUID.fromString("22222222-2222-7222-8222-222222222406");
    private static final UUID RESET_TARGET = UUID.fromString("22222222-2222-7222-8222-222222222407");
    private static final UUID LEAD_SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333361");
    private static final UUID STAGE_NEW_ID = UUID.fromString("44444444-4444-7444-8444-444444444461");
    private static final UUID STAGE_WON_ID = UUID.fromString("44444444-4444-7444-8444-444444444462");

    @Container
    static PostgreSQLContainer<?> postgres =
            new PostgreSQLContainer<>(DockerImageName.parse("postgres:18")).withInitScript("db/test-roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "crm_app");
        registry.add("spring.datasource.password", () -> "crm_app_test");
        registry.add("spring.flyway.user", () -> "crm_owner");
        registry.add("spring.flyway.password", () -> OWNER_PASSWORD);
        registry.add("crm.files.scanner", () -> "stub");
        registry.add("crm.files.storage-dir", () -> System.getProperty("java.io.tmpdir") + "/crm-contract-files");
    }

    @LocalServerPort
    int port;

    @Autowired
    JwtService jwtService;

    @Autowired
    PasswordHasher passwordHasher;

    private final HttpClient http = HttpClient.newHttpClient();

    @BeforeEach
    void seed() {
        String hash = passwordHasher.hash(GOOD_PASSWORD);
        ownerExecute("TRUNCATE TABLE audit_event, auth_throttle, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
        ownerExecute("INSERT INTO organization (id, name, slug) VALUES ('%s', 'Acme Realty', 'acme-realty')"
                .formatted(ORG_ID));
        ownerExecute("""
                INSERT INTO team (id, organization_id, name) VALUES
                    ('%s', '%s', 'Team A'),
                    ('%s', '%s', 'Empty Team')
                """.formatted(TEAM_A, ORG_ID, EMPTY_TEAM, ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id) VALUES
                    ('%s', '%s', 'admin@acme-realty.com', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'manager@acme-realty.com', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent@acme-realty.com', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'patch@acme-realty.com', 'Patch Target', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'activate@acme-realty.com', 'Activate Target', '%s', 'DEACTIVATED', '%s'),
                    ('%s', '%s', 'deactivate@acme-realty.com', 'Deactivate Target', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'reset@acme-realty.com', 'Reset Target', '%s', 'ACTIVE', '%s')
                """.formatted(
                        ADMIN_ID,
                        ORG_ID,
                        hash,
                        MANAGER_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        AGENT_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        PATCH_TARGET,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        ACTIVATE_TARGET,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        DEACTIVATE_TARGET,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        RESET_TARGET,
                        ORG_ID,
                        hash,
                        TEAM_A));
        ownerExecute("""
                INSERT INTO lead_source (id, organization_id, name, active) VALUES
                    ('%s', '%s', 'Website', true)
                """.formatted(LEAD_SOURCE_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO pipeline_stage (id, organization_id, name, category, position, active) VALUES
                    ('%s', '%s', 'New', 'OPEN', 0, true),
                    ('%s', '%s', 'Converted', 'WON', 1, true)
                """.formatted(STAGE_NEW_ID, ORG_ID, STAGE_WON_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(
                        ORG_ID, ADMIN_ID,
                        ORG_ID, MANAGER_ID,
                        ORG_ID, AGENT_ID,
                        ORG_ID, PATCH_TARGET,
                        ORG_ID, ACTIVATE_TARGET,
                        ORG_ID, DEACTIVATE_TARGET,
                        ORG_ID, RESET_TARGET));
    }

    @Test
    void implementedRouteResponsesValidateAgainstOpenApi() throws Exception {
        OpenApiInteractionValidator validator =
                OpenApiInteractionValidator.createFor(specPath()).build();
        String admin = jwtService.generateAccessToken(ADMIN_ID, ORG_ID, "ADMIN", 0, UUID.randomUUID());
        String manager = jwtService.generateAccessToken(MANAGER_ID, ORG_ID, "MANAGER", 0, UUID.randomUUID());

        // Public auth routes.
        HttpResponse<String> login = call(
                "POST",
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"agent@acme-realty.com\",\"password\":\""
                        + GOOD_PASSWORD + "\"}",
                null,
                null,
                null);
        assertValid(validator, "/auth/login", "POST", login, 200);
        String refreshToken = extractField(login.body(), "refreshToken");
        assertThat(refreshToken).isNotBlank();

        HttpResponse<String> loginBad = call(
                "POST",
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"ghost@acme-realty.com\",\"password\":\"wrong password\"}",
                null,
                null,
                null);
        assertValid(validator, "/auth/login", "POST", loginBad, 401);

        HttpResponse<String> verifyMfa =
                call("POST", "/api/v1/auth/mfa/verify", "{\"mfaToken\":\"\"}", null, null, null);
        assertValid(validator, "/auth/mfa/verify", "POST", verifyMfa, 400);

        HttpResponse<String> refreshCsrf = call(
                "POST",
                "/api/v1/auth/refresh",
                "{\"refreshToken\":\"" + refreshToken + "\"}",
                null,
                null,
                null,
                Map.of("X-Client-Type", "web"));
        assertValid(validator, "/auth/refresh", "POST", refreshCsrf, 401);
        assertThat(refreshCsrf.body()).contains("\"code\":\"CSRF_INVALID\"");

        HttpResponse<String> refresh =
                call("POST", "/api/v1/auth/refresh", "{\"refreshToken\":\"" + refreshToken + "\"}", null, null, null);
        assertValid(validator, "/auth/refresh", "POST", refresh, 200);

        String rotatedRefresh = extractField(refresh.body(), "refreshToken");
        assertThat(rotatedRefresh).isNotBlank();
        HttpResponse<String> logoutCsrf = call(
                "POST",
                "/api/v1/auth/logout",
                "{\"refreshToken\":\"" + rotatedRefresh + "\"}",
                null,
                null,
                null,
                Map.of("X-Client-Type", "web"));
        assertValid(validator, "/auth/logout", "POST", logoutCsrf, 401);
        assertThat(logoutCsrf.body()).contains("\"code\":\"CSRF_INVALID\"");

        HttpResponse<String> logout =
                call("POST", "/api/v1/auth/logout", "{\"refreshToken\":\"" + rotatedRefresh + "\"}", null, null, null);
        assertValid(validator, "/auth/logout", "POST", logout, 204);

        HttpResponse<String> logoutAll = call("POST", "/api/v1/auth/logout-all", "{}", null, null, null);
        assertValid(validator, "/auth/logout-all", "POST", logoutAll, 204);

        HttpResponse<String> forgot = call(
                "POST",
                "/api/v1/auth/password/forgot",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"ghost@acme-realty.com\"}",
                null,
                null,
                null);
        assertValid(validator, "/auth/password/forgot", "POST", forgot, 202);

        HttpResponse<String> reset = call(
                "POST",
                "/api/v1/auth/password/reset",
                "{\"token\":\"invalid-token\",\"newPassword\":\"" + NEW_PASSWORD + "\"}",
                null,
                null,
                null);
        assertValid(validator, "/auth/password/reset", "POST", reset, 400);

        HttpResponse<String> accept = call(
                "POST",
                "/api/v1/auth/invitations/accept",
                "{\"token\":\"invalid-token\",\"newPassword\":\"" + NEW_PASSWORD + "\"}",
                null,
                null,
                null);
        assertValid(validator, "/auth/invitations/accept", "POST", accept, 400);

        // Session routes.
        HttpResponse<String> me = call("GET", "/api/v1/me", null, admin, null, null);
        assertValid(validator, "/me", "GET", me, 200);

        HttpResponse<String> meUnauthenticated = call("GET", "/api/v1/me", null, null, null, null);
        assertValid(validator, "/me", "GET", meUnauthenticated, 401);

        HttpResponse<String> changePassword = call(
                "POST",
                "/api/v1/me/password",
                "{\"currentPassword\":\"wrong password\",\"newPassword\":\"" + NEW_PASSWORD + "\"}",
                admin,
                null,
                null);
        assertValid(validator, "/me/password", "POST", changePassword, 400);

        HttpResponse<String> enrol = call(
                "POST",
                "/api/v1/me/mfa",
                "{\"action\":\"begin\",\"currentPassword\":\"wrong password\"}",
                admin,
                null,
                null);
        assertValid(validator, "/me/mfa", "POST", enrol, 400);

        HttpResponse<String> resetLink =
                call("POST", "/api/v1/users/" + RESET_TARGET + "/reset-link", null, admin, null, null);
        assertValid(validator, "/users/{id}/reset-link", "POST", resetLink, 200);

        // User routes.
        HttpResponse<String> users = call("GET", "/api/v1/users?size=100", null, admin, null, null);
        assertValid(validator, "/users", "GET", users, 200);

        HttpResponse<String> invite = call(
                "POST",
                "/api/v1/users",
                "{\"email\":\"contract-invite@acme-realty.com\",\"name\":\"Contract Invite\",\"role\":\"AGENT\",\"teamId\":\""
                        + TEAM_A + "\"}",
                admin,
                null,
                "contract-idempotency-key-0001");
        assertValid(validator, "/users", "POST", invite, 201);

        HttpResponse<String> duplicateInvite = call(
                "POST",
                "/api/v1/users",
                "{\"email\":\"contract-invite@acme-realty.com\",\"name\":\"Contract Invite\",\"role\":\"AGENT\",\"teamId\":\""
                        + TEAM_A + "\"}",
                admin,
                null,
                "contract-idempotency-key-0002");
        assertValid(validator, "/users", "POST", duplicateInvite, 409);

        HttpResponse<String> user = call("GET", "/api/v1/users/" + PATCH_TARGET, null, admin, null, null);
        assertValid(validator, "/users/{id}", "GET", user, 200);

        HttpResponse<String> missingUser = call("GET", "/api/v1/users/" + UUID.randomUUID(), null, admin, null, null);
        assertValid(validator, "/users/{id}", "GET", missingUser, 404);

        HttpResponse<String> patch =
                call("PATCH", "/api/v1/users/" + PATCH_TARGET, "{\"name\":\"Contract Patched\"}", admin, "\"0\"", null);
        assertValid(validator, "/users/{id}", "PATCH", patch, 200);

        HttpResponse<String> stalePatch =
                call("PATCH", "/api/v1/users/" + PATCH_TARGET, "{\"name\":\"Stale Patch\"}", admin, "\"999\"", null);
        assertValid(validator, "/users/{id}", "PATCH", stalePatch, 412);

        HttpResponse<String> activate =
                call("POST", "/api/v1/users/" + ACTIVATE_TARGET + "/activate", null, admin, "\"0\"", null);
        assertValid(validator, "/users/{id}/activate", "POST", activate, 200);

        HttpResponse<String> deactivate = call(
                "POST",
                "/api/v1/users/" + DEACTIVATE_TARGET + "/deactivate",
                "{\"reassignToUserId\":null}",
                admin,
                "\"0\"",
                null);
        assertValid(validator, "/users/{id}/deactivate", "POST", deactivate, 200);

        // Team routes.
        HttpResponse<String> teams = call("GET", "/api/v1/teams", null, admin, null, null);
        assertValid(validator, "/teams", "GET", teams, 200);

        HttpResponse<String> createTeam =
                call("POST", "/api/v1/teams", "{\"name\":\"Contract Team\"}", admin, null, null);
        assertValid(validator, "/teams", "POST", createTeam, 201);

        HttpResponse<String> duplicateTeam = call("POST", "/api/v1/teams", "{\"name\":\"Team A\"}", admin, null, null);
        assertValid(validator, "/teams", "POST", duplicateTeam, 409);

        HttpResponse<String> renameTeam =
                call("PATCH", "/api/v1/teams/" + TEAM_A, "{\"name\":\"Team A Renamed\"}", admin, null, null);
        assertValid(validator, "/teams/{id}", "PATCH", renameTeam, 200);

        HttpResponse<String> deleteTeam = call("DELETE", "/api/v1/teams/" + EMPTY_TEAM, null, admin, null, null);
        assertValid(validator, "/teams/{id}", "DELETE", deleteTeam, 204);

        // Configuration lists and lead routes.
        HttpResponse<String> sources = call("GET", "/api/v1/sources", null, admin, null, null);
        assertValid(validator, "/sources", "GET", sources, 200);
        HttpResponse<String> createSource =
                call("POST", "/api/v1/sources", "{\"name\":\"Contract Source\"}", admin, null, null);
        assertValid(validator, "/sources", "POST", createSource, 201);
        String contractSourceId = extractField(createSource.body(), "id");
        HttpResponse<String> renameSource = call(
                "PATCH",
                "/api/v1/sources/" + contractSourceId,
                "{\"name\":\"Contract Source Renamed\"}",
                admin,
                null,
                null);
        assertValid(validator, "/sources/{id}", "PATCH", renameSource, 200);
        HttpResponse<String> deleteSource =
                call("DELETE", "/api/v1/sources/" + contractSourceId, null, admin, null, null);
        assertValid(validator, "/sources/{id}", "DELETE", deleteSource, 204);

        HttpResponse<String> stages = call("GET", "/api/v1/stages", null, admin, null, null);
        assertValid(validator, "/stages", "GET", stages, 200);
        HttpResponse<String> createStage = call(
                "POST", "/api/v1/stages", "{\"name\":\"Contract Stage\",\"category\":\"OPEN\"}", admin, null, null);
        assertValid(validator, "/stages", "POST", createStage, 201);
        String contractStageId = extractField(createStage.body(), "id");
        HttpResponse<String> renameStage = call(
                "PATCH",
                "/api/v1/stages/" + contractStageId,
                "{\"name\":\"Contract Stage Renamed\"}",
                admin,
                null,
                null);
        assertValid(validator, "/stages/{id}", "PATCH", renameStage, 200);
        HttpResponse<String> deleteStage = call("DELETE", "/api/v1/stages/" + contractStageId, null, admin, null, null);
        assertValid(validator, "/stages/{id}", "DELETE", deleteStage, 204);
        HttpResponse<String> reorderStages = call(
                "PUT",
                "/api/v1/stages/order",
                "{\"stageIds\":[\"" + STAGE_NEW_ID + "\",\"" + STAGE_WON_ID + "\"]}",
                admin,
                null,
                null);
        assertValid(validator, "/stages/order", "PUT", reorderStages, 200);

        HttpResponse<String> lostReasons = call("GET", "/api/v1/lost-reasons", null, admin, null, null);
        assertValid(validator, "/lost-reasons", "GET", lostReasons, 200);
        HttpResponse<String> createLostReason =
                call("POST", "/api/v1/lost-reasons", "{\"name\":\"Contract Reason\"}", admin, null, null);
        assertValid(validator, "/lost-reasons", "POST", createLostReason, 201);
        String contractReasonId = extractField(createLostReason.body(), "id");
        HttpResponse<String> renameLostReason = call(
                "PATCH",
                "/api/v1/lost-reasons/" + contractReasonId,
                "{\"name\":\"Contract Reason Renamed\"}",
                admin,
                null,
                null);
        assertValid(validator, "/lost-reasons/{id}", "PATCH", renameLostReason, 200);
        HttpResponse<String> deleteLostReason =
                call("DELETE", "/api/v1/lost-reasons/" + contractReasonId, null, admin, null, null);
        assertValid(validator, "/lost-reasons/{id}", "DELETE", deleteLostReason, 204);

        HttpResponse<String> tags = call("GET", "/api/v1/tags", null, admin, null, null);
        assertValid(validator, "/tags", "GET", tags, 200);
        HttpResponse<String> createTag = call("POST", "/api/v1/tags", "{\"name\":\"Contract Tag\"}", admin, null, null);
        assertValid(validator, "/tags", "POST", createTag, 201);
        String contractTagId = extractField(createTag.body(), "id");
        HttpResponse<String> deleteTag = call("DELETE", "/api/v1/tags/" + contractTagId, null, admin, null, null);
        assertValid(validator, "/tags/{id}", "DELETE", deleteTag, 204);

        HttpResponse<String> propertyTypes = call("GET", "/api/v1/property-types", null, admin, null, null);
        assertValid(validator, "/property-types", "GET", propertyTypes, 200);
        HttpResponse<String> createPropertyType =
                call("POST", "/api/v1/property-types", "{\"name\":\"Contract Type\"}", admin, null, null);
        assertValid(validator, "/property-types", "POST", createPropertyType, 201);
        String contractTypeId = extractField(createPropertyType.body(), "id");
        HttpResponse<String> deletePropertyType =
                call("DELETE", "/api/v1/property-types/" + contractTypeId, null, admin, null, null);
        assertValid(validator, "/property-types/{id}", "DELETE", deletePropertyType, 204);

        HttpResponse<String> createLead = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Contract Lead\",\"phone\":\"9876500000\",\"sourceId\":\"" + LEAD_SOURCE_ID + "\"}",
                admin,
                null,
                "contract-idempotency-key-lead-0001");
        assertValid(validator, "/leads", "POST", createLead, 201);
        String leadId = extractField(createLead.body(), "id");
        HttpResponse<String> leadList = call("GET", "/api/v1/leads", null, admin, null, null);
        assertValid(validator, "/leads", "GET", leadList, 200);
        HttpResponse<String> getLead = call("GET", "/api/v1/leads/" + leadId, null, admin, null, null);
        assertValid(validator, "/leads/{id}", "GET", getLead, 200);
        HttpResponse<String> missingLead = call("GET", "/api/v1/leads/" + UUID.randomUUID(), null, admin, null, null);
        assertValid(validator, "/leads/{id}", "GET", missingLead, 404);
        HttpResponse<String> duplicateCheck =
                call("POST", "/api/v1/leads/duplicate-check", "{\"phone\":\"9876500000\"}", admin, null, null);
        assertValid(validator, "/leads/duplicate-check", "POST", duplicateCheck, 200);
        HttpResponse<String> patchLead =
                call("PATCH", "/api/v1/leads/" + leadId, "{\"name\":\"Contract Lead Patched\"}", admin, "\"0\"", null);
        assertValid(validator, "/leads/{id}", "PATCH", patchLead, 200);
        HttpResponse<String> assignLead = call(
                "POST",
                "/api/v1/leads/" + leadId + "/assign",
                "{\"assigneeId\":\"" + AGENT_ID + "\"}",
                admin,
                "\"1\"",
                null);
        assertValid(validator, "/leads/{id}/assign", "POST", assignLead, 200);
        HttpResponse<String> changeStage = call(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_WON_ID + "\"}",
                admin,
                "\"2\"",
                null);
        assertValid(validator, "/leads/{id}/stage", "POST", changeStage, 200);
        HttpResponse<String> addNote =
                call("POST", "/api/v1/leads/" + leadId + "/notes", "{\"text\":\"Contract note\"}", admin, null, null);
        assertValid(validator, "/leads/{id}/notes", "POST", addNote, 201);
        HttpResponse<String> logContact = call(
                "POST",
                "/api/v1/leads/" + leadId + "/contacts",
                "{\"channel\":\"CALL\",\"outcome\":\"Connected\"}",
                admin,
                null,
                null);
        assertValid(validator, "/leads/{id}/contacts", "POST", logContact, 201);
        HttpResponse<String> activities =
                call("GET", "/api/v1/leads/" + leadId + "/activities?limit=2", null, admin, null, null);
        assertValid(validator, "/leads/{id}/activities", "GET", activities, 200);
        HttpResponse<String> archiveLead =
                call("POST", "/api/v1/leads/" + leadId + "/archive", null, admin, "\"3\"", null);
        assertValid(validator, "/leads/{id}/archive", "POST", archiveLead, 200);
        HttpResponse<String> restoreLead =
                call("POST", "/api/v1/leads/" + leadId + "/restore", null, admin, "\"4\"", null);
        assertValid(validator, "/leads/{id}/restore", "POST", restoreLead, 200);
        HttpResponse<String> deleteLead = call("DELETE", "/api/v1/leads/" + leadId, null, admin, "\"5\"", null);
        assertValid(validator, "/leads/{id}", "DELETE", deleteLead, 204);

        // Follow-ups, site visits and notifications (Phase 5).
        HttpResponse<String> contractLead = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Visit Lead\",\"phone\":\"9876511111\",\"sourceId\":\"" + LEAD_SOURCE_ID + "\"}",
                admin,
                null,
                "contract-idempotency-key-lead-0002");
        assertValid(validator, "/leads", "POST", contractLead, 201);
        String followLeadId = extractField(contractLead.body(), "id");
        HttpResponse<String> createFollowUp = call(
                "POST",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + followLeadId + "\",\"type\":\"CALL\",\"dueAt\":\"2099-01-01T10:00:00Z\","
                        + "\"assigneeId\":\"" + AGENT_ID + "\"}",
                admin,
                null,
                "contract-idempotency-key-followup-0001");
        assertValid(validator, "/follow-ups", "POST", createFollowUp, 201);
        String followUpId = extractField(createFollowUp.body(), "id");
        HttpResponse<String> listFollowUps = call("GET", "/api/v1/follow-ups?view=all", null, admin, null, null);
        assertValid(validator, "/follow-ups", "GET", listFollowUps, 200);
        HttpResponse<String> getFollowUp = call("GET", "/api/v1/follow-ups/" + followUpId, null, admin, null, null);
        assertValid(validator, "/follow-ups/{id}", "GET", getFollowUp, 200);
        HttpResponse<String> patchFollowUp = call(
                "PATCH", "/api/v1/follow-ups/" + followUpId, "{\"notes\":\"Contract notes\"}", admin, "\"0\"", null);
        assertValid(validator, "/follow-ups/{id}", "PATCH", patchFollowUp, 200);
        HttpResponse<String> rescheduleFollowUp = call(
                "POST",
                "/api/v1/follow-ups/" + followUpId + "/reschedule",
                "{\"dueAt\":\"2099-01-02T10:00:00Z\",\"reason\":\"Client asked\"}",
                admin,
                "\"1\"",
                null);
        assertValid(validator, "/follow-ups/{id}/reschedule", "POST", rescheduleFollowUp, 200);
        HttpResponse<String> completeFollowUp = call(
                "POST",
                "/api/v1/follow-ups/" + followUpId + "/complete",
                "{\"outcome\":\"Connected\",\"scheduleNext\":{\"type\":\"CALL\",\"dueAt\":\"2099-01-03T10:00:00Z\"}}",
                admin,
                "\"2\"",
                null);
        assertValid(validator, "/follow-ups/{id}/complete", "POST", completeFollowUp, 200);
        HttpResponse<String> secondFollowUp = call(
                "POST",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + followLeadId + "\",\"type\":\"EMAIL\",\"dueAt\":\"2099-01-04T10:00:00Z\"}",
                admin,
                null,
                "contract-idempotency-key-followup-0002");
        assertValid(validator, "/follow-ups", "POST", secondFollowUp, 201);
        String secondFollowUpId = extractField(secondFollowUp.body(), "id");
        HttpResponse<String> cancelFollowUp = call(
                "POST",
                "/api/v1/follow-ups/" + secondFollowUpId + "/cancel",
                "{\"reason\":\"Not needed\"}",
                admin,
                "\"0\"",
                null);
        assertValid(validator, "/follow-ups/{id}/cancel", "POST", cancelFollowUp, 200);
        HttpResponse<String> overdueFollowUp = call(
                "POST",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + followLeadId + "\",\"type\":\"CALL\",\"dueAt\":\"2020-01-01T10:00:00Z\","
                        + "\"confirmPastDue\":true,\"assigneeId\":\"" + ADMIN_ID + "\"}",
                admin,
                null,
                "contract-idempotency-key-followup-0003");
        assertValid(validator, "/follow-ups", "POST", overdueFollowUp, 201);

        HttpResponse<String> createVisit = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + followLeadId + "\",\"agentId\":\"" + AGENT_ID
                        + "\",\"scheduledAt\":\"2099-02-01T10:00:00Z\",\"location\":\"Pune site\"}",
                admin,
                null,
                "contract-idempotency-key-visit-0001");
        assertValid(validator, "/site-visits", "POST", createVisit, 201);
        String visitId = extractField(createVisit.body(), "id");
        HttpResponse<String> listVisits = call("GET", "/api/v1/site-visits", null, admin, null, null);
        assertValid(validator, "/site-visits", "GET", listVisits, 200);
        HttpResponse<String> getVisit = call("GET", "/api/v1/site-visits/" + visitId, null, admin, null, null);
        assertValid(validator, "/site-visits/{id}", "GET", getVisit, 200);
        HttpResponse<String> patchVisit =
                call("PATCH", "/api/v1/site-visits/" + visitId, "{\"location\":\"Pune site 2\"}", admin, "\"0\"", null);
        assertValid(validator, "/site-visits/{id}", "PATCH", patchVisit, 200);
        HttpResponse<String> visitOutcome = call(
                "POST",
                "/api/v1/site-visits/" + visitId + "/outcome",
                "{\"outcome\":\"COMPLETED\",\"feedback\":\"Liked it\"}",
                admin,
                "\"1\"",
                null);
        assertValid(validator, "/site-visits/{id}/outcome", "POST", visitOutcome, 200);

        HttpResponse<String> notifications = call("GET", "/api/v1/notifications", null, admin, null, null);
        assertValid(validator, "/notifications", "GET", notifications, 200);
        String notificationId = extractField(notifications.body(), "id");
        assertThat(notificationId).isNotBlank();
        HttpResponse<String> markRead =
                call("POST", "/api/v1/notifications/" + notificationId + "/read", null, admin, null, null);
        assertValid(validator, "/notifications/{id}/read", "POST", markRead, 204);
        HttpResponse<String> missingNotification =
                call("POST", "/api/v1/notifications/" + UUID.randomUUID() + "/read", null, admin, null, null);
        assertValid(validator, "/notifications/{id}/read", "POST", missingNotification, 404);

        // Properties and attachments (Phase 6).
        HttpResponse<String> createProperty = call(
                "POST",
                "/api/v1/properties",
                "{\"name\":\"Contract Towers\",\"location\":\"Pune\",\"priceMin\":1000000,"
                        + "\"priceMax\":2000000,\"currency\":\"INR\",\"status\":\"READY\"}",
                admin,
                null,
                null);
        assertValid(validator, "/properties", "POST", createProperty, 201);
        String propertyId = extractField(createProperty.body(), "id");
        HttpResponse<String> listProperties = call("GET", "/api/v1/properties?q=Contract", null, admin, null, null);
        assertValid(validator, "/properties", "GET", listProperties, 200);
        HttpResponse<String> getProperty = call("GET", "/api/v1/properties/" + propertyId, null, admin, null, null);
        assertValid(validator, "/properties/{id}", "GET", getProperty, 200);
        HttpResponse<String> missingProperty =
                call("GET", "/api/v1/properties/" + UUID.randomUUID(), null, admin, null, null);
        assertValid(validator, "/properties/{id}", "GET", missingProperty, 404);
        HttpResponse<String> patchProperty = call(
                "PATCH",
                "/api/v1/properties/" + propertyId,
                "{\"status\":\"SOLD_OUT\",\"notes\":\"Contract note\"}",
                admin,
                "\"0\"",
                null);
        assertValid(validator, "/properties/{id}", "PATCH", patchProperty, 200);
        HttpResponse<String> linkProperties = call(
                "PUT",
                "/api/v1/leads/" + followLeadId + "/properties",
                "{\"propertyIds\":[\"" + propertyId + "\"]}",
                admin,
                null,
                null);
        assertValid(validator, "/leads/{id}/properties", "PUT", linkProperties, 200);
        HttpResponse<String> createdVisit = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + followLeadId + "\",\"agentId\":\"" + AGENT_ID
                        + "\",\"propertyId\":\"" + propertyId
                        + "\",\"scheduledAt\":\"2099-02-05T10:00:00Z\",\"location\":\"Contract site\"}",
                admin,
                null,
                "contract-idempotency-key-visit-0002");
        assertValid(validator, "/site-visits", "POST", createdVisit, 201);
        HttpResponse<String> archiveProperty =
                call("DELETE", "/api/v1/properties/" + propertyId, null, admin, "\"1\"", null);
        assertValid(validator, "/properties/{id}", "DELETE", archiveProperty, 204);

        HttpResponse<String> upload = callMultipart(
                "/api/v1/attachments",
                followLeadId,
                "contract-brochure.pdf",
                "contract-idempotency-key-attachment-1",
                admin);
        assertValid(validator, "/attachments", "POST", upload, 201);
        String attachmentId = extractField(upload.body(), "id");
        HttpResponse<String> downloadUrl =
                call("GET", "/api/v1/attachments/" + attachmentId + "/download-url", null, admin, null, null);
        assertValid(validator, "/attachments/{id}/download-url", "GET", downloadUrl, 200);
        HttpResponse<String> deleteAttachment =
                call("DELETE", "/api/v1/attachments/" + attachmentId, null, admin, null, null);
        assertValid(validator, "/attachments/{id}", "DELETE", deleteAttachment, 204);
        HttpResponse<String> deletedDownloadUrl =
                call("GET", "/api/v1/attachments/" + attachmentId + "/download-url", null, admin, null, null);
        assertValid(validator, "/attachments/{id}/download-url", "GET", deletedDownloadUrl, 409);

        // Reports (Phase 8).
        HttpResponse<String> reportDashboard = call("GET", "/api/v1/reports/dashboard", null, admin, null, null);
        assertValid(validator, "/reports/dashboard", "GET", reportDashboard, 200);
        HttpResponse<String> reportBySource = call("GET", "/api/v1/reports/by-source", null, manager, null, null);
        assertValid(validator, "/reports/by-source", "GET", reportBySource, 200);
        HttpResponse<String> reportByStage = call("GET", "/api/v1/reports/by-stage", null, admin, null, null);
        assertValid(validator, "/reports/by-stage", "GET", reportByStage, 200);
        HttpResponse<String> reportTrend = call("GET", "/api/v1/reports/trend", null, admin, null, null);
        assertValid(validator, "/reports/trend", "GET", reportTrend, 200);
        HttpResponse<String> reportConversion = call("GET", "/api/v1/reports/conversion", null, admin, null, null);
        assertValid(validator, "/reports/conversion", "GET", reportConversion, 200);
        HttpResponse<String> reportAgents = call("GET", "/api/v1/reports/agents", null, admin, null, null);
        assertValid(validator, "/reports/agents", "GET", reportAgents, 200);
        // Login and refresh rotate the token version, so read the current version for the agent token.
        String agentToken =
                jwtService.generateAccessToken(AGENT_ID, ORG_ID, "AGENT", tokenVersion(AGENT_ID), UUID.randomUUID());
        HttpResponse<String> reportAgentsForbidden =
                call("GET", "/api/v1/reports/agents", null, agentToken, null, null);
        assertValid(validator, "/reports/agents", "GET", reportAgentsForbidden, 403);

        // Settings and public app config (Phase 9, SET-01..SET-08).
        HttpResponse<String> settings = call("GET", "/api/v1/settings", null, admin, null, null);
        assertValid(validator, "/settings", "GET", settings, 200);
        HttpResponse<String> settingsPatch = call(
                "PATCH",
                "/api/v1/settings",
                "{\"businessName\":\"Acme Realty Pvt\",\"currency\":\"INR\",\"retentionMonths\":24,"
                        + "\"roundRobinScope\":\"ORGANIZATION\",\"lostRequiresReason\":false,"
                        + "\"supportContact\":\"support@acme-realty.com\",\"helpText\":\"Getting started\"}",
                admin,
                "\"0\"",
                null);
        assertValid(validator, "/settings", "PATCH", settingsPatch, 200);
        HttpResponse<String> appConfig =
                call("GET", "/api/v1/app-config?platform=ANDROID&version=0.1.0", null, null, null, null);
        assertValid(validator, "/app-config", "GET", appConfig, 200);

        // Privacy requests and own account deletion (SET-05, STORE-01).
        HttpResponse<String> createPrivacy = call(
                "POST",
                "/api/v1/privacy-requests",
                "{\"type\":\"ACCESS\",\"subjectName\":\"Contract Subject\","
                        + "\"subjectEmail\":\"subject@example.com\",\"details\":\"Please share my data\"}",
                admin,
                null,
                null);
        assertValid(validator, "/privacy-requests", "POST", createPrivacy, 201);
        String privacyId = extractField(createPrivacy.body(), "id");
        HttpResponse<String> privacyList =
                call("GET", "/api/v1/privacy-requests?status=RECEIVED", null, admin, null, null);
        assertValid(validator, "/privacy-requests", "GET", privacyList, 200);
        HttpResponse<String> privacyGet = call("GET", "/api/v1/privacy-requests/" + privacyId, null, admin, null, null);
        assertValid(validator, "/privacy-requests/{id}", "GET", privacyGet, 200);
        HttpResponse<String> privacyPatch = call(
                "PATCH",
                "/api/v1/privacy-requests/" + privacyId,
                "{\"status\":\"IN_PROGRESS\",\"outcome\":\"Working on it\"}",
                admin,
                "\"0\"",
                null);
        assertValid(validator, "/privacy-requests/{id}", "PATCH", privacyPatch, 200);
        HttpResponse<String> privacyComplete = call(
                "PATCH",
                "/api/v1/privacy-requests/" + privacyId,
                "{\"status\":\"COMPLETED\",\"outcome\":\"Data shared\"}",
                admin,
                "\"1\"",
                null);
        assertValid(validator, "/privacy-requests/{id}", "PATCH", privacyComplete, 200);
        HttpResponse<String> deletionRequest =
                call("POST", "/api/v1/me/deletion-request", "{\"reason\":\"Leaving\"}", agentToken, null, null);
        assertValid(validator, "/me/deletion-request", "POST", deletionRequest, 202);
        HttpResponse<String> deletionAgain =
                call("POST", "/api/v1/me/deletion-request", "{\"reason\":\"Leaving\"}", agentToken, null, null);
        assertValid(validator, "/me/deletion-request", "POST", deletionAgain, 409);

        // Audit route and forbidden error shape.
        HttpResponse<String> audit = call("GET", "/api/v1/audit-events", null, admin, null, null);
        assertValid(validator, "/audit-events", "GET", audit, 200);

        HttpResponse<String> forbiddenAudit = call("GET", "/api/v1/audit-events", null, manager, null, null);
        assertValid(validator, "/audit-events", "GET", forbiddenAudit, 403);

        // Login lockout 429 response at the end because it locks this client IP for a short window.
        for (int i = 0; i < 5; i++) {
            call(
                    "POST",
                    "/api/v1/auth/login",
                    "{\"organizationSlug\":\"acme-realty\",\"email\":\"lockout@acme-realty.com\",\"password\":\"wrong password\"}",
                    null,
                    null,
                    null);
        }
        HttpResponse<String> locked = call(
                "POST",
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"lockout@acme-realty.com\",\"password\":\"wrong password\"}",
                null,
                null,
                null);
        assertValid(validator, "/auth/login", "POST", locked, 429);
    }

    private HttpResponse<String> call(
            String method, String path, String body, String bearer, String ifMatch, String idempotencyKey)
            throws Exception {
        return call(method, path, body, bearer, ifMatch, idempotencyKey, Map.of());
    }

    private HttpResponse<String> call(
            String method,
            String path,
            String body,
            String bearer,
            String ifMatch,
            String idempotencyKey,
            Map<String, String> extraHeaders)
            throws Exception {
        HttpRequest.BodyPublisher publisher =
                body == null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(body);
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path));
        if (body != null) {
            builder.header("Content-Type", "application/json");
        }
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        if (ifMatch != null) {
            builder.header("If-Match", ifMatch);
        }
        if (idempotencyKey != null) {
            builder.header("Idempotency-Key", idempotencyKey);
        }
        extraHeaders.forEach(builder::header);
        builder.method(method, publisher);
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> callMultipart(
            String path, String parentId, String fileName, String idempotencyKey, String bearer) throws Exception {
        String boundary = "----crmContractBoundary";
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        out.writeBytes(("--" + boundary + "\r\nContent-Disposition: form-data; name=\"parentType\"\r\n\r\nLEAD\r\n")
                .getBytes(java.nio.charset.StandardCharsets.UTF_8));
        out.writeBytes(
                ("--" + boundary + "\r\nContent-Disposition: form-data; name=\"parentId\"\r\n\r\n" + parentId + "\r\n")
                        .getBytes(java.nio.charset.StandardCharsets.UTF_8));
        out.writeBytes(("--" + boundary + "\r\nContent-Disposition: form-data; name=\"file\"; filename=\"" + fileName
                        + "\"\r\nContent-Type: application/pdf\r\n\r\n")
                .getBytes(java.nio.charset.StandardCharsets.UTF_8));
        out.writeBytes("%PDF-1.4 contract".getBytes(java.nio.charset.StandardCharsets.UTF_8));
        out.writeBytes(("\r\n--" + boundary + "--\r\n").getBytes(java.nio.charset.StandardCharsets.UTF_8));
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Content-Type", "multipart/form-data; boundary=" + boundary)
                .header("Authorization", "Bearer " + bearer)
                .header("Idempotency-Key", idempotencyKey)
                .POST(HttpRequest.BodyPublishers.ofByteArray(out.toByteArray()));
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private static void assertValid(
            OpenApiInteractionValidator validator,
            String specPath,
            String method,
            HttpResponse<String> response,
            int expectedStatus) {
        assertThat(response.statusCode())
                .as(method + " " + specPath + " status body=" + response.body())
                .isEqualTo(expectedStatus);
        SimpleResponse.Builder builder = SimpleResponse.Builder.status(response.statusCode());
        String contentType = response.headers().firstValue("Content-Type").orElse("");
        if (!contentType.isEmpty()) {
            builder.withContentType(contentType);
        }
        String etag = response.headers().firstValue("ETag").orElse("");
        if (!etag.isEmpty()) {
            builder.withHeader("ETag", etag);
        }
        String retryAfter = response.headers().firstValue("Retry-After").orElse("");
        if (!retryAfter.isEmpty()) {
            builder.withHeader("Retry-After", retryAfter);
        }
        if (!response.body().isEmpty()) {
            builder.withBody(response.body());
        }
        ValidationReport report = validator.validateResponse(specPath, Request.Method.valueOf(method), builder.build());
        if (report.hasErrors()) {
            String messages = report.getMessages().stream()
                    .filter(message -> message.getLevel() == ValidationReport.Level.ERROR)
                    .map(message -> message.getKey() + ": " + message.getMessage())
                    .collect(Collectors.joining("\n"));
            fail(method + " " + specPath + " response violates OpenAPI contract:\n" + messages + "\nstatus="
                    + response.statusCode() + "\nbody=" + response.body());
        }
    }

    private static String specPath() {
        Path path = Path.of("..", "contracts", "openapi.yaml");
        if (!Files.exists(path)) {
            path = Path.of("contracts", "openapi.yaml");
        }
        return path.toAbsolutePath().toString();
    }

    private static String extractField(String json, String field) {
        String search = "\"" + field + "\":\"";
        int start = json.indexOf(search);
        if (start < 0) {
            return "";
        }
        start += search.length();
        int end = json.indexOf("\"", start);
        return json.substring(start, end);
    }

    private void ownerExecute(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement()) {
            statement.execute(sql);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private int tokenVersion(UUID userId) {
        String sql = "SELECT token_version FROM user_account WHERE id = '" + userId + "'";
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement();
                java.sql.ResultSet rs = statement.executeQuery(sql)) {
            if (!rs.next()) {
                throw new IllegalStateException("User not found: " + userId);
            }
            return rs.getInt(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
