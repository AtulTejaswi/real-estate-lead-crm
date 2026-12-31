package com.example.crm.privacy;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.example.crm.file.ObjectStorage;
import com.example.crm.identity.PasswordHasher;
import com.example.crm.shared.security.JwtService;
import java.io.ByteArrayOutputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;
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
 * Phase 9 integration gate for settings, privacy requests, erasure, retention and the app config
 * (SET-01..SET-08, STORE-01). Erasure and retention are checked across database history rows and
 * stored files.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class PrivacySettingsHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final String STORAGE_DIR =
            System.getProperty("java.io.tmpdir").replace('\\', '/') + "/crm-privacy-test-" + UUID.randomUUID();

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111191");
    private static final UUID TEAM_ID = UUID.fromString("77777777-7777-7777-8777-777777777791");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222991");
    private static final UUID MANAGER_ID = UUID.fromString("22222222-2222-7222-8222-222222222992");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222993");
    private static final UUID SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333991");
    private static final UUID STAGE_OPEN_ID = UUID.fromString("44444444-4444-7444-8444-444444444991");
    private static final UUID STAGE_LOST_ID = UUID.fromString("44444444-4444-7444-8444-444444444992");
    private static final UUID STAGE_WON_ID = UUID.fromString("44444444-4444-7444-8444-444444444993");

    private static final String OLD_LOST = "99999999-9999-7999-8999-000000000091";
    private static final String OLD_ARCHIVED = "99999999-9999-7999-8999-000000000092";
    private static final String RECENT_LOST = "99999999-9999-7999-8999-000000000093";
    private static final String RECENT_OPEN = "99999999-9999-7999-8999-000000000094";
    private static final String OLD_STORAGE_KEY = ORG_ID + "/old-lost-attachment";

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
        registry.add("crm.files.storage-dir", () -> STORAGE_DIR);
        registry.add("crm.app-config.support-contact", () -> "help@acme.test");
        registry.add("crm.app-config.help-url", () -> "https://help.acme.test");
    }

    @LocalServerPort
    int port;

    @Autowired
    JwtService jwtService;

    @Autowired
    PasswordHasher passwordHasher;

    @Autowired
    RetentionService retentionService;

    @Autowired
    ObjectStorage objectStorage;

    private final HttpClient http = HttpClient.newHttpClient();

    @BeforeEach
    void seed() {
        String hash = passwordHasher.hash(GOOD_PASSWORD);
        ownerExecute("TRUNCATE TABLE audit_event, auth_throttle, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
        ownerExecute("INSERT INTO organization (id, name, slug) VALUES ('%s', 'Acme Realty', 'acme-realty')"
                .formatted(ORG_ID));
        ownerExecute("INSERT INTO team (id, organization_id, name) VALUES ('%s', '%s', 'Team A')"
                .formatted(TEAM_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id) VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s')
                """.formatted(
                        ADMIN_ID, ORG_ID, hash, MANAGER_ID, ORG_ID, hash, TEAM_ID, AGENT_ID, ORG_ID, hash, TEAM_ID));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(
                        ORG_ID, ADMIN_ID,
                        ORG_ID, MANAGER_ID,
                        ORG_ID, AGENT_ID));
        ownerExecute("INSERT INTO lead_source (id, organization_id, name, active) VALUES ('%s', '%s', 'Website', true)"
                .formatted(SOURCE_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO pipeline_stage (id, organization_id, name, category, position, active) VALUES
                    ('%s', '%s', 'New', 'OPEN', 0, true),
                    ('%s', '%s', 'Lost', 'LOST', 1, true),
                    ('%s', '%s', 'Converted', 'WON', 2, true)
                """.formatted(
                        STAGE_OPEN_ID, ORG_ID,
                        STAGE_LOST_ID, ORG_ID,
                        STAGE_WON_ID, ORG_ID));
    }

    @Test
    void settingsWorkflowIsAdminOnlyValidatedAndAudited() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        String manager = token(MANAGER_ID, "MANAGER");
        String agent = token(AGENT_ID, "AGENT");

        assertThat(send("GET", "/api/v1/settings", null, manager, null).statusCode())
                .isEqualTo(403);
        assertThat(send("GET", "/api/v1/settings", null, agent, null).statusCode())
                .isEqualTo(403);

        HttpResponse<String> initial = send("GET", "/api/v1/settings", null, admin, null);
        assertThat(initial.statusCode()).as(initial.body()).isEqualTo(200);
        assertThat(initial.headers().firstValue("ETag")).contains("\"0\"");
        assertThat(initial.body())
                .contains("\"businessName\":\"Acme Realty\"")
                .contains("\"retentionMonths\":36")
                .contains("\"roundRobinScope\":\"OFF\"")
                .contains("\"lostRequiresReason\":false")
                .contains("\"version\":0");

        // Missing, stale and invalid updates.
        assertThat(send("PATCH", "/api/v1/settings", "{\"currency\":\"INR\"}", admin, null)
                        .statusCode())
                .isEqualTo(400);
        assertThat(send("PATCH", "/api/v1/settings", "{\"currency\":\"INR\"}", admin, "\"3\"")
                        .statusCode())
                .isEqualTo(412);
        assertThat(send("PATCH", "/api/v1/settings", "{\"timezone\":\"Mars/Base\"}", admin, "\"0\"")
                        .statusCode())
                .isEqualTo(422);
        assertThat(send("PATCH", "/api/v1/settings", "{\"currency\":\"RUPEE\"}", admin, "\"0\"")
                        .statusCode())
                .isEqualTo(422);
        assertThat(send("PATCH", "/api/v1/settings", "{\"retentionMonths\":0}", admin, "\"0\"")
                        .statusCode())
                .isEqualTo(422);
        assertThat(send("PATCH", "/api/v1/settings", "{}", admin, "\"0\"").statusCode())
                .isEqualTo(422);
        assertThat(send("PATCH", "/api/v1/settings", "{\"currency\":\"USD\"}", manager, "\"0\"")
                        .statusCode())
                .isEqualTo(403);

        HttpResponse<String> updated = send(
                "PATCH",
                "/api/v1/settings",
                "{\"businessName\":\"Acme Realty Pvt Ltd\",\"timezone\":\"Asia/Calcutta\",\"currency\":\"usd\","
                        + "\"retentionMonths\":24,\"roundRobinScope\":\"BY_SOURCE\",\"lostRequiresReason\":true,"
                        + "\"supportContact\":\"help@acme.test\",\"helpText\":\"Start here: add a lead.\"}",
                admin,
                "\"0\"");
        assertThat(updated.statusCode()).as(updated.body()).isEqualTo(200);
        assertThat(updated.headers().firstValue("ETag")).contains("\"1\"");
        assertThat(updated.body())
                .contains("\"businessName\":\"Acme Realty Pvt Ltd\"")
                .contains("\"timezone\":\"Asia/Calcutta\"")
                .contains("\"currency\":\"USD\"")
                .contains("\"retentionMonths\":24")
                .contains("\"roundRobinScope\":\"BY_SOURCE\"")
                .contains("\"lostRequiresReason\":true")
                .contains("\"supportContact\":\"help@acme.test\"")
                .contains("\"helpText\":\"Start here: add a lead.\"")
                .contains("\"version\":1");
        assertThat(ownerString("SELECT timezone FROM organization WHERE id = '" + ORG_ID + "'"))
                .isEqualTo("Asia/Calcutta");
        assertThat(ownerInt("SELECT count(*) FROM audit_event WHERE action = 'SETTINGS_UPDATED' AND entity_id = '"
                        + ORG_ID + "'"))
                .isEqualTo(1);

        // lostRequiresReason=true makes a lost-reason required even on a stage that does not require it.
        HttpResponse<String> created = send(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Stage Lead\",\"phone\":\"9000000001\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null);
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        String leadId = extractField(created.body(), "id");
        HttpResponse<String> lostMove = send(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_LOST_ID + "\"}",
                admin,
                "\"0\"");
        assertThat(lostMove.statusCode()).as(lostMove.body()).isEqualTo(422);
        assertThat(lostMove.body()).contains("lostReasonId is required");
    }

    @Test
    void completingErasureRemovesLeadFilesAndHistory() throws Exception {
        String admin = token(ADMIN_ID, "ADMIN");
        HttpResponse<String> created = send(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Erase Me\",\"phone\":\"9876543210\",\"email\":\"person@example.com\",\"sourceId\":\""
                        + SOURCE_ID + "\"}",
                admin,
                null);
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        String leadId = extractField(created.body(), "id");
        HttpResponse<String> note =
                send("POST", "/api/v1/leads/" + leadId + "/notes", "{\"text\":\"Call me back\"}", admin, null);
        assertThat(note.statusCode()).as(note.body()).isEqualTo(201);
        HttpResponse<String> moved = send(
                "POST",
                "/api/v1/leads/" + leadId + "/stage",
                "{\"stageId\":\"" + STAGE_LOST_ID + "\"}",
                admin,
                "\"0\"");
        assertThat(moved.statusCode()).as(moved.body()).isEqualTo(200);
        HttpResponse<String> upload = upload(
                leadId,
                "LEAD",
                "doc.pdf",
                "application/pdf",
                "%PDF-1.4 privacy".getBytes(StandardCharsets.UTF_8),
                admin,
                "privacy-upload-1");
        assertThat(upload.statusCode()).as(upload.body()).isEqualTo(201);
        String storageKey = ownerString(
                "SELECT storage_key FROM attachment WHERE parent_id = '" + leadId + "' AND deleted_at IS NULL");
        assertThat(objectStorage.get(storageKey)).isNotEmpty();
        assertThat(ownerInt("SELECT count(*) FROM lead_activity WHERE lead_id = '" + leadId + "'"))
                .isGreaterThanOrEqualTo(2);
        assertThat(ownerInt("SELECT count(*) FROM lead_stage_history WHERE lead_id = '" + leadId + "'"))
                .isEqualTo(1);

        HttpResponse<String> keepCreated = send(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Keep Me\",\"phone\":\"9876543211\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                null);
        assertThat(keepCreated.statusCode()).as(keepCreated.body()).isEqualTo(201);
        String keepId = extractField(keepCreated.body(), "id");

        HttpResponse<String> request = send(
                "POST",
                "/api/v1/privacy-requests",
                "{\"type\":\"ERASURE\",\"subjectName\":\"Erase Me\",\"subjectPhone\":\"9876543210\","
                        + "\"subjectEmail\":\"PERSON@example.com\",\"details\":\"Please erase my data\"}",
                admin,
                null);
        assertThat(request.statusCode()).as(request.body()).isEqualTo(201);
        assertThat(request.headers().firstValue("ETag")).contains("\"0\"");
        assertThat(request.body())
                .contains("\"type\":\"ERASURE\"")
                .contains("\"status\":\"RECEIVED\"")
                .contains("\"handledBy\":null")
                .contains("\"dueAt\":\"")
                .contains("\"completedAt\":null")
                .contains("\"version\":0");
        String requestId = extractField(request.body(), "id");

        assertThat(send("PATCH", "/api/v1/privacy-requests/" + requestId, "{\"status\":\"IN_PROGRESS\"}", admin, null)
                        .statusCode())
                .isEqualTo(400);
        assertThat(send(
                                "PATCH",
                                "/api/v1/privacy-requests/" + requestId,
                                "{\"status\":\"IN_PROGRESS\"}",
                                admin,
                                "\"9\"")
                        .statusCode())
                .isEqualTo(412);
        HttpResponse<String> inProgress =
                send("PATCH", "/api/v1/privacy-requests/" + requestId, "{\"status\":\"IN_PROGRESS\"}", admin, "\"0\"");
        assertThat(inProgress.statusCode()).as(inProgress.body()).isEqualTo(200);
        assertThat(inProgress.body())
                .contains("\"status\":\"IN_PROGRESS\"")
                .contains("\"handledBy\":{\"id\":\"" + ADMIN_ID + "\",\"name\":\"Asha Rao\"}")
                .contains("\"completedAt\":null")
                .contains("\"version\":1");

        HttpResponse<String> completed = send(
                "PATCH",
                "/api/v1/privacy-requests/" + requestId,
                "{\"status\":\"COMPLETED\",\"outcome\":\"Erased on request\"}",
                admin,
                "\"1\"");
        assertThat(completed.statusCode()).as(completed.body()).isEqualTo(200);
        assertThat(completed.body())
                .contains("\"status\":\"COMPLETED\"")
                .contains("\"outcome\":\"Erased on request\"")
                .contains("\"completedAt\":\"")
                .contains("\"version\":2");

        // Lead, timeline, stage history, attachment row and stored file are all gone.
        assertThat(send("GET", "/api/v1/leads/" + leadId, null, admin, null).statusCode())
                .isEqualTo(404);
        assertThat(send("GET", "/api/v1/leads/" + keepId, null, admin, null).statusCode())
                .isEqualTo(200);
        assertThat(ownerInt("SELECT count(*) FROM lead WHERE id = '" + leadId + "'"))
                .isZero();
        assertThat(ownerInt("SELECT count(*) FROM lead_activity WHERE lead_id = '" + leadId + "'"))
                .isZero();
        assertThat(ownerInt("SELECT count(*) FROM lead_stage_history WHERE lead_id = '" + leadId + "'"))
                .isZero();
        assertThat(ownerInt("SELECT count(*) FROM attachment WHERE parent_id = '" + leadId + "'"))
                .isZero();
        assertThatThrownBy(() -> objectStorage.get(storageKey)).isInstanceOf(RuntimeException.class);
        assertThat(ownerInt("SELECT count(*) FROM audit_event WHERE action = 'PRIVACY_ERASURE_COMPLETED'"))
                .isEqualTo(1);
        assertThat(ownerString("SELECT details::text FROM audit_event WHERE action = 'PRIVACY_ERASURE_COMPLETED'"))
                .contains("\"leadsErased\": 1");

        // DO_NOT_CONTACT completion keeps the lead and stops contact.
        HttpResponse<String> dnc = send(
                "POST",
                "/api/v1/privacy-requests",
                "{\"type\":\"DO_NOT_CONTACT\",\"subjectName\":\"Keep Me\",\"subjectPhone\":\"+919876543211\"}",
                admin,
                null);
        assertThat(dnc.statusCode()).as(dnc.body()).isEqualTo(201);
        String dncId = extractField(dnc.body(), "id");
        HttpResponse<String> dncDone = send(
                "PATCH",
                "/api/v1/privacy-requests/" + dncId,
                "{\"status\":\"COMPLETED\",\"outcome\":\"Contact stopped\"}",
                admin,
                "\"0\"");
        assertThat(dncDone.statusCode()).as(dncDone.body()).isEqualTo(200);
        assertThat(send("GET", "/api/v1/leads/" + keepId, null, admin, null).statusCode())
                .isEqualTo(200);
        assertThat(ownerString("SELECT do_not_contact::text FROM lead WHERE id = '" + keepId + "'"))
                .isEqualTo("true");
        assertThat(ownerString("SELECT consent_status FROM lead WHERE id = '" + keepId + "'"))
                .isEqualTo("WITHDRAWN");

        // List filters, paging and validation.
        HttpResponse<String> erasedList =
                send("GET", "/api/v1/privacy-requests?type=ERASURE&status=COMPLETED", null, admin, null);
        assertThat(erasedList.statusCode()).as(erasedList.body()).isEqualTo(200);
        assertThat(erasedList.body())
                .contains("\"totalElements\":1")
                .contains(requestId)
                .doesNotContain(dncId);
        HttpResponse<String> paged = send("GET", "/api/v1/privacy-requests?size=1", null, admin, null);
        assertThat(paged.statusCode()).as(paged.body()).isEqualTo(200);
        assertThat(paged.body())
                .contains("\"size\":1")
                .contains("\"totalElements\":2")
                .contains("\"totalPages\":2");
        assertThat(send("GET", "/api/v1/privacy-requests?status=BOGUS", null, admin, null)
                        .statusCode())
                .isEqualTo(400);
        assertThat(send("GET", "/api/v1/privacy-requests", null, token(MANAGER_ID, "MANAGER"), null)
                        .statusCode())
                .isEqualTo(403);
        assertThat(send("GET", "/api/v1/privacy-requests/" + UUID.randomUUID(), null, admin, null)
                        .statusCode())
                .isEqualTo(404);
    }

    @Test
    void retentionPurgesOldLostAndArchivedLeadsAcrossFilesAndHistory() throws Exception {
        ownerExecute("UPDATE organization SET retention_months = 1 WHERE id = '" + ORG_ID + "'");
        ownerExecute("""
                INSERT INTO lead (id, organization_id, lead_number, name, phone_e164, source_id, stage_id, status,
                    lost_at, archived_at, created_at, updated_at) VALUES
                    ('%s', '%s', 'L-900001', 'Old Lost', '+919800000001', '%s', '%s', 'LOST',
                        now() - interval '40 days', NULL, now() - interval '60 days', now() - interval '40 days'),
                    ('%s', '%s', 'L-900002', 'Old Archived', '+919800000002', '%s', '%s', 'NEW',
                        NULL, now() - interval '40 days', now() - interval '80 days', now() - interval '40 days'),
                    ('%s', '%s', 'L-900003', 'Recent Lost', '+919800000003', '%s', '%s', 'LOST',
                        now() - interval '5 days', NULL, now() - interval '10 days', now() - interval '5 days'),
                    ('%s', '%s', 'L-900004', 'Recent Open', '+919800000004', '%s', '%s', 'NEW',
                        NULL, NULL, now() - interval '2 days', now() - interval '2 days')
                """.formatted(
                        OLD_LOST,
                        ORG_ID,
                        SOURCE_ID,
                        STAGE_LOST_ID,
                        OLD_ARCHIVED,
                        ORG_ID,
                        SOURCE_ID,
                        STAGE_OPEN_ID,
                        RECENT_LOST,
                        ORG_ID,
                        SOURCE_ID,
                        STAGE_LOST_ID,
                        RECENT_OPEN,
                        ORG_ID,
                        SOURCE_ID,
                        STAGE_OPEN_ID));
        ownerExecute("""
                INSERT INTO lead_activity (id, organization_id, lead_id, type, summary) VALUES
                    ('%s', '%s', '%s', 'NOTE', 'Old note')
                """.formatted(UUID.randomUUID(), ORG_ID, OLD_LOST));
        ownerExecute("""
                INSERT INTO lead_stage_history (id, organization_id, lead_id, to_stage_id) VALUES
                    ('%s', '%s', '%s', '%s')
                """.formatted(UUID.randomUUID(), ORG_ID, OLD_LOST, STAGE_LOST_ID));
        ownerExecute("""
                INSERT INTO attachment (id, organization_id, parent_type, parent_id, file_name, content_type,
                    size_bytes, storage_key, sha256, scan_status) VALUES
                    ('%s', '%s', 'LEAD', '%s', 'old.pdf', 'application/pdf', 4, '%s', '%s', 'CLEAN')
                """.formatted(UUID.randomUUID(), ORG_ID, OLD_LOST, OLD_STORAGE_KEY, "a".repeat(64)));
        objectStorage.put(OLD_STORAGE_KEY, new byte[] {1, 2, 3, 4});

        int purged = retentionService.run();
        assertThat(purged).isEqualTo(2);

        String admin = token(ADMIN_ID, "ADMIN");
        assertThat(send("GET", "/api/v1/leads/" + OLD_LOST, null, admin, null).statusCode())
                .isEqualTo(404);
        assertThat(send("GET", "/api/v1/leads/" + OLD_ARCHIVED, null, admin, null)
                        .statusCode())
                .isEqualTo(404);
        assertThat(send("GET", "/api/v1/leads/" + RECENT_LOST, null, admin, null)
                        .statusCode())
                .isEqualTo(200);
        assertThat(send("GET", "/api/v1/leads/" + RECENT_OPEN, null, admin, null)
                        .statusCode())
                .isEqualTo(200);
        assertThat(ownerInt("SELECT count(*) FROM lead_activity WHERE lead_id = '" + OLD_LOST + "'"))
                .isZero();
        assertThat(ownerInt("SELECT count(*) FROM lead_stage_history WHERE lead_id = '" + OLD_LOST + "'"))
                .isZero();
        assertThat(ownerInt("SELECT count(*) FROM attachment WHERE parent_id = '" + OLD_LOST + "'"))
                .isZero();
        assertThatThrownBy(() -> objectStorage.get(OLD_STORAGE_KEY)).isInstanceOf(RuntimeException.class);
        assertThat(ownerInt("SELECT count(*) FROM audit_event WHERE action = 'RETENTION_PURGED'"))
                .isEqualTo(1);
        assertThat(ownerString("SELECT details::text FROM audit_event WHERE action = 'RETENTION_PURGED'"))
                .contains("\"leadsErased\": 2");
        assertThat(retentionService.run()).isZero();
    }

    @Test
    void retentionRemovesOnlyExpiredIdempotencyRecords() {
        ownerExecute("DELETE FROM idempotency_record WHERE organization_id = '" + ORG_ID + "'");
        ownerExecute("""
                INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body, created_at)
                VALUES
                    ('%s', 'leads.create', 'old-key', '{}'::jsonb, now() - interval '8 days'),
                    ('%s', 'leads.create', 'new-key', '{}'::jsonb, now() - interval '1 day')
                """.formatted(ORG_ID, ORG_ID));

        retentionService.run();

        assertThat(ownerInt("SELECT count(*) FROM idempotency_record WHERE organization_id = '" + ORG_ID
                        + "' AND idempotency_key = 'old-key'"))
                .isZero();
        assertThat(ownerInt("SELECT count(*) FROM idempotency_record WHERE organization_id = '" + ORG_ID
                        + "' AND idempotency_key = 'new-key'"))
                .isEqualTo(1);
    }

    @Test
    void appConfigGatesOldVersionsAndAccountDeletionOpensPrivacyRequest() throws Exception {
        HttpResponse<String> old = send("GET", "/api/v1/app-config?platform=ANDROID&version=0.0.9", null, null, null);
        assertThat(old.statusCode()).as(old.body()).isEqualTo(200);
        assertThat(old.body())
                .contains("\"platform\":\"ANDROID\"")
                .contains("\"minimumSupportedVersion\":\"0.1.0\"")
                .contains("\"latestVersion\":\"0.1.0\"")
                .contains("\"updateRequired\":true")
                .contains("\"updateMessage\":\"")
                .contains("\"supportContact\":\"help@acme.test\"")
                .contains("\"helpUrl\":\"https://help.acme.test\"");

        HttpResponse<String> current = send("GET", "/api/v1/app-config?platform=IOS&version=0.1.0", null, null, null);
        assertThat(current.statusCode()).as(current.body()).isEqualTo(200);
        assertThat(current.body()).contains("\"updateRequired\":false").contains("\"updateMessage\":null");
        HttpResponse<String> newer = send("GET", "/api/v1/app-config?platform=WEB&version=1.2.3", null, null, null);
        assertThat(newer.statusCode()).as(newer.body()).isEqualTo(200);
        assertThat(newer.body()).contains("\"updateRequired\":false");
        assertThat(send("GET", "/api/v1/app-config?platform=WINDOWS", null, null, null)
                        .statusCode())
                .isEqualTo(400);

        String agent = token(AGENT_ID, "AGENT");
        HttpResponse<String> first =
                send("POST", "/api/v1/me/deletion-request", "{\"reason\":\"No longer needed\"}", agent, null);
        assertThat(first.statusCode()).as(first.body()).isEqualTo(202);
        HttpResponse<String> second =
                send("POST", "/api/v1/me/deletion-request", "{\"reason\":\"No longer needed\"}", agent, null);
        assertThat(second.statusCode()).as(second.body()).isEqualTo(409);
        assertThat(second.body()).contains("\"code\":\"CONFLICT\"");

        String admin = token(ADMIN_ID, "ADMIN");
        HttpResponse<String> requests =
                send("GET", "/api/v1/privacy-requests?type=ERASURE&status=RECEIVED", null, admin, null);
        assertThat(requests.statusCode()).as(requests.body()).isEqualTo(200);
        assertThat(requests.body())
                .contains("\"subjectName\":\"Ravi Kumar\"")
                .contains("\"subjectEmail\":\"agent@acme.test\"")
                .contains("No longer needed")
                .contains("\"type\":\"ERASURE\"");
        assertThat(send("GET", "/api/v1/privacy-requests", null, agent, null).statusCode())
                .isEqualTo(403);
    }

    private String token(UUID userId, String role) {
        return jwtService.generateAccessToken(userId, ORG_ID, role, 0, UUID.randomUUID());
    }

    private HttpResponse<String> send(String method, String path, String body, String bearer, String ifMatch)
            throws Exception {
        HttpRequest.BodyPublisher publisher =
                body == null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(body);
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path));
        if (body != null) {
            builder.header("Content-Type", "application/json");
            builder.header("Idempotency-Key", "privacy-test-" + UUID.randomUUID());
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

    private HttpResponse<String> upload(
            String parentId,
            String parentType,
            String fileName,
            String contentType,
            byte[] content,
            String bearer,
            String idempotencyKey)
            throws Exception {
        String boundary = "----crmPrivacyBoundary";
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        out.writeBytes(("--" + boundary + "\r\nContent-Disposition: form-data; name=\"parentType\"\r\n\r\n" + parentType
                        + "\r\n")
                .getBytes(StandardCharsets.UTF_8));
        out.writeBytes(
                ("--" + boundary + "\r\nContent-Disposition: form-data; name=\"parentId\"\r\n\r\n" + parentId + "\r\n")
                        .getBytes(StandardCharsets.UTF_8));
        out.writeBytes(("--" + boundary + "\r\nContent-Disposition: form-data; name=\"file\"; filename=\"" + fileName
                        + "\"\r\nContent-Type: " + contentType + "\r\n\r\n")
                .getBytes(StandardCharsets.UTF_8));
        out.writeBytes(content);
        out.writeBytes(("\r\n--" + boundary + "--\r\n").getBytes(StandardCharsets.UTF_8));
        HttpRequest.Builder builder = HttpRequest.newBuilder(
                        URI.create("http://localhost:" + port + "/api/v1/attachments"))
                .header("Content-Type", "multipart/form-data; boundary=" + boundary)
                .header("Authorization", "Bearer " + bearer)
                .header("Idempotency-Key", idempotencyKey)
                .POST(HttpRequest.BodyPublishers.ofByteArray(out.toByteArray()));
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

    private int ownerInt(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            assertThat(rs.next()).isTrue();
            return rs.getInt(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private String ownerString(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            assertThat(rs.next()).isTrue();
            return rs.getString(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private static String extractField(String json, String field) {
        Matcher matcher =
                Pattern.compile("\"" + Pattern.quote(field) + "\":\"([^\"]+)\"").matcher(json);
        assertThat(matcher.find()).as("field " + field + " in " + json).isTrue();
        return matcher.group(1);
    }
}
