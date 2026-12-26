package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.crm.shared.security.JwtService;
import java.io.ByteArrayOutputStream;
import java.io.Reader;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import javax.crypto.spec.SecretKeySpec;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.servlet.mvc.method.RequestMappingInfo;
import org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;
import org.yaml.snakeyaml.Yaml;

/**
 * Phase 2 S7 authorisation matrix gate. Every implemented Spring route must have a matrix entry and
 * an OpenAPI operation. Each route is checked for Admin, Manager and Agent. Each protected route is
 * also checked for no token, malformed, expired, revoked, deactivated, suspended-tenant, MFA
 * challenge and MFA-restricted identities. Scoped access covers self, team, unassigned, no-team and
 * cross-tenant targets.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class AuthorizationMatrixTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final String OTHER_PASSWORD = "another long unique passphrase 77";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111111");
    private static final UUID OTHER_ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111112");
    private static final UUID SUSPENDED_ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111113");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777771");
    private static final UUID TEAM_B = UUID.fromString("77777777-7777-7777-8777-777777777772");
    private static final UUID EMPTY_TEAM = UUID.fromString("77777777-7777-7777-8777-777777777773");
    private static final UUID OTHER_TEAM = UUID.fromString("77777777-7777-7777-8777-777777777774");
    private static final UUID LEAD_SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333331");
    private static final UUID SOURCE_EMPTY_ID = UUID.fromString("33333333-3333-7333-8333-333333333332");
    private static final UUID STAGE_OPEN_ID = UUID.fromString("44444444-4444-7444-8444-444444444401");
    private static final UUID STAGE_EMPTY_ID = UUID.fromString("44444444-4444-7444-8444-444444444402");
    private static final UUID LOST_REASON_ID = UUID.fromString("55555555-5555-7555-8555-555555555501");
    private static final UUID TAG_ID = UUID.fromString("66666666-6666-7666-8666-666666666601");
    private static final UUID PROPERTY_TYPE_ID = UUID.fromString("88888888-8888-7888-8888-888888888801");

    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222201");
    private static final UUID MANAGER_A_ID = UUID.fromString("22222222-2222-7222-8222-222222222202");
    private static final UUID AGENT_A1_ID = UUID.fromString("22222222-2222-7222-8222-222222222203");
    private static final UUID AGENT_A2_ID = UUID.fromString("22222222-2222-7222-8222-222222222204");
    private static final UUID MANAGER_B_ID = UUID.fromString("22222222-2222-7222-8222-222222222205");
    private static final UUID AGENT_B_ID = UUID.fromString("22222222-2222-7222-8222-222222222206");
    private static final UUID PATCH_TARGET_ID = UUID.fromString("22222222-2222-7222-8222-222222222207");
    private static final UUID ACTIVATE_TARGET_ID = UUID.fromString("22222222-2222-7222-8222-222222222208");
    private static final UUID DEACTIVATE_TARGET_ID = UUID.fromString("22222222-2222-7222-8222-222222222209");
    private static final UUID RESET_TARGET_ID = UUID.fromString("22222222-2222-7222-8222-222222222210");
    private static final UUID DEACTIVATED_USER_ID = UUID.fromString("22222222-2222-7222-8222-222222222211");
    private static final UUID OTHER_ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222212");
    private static final UUID OTHER_TARGET_ID = UUID.fromString("22222222-2222-7222-8222-222222222213");
    private static final UUID SUSPENDED_ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222214");
    private static final UUID UNASSIGNED_AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222215");
    private static final UUID MANAGER_NO_TEAM_ID = UUID.fromString("22222222-2222-7222-8222-222222222216");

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
        registry.add("crm.files.storage-dir", () -> System.getProperty("java.io.tmpdir") + "/crm-matrix-files");
    }

    @LocalServerPort
    int port;

    @Autowired
    JwtService jwtService;

    @Autowired
    PasswordHasher passwordHasher;

    @Autowired
    @Qualifier("requestMappingHandlerMapping")
    RequestMappingHandlerMapping handlerMapping;

    @Value("${crm.auth.jwt-secret}")
    String jwtSecret;

    private final HttpClient http = HttpClient.newHttpClient();

    private record Req(String path, String body, String ifMatch, String idempotencyKey, int expected) {}

    private record RoleCase(String method, String template, Map<String, Req> byRole) {}

    private record PublicCase(String method, String template, Req req) {}

    @BeforeEach
    void seed() {
        String hash = passwordHasher.hash(GOOD_PASSWORD);
        ownerExecute("TRUNCATE TABLE audit_event, auth_throttle, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
        ownerExecute("""
                INSERT INTO organization (id, name, slug, status) VALUES
                    ('%s', 'Acme Realty', 'acme-realty', 'ACTIVE'),
                    ('%s', 'Other Realty', 'other-realty', 'ACTIVE'),
                    ('%s', 'Suspended Realty', 'suspended-realty', 'SUSPENDED')
                """.formatted(ORG_ID, OTHER_ORG_ID, SUSPENDED_ORG_ID));
        ownerExecute("""
                INSERT INTO team (id, organization_id, name) VALUES
                    ('%s', '%s', 'Team A'),
                    ('%s', '%s', 'Team B'),
                    ('%s', '%s', 'Empty Team'),
                    ('%s', '%s', 'Other Team')
                """.formatted(TEAM_A, ORG_ID, TEAM_B, ORG_ID, EMPTY_TEAM, ORG_ID, OTHER_TEAM, OTHER_ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id) VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'manager-a@acme.test', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent-a1@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent-a2@acme.test', 'Priya Menon', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'manager-b@acme.test', 'Kabir Shah', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent-b@acme.test', 'Neha Patel', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'patch-target@acme.test', 'Patch Target', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'activate-target@acme.test', 'Activate Target', '%s', 'DEACTIVATED', '%s'),
                    ('%s', '%s', 'deactivate-target@acme.test', 'Deactivate Target', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'reset-target@acme.test', 'Reset Target', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'deactivated@acme.test', 'Deactivated User', '%s', 'DEACTIVATED', '%s'),
                    ('%s', '%s', 'other-admin@other.test', 'Other Admin', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'other-target@other.test', 'Other Target', '%s', 'ACTIVE', '%s')
                """.formatted(
                        ADMIN_ID,
                        ORG_ID,
                        hash,
                        MANAGER_A_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        AGENT_A1_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        AGENT_A2_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        MANAGER_B_ID,
                        ORG_ID,
                        hash,
                        TEAM_B,
                        AGENT_B_ID,
                        ORG_ID,
                        hash,
                        TEAM_B,
                        PATCH_TARGET_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        ACTIVATE_TARGET_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        DEACTIVATE_TARGET_ID,
                        ORG_ID,
                        hash,
                        TEAM_B,
                        RESET_TARGET_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        DEACTIVATED_USER_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        OTHER_ADMIN_ID,
                        OTHER_ORG_ID,
                        hash,
                        OTHER_TARGET_ID,
                        OTHER_ORG_ID,
                        hash,
                        OTHER_TEAM));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status) VALUES
                    ('%s', '%s', 'admin@suspended.test', 'Suspended Admin', '%s', 'ACTIVE'),
                    ('%s', '%s', 'unassigned@acme.test', 'Unassigned Agent', '%s', 'ACTIVE'),
                    ('%s', '%s', 'manager-no-team@acme.test', 'No Team Manager', '%s', 'ACTIVE')
                """.formatted(
                        SUSPENDED_ADMIN_ID,
                        SUSPENDED_ORG_ID,
                        hash,
                        UNASSIGNED_AGENT_ID,
                        ORG_ID,
                        hash,
                        MANAGER_NO_TEAM_ID,
                        ORG_ID,
                        hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                """.formatted(
                        ORG_ID, ADMIN_ID,
                        ORG_ID, MANAGER_A_ID,
                        ORG_ID, AGENT_A1_ID,
                        ORG_ID, AGENT_A2_ID,
                        ORG_ID, MANAGER_B_ID,
                        ORG_ID, AGENT_B_ID,
                        ORG_ID, PATCH_TARGET_ID,
                        ORG_ID, ACTIVATE_TARGET_ID,
                        ORG_ID, DEACTIVATE_TARGET_ID,
                        ORG_ID, RESET_TARGET_ID,
                        ORG_ID, DEACTIVATED_USER_ID,
                        OTHER_ORG_ID, OTHER_ADMIN_ID,
                        OTHER_ORG_ID, OTHER_TARGET_ID,
                        SUSPENDED_ORG_ID, SUSPENDED_ADMIN_ID));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                """.formatted(ORG_ID, UNASSIGNED_AGENT_ID, ORG_ID, MANAGER_NO_TEAM_ID));
        ownerExecute(
                """
                INSERT INTO lead_source (id, organization_id, name, active, created_by, updated_by) VALUES
                    ('%s', '%s', 'Website', true, '%s', '%s'),
                    ('%s', '%s', 'Empty Source', true, '%s', '%s')
                """.formatted(LEAD_SOURCE_ID, ORG_ID, ADMIN_ID, ADMIN_ID, SOURCE_EMPTY_ID, ORG_ID, ADMIN_ID, ADMIN_ID));
        ownerExecute(
                """
                INSERT INTO pipeline_stage (id, organization_id, name, category, position, active, created_by, updated_by) VALUES
                    ('%s', '%s', 'New', 'OPEN', 0, true, '%s', '%s'),
                    ('%s', '%s', 'Empty Stage', 'OPEN', 1, true, '%s', '%s')
                """.formatted(STAGE_OPEN_ID, ORG_ID, ADMIN_ID, ADMIN_ID, STAGE_EMPTY_ID, ORG_ID, ADMIN_ID, ADMIN_ID));
        ownerExecute("""
                INSERT INTO lost_reason (id, organization_id, name, active, created_by, updated_by) VALUES
                    ('%s', '%s', 'Budget mismatch', true, '%s', '%s')
                """.formatted(LOST_REASON_ID, ORG_ID, ADMIN_ID, ADMIN_ID));
        ownerExecute("""
                INSERT INTO tag (id, organization_id, name, active, created_by, updated_by) VALUES
                    ('%s', '%s', 'Hot', true, '%s', '%s')
                """.formatted(TAG_ID, ORG_ID, ADMIN_ID, ADMIN_ID));
        ownerExecute("""
                INSERT INTO property_type (id, organization_id, name, active, created_by, updated_by) VALUES
                    ('%s', '%s', 'Apartment', true, '%s', '%s')
                """.formatted(PROPERTY_TYPE_ID, ORG_ID, ADMIN_ID, ADMIN_ID));
    }

    private static RoleCase same(
            String method,
            String template,
            String path,
            String body,
            String ifMatch,
            String idempotencyKey,
            int admin,
            int manager,
            int agent) {
        Map<String, Req> byRole = new LinkedHashMap<>();
        byRole.put("ADMIN", new Req(path, body, ifMatch, idempotencyKey, admin));
        byRole.put("MANAGER", new Req(path, body, ifMatch, idempotencyKey, manager));
        byRole.put("AGENT", new Req(path, body, ifMatch, idempotencyKey, agent));
        return new RoleCase(method, template, byRole);
    }

    private static List<RoleCase> protectedCases() {
        List<RoleCase> cases = new ArrayList<>();
        cases.add(same("GET", "/api/v1/users", "/api/v1/users?size=100", null, null, null, 200, 200, 403));
        cases.add(same(
                "POST",
                "/api/v1/users",
                "/api/v1/users",
                "{\"email\":\"matrix-invite@acme.test\",\"name\":\"Matrix Invite\",\"role\":\"AGENT\",\"teamId\":\""
                        + TEAM_A + "\"}",
                null,
                "matrix-idempotency-key-0001",
                201,
                403,
                403));
        cases.add(same("GET", "/api/v1/users/{id}", "/api/v1/users/" + AGENT_A2_ID, null, null, null, 200, 200, 404));
        cases.add(same(
                "PATCH",
                "/api/v1/users/{id}",
                "/api/v1/users/" + PATCH_TARGET_ID,
                "{\"name\":\"Matrix Patched\"}",
                "\"0\"",
                null,
                200,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/users/{id}/activate",
                "/api/v1/users/" + ACTIVATE_TARGET_ID + "/activate",
                null,
                "\"0\"",
                null,
                200,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/users/{id}/deactivate",
                "/api/v1/users/" + DEACTIVATE_TARGET_ID + "/deactivate",
                "{\"reassignToUserId\":null}",
                "\"0\"",
                null,
                200,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/users/{id}/reset-link",
                "/api/v1/users/" + RESET_TARGET_ID + "/reset-link",
                null,
                null,
                null,
                200,
                403,
                403));
        cases.add(same("GET", "/api/v1/teams", "/api/v1/teams", null, null, null, 200, 200, 403));
        cases.add(same(
                "POST", "/api/v1/teams", "/api/v1/teams", "{\"name\":\"Matrix Team\"}", null, null, 201, 403, 403));
        cases.add(same(
                "PATCH",
                "/api/v1/teams/{id}",
                "/api/v1/teams/" + TEAM_B,
                "{\"name\":\"Team B Renamed\"}",
                null,
                null,
                200,
                403,
                403));
        cases.add(same("DELETE", "/api/v1/teams/{id}", "/api/v1/teams/" + EMPTY_TEAM, null, null, null, 204, 403, 403));
        cases.add(same("GET", "/api/v1/audit-events", "/api/v1/audit-events", null, null, null, 200, 403, 403));
        cases.add(same("GET", "/api/v1/leads", "/api/v1/leads", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/leads",
                "/api/v1/leads",
                "{\"name\":\"Matrix Lead\",\"phone\":\"9999999999\",\"sourceId\":\"" + LEAD_SOURCE_ID + "\"}",
                null,
                "matrix-idempotency-key-0001",
                201,
                201,
                201));
        cases.add(same(
                "GET",
                "/api/v1/leads/{id}",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099",
                null,
                null,
                null,
                404,
                404,
                404));
        cases.add(same(
                "PATCH",
                "/api/v1/leads/{id}",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099",
                "{\"name\":\"Matrix Patched\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/leads/duplicate-check",
                "/api/v1/leads/duplicate-check",
                "{\"phone\":\"+919999999999\"}",
                null,
                null,
                200,
                200,
                200));
        cases.add(same(
                "POST",
                "/api/v1/leads/{id}/archive",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099/archive",
                null,
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/leads/{id}/restore",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099/restore",
                null,
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "DELETE",
                "/api/v1/leads/{id}",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099",
                null,
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/leads/{id}/assign",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099/assign",
                "{\"assigneeId\":\"22222222-2222-7222-8222-222222222201\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/leads/{id}/stage",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099/stage",
                "{\"stageId\":\"" + STAGE_OPEN_ID + "\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/leads/{id}/notes",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099/notes",
                "{\"text\":\"Matrix note\"}",
                null,
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/leads/{id}/contacts",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099/contacts",
                "{\"channel\":\"CALL\",\"outcome\":\"Connected\"}",
                null,
                null,
                404,
                404,
                404));
        cases.add(same(
                "GET",
                "/api/v1/leads/{id}/activities",
                "/api/v1/leads/00000000-0000-7000-8000-000000000099/activities",
                null,
                null,
                null,
                404,
                404,
                404));
        cases.add(same("GET", "/api/v1/stages", "/api/v1/stages", null, null, null, 200, 200, 200));
        cases.add(same(
                "PUT",
                "/api/v1/stages/order",
                "/api/v1/stages/order",
                "{\"stageIds\":[\"" + STAGE_EMPTY_ID + "\",\"" + STAGE_OPEN_ID + "\"]}",
                null,
                null,
                200,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/stages",
                "/api/v1/stages",
                "{\"name\":\"Matrix Stage\",\"category\":\"OPEN\"}",
                null,
                null,
                201,
                403,
                403));
        cases.add(same(
                "PATCH",
                "/api/v1/stages/{id}",
                "/api/v1/stages/" + STAGE_EMPTY_ID,
                "{\"name\":\"Empty Stage Renamed\"}",
                null,
                null,
                200,
                403,
                403));
        cases.add(same(
                "DELETE", "/api/v1/stages/{id}", "/api/v1/stages/" + STAGE_EMPTY_ID, null, null, null, 204, 403, 403));
        cases.add(same("GET", "/api/v1/sources", "/api/v1/sources", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/sources",
                "/api/v1/sources",
                "{\"name\":\"Matrix Source\"}",
                null,
                null,
                201,
                403,
                403));
        cases.add(same(
                "PATCH",
                "/api/v1/sources/{id}",
                "/api/v1/sources/" + SOURCE_EMPTY_ID,
                "{\"name\":\"Empty Source Renamed\"}",
                null,
                null,
                200,
                403,
                403));
        cases.add(same(
                "DELETE",
                "/api/v1/sources/{id}",
                "/api/v1/sources/" + SOURCE_EMPTY_ID,
                null,
                null,
                null,
                204,
                403,
                403));
        cases.add(same("GET", "/api/v1/lost-reasons", "/api/v1/lost-reasons", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/lost-reasons",
                "/api/v1/lost-reasons",
                "{\"name\":\"Matrix Reason\"}",
                null,
                null,
                201,
                403,
                403));
        cases.add(same(
                "PATCH",
                "/api/v1/lost-reasons/{id}",
                "/api/v1/lost-reasons/" + LOST_REASON_ID,
                "{\"name\":\"Budget Mismatch Renamed\"}",
                null,
                null,
                200,
                403,
                403));
        cases.add(same(
                "DELETE",
                "/api/v1/lost-reasons/{id}",
                "/api/v1/lost-reasons/" + LOST_REASON_ID,
                null,
                null,
                null,
                204,
                403,
                403));
        cases.add(same("GET", "/api/v1/tags", "/api/v1/tags", null, null, null, 200, 200, 200));
        cases.add(same("POST", "/api/v1/tags", "/api/v1/tags", "{\"name\":\"Matrix Tag\"}", null, null, 201, 403, 403));
        cases.add(same(
                "PATCH",
                "/api/v1/tags/{id}",
                "/api/v1/tags/" + TAG_ID,
                "{\"name\":\"Hot Renamed\"}",
                null,
                null,
                200,
                403,
                403));
        cases.add(same("DELETE", "/api/v1/tags/{id}", "/api/v1/tags/" + TAG_ID, null, null, null, 204, 403, 403));
        cases.add(same("GET", "/api/v1/property-types", "/api/v1/property-types", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/property-types",
                "/api/v1/property-types",
                "{\"name\":\"Matrix Type\"}",
                null,
                null,
                201,
                403,
                403));
        cases.add(same(
                "PATCH",
                "/api/v1/property-types/{id}",
                "/api/v1/property-types/" + PROPERTY_TYPE_ID,
                "{\"name\":\"Apartment Renamed\"}",
                null,
                null,
                200,
                403,
                403));
        cases.add(same(
                "DELETE",
                "/api/v1/property-types/{id}",
                "/api/v1/property-types/" + PROPERTY_TYPE_ID,
                null,
                null,
                null,
                204,
                403,
                403));
        String missingId = "00000000-0000-7000-8000-000000000099";
        cases.add(same("GET", "/api/v1/follow-ups", "/api/v1/follow-ups", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/follow-ups",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + missingId + "\",\"type\":\"CALL\",\"dueAt\":\"2099-01-01T10:00:00Z\"}",
                null,
                "matrix-idempotency-key-followup-1",
                404,
                404,
                404));
        cases.add(same(
                "GET", "/api/v1/follow-ups/{id}", "/api/v1/follow-ups/" + missingId, null, null, null, 404, 404, 404));
        cases.add(same(
                "PATCH",
                "/api/v1/follow-ups/{id}",
                "/api/v1/follow-ups/" + missingId,
                "{\"notes\":\"Matrix note\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/follow-ups/{id}/reschedule",
                "/api/v1/follow-ups/" + missingId + "/reschedule",
                "{\"dueAt\":\"2099-01-02T10:00:00Z\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/follow-ups/{id}/complete",
                "/api/v1/follow-ups/" + missingId + "/complete",
                "{\"outcome\":\"Connected\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/follow-ups/{id}/cancel",
                "/api/v1/follow-ups/" + missingId + "/cancel",
                "{\"reason\":\"Duplicate\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same("GET", "/api/v1/site-visits", "/api/v1/site-visits", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/site-visits",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + missingId + "\",\"agentId\":\"" + ADMIN_ID
                        + "\",\"scheduledAt\":\"2099-01-01T10:00:00Z\",\"location\":\"Pune\"}",
                null,
                "matrix-idempotency-key-visit-1",
                404,
                404,
                404));
        cases.add(same(
                "GET",
                "/api/v1/site-visits/{id}",
                "/api/v1/site-visits/" + missingId,
                null,
                null,
                null,
                404,
                404,
                404));
        cases.add(same(
                "PATCH",
                "/api/v1/site-visits/{id}",
                "/api/v1/site-visits/" + missingId,
                "{\"location\":\"Pune 2\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same(
                "POST",
                "/api/v1/site-visits/{id}/outcome",
                "/api/v1/site-visits/" + missingId + "/outcome",
                "{\"outcome\":\"COMPLETED\"}",
                "\"0\"",
                null,
                404,
                404,
                404));
        cases.add(same("GET", "/api/v1/notifications", "/api/v1/notifications", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/notifications/{id}/read",
                "/api/v1/notifications/" + missingId + "/read",
                null,
                null,
                null,
                404,
                404,
                404));
        cases.add(same(
                "PUT",
                "/api/v1/leads/{id}/properties",
                "/api/v1/leads/" + missingId + "/properties",
                "{\"propertyIds\":[]}",
                null,
                null,
                404,
                404,
                403));
        cases.add(same("GET", "/api/v1/properties", "/api/v1/properties", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/properties",
                "/api/v1/properties",
                "{\"name\":\"Matrix Property\"}",
                null,
                null,
                201,
                201,
                403));
        cases.add(same(
                "GET", "/api/v1/properties/{id}", "/api/v1/properties/" + missingId, null, null, null, 404, 404, 404));
        cases.add(same(
                "PATCH",
                "/api/v1/properties/{id}",
                "/api/v1/properties/" + missingId,
                "{\"name\":\"Matrix Property Patched\"}",
                "\"0\"",
                null,
                404,
                404,
                403));
        cases.add(same(
                "DELETE",
                "/api/v1/properties/{id}",
                "/api/v1/properties/" + missingId,
                null,
                "\"0\"",
                null,
                404,
                404,
                403));
        cases.add(same(
                "POST",
                "/api/v1/attachments",
                "/api/v1/attachments",
                "MULTIPART:ORGANIZATION_LOGO:" + ORG_ID,
                null,
                "matrix-idempotency-key-attachment-1",
                201,
                403,
                403));
        cases.add(same(
                "GET",
                "/api/v1/attachments/{id}/download-url",
                "/api/v1/attachments/" + missingId + "/download-url",
                null,
                null,
                null,
                404,
                404,
                404));
        cases.add(same(
                "DELETE",
                "/api/v1/attachments/{id}",
                "/api/v1/attachments/" + missingId,
                null,
                null,
                null,
                404,
                404,
                404));
        cases.add(same("GET", "/api/v1/me", "/api/v1/me", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/me/password",
                "/api/v1/me/password",
                "{\"currentPassword\":\"wrong password\",\"newPassword\":\"" + OTHER_PASSWORD + "\"}",
                null,
                null,
                400,
                400,
                400));
        cases.add(same(
                "POST",
                "/api/v1/me/mfa",
                "/api/v1/me/mfa",
                "{\"action\":\"begin\",\"currentPassword\":\"wrong password\"}",
                null,
                null,
                400,
                400,
                400));
        cases.add(
                same("PATCH", "/api/v1/me", "/api/v1/me", "{\"name\":\"Matrix Patched\"}", null, null, 200, 200, 200));
        cases.add(same("GET", "/api/v1/me/sessions", "/api/v1/me/sessions", null, null, null, 200, 200, 200));
        cases.add(same(
                "DELETE",
                "/api/v1/me/sessions/{id}",
                "/api/v1/me/sessions/" + UUID.randomUUID(),
                null,
                null,
                null,
                404,
                404,
                404));
        // Phase 7: bulk actions, duplicate merge and saved views (LEAD-08, 10, 13).
        cases.add(same(
                "POST",
                "/api/v1/leads/bulk",
                "/api/v1/leads/bulk",
                "{\"action\":\"ASSIGN\",\"leadIds\":[\"99999999-9999-7999-8999-999999999991\"],"
                        + "\"assigneeId\":null}",
                null,
                "matrix-idempotency-key-bulk-01",
                200,
                200,
                403));
        cases.add(same(
                "POST",
                "/api/v1/leads/{id}/merge",
                "/api/v1/leads/99999999-9999-7999-8999-999999999992/merge",
                "{\"survivorId\":\"99999999-9999-7999-8999-999999999993\"}",
                null,
                "matrix-idempotency-key-merge-1",
                404,
                404,
                403));
        cases.add(same("GET", "/api/v1/saved-views", "/api/v1/saved-views", null, null, null, 200, 200, 200));
        cases.add(same(
                "POST",
                "/api/v1/saved-views",
                "/api/v1/saved-views",
                "{\"name\":\"My leads view\",\"resource\":\"LEADS\",\"filters\":{\"hasNextFollowUp\":false}}",
                null,
                null,
                201,
                201,
                201));
        cases.add(same(
                "PATCH",
                "/api/v1/saved-views/{id}",
                "/api/v1/saved-views/" + UUID.randomUUID(),
                "{\"name\":\"Updated view\",\"resource\":\"LEADS\",\"filters\":{}}",
                null,
                null,
                404,
                404,
                404));
        cases.add(same(
                "DELETE",
                "/api/v1/saved-views/{id}",
                "/api/v1/saved-views/" + UUID.randomUUID(),
                null,
                null,
                null,
                404,
                404,
                404));
        // Phase 7: CSV import (Admin only) and CSV export (Admin, Manager with lead.export).
        cases.add(same(
                "POST",
                "/api/v1/imports",
                "/api/v1/imports",
                "MULTIPART_CSV:name,phone\r\nMatrix Lead,9876543210\r\n",
                null,
                "matrix-idempotency-key-import-1",
                201,
                403,
                403));
        cases.add(same(
                "GET",
                "/api/v1/imports/{id}",
                "/api/v1/imports/" + UUID.randomUUID(),
                null,
                null,
                null,
                404,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/imports/{id}/mapping",
                "/api/v1/imports/" + UUID.randomUUID() + "/mapping",
                "{\"columnMapping\":{\"name\":\"name\",\"phone\":\"phone\"}}",
                null,
                null,
                404,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/imports/{id}/validate",
                "/api/v1/imports/" + UUID.randomUUID() + "/validate",
                null,
                null,
                null,
                404,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/imports/{id}/commit",
                "/api/v1/imports/" + UUID.randomUUID() + "/commit",
                "{\"duplicateStrategy\":\"SKIP\"}",
                null,
                "matrix-idempotency-key-import-commit-1",
                404,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/exports",
                "/api/v1/exports",
                "{\"resource\":\"LEADS\",\"filters\":{}}",
                null,
                "matrix-idempotency-key-export-1",
                202,
                202,
                403));
        cases.add(same(
                "GET",
                "/api/v1/exports/{id}",
                "/api/v1/exports/" + UUID.randomUUID(),
                null,
                null,
                null,
                404,
                404,
                403));
        // Phase 8: dashboard and reports (REP-01..REP-10).
        cases.add(
                same("GET", "/api/v1/reports/dashboard", "/api/v1/reports/dashboard", null, null, null, 200, 200, 200));
        cases.add(
                same("GET", "/api/v1/reports/by-source", "/api/v1/reports/by-source", null, null, null, 200, 200, 200));
        cases.add(same("GET", "/api/v1/reports/by-stage", "/api/v1/reports/by-stage", null, null, null, 200, 200, 200));
        cases.add(same("GET", "/api/v1/reports/trend", "/api/v1/reports/trend", null, null, null, 200, 200, 200));
        cases.add(same(
                "GET", "/api/v1/reports/conversion", "/api/v1/reports/conversion", null, null, null, 200, 200, 200));
        cases.add(same("GET", "/api/v1/reports/agents", "/api/v1/reports/agents", null, null, null, 200, 200, 403));
        // Phase 9: settings, privacy requests and own account deletion (SET-01..SET-08, STORE-01).
        cases.add(same("GET", "/api/v1/settings", "/api/v1/settings", null, null, null, 200, 403, 403));
        cases.add(same(
                "PATCH",
                "/api/v1/settings",
                "/api/v1/settings",
                "{\"businessName\":\"Matrix Realty\"}",
                "\"0\"",
                null,
                200,
                403,
                403));
        cases.add(same("GET", "/api/v1/privacy-requests", "/api/v1/privacy-requests", null, null, null, 200, 403, 403));
        cases.add(same(
                "POST",
                "/api/v1/privacy-requests",
                "/api/v1/privacy-requests",
                "{\"type\":\"ACCESS\",\"subjectName\":\"Matrix Subject\"}",
                null,
                null,
                201,
                403,
                403));
        cases.add(same(
                "GET",
                "/api/v1/privacy-requests/{id}",
                "/api/v1/privacy-requests/" + UUID.randomUUID(),
                null,
                null,
                null,
                404,
                403,
                403));
        cases.add(same(
                "PATCH",
                "/api/v1/privacy-requests/{id}",
                "/api/v1/privacy-requests/" + UUID.randomUUID(),
                "{\"status\":\"IN_PROGRESS\"}",
                "\"0\"",
                null,
                404,
                403,
                403));
        cases.add(same(
                "POST",
                "/api/v1/me/deletion-request",
                "/api/v1/me/deletion-request",
                "{\"reason\":\"Leaving\"}",
                null,
                null,
                202,
                202,
                202));
        return cases;
    }

    private static List<PublicCase> publicCases() {
        List<PublicCase> cases = new ArrayList<>();
        cases.add(new PublicCase(
                "POST",
                "/api/v1/auth/login",
                new Req(
                        "/api/v1/auth/login",
                        "{\"organizationSlug\":\"acme-realty\",\"email\":\"agent-a1@acme.test\",\"password\":\""
                                + GOOD_PASSWORD + "\"}",
                        null,
                        null,
                        200)));
        cases.add(new PublicCase(
                "POST",
                "/api/v1/auth/mfa/verify",
                new Req("/api/v1/auth/mfa/verify", "{\"mfaToken\":\"\"}", null, null, 400)));
        cases.add(
                new PublicCase("POST", "/api/v1/auth/refresh", new Req("/api/v1/auth/refresh", "{}", null, null, 401)));
        cases.add(new PublicCase("POST", "/api/v1/auth/logout", new Req("/api/v1/auth/logout", "{}", null, null, 204)));
        cases.add(new PublicCase(
                "POST", "/api/v1/auth/logout-all", new Req("/api/v1/auth/logout-all", "{}", null, null, 204)));
        cases.add(new PublicCase(
                "POST",
                "/api/v1/auth/password/forgot",
                new Req(
                        "/api/v1/auth/password/forgot",
                        "{\"organizationSlug\":\"acme-realty\",\"email\":\"nobody@acme.test\"}",
                        null,
                        null,
                        202)));
        cases.add(new PublicCase(
                "POST",
                "/api/v1/auth/password/reset",
                new Req(
                        "/api/v1/auth/password/reset",
                        "{\"token\":\"invalid-token\",\"newPassword\":\"" + OTHER_PASSWORD + "\"}",
                        null,
                        null,
                        400)));
        cases.add(new PublicCase(
                "POST",
                "/api/v1/auth/invitations/accept",
                new Req(
                        "/api/v1/auth/invitations/accept",
                        "{\"token\":\"invalid-token\",\"newPassword\":\"" + OTHER_PASSWORD + "\"}",
                        null,
                        null,
                        400)));
        cases.add(new PublicCase(
                "GET",
                "/api/v1/app-config",
                new Req("/api/v1/app-config?platform=WEB&version=0.1.0", null, null, null, 200)));
        return cases;
    }

    private static Set<String> matrixKeys(List<RoleCase> protectedRoutes, List<PublicCase> publicRoutes) {
        Set<String> matrix = new LinkedHashSet<>();
        for (RoleCase route : protectedRoutes) {
            matrix.add(route.method() + " " + route.template());
        }
        for (PublicCase route : publicRoutes) {
            matrix.add(route.method() + " " + route.template());
        }
        return matrix;
    }

    @Test
    void everySpringRouteHasMatrixEntryAndOpenApiOperation() throws Exception {
        List<RoleCase> protectedRoutes = protectedCases();
        List<PublicCase> publicRoutes = publicCases();
        Set<String> matrix = matrixKeys(protectedRoutes, publicRoutes);

        Set<String> springRoutes = new LinkedHashSet<>();
        for (Map.Entry<RequestMappingInfo, ?> entry :
                handlerMapping.getHandlerMethods().entrySet()) {
            RequestMappingInfo info = entry.getKey();
            Set<RequestMethod> methods = info.getMethodsCondition().getMethods();
            for (String pattern : info.getPatternValues()) {
                if (!pattern.startsWith("/api/v1")) {
                    continue;
                }
                for (RequestMethod method : methods) {
                    springRoutes.add(method.name() + " " + pattern);
                }
            }
        }
        assertThat(springRoutes)
                .as("Every implemented Spring route must have an entry in the use-case authorisation matrix")
                .containsExactlyInAnyOrderElementsOf(matrix);

        Map<?, ?> spec = loadOpenApi();
        Map<?, ?> paths = (Map<?, ?>) spec.get("paths");
        assertThat(paths).isNotNull();
        for (String key : matrix) {
            String[] parts = key.split(" ", 2);
            String method = parts[0].toLowerCase(Locale.ROOT);
            String path = parts[1].substring("/api/v1".length());
            Object pathItem = paths.get(path);
            assertThat(pathItem).as("OpenAPI path for " + key).isInstanceOf(Map.class);
            assertThat(((Map<?, ?>) pathItem).containsKey(method))
                    .as("OpenAPI operation for " + key)
                    .isTrue();
        }
    }

    @Test
    void everyProtectedRouteEnforcesAdminManagerAgentMatrix() throws Exception {
        Map<String, String> tokens = Map.of(
                "ADMIN", token(ADMIN_ID, ORG_ID, "ADMIN"),
                "MANAGER", token(MANAGER_A_ID, ORG_ID, "MANAGER"),
                "AGENT", token(AGENT_A1_ID, ORG_ID, "AGENT"));
        for (RoleCase route : protectedCases()) {
            String key = route.method() + " " + route.template();
            for (String role : List.of("ADMIN", "MANAGER", "AGENT")) {
                Req req = route.byRole().get(role);
                HttpResponse<String> response = send(route.method(), req, tokens.get(role));
                assertThat(response.statusCode())
                        .as(key + " for " + role + " body=" + response.body())
                        .isEqualTo(req.expected());
                if (req.expected() == 403) {
                    assertThat(response.body())
                            .as(key + " for " + role + " problem body")
                            .contains("\"code\":\"FORBIDDEN\"");
                }
            }
        }
        for (PublicCase route : publicCases()) {
            String key = route.method() + " " + route.template();
            HttpResponse<String> response = send(route.method(), route.req(), null);
            assertThat(response.statusCode())
                    .as(key + " without a token body=" + response.body())
                    .isEqualTo(route.req().expected());
        }
    }

    @Test
    void everyProtectedRouteRejectsBadIdentityStates() throws Exception {
        Map<String, String> badTokens = new LinkedHashMap<>();
        badTokens.put("no token", null);
        badTokens.put("malformed token", "not-a-jwt");
        badTokens.put("expired token", expiredToken(ADMIN_ID, ORG_ID, "ADMIN"));
        badTokens.put(
                "revoked token version",
                jwtService.generateAccessToken(ADMIN_ID, ORG_ID, "ADMIN", 7, UUID.randomUUID()));
        badTokens.put("deactivated user", token(DEACTIVATED_USER_ID, ORG_ID, "AGENT"));
        badTokens.put("suspended organisation", token(SUSPENDED_ADMIN_ID, SUSPENDED_ORG_ID, "ADMIN"));
        badTokens.put("MFA challenge token", jwtService.generateMfaChallengeToken(ADMIN_ID, ORG_ID, UUID.randomUUID()));

        for (RoleCase route : protectedCases()) {
            String key = route.method() + " " + route.template();
            Req req = route.byRole().get("ADMIN");
            for (Map.Entry<String, String> entry : badTokens.entrySet()) {
                HttpResponse<String> response = send(route.method(), req, entry.getValue());
                assertThat(response.statusCode())
                        .as(key + " with " + entry.getKey())
                        .isEqualTo(401);
                assertThat(response.body())
                        .as(key + " with " + entry.getKey() + " problem body")
                        .contains("\"code\":\"UNAUTHENTICATED\"");
            }
        }
    }

    @Test
    void restrictedMfaTokenOnlyReachesEnrolmentAndLogoutRoutes() throws Exception {
        String restricted = jwtService.generateAccessToken(ADMIN_ID, ORG_ID, "ADMIN", 0, UUID.randomUUID(), true);
        Set<String> allowed = Set.of("GET /api/v1/me", "POST /api/v1/me/mfa");
        for (RoleCase route : protectedCases()) {
            String key = route.method() + " " + route.template();
            Req req = route.byRole().get("ADMIN");
            HttpResponse<String> response = send(route.method(), req, restricted);
            if (allowed.contains(key)) {
                assertThat(response.statusCode())
                        .as(key + " with restricted token body=" + response.body())
                        .isEqualTo(req.expected());
            } else {
                assertThat(response.statusCode())
                        .as(key + " with restricted token")
                        .isEqualTo(403);
                assertThat(response.body()).as(key + " restricted problem body").contains("\"code\":\"MFA_REQUIRED\"");
            }
        }
        HttpResponse<String> logout = send("POST", new Req("/api/v1/auth/logout", "{}", null, null, 204), restricted);
        assertThat(logout.statusCode()).isEqualTo(204);
    }

    @Test
    void scopedAccessFollowsSelfTeamAndCrossTenantRules() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String managerA = token(MANAGER_A_ID, ORG_ID, "MANAGER");
        String managerNoTeam = token(MANAGER_NO_TEAM_ID, ORG_ID, "MANAGER");
        String agentA1 = token(AGENT_A1_ID, ORG_ID, "AGENT");
        String unassignedAgent = token(UNASSIGNED_AGENT_ID, ORG_ID, "AGENT");
        String otherAdmin = token(OTHER_ADMIN_ID, OTHER_ORG_ID, "ADMIN");

        // Agent: self only, whether assigned to a team or not.
        assertStatus(200, "GET", "/api/v1/users/" + AGENT_A1_ID, null, null, agentA1);
        assertStatus(404, "GET", "/api/v1/users/" + AGENT_A2_ID, null, null, agentA1);
        assertStatus(200, "GET", "/api/v1/users/" + UNASSIGNED_AGENT_ID, null, null, unassignedAgent);
        assertStatus(404, "GET", "/api/v1/users/" + AGENT_A1_ID, null, null, unassignedAgent);

        // Manager: own team only, and unassigned users are out of scope.
        assertStatus(200, "GET", "/api/v1/users/" + AGENT_A2_ID, null, null, managerA);
        assertStatus(404, "GET", "/api/v1/users/" + AGENT_B_ID, null, null, managerA);
        assertStatus(404, "GET", "/api/v1/users/" + UNASSIGNED_AGENT_ID, null, null, managerA);
        HttpResponse<String> managerList = get("/api/v1/users?size=100", managerA);
        assertThat(managerList.statusCode()).isEqualTo(200);
        assertThat(managerList.body())
                .contains("agent-a2@acme.test")
                .doesNotContain("agent-b@acme.test", "unassigned@acme.test");
        HttpResponse<String> managerTeams = get("/api/v1/teams", managerA);
        assertThat(managerTeams.statusCode()).isEqualTo(200);
        assertThat(managerTeams.body()).contains("Team A").doesNotContain("Team B", "Other Team");

        // Manager without a team: no directory rows, no teams, no target access.
        HttpResponse<String> noTeamList = get("/api/v1/users?size=100", managerNoTeam);
        assertThat(noTeamList.statusCode()).isEqualTo(200);
        assertThat(noTeamList.body())
                .contains("\"totalElements\":0")
                .doesNotContain("agent-a1@acme.test", "unassigned@acme.test");
        HttpResponse<String> noTeamTeams = get("/api/v1/teams", managerNoTeam);
        assertThat(noTeamTeams.statusCode()).isEqualTo(200);
        assertThat(noTeamTeams.body()).isEqualTo("[]");
        assertStatus(404, "GET", "/api/v1/users/" + AGENT_A2_ID, null, null, managerNoTeam);
        assertStatus(404, "GET", "/api/v1/users/" + UNASSIGNED_AGENT_ID, null, null, managerNoTeam);

        // Other tenant targets return 404 for every target-id route.
        for (TargetReq req : crossTenantTargets(OTHER_TARGET_ID, OTHER_TEAM)) {
            assertStatus(404, req.method(), req.path(), req.body(), req.ifMatch(), admin);
        }

        // Symmetric check: another tenant cannot read or change this tenant.
        assertStatus(404, "GET", "/api/v1/users/" + ADMIN_ID, null, null, otherAdmin);
        assertStatus(404, "DELETE", "/api/v1/teams/" + TEAM_A, null, null, otherAdmin);
    }

    private record TargetReq(String method, String path, String body, String ifMatch) {}

    private static List<TargetReq> crossTenantTargets(UUID userId, UUID teamId) {
        return List.of(
                new TargetReq("GET", "/api/v1/users/" + userId, null, null),
                new TargetReq("PATCH", "/api/v1/users/" + userId, "{\"name\":\"Hack\"}", "\"0\""),
                new TargetReq("POST", "/api/v1/users/" + userId + "/activate", null, "\"0\""),
                new TargetReq(
                        "POST", "/api/v1/users/" + userId + "/deactivate", "{\"reassignToUserId\":null}", "\"0\""),
                new TargetReq("POST", "/api/v1/users/" + userId + "/reset-link", null, null),
                new TargetReq("PATCH", "/api/v1/teams/" + teamId, "{\"name\":\"Hack\"}", null),
                new TargetReq("DELETE", "/api/v1/teams/" + teamId, null, null),
                new TargetReq("GET", "/api/v1/properties/" + userId, null, null),
                new TargetReq("PATCH", "/api/v1/properties/" + userId, "{\"name\":\"Hack\"}", "\"0\""),
                new TargetReq("DELETE", "/api/v1/properties/" + userId, null, "\"0\""),
                new TargetReq("PUT", "/api/v1/leads/" + userId + "/properties", "{\"propertyIds\":[]}", null),
                new TargetReq("GET", "/api/v1/attachments/" + userId + "/download-url", null, null),
                new TargetReq("DELETE", "/api/v1/attachments/" + userId, null, null));
    }

    private void assertStatus(int expected, String method, String path, String body, String ifMatch, String bearer)
            throws Exception {
        HttpResponse<String> response = send(method, new Req(path, body, ifMatch, null, expected), bearer);
        assertThat(response.statusCode())
                .as(method + " " + path + " body=" + response.body())
                .isEqualTo(expected);
    }

    private HttpResponse<String> get(String path, String bearer) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .GET();
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> send(String method, Req req, String bearer) throws Exception {
        boolean multipartCsv = req.body() != null && req.body().startsWith("MULTIPART_CSV:");
        boolean multipart = req.body() != null && req.body().startsWith("MULTIPART:");
        HttpRequest.BodyPublisher publisher;
        if (multipartCsv) {
            publisher = HttpRequest.BodyPublishers.ofByteArray(
                    multipartCsvBody(req.body().substring("MULTIPART_CSV:".length())));
        } else if (multipart) {
            publisher = HttpRequest.BodyPublishers.ofByteArray(multipartBody(req.body()));
        } else {
            publisher = req.body() == null
                    ? HttpRequest.BodyPublishers.noBody()
                    : HttpRequest.BodyPublishers.ofString(req.body());
        }
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + req.path()));
        if (multipart || multipartCsv) {
            builder.header("Content-Type", "multipart/form-data; boundary=----crmMatrixBoundary");
        } else if (req.body() != null) {
            builder.header("Content-Type", "application/json");
        }
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        if (req.ifMatch() != null) {
            builder.header("If-Match", req.ifMatch());
        }
        if (req.idempotencyKey() != null) {
            builder.header("Idempotency-Key", req.idempotencyKey());
        }
        builder.method(method, publisher);
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private static byte[] multipartCsvBody(String csv) {
        String boundary = "----crmMatrixBoundary";
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        out.writeBytes(("--" + boundary
                        + "\r\nContent-Disposition: form-data; name=\"file\"; filename=\"matrix.csv\"\r\n"
                        + "Content-Type: text/csv\r\n\r\n")
                .getBytes(StandardCharsets.UTF_8));
        out.writeBytes(csv.getBytes(StandardCharsets.UTF_8));
        out.writeBytes(("\r\n--" + boundary + "--\r\n").getBytes(StandardCharsets.UTF_8));
        return out.toByteArray();
    }

    private static byte[] multipartBody(String encoded) {
        String[] parts = encoded.split(":", 3);
        String boundary = "----crmMatrixBoundary";
        byte[] png = {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A};
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        out.writeBytes(("--" + boundary + "\r\nContent-Disposition: form-data; name=\"parentType\"\r\n\r\n" + parts[1]
                        + "\r\n")
                .getBytes(StandardCharsets.UTF_8));
        out.writeBytes(
                ("--" + boundary + "\r\nContent-Disposition: form-data; name=\"parentId\"\r\n\r\n" + parts[2] + "\r\n")
                        .getBytes(StandardCharsets.UTF_8));
        out.writeBytes(("--" + boundary
                        + "\r\nContent-Disposition: form-data; name=\"file\"; filename=\"logo.png\"\r\n"
                        + "Content-Type: image/png\r\n\r\n")
                .getBytes(StandardCharsets.UTF_8));
        out.writeBytes(png);
        out.writeBytes(("\r\n--" + boundary + "--\r\n").getBytes(StandardCharsets.UTF_8));
        return out.toByteArray();
    }

    private String token(UUID userId, UUID orgId, String role) {
        return jwtService.generateAccessToken(userId, orgId, role, 0, UUID.randomUUID());
    }

    private String expiredToken(UUID userId, UUID orgId, String role) {
        SecretKeySpec key = new SecretKeySpec(jwtSecret.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
        JwtEncoder encoder = NimbusJwtEncoder.withSecretKey(key).build();
        Instant now = Instant.now();
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .subject(userId.toString())
                .issuer("crm-api")
                .issuedAt(now.minusSeconds(7200))
                .expiresAt(now.minusSeconds(3600))
                .claim("org", orgId.toString())
                .claim("role", role)
                .claim("ver", 0)
                .claim("sid", UUID.randomUUID().toString())
                .claim("typ", "access")
                .build();
        return encoder.encode(JwtEncoderParameters.from(claims)).getTokenValue();
    }

    private Map<?, ?> loadOpenApi() throws Exception {
        Path path = Path.of("..", "contracts", "openapi.yaml");
        if (!Files.exists(path)) {
            path = Path.of("contracts", "openapi.yaml");
        }
        try (Reader reader = Files.newBufferedReader(path, StandardCharsets.UTF_8)) {
            return new Yaml().load(reader);
        }
    }

    private void ownerExecute(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement()) {
            statement.execute(sql);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
