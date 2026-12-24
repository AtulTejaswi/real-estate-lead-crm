package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.fail;

import com.atlassian.oai.validator.OpenApiInteractionValidator;
import com.atlassian.oai.validator.model.Request;
import com.atlassian.oai.validator.model.SimpleResponse;
import com.atlassian.oai.validator.report.ValidationReport;
import com.example.crm.shared.security.JwtService;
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
}
