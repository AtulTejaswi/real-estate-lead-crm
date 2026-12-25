package com.example.crm.visit;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.crm.identity.PasswordHasher;
import com.example.crm.shared.security.JwtService;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;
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
 * Phase 5 integration gate for VISIT-01 and VISIT-02: scheduling with an optional property,
 * agent overlap warning and confirmation, reschedule/cancel/complete/no-show outcomes with
 * feedback, scope and timeline entries.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class VisitHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111171");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777721");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222701");
    private static final UUID MANAGER_ID = UUID.fromString("22222222-2222-7222-8222-222222222702");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222703");
    private static final UUID OTHER_AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222704");
    private static final UUID SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333371");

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
        ownerExecute(
                "INSERT INTO team (id, organization_id, name) VALUES ('%s', '%s', 'Team A')".formatted(TEAM_A, ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id) VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent2@acme.test', 'Priya Menon', '%s', 'ACTIVE', '%s')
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
                        OTHER_AGENT_ID,
                        ORG_ID,
                        hash,
                        TEAM_A));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(ORG_ID, ADMIN_ID, ORG_ID, MANAGER_ID, ORG_ID, AGENT_ID, ORG_ID, OTHER_AGENT_ID));
        ownerExecute("INSERT INTO lead_source (id, organization_id, name, active) VALUES ('%s', '%s', 'Website', true)"
                .formatted(SOURCE_ID, ORG_ID));
    }

    @Test
    void scheduleWarnsOnOverlapAndRecordsOutcomeInTimeline() throws Exception {
        String agent = token(AGENT_ID, "AGENT");
        String otherAgent = token(OTHER_AGENT_ID, "AGENT");
        String admin = token(ADMIN_ID, "ADMIN");
        String leadId = createLead(agent, "9876500011");

        String visitBody = "{\"leadId\":\"" + leadId + "\",\"agentId\":\"" + AGENT_ID
                + "\",\"scheduledAt\":\"2099-06-01T10:00:00Z\",\"location\":\"Pune site\","
                + "\"notes\":\"Bring floor plan\"}";
        HttpResponse<String> created =
                call("POST", "/api/v1/site-visits", visitBody, agent, null, "visit-key-create-0001");
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        assertThat(created.body())
                .contains("\"status\":\"SCHEDULED\"")
                .contains("\"location\":\"Pune site\"")
                .contains("\"property\":null");
        String visitId = extractField(created.body(), "id");

        HttpResponse<String> repeated =
                call("POST", "/api/v1/site-visits", visitBody, agent, null, "visit-key-create-0001");
        assertThat(repeated.statusCode()).as(repeated.body()).isEqualTo(201);
        assertThat(extractField(repeated.body(), "id")).isEqualTo(visitId);
        assertThat(count("SELECT count(*) FROM site_visit")).isEqualTo(1);

        // VISIT-01: same agent within one hour needs confirmOverlap=true.
        HttpResponse<String> overlap = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + leadId + "\",\"agentId\":\"" + AGENT_ID
                        + "\",\"scheduledAt\":\"2099-06-01T10:30:00Z\",\"location\":\"Pune site 2\"}",
                agent,
                null,
                "visit-key-overlap-0001");
        assertThat(overlap.statusCode()).isEqualTo(422);
        assertThat(overlap.body()).contains("AGENT_TIME_OVERLAP");

        HttpResponse<String> overlapConfirmed = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + leadId + "\",\"agentId\":\"" + AGENT_ID
                        + "\",\"scheduledAt\":\"2099-06-01T10:30:00Z\",\"location\":\"Pune site 2\","
                        + "\"confirmOverlap\":true}",
                agent,
                null,
                "visit-key-overlap-0002");
        assertThat(overlapConfirmed.statusCode()).as(overlapConfirmed.body()).isEqualTo(201);
        String overlapVisitId = extractField(overlapConfirmed.body(), "id");

        // A different agent at the same time is not an overlap.
        String lead2 = createLead(agent, "9876500012");
        HttpResponse<String> otherAgentVisit = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + lead2 + "\",\"agentId\":\"" + OTHER_AGENT_ID
                        + "\",\"scheduledAt\":\"2099-06-01T10:00:00Z\",\"location\":\"Pune site 3\"}",
                admin,
                null,
                "visit-key-other-agent-01");
        assertThat(otherAgentVisit.statusCode()).as(otherAgentVisit.body()).isEqualTo(201);
        String otherVisitId = extractField(otherAgentVisit.body(), "id");

        // Scope: the other agent cannot see this visit.
        assertThat(get("/api/v1/site-visits/" + visitId, otherAgent).statusCode())
                .isEqualTo(404);
        assertThat(get("/api/v1/site-visits/" + otherVisitId, otherAgent).statusCode())
                .isEqualTo(200);

        // Edit with If-Match.
        HttpResponse<String> stale = call(
                "PATCH", "/api/v1/site-visits/" + visitId, "{\"location\":\"New location\"}", agent, "\"9\"", null);
        assertThat(stale.statusCode()).isEqualTo(412);
        HttpResponse<String> patched = call(
                "PATCH", "/api/v1/site-visits/" + visitId, "{\"location\":\"New location\"}", agent, "\"0\"", null);
        assertThat(patched.statusCode()).as(patched.body()).isEqualTo(200);
        assertThat(patched.headers().firstValue("ETag")).hasValue("\"1\"");
        assertThat(patched.body()).contains("\"location\":\"New location\"");

        // VISIT-02: reschedule outcome needs a new time, then a final outcome can be recorded.
        HttpResponse<String> rescheduled = call(
                "POST",
                "/api/v1/site-visits/" + visitId + "/outcome",
                "{\"outcome\":\"RESCHEDULED\",\"feedback\":\"Client asked for next week\","
                        + "\"rescheduledAt\":\"2099-06-08T10:00:00Z\"}",
                agent,
                "\"1\"",
                null);
        assertThat(rescheduled.statusCode()).as(rescheduled.body()).isEqualTo(200);
        assertThat(rescheduled.body())
                .contains("\"status\":\"RESCHEDULED\"")
                .contains("\"scheduledAt\":\"2099-06-08T10:00:00Z\"")
                .contains("\"feedback\":\"Client asked for next week\"");

        HttpResponse<String> completed = call(
                "POST",
                "/api/v1/site-visits/" + visitId + "/outcome",
                "{\"outcome\":\"COMPLETED\",\"feedback\":\"Liked the flat\"}",
                agent,
                "\"2\"",
                null);
        assertThat(completed.statusCode()).as(completed.body()).isEqualTo(200);
        assertThat(completed.body()).contains("\"status\":\"COMPLETED\"").contains("\"outcomeAt\":\"");
        HttpResponse<String> finalAgain = call(
                "POST",
                "/api/v1/site-visits/" + visitId + "/outcome",
                "{\"outcome\":\"NO_SHOW\"}",
                agent,
                "\"3\"",
                null);
        assertThat(finalAgain.statusCode()).isEqualTo(409);

        HttpResponse<String> cancelVisit = call(
                "POST",
                "/api/v1/site-visits/" + overlapVisitId + "/outcome",
                "{\"outcome\":\"CANCELLED\"}",
                agent,
                "\"0\"",
                null);
        assertThat(cancelVisit.statusCode()).as(cancelVisit.body()).isEqualTo(200);
        assertThat(cancelVisit.body()).contains("\"status\":\"CANCELLED\"");

        HttpResponse<String> noShowVisit = call(
                "POST",
                "/api/v1/site-visits/" + otherVisitId + "/outcome",
                "{\"outcome\":\"NO_SHOW\"}",
                otherAgent,
                "\"0\"",
                null);
        assertThat(noShowVisit.statusCode()).as(noShowVisit.body()).isEqualTo(200);
        assertThat(noShowVisit.body()).contains("\"status\":\"NO_SHOW\"");

        // Results are filterable for reports and appear in the lead timeline.
        HttpResponse<String> completedList = get("/api/v1/site-visits?status=COMPLETED", admin);
        assertThat(completedList.statusCode()).isEqualTo(200);
        assertThat(completedList.body()).contains(visitId).doesNotContain(overlapVisitId);

        HttpResponse<String> timeline = get("/api/v1/leads/" + leadId + "/activities?limit=100", agent);
        assertThat(timeline.statusCode()).isEqualTo(200);
        assertThat(timeline.body())
                .contains("VISIT_SCHEDULED")
                .contains("VISIT_OUTCOME")
                .contains("COMPLETED");
    }

    @Test
    void agentCannotScheduleForAnotherAgent() throws Exception {
        String agent = token(AGENT_ID, "AGENT");
        String leadId = createLead(agent, "9876500013");
        HttpResponse<String> response = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + leadId + "\",\"agentId\":\"" + OTHER_AGENT_ID
                        + "\",\"scheduledAt\":\"2099-07-01T10:00:00Z\",\"location\":\"Pune\"}",
                agent,
                null,
                "visit-key-scope-00001");
        assertThat(response.statusCode()).isEqualTo(422);
        assertThat(response.body()).contains("VALIDATION_FAILED");
    }

    private String createLead(String bearer, String phone) throws Exception {
        HttpResponse<String> response = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Visit Lead " + phone + "\",\"phone\":\"" + phone + "\",\"sourceId\":\"" + SOURCE_ID
                        + "\"}",
                bearer,
                null,
                "lead-visit-key-" + phone);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(201);
        return extractField(response.body(), "id");
    }

    private String token(UUID userId, String role) {
        return jwtService.generateAccessToken(userId, ORG_ID, role, 0, UUID.randomUUID());
    }

    private HttpResponse<String> get(String path, String bearer) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .GET();
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> call(
            String method, String path, String body, String bearer, String ifMatch, String idempotencyKey)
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
        builder.method(method, publisher);
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private static String extractField(String json, String field) {
        String search = "\"" + field + "\":\"";
        int start = json.indexOf(search);
        if (start < 0) return "";
        start += search.length();
        int end = json.indexOf('"', start);
        return json.substring(start, end);
    }

    private long count(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            rs.next();
            return rs.getLong(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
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
