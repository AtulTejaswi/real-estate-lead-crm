package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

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
 * Phase 3 integration gate: LEAD-01 to 05, 09, 11, 12. Validation, phone normalisation, scope,
 * concurrency, idempotency, duplicate warning, lifecycle actions and the timeline.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class LeadHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111151");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777701");
    private static final UUID TEAM_B = UUID.fromString("77777777-7777-7777-8777-777777777702");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222501");
    private static final UUID MANAGER_A_ID = UUID.fromString("22222222-2222-7222-8222-222222222502");
    private static final UUID AGENT_A1_ID = UUID.fromString("22222222-2222-7222-8222-222222222503");
    private static final UUID AGENT_A2_ID = UUID.fromString("22222222-2222-7222-8222-222222222504");
    private static final UUID AGENT_B_ID = UUID.fromString("22222222-2222-7222-8222-222222222505");
    private static final UUID SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333351");
    private static final UUID STAGE_NEW_ID = UUID.fromString("44444444-4444-7444-8444-444444444451");
    private static final UUID STAGE_WON_ID = UUID.fromString("44444444-4444-7444-8444-444444444452");
    private static final UUID STAGE_LOST_ID = UUID.fromString("44444444-4444-7444-8444-444444444453");
    private static final UUID LOST_REASON_ID = UUID.fromString("55555555-5555-7555-8555-555555555551");
    private static final UUID TAG_ID = UUID.fromString("66666666-6666-7666-8666-666666666651");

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
                    ('%s', '%s', 'Team B')
                """.formatted(TEAM_A, ORG_ID, TEAM_B, ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id) VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'manager-a@acme.test', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent-a1@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent-a2@acme.test', 'Priya Menon', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent-b@acme.test', 'Neha Patel', '%s', 'ACTIVE', '%s')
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
                        AGENT_B_ID,
                        ORG_ID,
                        hash,
                        TEAM_B));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(
                        ORG_ID, ADMIN_ID,
                        ORG_ID, MANAGER_A_ID,
                        ORG_ID, AGENT_A1_ID,
                        ORG_ID, AGENT_A2_ID,
                        ORG_ID, AGENT_B_ID));
        ownerExecute("""
                INSERT INTO lead_source (id, organization_id, name, active) VALUES
                    ('%s', '%s', 'Website', true)
                """.formatted(SOURCE_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO pipeline_stage (id, organization_id, name, category, position, active, requires_lost_reason) VALUES
                    ('%s', '%s', 'New', 'OPEN', 0, true, false),
                    ('%s', '%s', 'Converted', 'WON', 1, true, false),
                    ('%s', '%s', 'Lost', 'LOST', 2, true, true)
                """.formatted(
                        STAGE_NEW_ID, ORG_ID,
                        STAGE_WON_ID, ORG_ID,
                        STAGE_LOST_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO lost_reason (id, organization_id, name, active) VALUES
                    ('%s', '%s', 'Budget mismatch', true)
                """.formatted(LOST_REASON_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO tag (id, organization_id, name, active) VALUES
                    ('%s', '%s', 'Hot', true)
                """.formatted(TAG_ID, ORG_ID));
    }

    @Test
    void createValidatesNormalisesAndIsIdempotent() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");

        HttpResponse<String> missingSource = call(
                "POST", "/api/v1/leads", "{\"name\":\"No Source\",\"phone\":\"9876543210\"}", admin, null, key("a1"));
        assertThat(missingSource.statusCode()).isEqualTo(422);
        assertThat(missingSource.body()).contains("VALIDATION_FAILED");

        HttpResponse<String> badPhone = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Bad Phone\",\"phone\":\"abc\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("a2"));
        assertThat(badPhone.statusCode()).isEqualTo(422);

        String body = "{\"name\":\"Asha Lead\",\"phone\":\"98765 43210\",\"email\":\"asha@example.test\","
                + "\"sourceId\":\"" + SOURCE_ID + "\",\"priority\":\"HIGH\",\"doNotContact\":true,"
                + "\"consentStatus\":\"CONSENTED\",\"tagIds\":[\"" + TAG_ID + "\"]}";
        HttpResponse<String> created = call("POST", "/api/v1/leads", body, admin, null, key("a3"));
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        assertThat(created.headers().firstValue("ETag")).hasValue("\"0\"");
        assertThat(created.body())
                .contains("\"phone\":\"+919876543210\"")
                .contains("\"phoneRaw\":\"98765 43210\"")
                .contains("\"leadNumber\":\"L-")
                .contains("\"name\":\"Hot\"")
                .contains("\"doNotContact\":true");
        String leadId = extractField(created.body(), "id");

        HttpResponse<String> repeated = call("POST", "/api/v1/leads", body, admin, null, key("a3"));
        assertThat(repeated.statusCode()).isEqualTo(201);
        assertThat(extractField(repeated.body(), "id")).isEqualTo(leadId);
        assertThat(count("SELECT count(*) FROM lead")).isEqualTo(1);

        // LEAD-05: the same phone or email is a warning, not an error.
        HttpResponse<String> duplicate = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Second Lead\",\"phone\":\"+919876543210\",\"email\":\"ASHA@example.test\","
                        + "\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("a4"));
        assertThat(duplicate.statusCode()).as(duplicate.body()).isEqualTo(201);
        assertThat(count("SELECT count(*) FROM lead")).isEqualTo(2);

        HttpResponse<String> check =
                call("POST", "/api/v1/leads/duplicate-check", "{\"phone\":\"9876543210\"}", admin, null, null);
        assertThat(check.statusCode()).isEqualTo(200);
        assertThat(check.body()).contains("\"duplicateExists\":true").contains(leadId);
    }

    @Test
    void duplicateDetailsAreHiddenOutsideAgentScope() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        String agentA1 = token(AGENT_A1_ID, "AGENT");
        String agentA2 = token(AGENT_A2_ID, "AGENT");

        HttpResponse<String> created = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Scoped Lead\",\"phone\":\"9000000001\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                agentA1,
                null,
                key("b1"));
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        String leadId = extractField(created.body(), "id");
        assertThat(created.body())
                .contains("\"assignedUser\":{\"id\":\"" + AGENT_A1_ID + "\"")
                .contains("\"name\":\"Ravi Kumar\"");

        HttpResponse<String> hidden =
                call("POST", "/api/v1/leads/duplicate-check", "{\"phone\":\"9000000001\"}", agentA2, null, null);
        assertThat(hidden.statusCode()).isEqualTo(200);
        assertThat(hidden.body())
                .contains("\"duplicateExists\":true")
                .contains("\"outOfScopeCount\":1")
                .doesNotContain(leadId)
                .doesNotContain("Scoped Lead");

        HttpResponse<String> visible =
                call("POST", "/api/v1/leads/duplicate-check", "{\"phone\":\"9000000001\"}", admin, null, null);
        assertThat(visible.body()).contains(leadId).contains("Scoped Lead");
    }

    @Test
    void scopeConcurrencyLifecycleAndTimeline() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        String managerA = token(MANAGER_A_ID, "MANAGER");
        String agentA1 = token(AGENT_A1_ID, "AGENT");
        String agentA2 = token(AGENT_A2_ID, "AGENT");

        HttpResponse<String> created = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Lifecycle Lead\",\"phone\":\"9000000002\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                agentA1,
                null,
                key("c1"));
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        String leadId = extractField(created.body(), "id");

        // Scope: agent self only, manager own team.
        assertThat(get("/api/v1/leads/" + leadId, agentA2).statusCode()).isEqualTo(404);
        assertThat(get("/api/v1/leads/" + leadId, managerA).statusCode()).isEqualTo(200);

        // Concurrency: If-Match is required and stale versions are rejected.
        assertThat(call("PATCH", "/api/v1/leads/" + leadId, "{\"name\":\"No Version\"}", agentA1, null, null)
                        .statusCode())
                .isEqualTo(400);
        HttpResponse<String> stale =
                call("PATCH", "/api/v1/leads/" + leadId, "{\"name\":\"Stale\"}", agentA1, "\"9\"", null);
        assertThat(stale.statusCode()).isEqualTo(412);
        assertThat(stale.body()).contains("RECORD_CHANGED");
        HttpResponse<String> patched = call(
                "PATCH",
                "/api/v1/leads/" + leadId,
                "{\"name\":\"Lifecycle Patched\",\"budgetMin\":1000,\"budgetMax\":5000}",
                agentA1,
                "\"0\"",
                null);
        assertThat(patched.statusCode()).as(patched.body()).isEqualTo(200);
        assertThat(patched.headers().firstValue("ETag")).hasValue("\"1\"");

        // Archive: agents cannot; managers in scope can.
        HttpResponse<String> agentArchive =
                call("POST", "/api/v1/leads/" + leadId + "/archive", null, agentA1, "\"1\"", null);
        assertThat(agentArchive.statusCode()).isEqualTo(403);
        HttpResponse<String> archived =
                call("POST", "/api/v1/leads/" + leadId + "/archive", null, managerA, "\"1\"", null);
        assertThat(archived.statusCode()).as(archived.body()).isEqualTo(200);
        assertThat(archived.body()).contains("\"archivedAt\":\"");
        assertThat(get("/api/v1/leads", managerA).body()).doesNotContain(leadId);
        assertThat(get("/api/v1/leads?archived=true", managerA).body()).contains(leadId);
        HttpResponse<String> staleRestore =
                call("POST", "/api/v1/leads/" + leadId + "/restore", null, managerA, "\"1\"", null);
        assertThat(staleRestore.statusCode()).isEqualTo(412);
        HttpResponse<String> restored =
                call("POST", "/api/v1/leads/" + leadId + "/restore", null, managerA, "\"2\"", null);
        assertThat(restored.statusCode()).as(restored.body()).isEqualTo(200);

        // Assign: agent forbidden; manager within team allowed; other team rejected.
        assertThat(call(
                                "POST",
                                "/api/v1/leads/" + leadId + "/assign",
                                "{\"assigneeId\":\"" + AGENT_A2_ID + "\"}",
                                agentA1,
                                "\"3\"",
                                null)
                        .statusCode())
                .isEqualTo(403);
        HttpResponse<String> otherTeam = call(
                "POST",
                "/api/v1/leads/" + leadId + "/assign",
                "{\"assigneeId\":\"" + AGENT_B_ID + "\"}",
                managerA,
                "\"3\"",
                null);
        assertThat(otherTeam.statusCode()).isEqualTo(422);
        HttpResponse<String> assigned = call(
                "POST",
                "/api/v1/leads/" + leadId + "/assign",
                "{\"assigneeId\":\"" + AGENT_A2_ID + "\"}",
                managerA,
                "\"3\"",
                null);
        assertThat(assigned.statusCode()).as(assigned.body()).isEqualTo(200);
        assertThat(assigned.body()).contains("\"assignedUser\":{\"id\":\"" + AGENT_A2_ID + "\"");
        assertThat(get("/api/v1/leads/" + leadId, agentA1).statusCode()).isEqualTo(404);
        assertThat(get("/api/v1/leads/" + leadId, agentA2).statusCode()).isEqualTo(200);

        // Stage change: WON then reopen needs a manager and a reason.
        HttpResponse<String> won = call(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_WON_ID + "\"}",
                agentA2,
                "\"4\"",
                null);
        assertThat(won.statusCode()).as(won.body()).isEqualTo(200);
        assertThat(won.body()).contains("\"convertedAt\":\"");
        HttpResponse<String> agentReopen = call(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_NEW_ID + "\",\"reason\":\"Customer returned\"}",
                agentA2,
                "\"5\"",
                null);
        assertThat(agentReopen.statusCode()).isEqualTo(403);
        HttpResponse<String> reopenNoReason = call(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_NEW_ID + "\"}",
                managerA,
                "\"5\"",
                null);
        assertThat(reopenNoReason.statusCode()).isEqualTo(422);
        HttpResponse<String> reopened = call(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_NEW_ID + "\",\"reason\":\"Customer returned\"}",
                managerA,
                "\"5\"",
                null);
        assertThat(reopened.statusCode()).as(reopened.body()).isEqualTo(200);
        assertThat(reopened.body()).contains("\"convertedAt\":null");
        assertThat(count("SELECT count(*) FROM audit_event WHERE action = 'LEAD_REOPENED' AND entity_id = '" + leadId
                        + "'"))
                .isEqualTo(1);
        assertThat(count("SELECT count(*) FROM audit_event WHERE action = 'LEAD_ASSIGNED' AND entity_id = '" + leadId
                        + "'"))
                .isEqualTo(1);

        HttpResponse<String> lostNoReason = call(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_LOST_ID + "\"}",
                managerA,
                "\"6\"",
                null);
        assertThat(lostNoReason.statusCode()).isEqualTo(422);
        HttpResponse<String> lost = call(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_LOST_ID + "\",\"lostReasonId\":\"" + LOST_REASON_ID + "\"}",
                managerA,
                "\"6\"",
                null);
        assertThat(lost.statusCode()).as(lost.body()).isEqualTo(200);
        assertThat(lost.body()).contains("\"lostAt\":\"").contains("\"lostReasonId\":\"" + LOST_REASON_ID + "\"");

        // Timeline: notes, contacts and pagination.
        HttpResponse<String> note = call(
                "POST", "/api/v1/leads/" + leadId + "/notes", "{\"text\":\"Called back later\"}", agentA2, null, null);
        assertThat(note.statusCode()).as(note.body()).isEqualTo(201);
        assertThat(note.body()).contains("\"type\":\"NOTE\"");
        HttpResponse<String> contact = call(
                "POST",
                "/api/v1/leads/" + leadId + "/contacts",
                "{\"channel\":\"CALL\",\"outcome\":\"Connected\",\"note\":\"Interested\"}",
                agentA2,
                null,
                null);
        assertThat(contact.statusCode()).as(contact.body()).isEqualTo(201);
        assertThat(contact.body()).contains("\"type\":\"CONTACT_LOGGED\"").contains("\"channel\":\"CALL\"");
        HttpResponse<String> futureContact = call(
                "POST",
                "/api/v1/leads/" + leadId + "/contacts",
                "{\"channel\":\"CALL\",\"outcome\":\"Connected\",\"occurredAt\":\"2999-01-01T00:00:00Z\"}",
                agentA2,
                null,
                null);
        assertThat(futureContact.statusCode()).isEqualTo(422);
        HttpResponse<String> page1 = get("/api/v1/leads/" + leadId + "/activities?limit=2", agentA2);
        assertThat(page1.statusCode()).isEqualTo(200);
        assertThat(page1.body())
                .contains("\"items\":[")
                .contains("\"nextCursor\":\"")
                .contains("\"CONTACT_LOGGED\"");
        String cursor = extractField(page1.body(), "nextCursor");
        HttpResponse<String> page2 = get("/api/v1/leads/" + leadId + "/activities?limit=2&cursor=" + cursor, agentA2);
        assertThat(page2.statusCode()).isEqualTo(200);
        assertThat(page2.body()).contains("\"STAGE_CHANGED\"");

        // Delete: Admin only, audited, personal data erased.
        assertThat(call("DELETE", "/api/v1/leads/" + leadId, null, managerA, "\"7\"", null)
                        .statusCode())
                .isEqualTo(403);
        assertThat(call("DELETE", "/api/v1/leads/" + leadId, null, admin, "\"0\"", null)
                        .statusCode())
                .isEqualTo(412);
        HttpResponse<String> deleted = call("DELETE", "/api/v1/leads/" + leadId, null, admin, "\"7\"", null);
        assertThat(deleted.statusCode()).as(deleted.body()).isEqualTo(204);
        assertThat(get("/api/v1/leads/" + leadId, admin).statusCode()).isEqualTo(404);
        assertThat(count("SELECT count(*) FROM lead WHERE id = '" + leadId + "'"))
                .isZero();
        assertThat(count("SELECT count(*) FROM lead_activity WHERE lead_id = '" + leadId + "'"))
                .isZero();
        assertThat(count("SELECT count(*) FROM audit_event WHERE action = 'LEAD_DELETED'"))
                .isEqualTo(1);
    }

    @Test
    void roundRobinAssignsNewLeadsSkipsInactiveAndRespectsScope() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        String managerA = token(MANAGER_A_ID, "MANAGER");
        ownerExecute("UPDATE organization SET round_robin_scope = 'ORGANIZATION' WHERE id = '" + ORG_ID + "'");
        ownerExecute("UPDATE user_account SET status = 'DEACTIVATED' WHERE id = '" + AGENT_A2_ID + "'");

        // Admin: active users in id order are Admin, Manager A, Agent A1, Agent B (A2 is inactive).
        HttpResponse<String> r1 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Round Robin 1\",\"phone\":\"9100000001\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("rr1"));
        assertThat(r1.statusCode()).as(r1.body()).isEqualTo(201);
        assertThat(r1.body()).contains("\"assignedUser\":{\"id\":\"" + ADMIN_ID + "\"");
        HttpResponse<String> r2 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Round Robin 2\",\"phone\":\"9100000002\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("rr2"));
        assertThat(r2.statusCode()).as(r2.body()).isEqualTo(201);
        assertThat(r2.body()).contains("\"assignedUser\":{\"id\":\"" + MANAGER_A_ID + "\"");
        HttpResponse<String> r3 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Round Robin 3\",\"phone\":\"9100000003\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("rr3"));
        assertThat(r3.statusCode()).as(r3.body()).isEqualTo(201);
        assertThat(r3.body()).contains("\"assignedUser\":{\"id\":\"" + AGENT_A1_ID + "\"");
        HttpResponse<String> r4 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Round Robin 4\",\"phone\":\"9100000004\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("rr4"));
        assertThat(r4.statusCode()).as(r4.body()).isEqualTo(201);
        assertThat(r4.body()).contains("\"assignedUser\":{\"id\":\"" + AGENT_B_ID + "\"");
        HttpResponse<String> r5 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Round Robin 5\",\"phone\":\"9100000005\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("rr5"));
        assertThat(r5.statusCode()).as(r5.body()).isEqualTo(201);
        assertThat(r5.body()).contains("\"assignedUser\":{\"id\":\"" + ADMIN_ID + "\"");
        assertThat(count("SELECT count(*) FROM lead WHERE assigned_user_id = '" + AGENT_A2_ID + "'"))
                .isZero();
        assertThat(count("SELECT count(*) FROM lead_assignment_history")).isEqualTo(5);

        // A manual assignee wins over round-robin and does not move the pointer.
        HttpResponse<String> manual = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Manual Lead\",\"phone\":\"9100000006\",\"sourceId\":\"" + SOURCE_ID
                        + "\",\"assignedUserId\":\"" + AGENT_B_ID + "\"}",
                admin,
                null,
                key("rr6"));
        assertThat(manual.statusCode()).as(manual.body()).isEqualTo(201);
        assertThat(manual.body()).contains("\"assignedUser\":{\"id\":\"" + AGENT_B_ID + "\"");
        HttpResponse<String> afterManual = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Round Robin 7\",\"phone\":\"9100000007\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("rr7"));
        assertThat(afterManual.statusCode()).as(afterManual.body()).isEqualTo(201);
        assertThat(afterManual.body()).contains("\"assignedUser\":{\"id\":\"" + MANAGER_A_ID + "\"");

        // Manager scope stays inside the Manager's own team.
        ownerExecute("DELETE FROM round_robin_state");
        HttpResponse<String> team1 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Team Round Robin 1\",\"phone\":\"9200000001\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                managerA,
                null,
                key("rr8"));
        assertThat(team1.statusCode()).as(team1.body()).isEqualTo(201);
        assertThat(team1.body()).contains("\"assignedUser\":{\"id\":\"" + MANAGER_A_ID + "\"");
        HttpResponse<String> team2 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Team Round Robin 2\",\"phone\":\"9200000002\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                managerA,
                null,
                key("rr9"));
        assertThat(team2.statusCode()).as(team2.body()).isEqualTo(201);
        assertThat(team2.body()).contains("\"assignedUser\":{\"id\":\"" + AGENT_A1_ID + "\"");

        // BY_SOURCE keeps a separate pointer for each source.
        UUID secondSource = UUID.fromString("33333333-3333-7333-8333-333333333352");
        ownerExecute("INSERT INTO lead_source (id, organization_id, name, active) VALUES ('" + secondSource + "', '"
                + ORG_ID + "', 'Walk-in', true)");
        ownerExecute("DELETE FROM round_robin_state");
        ownerExecute("UPDATE organization SET round_robin_scope = 'BY_SOURCE' WHERE id = '" + ORG_ID + "'");
        HttpResponse<String> s1 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Source One Lead\",\"phone\":\"9300000001\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("rr10"));
        assertThat(s1.statusCode()).as(s1.body()).isEqualTo(201);
        assertThat(s1.body()).contains("\"assignedUser\":{\"id\":\"" + ADMIN_ID + "\"");
        HttpResponse<String> s2 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Source Two Lead\",\"phone\":\"9300000002\",\"sourceId\":\"" + secondSource + "\"}",
                admin,
                null,
                key("rr11"));
        assertThat(s2.statusCode()).as(s2.body()).isEqualTo(201);
        assertThat(s2.body()).contains("\"assignedUser\":{\"id\":\"" + ADMIN_ID + "\"");
        HttpResponse<String> s3 = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Source One Lead 2\",\"phone\":\"9300000003\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null,
                key("rr12"));
        assertThat(s3.statusCode()).as(s3.body()).isEqualTo(201);
        assertThat(s3.body()).contains("\"assignedUser\":{\"id\":\"" + MANAGER_A_ID + "\"");
        assertThat(count("SELECT count(*) FROM round_robin_state")).isEqualTo(2);
    }

    private static String key(String suffix) {
        return "lead-http-idempotency-key-" + suffix;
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
        if (start < 0) {
            return "";
        }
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
