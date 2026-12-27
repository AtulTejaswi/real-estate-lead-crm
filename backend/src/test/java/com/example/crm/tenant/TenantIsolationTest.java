package com.example.crm.tenant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.example.crm.identity.PasswordHasher;
import com.example.crm.shared.security.JwtService;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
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
 * Phase 2 S7 tenant isolation gate. Cross-tenant ids return 404 on every target route, list
 * endpoints are tenant-scoped, raw crm_app queries see zero rows without tenant context, login is
 * organisation-scoped, and audit rows are append-only for the runtime login.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class TenantIsolationTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String APP_PASSWORD = "crm_app_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";

    private static final UUID ORG_ONE = UUID.fromString("11111111-1111-7111-8111-111111111121");
    private static final UUID ORG_TWO = UUID.fromString("11111111-1111-7111-8111-111111111122");
    private static final UUID TEAM_ONE_A = UUID.fromString("77777777-7777-7777-8777-777777777781");
    private static final UUID TEAM_ONE_B = UUID.fromString("77777777-7777-7777-8777-777777777782");
    private static final UUID TEAM_TWO = UUID.fromString("77777777-7777-7777-8777-777777777783");

    private static final UUID ADMIN_ONE = UUID.fromString("22222222-2222-7222-8222-222222222301");
    private static final UUID MANAGER_ONE = UUID.fromString("22222222-2222-7222-8222-222222222302");
    private static final UUID AGENT_ONE_A = UUID.fromString("22222222-2222-7222-8222-222222222303");
    private static final UUID AGENT_ONE_B = UUID.fromString("22222222-2222-7222-8222-222222222304");
    private static final UUID ADMIN_TWO = UUID.fromString("22222222-2222-7222-8222-222222222305");
    private static final UUID AGENT_TWO = UUID.fromString("22222222-2222-7222-8222-222222222306");

    @Container
    static PostgreSQLContainer<?> postgres =
            new PostgreSQLContainer<>(DockerImageName.parse("postgres:18")).withInitScript("db/test-roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "crm_app");
        registry.add("spring.datasource.password", () -> APP_PASSWORD);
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
                """.formatted(ORG_ONE, ORG_TWO));
        ownerExecute("""
                INSERT INTO team (id, organization_id, name) VALUES
                    ('%s', '%s', 'Team One A'),
                    ('%s', '%s', 'Team One B'),
                    ('%s', '%s', 'Team Two')
                """.formatted(TEAM_ONE_A, ORG_ONE, TEAM_ONE_B, ORG_ONE, TEAM_TWO, ORG_TWO));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id) VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent-a@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent-b@acme.test', 'Neha Patel', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'admin@other.test', 'Other Admin', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'agent@other.test', 'Other Agent', '%s', 'ACTIVE', '%s')
                """.formatted(
                        ADMIN_ONE,
                        ORG_ONE,
                        hash,
                        MANAGER_ONE,
                        ORG_ONE,
                        hash,
                        TEAM_ONE_A,
                        AGENT_ONE_A,
                        ORG_ONE,
                        hash,
                        TEAM_ONE_A,
                        AGENT_ONE_B,
                        ORG_ONE,
                        hash,
                        TEAM_ONE_B,
                        ADMIN_TWO,
                        ORG_TWO,
                        hash,
                        AGENT_TWO,
                        ORG_TWO,
                        hash,
                        TEAM_TWO));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(
                        ORG_ONE, ADMIN_ONE,
                        ORG_ONE, MANAGER_ONE,
                        ORG_ONE, AGENT_ONE_A,
                        ORG_ONE, AGENT_ONE_B,
                        ORG_TWO, ADMIN_TWO,
                        ORG_TWO, AGENT_TWO));
        insertAudit(UUID.fromString("aaaaaaaa-aaaa-7aaa-8aaa-aaaaaaaaaaa1"), ORG_ONE, ADMIN_ONE, "ORG_ONE_EVENT");
        insertAudit(UUID.fromString("aaaaaaaa-aaaa-7aaa-8aaa-aaaaaaaaaaa2"), ORG_TWO, ADMIN_TWO, "ORG_TWO_EVENT");
    }

    @Test
    void listEndpointsAndAuditAreTenantScoped() throws Exception {
        String adminOne = token(ADMIN_ONE, ORG_ONE, "ADMIN");
        String managerOne = token(MANAGER_ONE, ORG_ONE, "MANAGER");
        String adminTwo = token(ADMIN_TWO, ORG_TWO, "ADMIN");

        HttpResponse<String> usersOne = get("/api/v1/users?size=100", adminOne);
        assertThat(usersOne.statusCode()).isEqualTo(200);
        assertThat(usersOne.body())
                .contains("admin@acme.test", "agent-a@acme.test", "agent-b@acme.test")
                .doesNotContain("admin@other.test", "agent@other.test");

        HttpResponse<String> usersTwo = get("/api/v1/users?size=100", adminTwo);
        assertThat(usersTwo.statusCode()).isEqualTo(200);
        assertThat(usersTwo.body())
                .contains("admin@other.test", "agent@other.test")
                .doesNotContain("admin@acme.test", "agent-a@acme.test");

        HttpResponse<String> managerUsers = get("/api/v1/users?size=100", managerOne);
        assertThat(managerUsers.statusCode()).isEqualTo(200);
        assertThat(managerUsers.body()).contains("agent-a@acme.test").doesNotContain("agent-b@acme.test");

        HttpResponse<String> teamsOne = get("/api/v1/teams", adminOne);
        assertThat(teamsOne.statusCode()).isEqualTo(200);
        assertThat(teamsOne.body()).contains("Team One A", "Team One B").doesNotContain("Team Two");

        HttpResponse<String> teamsTwo = get("/api/v1/teams", adminTwo);
        assertThat(teamsTwo.statusCode()).isEqualTo(200);
        assertThat(teamsTwo.body()).contains("Team Two").doesNotContain("Team One A");

        HttpResponse<String> auditOne = get("/api/v1/audit-events", adminOne);
        assertThat(auditOne.statusCode()).isEqualTo(200);
        assertThat(auditOne.body()).contains("ORG_ONE_EVENT").doesNotContain("ORG_TWO_EVENT");

        HttpResponse<String> auditTwo = get("/api/v1/audit-events", adminTwo);
        assertThat(auditTwo.statusCode()).isEqualTo(200);
        assertThat(auditTwo.body()).contains("ORG_TWO_EVENT").doesNotContain("ORG_ONE_EVENT");
    }

    @Test
    void crossTenantIdsReturn404OnEveryTargetRoute() throws Exception {
        String adminOne = token(ADMIN_ONE, ORG_ONE, "ADMIN");
        String adminTwo = token(ADMIN_TWO, ORG_TWO, "ADMIN");
        String managerOne = token(MANAGER_ONE, ORG_ONE, "MANAGER");
        String agentOneA = token(AGENT_ONE_A, ORG_ONE, "AGENT");

        // Each Admin cannot see or change the other organisation's records on any target route.
        assertCrossTenantTargets(adminOne, AGENT_TWO, TEAM_TWO);
        assertCrossTenantTargets(adminTwo, AGENT_ONE_A, TEAM_ONE_A);

        // Manager and Agent scopes do not cross team or tenant boundaries.
        assertStatus(404, "GET", "/api/v1/users/" + AGENT_ONE_B, null, null, managerOne);
        assertStatus(404, "GET", "/api/v1/users/" + AGENT_TWO, null, null, managerOne);
        assertStatus(404, "GET", "/api/v1/users/" + AGENT_ONE_B, null, null, agentOneA);
        assertStatus(404, "GET", "/api/v1/users/" + AGENT_TWO, null, null, agentOneA);
    }

    private record Call(String method, String path, String body, String ifMatch) {}

    private void assertCrossTenantTargets(String admin, UUID userId, UUID teamId) throws Exception {
        List<Call> calls = List.of(
                new Call("GET", "/api/v1/users/" + userId, null, null),
                new Call("PATCH", "/api/v1/users/" + userId, "{\"name\":\"Hack\"}", "\"0\""),
                new Call("POST", "/api/v1/users/" + userId + "/activate", null, "\"0\""),
                new Call("POST", "/api/v1/users/" + userId + "/deactivate", "{\"reassignToUserId\":null}", "\"0\""),
                new Call("POST", "/api/v1/users/" + userId + "/reset-link", null, null),
                new Call("PATCH", "/api/v1/teams/" + teamId, "{\"name\":\"Hack\"}", null),
                new Call("DELETE", "/api/v1/teams/" + teamId, null, null),
                new Call("GET", "/api/v1/privacy-requests/" + userId, null, null),
                new Call("PATCH", "/api/v1/privacy-requests/" + userId, "{\"outcome\":\"Hack\"}", "\"0\""));
        for (Call call : calls) {
            assertStatus(404, call.method(), call.path(), call.body(), call.ifMatch(), admin);
        }
    }

    private void assertStatus(int expected, String method, String path, String body, String ifMatch, String bearer)
            throws Exception {
        HttpResponse<String> response = send(method, path, body, bearer, ifMatch);
        assertThat(response.statusCode())
                .as(method + " " + path + " body=" + response.body())
                .isEqualTo(expected);
    }

    @Test
    void crossTenantReassigneeIsRejectedWithoutChangingTheUser() throws Exception {
        String adminOne = token(ADMIN_ONE, ORG_ONE, "ADMIN");
        HttpResponse<String> response = send(
                "POST",
                "/api/v1/users/" + AGENT_ONE_B + "/deactivate",
                "{\"reassignToUserId\":\"" + AGENT_TWO + "\"}",
                adminOne,
                "\"0\"");
        assertThat(response.statusCode()).isEqualTo(422);
        assertThat(response.body()).contains("\"code\":\"INVALID_REASSIGNEE\"");
        HttpResponse<String> stillActive = get("/api/v1/users/" + AGENT_ONE_B, adminOne);
        assertThat(stillActive.statusCode()).isEqualTo(200);
        assertThat(stillActive.body()).contains("\"status\":\"ACTIVE\"");
    }

    @Test
    void loginIsOrganisationScoped() throws Exception {
        HttpResponse<String> wrongOrg = post(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"other-realty\",\"email\":\"admin@acme.test\",\"password\":\"" + GOOD_PASSWORD
                        + "\"}");
        assertThat(wrongOrg.statusCode()).isEqualTo(401);

        HttpResponse<String> orgTwoLogin = post(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"other-realty\",\"email\":\"admin@other.test\",\"password\":\"" + GOOD_PASSWORD
                        + "\"}");
        assertThat(orgTwoLogin.statusCode()).isEqualTo(200);
        assertThat(orgTwoLogin.body()).contains("\"slug\":\"other-realty\"").doesNotContain("acme-realty");
        String accessToken = extractField(orgTwoLogin.body(), "accessToken");
        HttpResponse<String> me = get("/api/v1/me", accessToken);
        assertThat(me.statusCode()).isEqualTo(200);
        assertThat(me.body()).contains("\"slug\":\"other-realty\"").doesNotContain("acme-realty");
    }

    @Test
    void runtimeLoginSeesZeroRowsWithoutContextAndAuditIsAppendOnly() throws Exception {
        List<String> rlsTables = new ArrayList<>();
        try (Connection app = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_app", APP_PASSWORD);
                Statement statement = app.createStatement();
                ResultSet rs = statement.executeQuery("""
                        SELECT c.relname
                        FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
                        WHERE n.nspname = 'public' AND c.relkind = 'r' AND c.relrowsecurity
                        ORDER BY c.relname
                        """)) {
            while (rs.next()) {
                rlsTables.add(rs.getString(1));
            }
        }
        assertThat(rlsTables)
                .as("every tenant table with row level security must be checked for zero rows")
                .containsExactlyInAnyOrder(
                        "attachment",
                        "audit_event",
                        "export_job",
                        "follow_up_task",
                        "import_job",
                        "import_row_error",
                        "idempotency_record",
                        "lead",
                        "lead_activity",
                        "lead_assignment_history",
                        "lead_source",
                        "lead_stage_history",
                        "lost_reason",
                        "mfa_credential",
                        "mfa_recovery_code",
                        "notification",
                        "one_time_token",
                        "pipeline_stage",
                        "privacy_request",
                        "property",
                        "property_type",
                        "refresh_session",
                        "round_robin_state",
                        "saved_view",
                        "site_visit",
                        "tag",
                        "team",
                        "user_account",
                        "user_role");

        try (Connection app = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_app", APP_PASSWORD)) {
            for (String table : rlsTables) {
                try (Statement statement = app.createStatement();
                        ResultSet rs = statement.executeQuery("SELECT count(*) FROM " + table)) {
                    rs.next();
                    assertThat(rs.getLong(1))
                            .as("rows visible in " + table + " without context")
                            .isZero();
                }
            }
        }

        try (Connection app = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_app", APP_PASSWORD)) {
            app.setAutoCommit(false);
            setContext(app, ORG_ONE);
            assertThat(count(app, "SELECT count(*) FROM user_account")).isEqualTo(4);
            assertThat(count(app, "SELECT count(*) FROM team")).isEqualTo(2);
            assertThat(count(app, "SELECT count(*) FROM audit_event")).isEqualTo(1);
        }

        assertThatThrownBy(() -> appExecute("UPDATE audit_event SET action = 'HACKED'"))
                .isInstanceOf(SQLException.class)
                .hasMessageContaining("permission denied");
        assertThatThrownBy(() -> appExecute("DELETE FROM audit_event"))
                .isInstanceOf(SQLException.class)
                .hasMessageContaining("permission denied");

        try (Connection app = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_app", APP_PASSWORD)) {
            app.setAutoCommit(false);
            setContext(app, ORG_ONE);
            assertThat(count(app, "SELECT count(*) FROM audit_event")).isEqualTo(1);
            assertThat(count(app, "SELECT count(*) FROM audit_event WHERE action = 'ORG_ONE_EVENT'"))
                    .isEqualTo(1);
        }
    }

    private static void setContext(Connection app, UUID orgId) throws SQLException {
        try (PreparedStatement setContext = app.prepareStatement("SELECT set_config('app.organization_id', ?, true)")) {
            setContext.setString(1, orgId.toString());
            try (ResultSet rs = setContext.executeQuery()) {
                rs.next();
            }
        }
    }

    private void appExecute(String sql) throws Exception {
        try (Connection app = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_app", APP_PASSWORD)) {
            app.setAutoCommit(false);
            try {
                setContext(app, ORG_ONE);
                try (Statement statement = app.createStatement()) {
                    statement.executeUpdate(sql);
                }
                app.commit();
            } catch (SQLException e) {
                app.rollback();
                throw e;
            }
        }
    }

    private static long count(Connection connection, String sql) throws SQLException {
        try (Statement statement = connection.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            rs.next();
            return rs.getLong(1);
        }
    }

    private void insertAudit(UUID id, UUID orgId, UUID actorId, String action) {
        ownerExecute("""
                INSERT INTO audit_event
                    (id, organization_id, actor_user_id, actor_type, action, entity_type, entity_id,
                     occurred_at, ip, user_agent, trace_id, details)
                VALUES ('%s', '%s', '%s', 'USER', '%s', 'user', '%s', '%s'::timestamptz,
                        '10.0.0.5'::inet, 'test-agent', 'trace-s7', '{}'::jsonb)
                """.formatted(id, orgId, actorId, action, actorId, Instant.now()));
    }

    private String token(UUID userId, UUID orgId, String role) {
        return jwtService.generateAccessToken(userId, orgId, role, 0, UUID.randomUUID());
    }

    private HttpResponse<String> get(String path, String bearer) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .GET();
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> post(String path, String body) throws Exception {
        HttpRequest request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build();
        return http.send(request, HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> send(String method, String path, String body, String bearer, String ifMatch)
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
        builder.method(method, publisher);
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

    private void ownerExecute(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement()) {
            statement.execute(sql);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
