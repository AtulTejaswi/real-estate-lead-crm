package com.example.crm.task;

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
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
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
 * Phase 5 integration gate for TASK-01..04: create with past-due confirmation, Today/Overdue/
 * Upcoming views at midnight boundaries in the organisation timezone, reschedule, complete with
 * outcome and next task, cancel with reason, scope and timeline entries.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class FollowUpHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111161");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777711");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222601");
    private static final UUID MANAGER_ID = UUID.fromString("22222222-2222-7222-8222-222222222602");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222603");
    private static final UUID OTHER_AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222604");
    private static final UUID SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333361");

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
        ownerExecute("INSERT INTO organization (id, name, slug, timezone) "
                + "VALUES ('%s', 'Acme Realty', 'acme-realty', 'Asia/Kolkata')".formatted(ORG_ID));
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
    void createValidatesPastDueAndIsIdempotent() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        String leadId = createLead(admin, "9876500001");

        HttpResponse<String> missingType = call(
                "POST",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + leadId + "\",\"dueAt\":\"2099-01-01T10:00:00Z\"}",
                admin,
                null,
                "followup-key-missing-type-01");
        assertThat(missingType.statusCode()).isEqualTo(422);

        HttpResponse<String> pastDue = call(
                "POST",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + leadId + "\",\"type\":\"CALL\",\"dueAt\":\"2020-01-01T10:00:00Z\"}",
                admin,
                null,
                "followup-key-past-due-0001");
        assertThat(pastDue.statusCode()).isEqualTo(422);
        assertThat(pastDue.body()).contains("PAST_DUE_CONFIRMATION_REQUIRED");

        String body = "{\"leadId\":\"" + leadId + "\",\"type\":\"CALL\",\"dueAt\":\"2099-01-01T10:00:00Z\","
                + "\"assigneeId\":\"" + AGENT_ID + "\",\"notes\":\"Call about 2 BHK\"}";
        HttpResponse<String> created =
                call("POST", "/api/v1/follow-ups", body, admin, null, "followup-key-create-0001");
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        assertThat(created.headers().firstValue("ETag")).hasValue("\"0\"");
        assertThat(created.body())
                .contains("\"type\":\"CALL\"")
                .contains("\"status\":\"OPEN\"")
                .contains("\"name\":\"Ravi Kumar\"")
                .contains("\"leadNumber\":\"L-");
        String taskId = extractField(created.body(), "id");

        HttpResponse<String> repeated =
                call("POST", "/api/v1/follow-ups", body, admin, null, "followup-key-create-0001");
        assertThat(repeated.statusCode()).as(repeated.body()).isEqualTo(201);
        assertThat(extractField(repeated.body(), "id")).isEqualTo(taskId);
        assertThat(count("SELECT count(*) FROM follow_up_task")).isEqualTo(1);
        assertThat(count("SELECT count(*) FROM lead_activity WHERE lead_id = '" + leadId
                        + "' AND type = 'FOLLOW_UP_CREATED'"))
                .isEqualTo(1);
        assertThat(count("SELECT count(*) FROM lead WHERE id = '" + leadId + "' AND next_follow_up_at IS NOT NULL"))
                .isEqualTo(1);

        HttpResponse<String> confirmedPast = call(
                "POST",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + leadId + "\",\"type\":\"CALL\",\"dueAt\":\"2020-01-01T10:00:00Z\","
                        + "\"confirmPastDue\":true}",
                admin,
                null,
                "followup-key-past-due-0002");
        assertThat(confirmedPast.statusCode()).as(confirmedPast.body()).isEqualTo(201);

        // Scope: another agent cannot see or change the task.
        String agent = token(AGENT_ID, "AGENT");
        String otherAgent = token(OTHER_AGENT_ID, "AGENT");
        assertThat(get("/api/v1/follow-ups/" + taskId, agent).statusCode()).isEqualTo(200);
        assertThat(get("/api/v1/follow-ups/" + taskId, otherAgent).statusCode()).isEqualTo(404);
        assertThat(call(
                                "POST",
                                "/api/v1/follow-ups/" + taskId + "/cancel",
                                "{\"reason\":\"Hack\"}",
                                otherAgent,
                                "\"0\"",
                                null)
                        .statusCode())
                .isEqualTo(404);
    }

    @Test
    void viewsRespectOrganisationTimezoneMidnightBoundaries() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        String leadId = createLead(admin, "9876500002");
        String lead2 = createLead(admin, "9876500003");

        ZoneId zone = ZoneId.of("Asia/Kolkata");
        ZonedDateTime nowLocal = ZonedDateTime.now(zone);
        Instant startOfToday = nowLocal.toLocalDate().atStartOfDay(zone).toInstant();
        Instant startOfTomorrow =
                nowLocal.toLocalDate().plusDays(1).atStartOfDay(zone).toInstant();

        // One minute before midnight yesterday = overdue; one minute after midnight = today;
        // one minute before midnight tomorrow = today; one minute after midnight = upcoming.
        String overdueAt = startOfToday.minusSeconds(60).toString();
        String earlyToday = startOfToday.plusSeconds(60).toString();
        String lateToday = startOfTomorrow.minusSeconds(60).toString();
        String upcoming = startOfTomorrow.plusSeconds(60).toString();

        String overdueId = createTask(admin, leadId, overdueAt, "key-overdue-00001", true);
        String earlyId = createTask(admin, leadId, earlyToday, "key-early-0000001", true);
        String lateId = createTask(admin, lead2, lateToday, "key-late-00000001");
        String upcomingId = createTask(admin, lead2, upcoming, "key-upcoming-0001");

        assertThat(ids(get("/api/v1/follow-ups?view=overdue&size=100", admin))).containsExactly(overdueId);
        assertThat(ids(get("/api/v1/follow-ups?view=today&size=100", admin)))
                .containsExactlyInAnyOrder(earlyId, lateId);
        assertThat(ids(get("/api/v1/follow-ups?view=upcoming&size=100", admin))).containsExactly(upcomingId);
        assertThat(ids(get("/api/v1/follow-ups?view=overdue&size=100", token(AGENT_ID, "AGENT"))))
                .isEmpty();
    }

    @Test
    void rescheduleCompleteNextAndCancelKeepHistory() throws Exception {
        String agent = token(AGENT_ID, "AGENT");
        String leadId = createLead(agent, "9876500004");
        String taskId = createTask(agent, leadId, "2099-05-01T10:00:00Z", "key-history-00001");

        HttpResponse<String> noVersion = call(
                "POST",
                "/api/v1/follow-ups/" + taskId + "/reschedule",
                "{\"dueAt\":\"2099-05-02T10:00:00Z\"}",
                agent,
                null,
                null);
        assertThat(noVersion.statusCode()).isEqualTo(400);

        HttpResponse<String> rescheduled = call(
                "POST",
                "/api/v1/follow-ups/" + taskId + "/reschedule",
                "{\"dueAt\":\"2099-05-02T10:00:00Z\",\"reason\":\"Client out of town\"}",
                agent,
                "\"0\"",
                null);
        assertThat(rescheduled.statusCode()).as(rescheduled.body()).isEqualTo(200);
        assertThat(rescheduled.body())
                .contains("\"dueAt\":\"2099-05-02T10:00:00Z\"")
                .contains("\"version\":1");

        HttpResponse<String> patched = call(
                "PATCH",
                "/api/v1/follow-ups/" + taskId,
                "{\"notes\":\"Updated notes\",\"type\":\"MEETING\"}",
                agent,
                "\"1\"",
                null);
        assertThat(patched.statusCode()).as(patched.body()).isEqualTo(200);
        assertThat(patched.body()).contains("\"type\":\"MEETING\"").contains("\"version\":2");

        HttpResponse<String> completed = call(
                "POST",
                "/api/v1/follow-ups/" + taskId + "/complete",
                "{\"outcome\":\"Connected, interested\",\"note\":\"Call summary\","
                        + "\"scheduleNext\":{\"type\":\"CALL\",\"dueAt\":\"2099-05-03T10:00:00Z\"}}",
                agent,
                "\"2\"",
                null);
        assertThat(completed.statusCode()).as(completed.body()).isEqualTo(200);
        assertThat(completed.body())
                .contains("\"status\":\"COMPLETED\"")
                .contains("\"outcome\":\"Connected, interested\"")
                .contains("\"nextTask\":{");
        String nextTaskId = extractField(completed.body(), "id");
        // The first "id" in the response is the completed task; the next task is a different id.
        assertThat(nextTaskId).isNotBlank();
        assertThat(count("SELECT count(*) FROM follow_up_task WHERE lead_id = '" + leadId + "' AND status = 'OPEN'"))
                .isEqualTo(1);

        HttpResponse<String> completeAgain = call(
                "POST", "/api/v1/follow-ups/" + taskId + "/complete", "{\"outcome\":\"Again\"}", agent, "\"3\"", null);
        assertThat(completeAgain.statusCode()).isEqualTo(409);

        String nextTask =
                scalar("SELECT id::text FROM follow_up_task WHERE lead_id = '" + leadId + "' AND status = 'OPEN'");
        HttpResponse<String> cancelled = call(
                "POST",
                "/api/v1/follow-ups/" + nextTask + "/cancel",
                "{\"reason\":\"Client converted elsewhere\"}",
                agent,
                "\"0\"",
                null);
        assertThat(cancelled.statusCode()).as(cancelled.body()).isEqualTo(200);
        assertThat(cancelled.body())
                .contains("\"status\":\"CANCELLED\"")
                .contains("\"cancelledReason\":\"Client converted elsewhere\"");
        assertThat(count("SELECT count(*) FROM follow_up_task WHERE lead_id = '" + leadId + "'"))
                .isEqualTo(2);

        // History stays in the timeline, newest first.
        HttpResponse<String> timeline = get("/api/v1/leads/" + leadId + "/activities?limit=100", agent);
        assertThat(timeline.statusCode()).isEqualTo(200);
        assertThat(timeline.body())
                .contains("FOLLOW_UP_CREATED")
                .contains("FOLLOW_UP_RESCHEDULED")
                .contains("FOLLOW_UP_COMPLETED")
                .contains("FOLLOW_UP_CANCELLED");
        // The lead has no open task left, so the next-action flag is cleared.
        assertThat(count("SELECT count(*) FROM lead WHERE id = '" + leadId + "' AND next_follow_up_at IS NULL"))
                .isEqualTo(1);
    }

    private String createLead(String bearer, String phone) throws Exception {
        HttpResponse<String> response = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Follow Lead " + phone + "\",\"phone\":\"" + phone + "\",\"sourceId\":\"" + SOURCE_ID
                        + "\"}",
                bearer,
                null,
                "lead-followup-key-" + phone);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(201);
        return extractField(response.body(), "id");
    }

    private String createTask(String bearer, String leadId, String dueAt, String key) throws Exception {
        return createTask(bearer, leadId, dueAt, key, false);
    }

    private String createTask(String bearer, String leadId, String dueAt, String key, boolean confirmPastDue)
            throws Exception {
        HttpResponse<String> response = call(
                "POST",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + leadId + "\",\"type\":\"CALL\",\"dueAt\":\"" + dueAt + "\""
                        + (confirmPastDue ? ",\"confirmPastDue\":true" : "") + "}",
                bearer,
                null,
                key);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(201);
        return extractField(response.body(), "id");
    }

    private java.util.List<String> ids(HttpResponse<String> response) {
        assertThat(response.statusCode()).as(response.body()).isEqualTo(200);
        java.util.List<String> result = new java.util.ArrayList<>();
        java.util.regex.Matcher matcher =
                java.util.regex.Pattern.compile("\"id\":\"([^\"]+)\",\"lead\":").matcher(response.body());
        while (matcher.find()) {
            result.add(matcher.group(1));
        }
        return result;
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

    private String scalar(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            rs.next();
            return rs.getString(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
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
