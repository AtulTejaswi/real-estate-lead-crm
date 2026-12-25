package com.example.crm.notification;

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
 * Phase 5 integration gate for TASK-05 (in-app reminders): due and overdue follow-up reminders,
 * visit reminders, phone-number masking, idempotent re-generation (simulating a restart), mark-as-
 * read and user isolation.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class NotificationReminderTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111181");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777731");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222801");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222802");
    private static final UUID OTHER_AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222803");
    private static final UUID SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333381");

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
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent2@acme.test', 'Priya Menon', '%s', 'ACTIVE', '%s')
                """.formatted(
                        ADMIN_ID, ORG_ID, hash, AGENT_ID, ORG_ID, hash, TEAM_A, OTHER_AGENT_ID, ORG_ID, hash, TEAM_A));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(ORG_ID, ADMIN_ID, ORG_ID, AGENT_ID, ORG_ID, OTHER_AGENT_ID));
        ownerExecute("INSERT INTO lead_source (id, organization_id, name, active) VALUES ('%s', '%s', 'Website', true)"
                .formatted(SOURCE_ID, ORG_ID));
    }

    @Test
    void generatesDueOverdueAndVisitRemindersWithoutPhoneNumbers() throws Exception {
        String agent = token(AGENT_ID, "AGENT");
        String otherAgent = token(OTHER_AGENT_ID, "AGENT");
        Instant now = Instant.now();
        ZoneId zone = ZoneId.of("Asia/Kolkata");
        ZonedDateTime local = ZonedDateTime.ofInstant(now, zone);
        Instant startOfToday = local.toLocalDate().atStartOfDay(zone).toInstant();

        // The lead name itself contains a phone-like number to prove masking.
        String leadId = createLead(agent, "Lead 9876500021", "9876500021");

        String overdueAt = startOfToday.minusSeconds(3600).toString();
        String dueTodayAt = startOfToday.plusSeconds(60).toString();
        // Make sure "today" is not already over in Kolkata; if it is, a due time just after start
        // still counts as overdue in the past, so use the later of now and start of today.
        if (now.isBefore(startOfToday.plusSeconds(120))) {
            dueTodayAt = now.plusSeconds(60).toString();
        }

        createTask(agent, leadId, overdueAt, "notif-key-overdue-001");
        createTask(agent, leadId, dueTodayAt, "notif-key-due-0000001");
        createTask(agent, leadId, "2099-01-01T10:00:00Z", "notif-key-upcoming-01");
        createVisit(agent, leadId, now.plusSeconds(3600).toString(), "notif-key-visit-0001");

        HttpResponse<String> first = get("/api/v1/notifications?size=100", agent);
        assertThat(first.statusCode()).as(first.body()).isEqualTo(200);
        assertThat(first.body())
                .contains("FOLLOW_UP_OVERDUE")
                .contains("FOLLOW_UP_DUE")
                .contains("VISIT_REMINDER")
                .doesNotContain("+919876500021")
                .doesNotContain("9876500021");
        assertThat(count("SELECT count(*) FROM notification")).isEqualTo(3);

        // Regenerating on the next read (or after an app/API restart) does not duplicate rows.
        HttpResponse<String> second = get("/api/v1/notifications?size=100", agent);
        assertThat(second.statusCode()).isEqualTo(200);
        assertThat(count("SELECT count(*) FROM notification")).isEqualTo(3);

        // Another user does not see these notifications.
        HttpResponse<String> other = get("/api/v1/notifications", otherAgent);
        assertThat(other.statusCode()).isEqualTo(200);
        assertThat(other.body()).contains("\"totalElements\":0");

        // Mark one as read; unreadOnly hides it afterwards.
        String notificationId = extractField(first.body(), "id");
        HttpResponse<String> read = call("POST", "/api/v1/notifications/" + notificationId + "/read", agent);
        assertThat(read.statusCode()).isEqualTo(204);
        HttpResponse<String> unread = get("/api/v1/notifications?unreadOnly=true&size=100", agent);
        assertThat(unread.statusCode()).isEqualTo(200);
        assertThat(unread.body()).doesNotContain(notificationId).contains("\"totalElements\":2");
        assertThat(call("POST", "/api/v1/notifications/" + notificationId + "/read", otherAgent)
                        .statusCode())
                .isEqualTo(404);
    }

    @Test
    void maskReplacesPhoneLikeSequences() {
        assertThat(NotificationService.mask("Call Ravi on +91 98765 43210 today"))
                .isEqualTo("Call Ravi on [number hidden] today");
        assertThat(NotificationService.mask("Follow-up due for Ravi Kumar (CALL)"))
                .isEqualTo("Follow-up due for Ravi Kumar (CALL)");
    }

    private String createLead(String bearer, String name, String phone) throws Exception {
        HttpResponse<String> response = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"" + name + "\",\"phone\":\"" + phone + "\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                bearer,
                "lead-notif-key-" + phone);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(201);
        return extractField(response.body(), "id");
    }

    private void createTask(String bearer, String leadId, String dueAt, String key) throws Exception {
        HttpResponse<String> response = call(
                "POST",
                "/api/v1/follow-ups",
                "{\"leadId\":\"" + leadId + "\",\"type\":\"CALL\",\"dueAt\":\"" + dueAt + "\",\"confirmPastDue\":true}",
                bearer,
                key);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(201);
    }

    private void createVisit(String bearer, String leadId, String scheduledAt, String key) throws Exception {
        HttpResponse<String> response = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + leadId + "\",\"agentId\":\"" + AGENT_ID + "\",\"scheduledAt\":\"" + scheduledAt
                        + "\",\"location\":\"Pune\"}",
                bearer,
                key);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(201);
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

    private HttpResponse<String> call(String method, String path, String bearer) throws Exception {
        return call(method, path, null, bearer, null);
    }

    private HttpResponse<String> call(String method, String path, String body, String bearer, String idempotencyKey)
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
