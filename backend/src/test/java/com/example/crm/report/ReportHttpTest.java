package com.example.crm.report;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.crm.identity.PasswordHasher;
import com.example.crm.shared.security.JwtService;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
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

/**
 * Phase 8 integration gate for REP-01..REP-10. Fixtures are seeded with fixed timestamps in a
 * past period; every figure is asserted against hand-calculated values for Admin, Manager and
 * Agent scope in the organisation timezone (Asia/Kolkata).
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class ReportHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final ZoneId IST = ZoneId.of("Asia/Kolkata");

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111181");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777781");
    private static final UUID TEAM_B = UUID.fromString("77777777-7777-7777-8777-777777777782");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222801");
    private static final UUID MANAGER_ID = UUID.fromString("22222222-2222-7222-8222-222222222802");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222803");
    private static final UUID AGENT2_ID = UUID.fromString("22222222-2222-7222-8222-222222222804");
    private static final UUID AGENT_B_ID = UUID.fromString("22222222-2222-7222-8222-222222222805");
    private static final UUID SOURCE_WEB = UUID.fromString("33333333-3333-7333-8333-333333333381");
    private static final UUID SOURCE_REF = UUID.fromString("33333333-3333-7333-8333-333333333382");
    private static final UUID STAGE_NEW = UUID.fromString("44444444-4444-7444-8444-444444444481");
    private static final UUID STAGE_WON = UUID.fromString("44444444-4444-7444-8444-444444444482");
    private static final UUID STAGE_LOST = UUID.fromString("44444444-4444-7444-8444-444444444483");

    private static final String LEAD_1 = "99999999-9999-7999-8999-000000000001";
    private static final String LEAD_2 = "99999999-9999-7999-8999-000000000002";
    private static final String LEAD_3 = "99999999-9999-7999-8999-000000000003";
    private static final String LEAD_4 = "99999999-9999-7999-8999-000000000004";
    private static final String LEAD_5 = "99999999-9999-7999-8999-000000000005";
    private static final String LEAD_6 = "99999999-9999-7999-8999-000000000006";
    private static final String LEAD_7 = "99999999-9999-7999-8999-000000000007";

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
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent2@acme.test', 'Priya Menon', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agentb@acme.test', 'Neha Patel', '%s', 'ACTIVE', '%s')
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
                        AGENT2_ID,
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
                        ORG_ID, MANAGER_ID,
                        ORG_ID, AGENT_ID,
                        ORG_ID, AGENT2_ID,
                        ORG_ID, AGENT_B_ID));
        ownerExecute("""
                INSERT INTO lead_source (id, organization_id, name, active) VALUES
                    ('%s', '%s', 'Website', true),
                    ('%s', '%s', 'Referral', true)
                """.formatted(SOURCE_WEB, ORG_ID, SOURCE_REF, ORG_ID));
        ownerExecute("""
                INSERT INTO pipeline_stage (id, organization_id, name, category, position, active) VALUES
                    ('%s', '%s', 'New', 'OPEN', 0, true),
                    ('%s', '%s', 'Converted', 'WON', 1, true),
                    ('%s', '%s', 'Lost', 'LOST', 2, true)
                """.formatted(STAGE_NEW, ORG_ID, STAGE_WON, ORG_ID, STAGE_LOST, ORG_ID));
        ownerExecute("""
                INSERT INTO lead (id, organization_id, lead_number, name, source_id, stage_id, assigned_user_id,
                    created_at, updated_at, archived_at, imported_at, converted_at, lost_at) VALUES
                    ('%s', '%s', 'L-000001', 'Lead One', '%s', '%s', '%s',
                        '2026-12-05 10:00:00+05:30', now(), NULL, NULL, NULL, NULL),
                    ('%s', '%s', 'L-000002', 'Lead Two', '%s', '%s', '%s',
                        '2026-12-06 10:00:00+05:30', now(), NULL, NULL, '2026-12-10 10:00:00+05:30', NULL),
                    ('%s', '%s', 'L-000003', 'Lead Three', '%s', '%s', '%s',
                        '2026-12-07 10:00:00+05:30', now(), NULL, NULL, NULL, '2026-12-12 10:00:00+05:30'),
                    ('%s', '%s', 'L-000004', 'Lead Four', '%s', '%s', NULL,
                        '2026-12-08 10:00:00+05:30', now(), NULL, '2026-12-08 10:00:00+05:30', NULL, NULL),
                    ('%s', '%s', 'L-000005', 'Lead Five', '%s', '%s', '%s',
                        '2026-12-09 10:00:00+05:30', now(), NULL, NULL, NULL, NULL),
                    ('%s', '%s', 'L-000006', 'Lead Archived', '%s', '%s', '%s',
                        '2026-12-09 10:00:00+05:30', now(), now(), NULL, NULL, NULL),
                    ('%s', '%s', 'L-000007', 'Lead Seven', '%s', '%s', '%s',
                        '2026-11-20 10:00:00+05:30', now(), NULL, NULL, '2026-12-05 10:00:00+05:30', NULL)
                """.formatted(
                        LEAD_1,
                        ORG_ID,
                        SOURCE_WEB,
                        STAGE_NEW,
                        AGENT_ID,
                        LEAD_2,
                        ORG_ID,
                        SOURCE_WEB,
                        STAGE_WON,
                        AGENT_ID,
                        LEAD_3,
                        ORG_ID,
                        SOURCE_REF,
                        STAGE_LOST,
                        AGENT2_ID,
                        LEAD_4,
                        ORG_ID,
                        SOURCE_WEB,
                        STAGE_NEW,
                        LEAD_5,
                        ORG_ID,
                        SOURCE_REF,
                        STAGE_NEW,
                        AGENT_B_ID,
                        LEAD_6,
                        ORG_ID,
                        SOURCE_WEB,
                        STAGE_NEW,
                        AGENT_ID,
                        LEAD_7,
                        ORG_ID,
                        SOURCE_WEB,
                        STAGE_WON,
                        AGENT_ID));
        ownerExecute("""
                INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, occurred_at, summary)
                VALUES
                    ('%s', '%s', '%s', 'CONTACT_LOGGED', '%s', '2026-12-05 10:30:00+05:30', 'Contact logged'),
                    ('%s', '%s', '%s', 'CONTACT_LOGGED', '%s', '2026-12-06 11:00:00+05:30', 'Contact logged'),
                    ('%s', '%s', '%s', 'CONTACT_LOGGED', '%s', '2026-11-20 11:30:00+05:30', 'Contact logged')
                """.formatted(
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_2,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_7,
                        AGENT_ID));
        Instant dueToday = LocalDate.now(IST).atStartOfDay(IST).plusSeconds(1).toInstant();
        ownerExecute("""
                INSERT INTO follow_up_task (id, organization_id, lead_id, assignee_id, type, due_at, status,
                    completed_at) VALUES
                    ('%s', '%s', '%s', '%s', 'CALL', '2026-12-10 10:00:00+05:30', 'COMPLETED',
                        '2026-12-09 10:00:00+05:30'),
                    ('%s', '%s', '%s', '%s', 'CALL', '2026-12-11 10:00:00+05:30', 'COMPLETED',
                        '2026-12-12 10:00:00+05:30'),
                    ('%s', '%s', '%s', '%s', 'CALL', '2026-12-12 10:00:00+05:30', 'COMPLETED',
                        '2026-12-12 09:00:00+05:30'),
                    ('%s', '%s', '%s', '%s', 'CALL', '2026-12-13 10:00:00+05:30', 'OPEN', NULL),
                    ('%s', '%s', '%s', '%s', 'CALL', '2026-12-14 10:00:00+05:30', 'CANCELLED', NULL),
                    ('%s', '%s', '%s', '%s', 'CALL', '%s', 'OPEN', NULL)
                """.formatted(
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        dueToday));
        ownerExecute("""
                INSERT INTO site_visit (id, organization_id, lead_id, agent_id, scheduled_at, location, status)
                VALUES
                    ('%s', '%s', '%s', '%s', '2026-12-15 10:00:00+05:30', 'Pune site', 'COMPLETED'),
                    ('%s', '%s', '%s', '%s', '2026-12-16 10:00:00+05:30', 'Pune site', 'NO_SHOW'),
                    ('%s', '%s', '%s', '%s', '2026-12-17 10:00:00+05:30', 'Pune site', 'SCHEDULED')
                """.formatted(
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_1,
                        AGENT_ID,
                        UUID.randomUUID(),
                        ORG_ID,
                        LEAD_3,
                        AGENT2_ID));
    }

    @Test
    void adminDashboardMatchesHandCalculatedFigures() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        HttpResponse<String> response = get("/api/v1/reports/dashboard?from=2026-12-01&to=2026-12-25", admin);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(200);
        assertThat(response.body())
                .contains("\"timezone\":\"Asia/Kolkata\"")
                .contains("\"period\":{\"from\":\"2026-12-01\",\"to\":\"2026-12-25\"}")
                .contains("\"activeLeads\":3")
                .contains("\"newLeads\":{\"total\":5,\"imported\":1}")
                .contains("\"dueToday\":1")
                .contains("\"siteVisits\":{\"total\":3,\"completed\":1,\"noShow\":1,\"cancelled\":0,"
                        + "\"rescheduled\":0,\"scheduled\":1}")
                .contains("\"conversions\":2")
                .contains("\"lost\":1")
                .contains("\"conversionRate\":0.2")
                .contains("\"firstResponseMinutesMedian\":45.0")
                .contains("\"followUpDisciplineRate\":0.5");
        Matcher matcher = Pattern.compile("\"overdue\":(\\d+)").matcher(response.body());
        assertThat(matcher.find()).isTrue();
        assertThat(Integer.parseInt(matcher.group(1))).isGreaterThanOrEqualTo(1);
    }

    @Test
    void managerAndAgentSeeOnlyTheirScope() throws Exception {
        String manager = token(MANAGER_ID, "MANAGER");
        HttpResponse<String> managerResponse = get("/api/v1/reports/dashboard?from=2026-12-01&to=2026-12-25", manager);
        assertThat(managerResponse.statusCode()).as(managerResponse.body()).isEqualTo(200);
        assertThat(managerResponse.body())
                .contains("\"activeLeads\":2")
                .contains("\"newLeads\":{\"total\":4,\"imported\":1}")
                .contains("\"conversions\":2")
                .contains("\"lost\":1")
                .contains("\"conversionRate\":0.25");

        String agent = token(AGENT_ID, "AGENT");
        HttpResponse<String> agentResponse = get("/api/v1/reports/dashboard?from=2026-12-01&to=2026-12-25", agent);
        assertThat(agentResponse.statusCode()).as(agentResponse.body()).isEqualTo(200);
        assertThat(agentResponse.body())
                .contains("\"activeLeads\":1")
                .contains("\"newLeads\":{\"total\":2,\"imported\":0}")
                .contains("\"siteVisits\":{\"total\":2,\"completed\":1,\"noShow\":1,\"cancelled\":0,"
                        + "\"rescheduled\":0,\"scheduled\":0}")
                .contains("\"conversions\":2")
                .contains("\"lost\":0")
                .contains("\"conversionRate\":0.5")
                .contains("\"firstResponseMinutesMedian\":45.0");

        HttpResponse<String> agentReport = get("/api/v1/reports/agents", agent);
        assertThat(agentReport.statusCode()).isEqualTo(403);
        assertThat(agentReport.body()).contains("\"code\":\"FORBIDDEN\"");
    }

    @Test
    void stageSourceTrendAndConversionReportsMatchFixtures() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");

        HttpResponse<String> byStage = get("/api/v1/reports/by-stage", admin);
        assertThat(byStage.statusCode()).as(byStage.body()).isEqualTo(200);
        assertThat(byStage.body())
                .contains("\"stageName\":\"New\",\"category\":\"OPEN\",\"leadCount\":3")
                .contains("\"stageName\":\"Converted\",\"category\":\"WON\",\"leadCount\":2")
                .contains("\"stageName\":\"Lost\",\"category\":\"LOST\",\"leadCount\":1");

        HttpResponse<String> bySource = get("/api/v1/reports/by-source?from=2026-12-01&to=2026-12-25", admin);
        assertThat(bySource.statusCode()).as(bySource.body()).isEqualTo(200);
        assertThat(bySource.body())
                .contains("\"sourceName\":\"Website\",\"newLeads\":3,\"conversions\":2,\"lost\":0")
                .contains("\"sourceName\":\"Referral\",\"newLeads\":2,\"conversions\":0,\"lost\":1");

        HttpResponse<String> trend = get("/api/v1/reports/trend?from=2026-12-01&to=2026-12-25", admin);
        assertThat(trend.statusCode()).as(trend.body()).isEqualTo(200);
        assertThat(trend.body())
                .contains("\"points\":[{\"month\":\"2026-12\",\"newLeads\":5,\"conversions\":2,"
                        + "\"lost\":1,\"conversionRate\":0.4}]");

        HttpResponse<String> conversion = get("/api/v1/reports/conversion?from=2026-12-01&to=2026-12-25", admin);
        assertThat(conversion.statusCode()).as(conversion.body()).isEqualTo(200);
        assertThat(conversion.body())
                .contains("\"cohorts\":[{\"month\":\"2026-12\",\"created\":5,\"won\":1," + "\"conversionRate\":0.2}]");

        HttpResponse<String> badDate = get("/api/v1/reports/dashboard?from=not-a-date", admin);
        assertThat(badDate.statusCode()).isEqualTo(400);
        assertThat(badDate.body()).contains("\"code\":\"VALIDATION_FAILED\"");
    }

    @Test
    void agentsReportShowsPerUserFiguresWithinScope() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        HttpResponse<String> response = get("/api/v1/reports/agents?from=2026-12-01&to=2026-12-25", admin);
        assertThat(response.statusCode()).as(response.body()).isEqualTo(200);
        assertThat(response.body())
                .contains("\"name\":\"Ravi Kumar\",\"activeLeads\":1,\"newLeads\":2,"
                        + "\"followUpsCompleted\":3,\"followUpDisciplineRate\":0.5,\"visitsCompleted\":1,"
                        + "\"conversions\":2,\"firstResponseMinutesMedian\":45.0")
                .contains("\"name\":\"Priya Menon\",\"activeLeads\":0,\"newLeads\":1,"
                        + "\"followUpsCompleted\":0,\"followUpDisciplineRate\":null,\"visitsCompleted\":0,"
                        + "\"conversions\":0,\"firstResponseMinutesMedian\":null");

        String manager = token(MANAGER_ID, "MANAGER");
        HttpResponse<String> managerResponse = get("/api/v1/reports/agents?from=2026-12-01&to=2026-12-25", manager);
        assertThat(managerResponse.statusCode()).as(managerResponse.body()).isEqualTo(200);
        assertThat(managerResponse.body())
                .contains("\"name\":\"Ravi Kumar\"")
                .contains("\"name\":\"Priya Menon\"")
                .doesNotContain("\"name\":\"Neha Patel\"")
                .doesNotContain("\"name\":\"Asha Rao\"");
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

    private void ownerExecute(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement()) {
            statement.execute(sql);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
