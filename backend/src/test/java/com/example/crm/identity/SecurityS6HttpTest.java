package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.crm.shared.security.JwtService;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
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

/** S6 HTTP tests: deactivation, audit viewer authorisation and login throttling. */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class SecurityS6HttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111111");
    private static final UUID OTHER_ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111112");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222221");
    private static final UUID MANAGER_ID = UUID.fromString("33333333-3333-7333-8333-333333333331");
    private static final UUID AGENT_ID = UUID.fromString("44444444-4444-7444-8444-444444444441");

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
        ownerExecute("""
                INSERT INTO organization (id, name, slug) VALUES
                    ('%s', 'Acme Realty', 'acme-realty'),
                    ('%s', 'Other Realty', 'other-realty')
                """.formatted(ORG_ID, OTHER_ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status)
                VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE'),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE')
                """.formatted(ADMIN_ID, ORG_ID, hash, MANAGER_ID, ORG_ID, hash, AGENT_ID, ORG_ID, hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(ORG_ID, ADMIN_ID, ORG_ID, MANAGER_ID, ORG_ID, AGENT_ID));
    }

    @Test
    void deactivationEndsSessionsOnNextRequestAndRejectsLastAdmin() throws Exception {
        HttpResponse<String> login = post(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"agent@acme.test\",\"password\":\"" + GOOD_PASSWORD
                        + "\"}",
                null);
        assertThat(login.statusCode()).isEqualTo(200);
        String agentToken = extractField(login.body(), "accessToken");
        String agentRefresh = extractField(login.body(), "refreshToken");
        assertThat(agentToken).isNotBlank();
        assertThat(agentRefresh).isNotBlank();

        String adminToken = jwtService.generateAccessToken(ADMIN_ID, ORG_ID, "ADMIN", 0, UUID.randomUUID());
        HttpResponse<String> deactivated = postWithHeaders(
                "/api/v1/users/" + AGENT_ID + "/deactivate", "{\"reassignToUserId\":null}", adminToken, "\"0\"");
        assertThat(deactivated.statusCode()).isEqualTo(200);
        assertThat(deactivated.body()).contains("\"status\":\"DEACTIVATED\"");
        assertThat(deactivated.body()).contains("\"version\":1");

        // The deactivated user's access token fails on the next request.
        HttpResponse<String> me = get("/api/v1/me", agentToken);
        assertThat(me.statusCode()).isEqualTo(401);

        // The refresh session was revoked.
        HttpResponse<String> refresh =
                post("/api/v1/auth/refresh", "{\"refreshToken\":\"" + agentRefresh + "\"}", null);
        assertThat(refresh.statusCode()).isEqualTo(401);

        // The last active Admin cannot be deactivated.
        HttpResponse<String> lastAdmin = postWithHeaders(
                "/api/v1/users/" + ADMIN_ID + "/deactivate", "{\"reassignToUserId\":null}", adminToken, "\"0\"");
        assertThat(lastAdmin.statusCode()).isEqualTo(422);
        assertThat(lastAdmin.body()).contains("\"code\":\"LAST_ADMIN\"");
    }

    @Test
    void auditEventsAreAdminOnlyTenantScopedFilteredAndCursorPaged() throws Exception {
        Instant base = Instant.parse("2026-12-24T10:00:00Z");
        UUID e1 = UUID.fromString("aaaaaaaa-aaaa-7aaa-8aaa-aaaaaaaaaaa1");
        UUID e2 = UUID.fromString("aaaaaaaa-aaaa-7aaa-8aaa-aaaaaaaaaaa2");
        UUID e3 = UUID.fromString("aaaaaaaa-aaaa-7aaa-8aaa-aaaaaaaaaaa3");
        UUID e4 = UUID.fromString("aaaaaaaa-aaaa-7aaa-8aaa-aaaaaaaaaaa4");
        UUID e5 = UUID.fromString("aaaaaaaa-aaaa-7aaa-8aaa-aaaaaaaaaaa5");
        UUID otherEvent = UUID.fromString("bbbbbbbb-bbbb-7bbb-8bbb-bbbbbbbbbbb1");
        insertAudit(
                e1,
                ORG_ID,
                ADMIN_ID,
                "USER",
                "USER_UPDATED",
                "user_account",
                AGENT_ID,
                base.plusSeconds(10),
                "{\"role\":\"AGENT\"}");
        insertAudit(e2, ORG_ID, ADMIN_ID, "USER", "USER_INVITED", "user_account", AGENT_ID, base.plusSeconds(20), "{}");
        insertAudit(e3, ORG_ID, null, "SYSTEM", "TEAM_CREATED", "team", null, base.plusSeconds(30), "{}");
        insertAudit(e4, ORG_ID, MANAGER_ID, "USER", "TEAM_RENAMED", "team", null, base.plusSeconds(40), "{}");
        insertAudit(
                e5, ORG_ID, ADMIN_ID, "USER", "USER_ACTIVATED", "user_account", ADMIN_ID, base.plusSeconds(50), "{}");
        insertAudit(otherEvent, OTHER_ORG_ID, null, "SYSTEM", "OTHER_EVENT", "team", null, base.plusSeconds(60), "{}");

        String adminToken = jwtService.generateAccessToken(ADMIN_ID, ORG_ID, "ADMIN", 0, UUID.randomUUID());
        HttpResponse<String> page1 = get("/api/v1/audit-events?limit=2", adminToken);
        assertThat(page1.statusCode()).isEqualTo(200);
        List<String> page1Ids = extractIds(page1.body());
        assertThat(page1Ids).containsExactly(e5.toString(), e4.toString());
        assertThat(page1.body()).doesNotContain(otherEvent.toString());
        String nextCursor = extractField(page1.body(), "nextCursor");
        assertThat(nextCursor).isNotBlank();

        HttpResponse<String> page2 = get(
                "/api/v1/audit-events?limit=2&cursor=" + URLEncoder.encode(nextCursor, StandardCharsets.UTF_8),
                adminToken);
        assertThat(page2.statusCode()).isEqualTo(200);
        assertThat(extractIds(page2.body())).containsExactly(e3.toString(), e2.toString());
        String nextCursor2 = extractField(page2.body(), "nextCursor");
        assertThat(nextCursor2).isNotBlank();

        HttpResponse<String> page3 = get(
                "/api/v1/audit-events?limit=2&cursor=" + URLEncoder.encode(nextCursor2, StandardCharsets.UTF_8),
                adminToken);
        assertThat(page3.statusCode()).isEqualTo(200);
        assertThat(extractIds(page3.body())).containsExactly(e1.toString());
        assertThat(page3.body()).contains("\"nextCursor\":null");

        // The actor of a SYSTEM event is shown with the System label.
        HttpResponse<String> filtered = get("/api/v1/audit-events?action=TEAM_CREATED&entityType=team", adminToken);
        assertThat(filtered.statusCode()).isEqualTo(200);
        assertThat(extractIds(filtered.body())).containsExactly(e3.toString());
        assertThat(filtered.body()).contains("\"name\":\"System\"").contains("\"type\":\"SYSTEM\"");

        HttpResponse<String> byActor = get("/api/v1/audit-events?actorUserId=" + MANAGER_ID, adminToken);
        assertThat(byActor.statusCode()).isEqualTo(200);
        assertThat(extractIds(byActor.body())).containsExactly(e4.toString());

        HttpResponse<String> badCursor = get("/api/v1/audit-events?cursor=not-a-cursor", adminToken);
        assertThat(badCursor.statusCode()).isEqualTo(400);

        // Manager and Agent get 403; unauthenticated gets 401.
        String managerToken = jwtService.generateAccessToken(MANAGER_ID, ORG_ID, "MANAGER", 0, UUID.randomUUID());
        String agentToken = jwtService.generateAccessToken(AGENT_ID, ORG_ID, "AGENT", 0, UUID.randomUUID());
        assertThat(get("/api/v1/audit-events", managerToken).statusCode()).isEqualTo(403);
        assertThat(get("/api/v1/audit-events", agentToken).statusCode()).isEqualTo(403);
        assertThat(get("/api/v1/audit-events", null).statusCode()).isEqualTo(401);
    }

    @Test
    void loginThrottleLocksAndReturns429() throws Exception {
        for (int i = 0; i < 5; i++) {
            HttpResponse<String> failed = post(
                    "/api/v1/auth/login",
                    "{\"organizationSlug\":\"acme-realty\",\"email\":\"ghost@acme.test\",\"password\":\"wrong password\"}",
                    null);
            assertThat(failed.statusCode()).isEqualTo(401);
        }
        HttpResponse<String> locked = post(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"ghost@acme.test\",\"password\":\"wrong password\"}",
                null);
        assertThat(locked.statusCode()).isEqualTo(429);
        assertThat(locked.body()).contains("\"code\":\"TOO_MANY_ATTEMPTS\"");

        // The same client IP is locked, so a known account gets the same 429 answer.
        HttpResponse<String> known = post(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"admin@acme.test\",\"password\":\"" + GOOD_PASSWORD
                        + "\"}",
                null);
        assertThat(known.statusCode()).isEqualTo(429);
        assertThat(known.body()).contains("\"code\":\"TOO_MANY_ATTEMPTS\"");
    }

    @Test
    void idleRefreshSessionExpiresAndCannotRefresh() throws Exception {
        HttpResponse<String> login = post(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"agent@acme.test\",\"password\":\"" + GOOD_PASSWORD
                        + "\"}",
                null);
        assertThat(login.statusCode()).isEqualTo(200);
        String refreshToken = extractField(login.body(), "refreshToken");
        assertThat(refreshToken).isNotBlank();

        ownerExecute("UPDATE refresh_session SET last_used_at = now() - interval '16 minutes' WHERE user_id = '"
                + AGENT_ID + "' AND revoked_at IS NULL");

        HttpResponse<String> expired =
                post("/api/v1/auth/refresh", "{\"refreshToken\":\"" + refreshToken + "\"}", null);
        assertThat(expired.statusCode()).isEqualTo(401);

        // The idle session is revoked, so the token stays dead even if the timestamp is reset.
        ownerExecute("UPDATE refresh_session SET last_used_at = now() WHERE user_id = '" + AGENT_ID + "'");
        HttpResponse<String> replay = post("/api/v1/auth/refresh", "{\"refreshToken\":\"" + refreshToken + "\"}", null);
        assertThat(replay.statusCode()).isEqualTo(401);
    }

    private void insertAudit(
            UUID id,
            UUID orgId,
            UUID actorId,
            String actorType,
            String action,
            String entityType,
            UUID entityId,
            Instant occurredAt,
            String detailsJson) {
        String actorSql = actorId == null ? "NULL" : "'" + actorId + "'";
        String entitySql = entityId == null ? "NULL" : "'" + entityId + "'";
        ownerExecute(
                """
                INSERT INTO audit_event
                    (id, organization_id, actor_user_id, actor_type, action, entity_type, entity_id,
                     occurred_at, ip, user_agent, trace_id, details)
                VALUES ('%s', '%s', %s, '%s', '%s', '%s', %s, '%s'::timestamptz,
                        '10.0.0.5'::inet, 'test-agent', 'trace-s6', '%s'::jsonb)
                """.formatted(id, orgId, actorSql, actorType, action, entityType, entitySql, occurredAt, detailsJson));
    }

    private HttpResponse<String> post(String path, String body, String bearer) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(body));
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> postWithHeaders(String path, String body, String bearer, String ifMatch)
            throws Exception {
        HttpRequest request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Content-Type", "application/json")
                .header("Authorization", "Bearer " + bearer)
                .header("If-Match", ifMatch)
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build();
        return http.send(request, HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> get(String path, String bearer) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .GET();
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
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

    private static List<String> extractIds(String json) {
        List<String> ids = new ArrayList<>();
        Matcher matcher = Pattern.compile("\"id\":\"([0-9a-f-]{36})\"").matcher(json);
        while (matcher.find()) {
            String id = matcher.group(1);
            // Only audit event ids from this test use this prefix; actor ids have other prefixes.
            if (id.startsWith("aaaaaaaa-")) {
                ids.add(id);
            }
        }
        return ids;
    }

    private void ownerExecute(String sql) {
        try (Connection owner = ownerConnection();
                Statement statement = owner.createStatement()) {
            statement.execute(sql);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private Connection ownerConnection() throws Exception {
        return DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
    }
}
