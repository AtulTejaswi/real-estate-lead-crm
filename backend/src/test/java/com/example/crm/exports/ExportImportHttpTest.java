package com.example.crm.exports;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.example.crm.file.ObjectStorage;
import com.example.crm.identity.PasswordHasher;
import com.example.crm.imports.ImportService;
import com.example.crm.privacy.RetentionService;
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
 * Phase 7 integration gate for LEAD-06 (CSV import) and LEAD-07 (CSV export): background jobs,
 * formula injection neutralisation, audit events, signed expiring download link, validation error
 * file, duplicate handling, tenant isolation and resume after a job restart mid-way.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class ExportImportHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final String STORAGE_DIR =
            System.getProperty("java.io.tmpdir").replace('\\', '/') + "/crm-export-import-test-" + UUID.randomUUID();

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111193");
    private static final UUID OTHER_ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111194");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222911");
    private static final UUID MANAGER_ID = UUID.fromString("22222222-2222-7222-8222-222222222912");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222913");
    private static final UUID OTHER_ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222914");
    private static final UUID SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333391");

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
        registry.add("crm.exports.download-ttl-seconds", () -> "900");
    }

    @LocalServerPort
    int port;

    @Autowired
    JwtService jwtService;

    @Autowired
    PasswordHasher passwordHasher;

    @Autowired
    ImportService importService;

    @Autowired
    ObjectStorage objectStorage;

    @Autowired
    RetentionService retentionService;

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
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status) VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE'),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE'),
                    ('%s', '%s', 'admin@other.test', 'Other Admin', '%s', 'ACTIVE')
                """.formatted(
                        ADMIN_ID,
                        ORG_ID,
                        hash,
                        MANAGER_ID,
                        ORG_ID,
                        hash,
                        AGENT_ID,
                        ORG_ID,
                        hash,
                        OTHER_ADMIN_ID,
                        OTHER_ORG_ID,
                        hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                """.formatted(
                        ORG_ID, ADMIN_ID,
                        ORG_ID, MANAGER_ID,
                        ORG_ID, AGENT_ID,
                        OTHER_ORG_ID, OTHER_ADMIN_ID));
        ownerExecute("INSERT INTO lead_source (id, organization_id, name, active) VALUES ('%s', '%s', 'Website', true)"
                .formatted(SOURCE_ID, ORG_ID));
    }

    // ---------------------------------------------------------------- export

    @Test
    void exportNeutralisesFormulaInjectionIsAuditedAndHasExpiringSignedLink() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String manager = token(MANAGER_ID, ORG_ID, "MANAGER");
        String agent = token(AGENT_ID, ORG_ID, "AGENT");
        String otherAdmin = token(OTHER_ADMIN_ID, OTHER_ORG_ID, "ADMIN");
        assertThat(createLead(admin, "=1+1", "+cmd|' /C calc'!A0", "9876530001").statusCode())
                .isEqualTo(201);
        assertThat(createLead(admin, "Plain Lead", "normal note", "9876530002").statusCode())
                .isEqualTo(201);

        HttpResponse<String> agentExport = call(
                "POST", "/api/v1/exports", "{\"resource\":\"LEADS\",\"filters\":{}}", agent, "export-key-agent-0001");
        assertThat(agentExport.statusCode()).as(agentExport.body()).isEqualTo(403);

        // A Manager with the lead.export permission can also request an export.
        HttpResponse<String> managerExport = call(
                "POST",
                "/api/v1/exports",
                "{\"resource\":\"LEADS\",\"filters\":{}}",
                manager,
                "export-key-manager-0001");
        assertThat(managerExport.statusCode()).as(managerExport.body()).isEqualTo(202);

        HttpResponse<String> created = call(
                "POST", "/api/v1/exports", "{\"resource\":\"LEADS\",\"filters\":{}}", admin, "export-key-admin-00001");
        assertThat(created.statusCode()).as(created.body()).isEqualTo(202);
        assertThat(created.body()).contains("\"resource\":\"LEADS\"").contains("\"status\":\"QUEUED\"");
        String exportId = extractField(created.body(), "id");

        // Replay with the same Idempotency-Key returns the same job.
        HttpResponse<String> replay = call(
                "POST", "/api/v1/exports", "{\"resource\":\"LEADS\",\"filters\":{}}", admin, "export-key-admin-00001");
        assertThat(replay.statusCode()).isEqualTo(202);
        assertThat(extractField(replay.body(), "id")).isEqualTo(exportId);

        String completed = pollExport(admin, exportId);
        assertThat(completed).contains("\"status\":\"COMPLETED\"").contains("\"rowCount\":2");
        String downloadUrl = extractField(completed, "downloadUrl");
        assertThat(downloadUrl)
                .startsWith("http://localhost:" + port + "/api/v1/exports/" + exportId + "?")
                .contains("signature=")
                .contains("expires=");
        assertThat(completed).contains("\"downloadExpiresAt\":\"");

        HttpResponse<String> csv = getRaw(downloadUrl);
        assertThat(csv.statusCode()).as(csv.body()).isEqualTo(200);
        assertThat(csv.headers().firstValue("Content-Type").orElse("")).contains("text/csv");
        assertThat(csv.headers().firstValue("Content-Disposition").orElse("")).contains("attachment");
        assertThat(csv.body()).contains("'=1+1", "'+cmd|' /C calc'!A0", "Plain Lead");
        assertThat(csv.body()).doesNotContain(",=1+1", ",+cmd");

        // The signed link works without a token, but not after expiry or with a changed signature.
        assertThat(getRaw(downloadUrl).statusCode()).isEqualTo(200);
        HttpResponse<String> expired = getRaw(replaceExpires(downloadUrl, "1"));
        assertThat(expired.statusCode()).as(expired.body()).isEqualTo(410);
        assertThat(expired.body()).contains("DOWNLOAD_LINK_EXPIRED");
        HttpResponse<String> tampered = getRaw(replaceSignature(downloadUrl));
        assertThat(tampered.statusCode()).as(tampered.body()).isEqualTo(403);
        assertThat(tampered.body()).contains("INVALID_DOWNLOAD_SIGNATURE");

        // Audit trail: requested and completed.
        assertThat(count("SELECT count(*) FROM audit_event WHERE organization_id = '" + ORG_ID
                        + "' AND action = 'EXPORT_REQUESTED' AND entity_id = '" + exportId + "'"))
                .isEqualTo(1);
        assertThat(count("SELECT count(*) FROM audit_event WHERE organization_id = '" + ORG_ID
                        + "' AND action = 'EXPORT_COMPLETED' AND entity_id = '" + exportId + "'"))
                .isEqualTo(1);

        // Another tenant gets 404 for the job, and a manager does not see another user's job.
        assertThat(call("GET", "/api/v1/exports/" + exportId, null, otherAdmin, null)
                        .statusCode())
                .isEqualTo(404);
        assertThat(call("GET", "/api/v1/exports/" + exportId, null, manager, null)
                        .statusCode())
                .isEqualTo(404);
    }

    // ---------------------------------------------------------------- import

    @Test
    void importValidatesCommitsInBackgroundAndWritesErrorFile() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String agent = token(AGENT_ID, ORG_ID, "AGENT");
        String csv = """
                Full Name,Mobile,Email,Notes
                Good One,9876540001,good@x.test,ok
                ,9876540002,noname@x.test,missing name
                Formula Lead,9876540003,,=1+1
                Duplicate Phone,9876540001,,dup
                Bad Email,9876540004,not-an-email,bad
                """;

        // Agent cannot import.
        HttpResponse<String> denied = uploadCsv(agent, csv, "import-key-agent-00001");
        assertThat(denied.statusCode()).as(denied.body()).isEqualTo(403);

        HttpResponse<String> uploaded = uploadCsv(admin, csv, "import-key-admin-00001");
        assertThat(uploaded.statusCode()).as(uploaded.body()).isEqualTo(201);
        assertThat(uploaded.body()).contains("\"status\":\"UPLOADED\"").contains("\"totalRows\":5");
        String importId = extractField(uploaded.body(), "id");

        // Same Idempotency-Key returns the same job.
        HttpResponse<String> replay = uploadCsv(admin, csv, "import-key-admin-00001");
        assertThat(replay.statusCode()).isEqualTo(201);
        assertThat(extractField(replay.body(), "id")).isEqualTo(importId);

        // Commit before validation is rejected.
        HttpResponse<String> early = call(
                "POST",
                "/api/v1/imports/" + importId + "/commit",
                "{\"duplicateStrategy\":\"SKIP\"}",
                admin,
                "import-commit-key-early1");
        assertThat(early.statusCode()).as(early.body()).isEqualTo(409);

        // Mapping requires name and phone.
        HttpResponse<String> badMapping = call(
                "POST",
                "/api/v1/imports/" + importId + "/mapping",
                "{\"columnMapping\":{\"Full Name\":\"name\"}}",
                admin,
                null);
        assertThat(badMapping.statusCode()).as(badMapping.body()).isEqualTo(422);

        HttpResponse<String> mapped = call(
                "POST",
                "/api/v1/imports/" + importId + "/mapping",
                "{\"columnMapping\":{\"Full Name\":\"name\",\"Mobile\":\"phone\",\"Email\":\"email\","
                        + "\"Notes\":\"notes\"}}",
                admin,
                null);
        assertThat(mapped.statusCode()).as(mapped.body()).isEqualTo(200);
        assertThat(mapped.body()).contains("\"status\":\"MAPPED\"");

        HttpResponse<String> validated = call("POST", "/api/v1/imports/" + importId + "/validate", null, admin, null);
        assertThat(validated.statusCode()).as(validated.body()).isEqualTo(200);
        assertThat(validated.body())
                .contains("\"status\":\"VALIDATED\"")
                .contains("\"validRows\":3")
                .contains("\"errorRows\":2")
                .contains("\"duplicateRows\":1")
                .contains("\"rowNumber\":3")
                .contains("VALIDATION_FAILED")
                .contains("\"matchedOn\":\"PHONE\"")
                .contains("\"rowNumber\":5");

        HttpResponse<String> committed = call(
                "POST",
                "/api/v1/imports/" + importId + "/commit",
                "{\"duplicateStrategy\":\"SKIP\",\"defaultSourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                "import-commit-key-00001");
        assertThat(committed.statusCode()).as(committed.body()).isEqualTo(202);
        assertThat(committed.body()).contains("\"status\":\"COMMITTING\"");

        // Same Idempotency-Key returns the same job instead of starting again.
        HttpResponse<String> commitReplay = call(
                "POST",
                "/api/v1/imports/" + importId + "/commit",
                "{\"duplicateStrategy\":\"SKIP\",\"defaultSourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                "import-commit-key-00001");
        assertThat(commitReplay.statusCode()).isEqualTo(202);
        assertThat(extractField(commitReplay.body(), "id")).isEqualTo(importId);

        String done = pollImport(admin, importId);
        assertThat(done)
                .contains("\"status\":\"COMPLETED\"")
                .contains("\"importedRows\":2")
                .contains("\"errorRows\":3");
        String errorFileId = extractField(done, "errorFileAttachmentId");
        assertThat(errorFileId).isNotBlank();

        // Good rows are saved, bad and duplicate rows are not. Formula text stays as data.
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID + "'"))
                .isEqualTo(2);
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID
                        + "' AND name = 'Formula Lead' AND notes = '=1+1'"))
                .isEqualTo(1);
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID
                        + "' AND phone_e164 = '+919876540001'"))
                .isEqualTo(1);

        // The error file lists the bad row and the skipped duplicate row.
        HttpResponse<String> urlResponse =
                call("GET", "/api/v1/attachments/" + errorFileId + "/download-url", null, admin, null);
        assertThat(urlResponse.statusCode()).as(urlResponse.body()).isEqualTo(200);
        HttpResponse<String> errorCsv = getRaw(extractField(urlResponse.body(), "url"));
        assertThat(errorCsv.statusCode()).as(errorCsv.body()).isEqualTo(200);
        assertThat(errorCsv.body())
                .contains("Row,Column,Code,Message")
                .contains("3,name,VALIDATION_FAILED")
                .contains("5,phone,DUPLICATE_SKIPPED")
                .contains("6,email,VALIDATION_FAILED");
        // Agent cannot read the error file.
        assertThat(call("GET", "/api/v1/attachments/" + errorFileId + "/download-url", null, agent, null)
                        .statusCode())
                .isEqualTo(403);

        // Audit trail for each step.
        for (String action : new String[] {
            "IMPORT_UPLOADED", "IMPORT_MAPPED", "IMPORT_VALIDATED", "IMPORT_SUBMITTED", "IMPORT_COMPLETED"
        }) {
            assertThat(count("SELECT count(*) FROM audit_event WHERE organization_id = '" + ORG_ID + "' AND action = '"
                            + action + "'"))
                    .as(action)
                    .isEqualTo(1);
        }
    }

    @Test
    void importResumesFromLastProcessedRowAfterRestart() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String csv = "name,phone\r\nRow Two,9876550002\r\nRow Three,9876550003\r\nRow Four,9876550004\r\n";
        HttpResponse<String> uploaded = uploadCsv(admin, csv, "import-resume-key-0001");
        assertThat(uploaded.statusCode()).as(uploaded.body()).isEqualTo(201);
        String importId = extractField(uploaded.body(), "id");
        assertThat(call(
                                "POST",
                                "/api/v1/imports/" + importId + "/mapping",
                                "{\"columnMapping\":{\"name\":\"name\",\"phone\":\"phone\"}}",
                                admin,
                                null)
                        .statusCode())
                .isEqualTo(200);
        assertThat(call("POST", "/api/v1/imports/" + importId + "/validate", null, admin, null)
                        .statusCode())
                .isEqualTo(200);

        // Simulate a job that stopped mid-way: row number 2 (first data row) was already handled,
        // the job is still COMMITTING, and two data rows remain.
        ownerExecute("UPDATE import_job SET status = 'COMMITTING', duplicate_strategy = 'SKIP', default_source_id = '"
                + SOURCE_ID + "', started_at = now(), last_processed_row = 2, imported_rows = 1, "
                + "updated_at = now() WHERE id = '" + importId + "'");

        importService.resumePendingJobs();
        String done = pollImport(admin, importId);
        assertThat(done).contains("\"status\":\"COMPLETED\"");

        // Resume must not import row 2 again.
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID + "'"))
                .isEqualTo(2);
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID
                        + "' AND phone_e164 = '+919876550002'"))
                .isEqualTo(0);
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID
                        + "' AND phone_e164 IN ('+919876550003', '+919876550004')"))
                .isEqualTo(2);
    }

    @Test
    void importFiftyThousandRowsInBackgroundChecksCountsAndErrorFile() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        int goodRows = 49_990;
        int invalidRows = 5;
        int duplicateRows = 5;
        int totalRows = goodRows + invalidRows + duplicateRows;
        assertThat(totalRows).isEqualTo(50_000);

        StringBuilder csv = new StringBuilder(totalRows * 26);
        csv.append("Full Name,Mobile\r\n");
        for (int i = 0; i < goodRows; i++) {
            csv.append("Lead ").append(i).append(',').append(9000000000L + i).append("\r\n");
        }
        for (int i = 0; i < invalidRows; i++) {
            // Row has a valid phone but no name: one validation error per row.
            csv.append(",98").append(String.format("%08d", i)).append("\r\n");
        }
        for (int i = 0; i < duplicateRows; i++) {
            // Same phone as good row i: duplicate of an existing lead in this file.
            csv.append("Duplicate ")
                    .append(i)
                    .append(',')
                    .append(9000000000L + i)
                    .append("\r\n");
        }
        String body = csv.toString();

        long uploadStart = System.nanoTime();
        HttpResponse<String> uploaded = uploadCsv(admin, body, "import-50k-key-000001");
        assertThat(uploaded.statusCode()).as(uploaded.body()).isEqualTo(201);
        assertThat(uploaded.body()).contains("\"status\":\"UPLOADED\"").contains("\"totalRows\":50000");
        String importId = extractField(uploaded.body(), "id");
        long uploadMs = (System.nanoTime() - uploadStart) / 1_000_000;

        HttpResponse<String> mapped = call(
                "POST",
                "/api/v1/imports/" + importId + "/mapping",
                "{\"columnMapping\":{\"Full Name\":\"name\",\"Mobile\":\"phone\"}}",
                admin,
                null);
        assertThat(mapped.statusCode()).as(mapped.body()).isEqualTo(200);

        long validateStart = System.nanoTime();
        HttpResponse<String> validated = call("POST", "/api/v1/imports/" + importId + "/validate", null, admin, null);
        assertThat(validated.statusCode()).as(validated.body()).isEqualTo(200);
        long validateMs = (System.nanoTime() - validateStart) / 1_000_000;
        assertThat(validated.body())
                .contains("\"status\":\"VALIDATED\"")
                .contains("\"totalRows\":50000")
                .contains("\"validRows\":49995")
                .contains("\"errorRows\":5")
                .contains("\"duplicateRows\":5");

        long commitStart = System.nanoTime();
        HttpResponse<String> committed = call(
                "POST",
                "/api/v1/imports/" + importId + "/commit",
                "{\"duplicateStrategy\":\"SKIP\",\"defaultSourceId\":\"" + SOURCE_ID + "\"}",
                admin,
                "import-50k-commit-key-01");
        assertThat(committed.statusCode()).as(committed.body()).isEqualTo(202);
        assertThat(committed.body()).contains("\"status\":\"COMMITTING\"");

        String done = pollImportAdmin(importId, 45 * 60_000L);
        long workerMs = (System.nanoTime() - commitStart) / 1_000_000;
        System.out.printf(
                "50k import timing: upload=%d ms, validate=%d ms, background commit=%d ms (%.1f s)%n",
                uploadMs, validateMs, workerMs, workerMs / 1000.0);

        assertThat(done)
                .contains("\"status\":\"COMPLETED\"")
                .contains("\"importedRows\":49990")
                .contains("\"errorRows\":10");
        String errorFileId = extractField(done, "errorFileAttachmentId");
        assertThat(errorFileId).isNotBlank();
        assertThat(extractField(done, "failureReason")).isEmpty();

        // Every good row is a lead; invalid, duplicate and extra rows are not.
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID + "'"))
                .isEqualTo(49_990);
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID
                        + "' AND phone_e164 = '+919800000000'"))
                .isEqualTo(0);
        assertThat(count("SELECT count(*) FROM lead WHERE organization_id = '" + ORG_ID
                        + "' AND phone_e164 = '+919800000004'"))
                .isEqualTo(0);

        // Error file has a header and one line for each of the 10 failed rows.
        String freshAdmin = token(ADMIN_ID, ORG_ID, "ADMIN");
        HttpResponse<String> urlResponse =
                call("GET", "/api/v1/attachments/" + errorFileId + "/download-url", null, freshAdmin, null);
        assertThat(urlResponse.statusCode()).as(urlResponse.body()).isEqualTo(200);
        HttpResponse<String> errorCsv = getRaw(extractField(urlResponse.body(), "url"));
        assertThat(errorCsv.statusCode()).as(errorCsv.body()).isEqualTo(200);
        String[] lines = errorCsv.body().split("\r?\n");
        assertThat(lines).hasSize(11);
        assertThat(lines[0]).isEqualTo("Row,Column,Code,Message");
        assertThat(errorCsv.body()).contains("49992,name,VALIDATION_FAILED").contains("49997,phone,DUPLICATE_SKIPPED");
        assertThat(count("SELECT count(*) FROM audit_event WHERE organization_id = '" + ORG_ID
                        + "' AND action = 'IMPORT_COMPLETED' AND entity_id = '" + importId + "'"))
                .isEqualTo(1);
    }

    // --------------------------------------------------------------- helpers

    private HttpResponse<String> createLead(String bearer, String name, String notes, String phone) throws Exception {
        String body = "{\"name\":\"" + name.replace("\"", "\\\"") + "\",\"phone\":\"" + phone + "\",\"notes\":\""
                + notes.replace("\"", "\\\"").replace("\\", "\\\\") + "\",\"sourceId\":\"" + SOURCE_ID + "\"}";
        return call("POST", "/api/v1/leads", body, bearer, "export-lead-key-" + phone);
    }

    private HttpResponse<String> uploadCsv(String bearer, String csv, String idempotencyKey) throws Exception {
        String boundary = "----crmImportBoundary";
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        out.writeBytes(("--" + boundary
                        + "\r\nContent-Disposition: form-data; name=\"file\"; filename=\"leads.csv\"\r\n"
                        + "Content-Type: text/csv\r\n\r\n")
                .getBytes(StandardCharsets.UTF_8));
        out.writeBytes(csv.getBytes(StandardCharsets.UTF_8));
        out.writeBytes(("\r\n--" + boundary + "--\r\n").getBytes(StandardCharsets.UTF_8));
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + "/api/v1/imports"))
                .header("Content-Type", "multipart/form-data; boundary=" + boundary);
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        if (idempotencyKey != null) {
            builder.header("Idempotency-Key", idempotencyKey);
        }
        builder.POST(HttpRequest.BodyPublishers.ofByteArray(out.toByteArray()));
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    @Test
    void removesExpiredExportsAndOldImportDocuments() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        assertThat(createLead(admin, "Retention Lead", "note", "9876530099").statusCode())
                .isEqualTo(201);
        HttpResponse<String> created = call(
                "POST",
                "/api/v1/exports",
                "{\"resource\":\"LEADS\",\"filters\":{}}",
                admin,
                "export-retention-key-001");
        assertThat(created.statusCode()).as(created.body()).isEqualTo(202);
        String exportId = extractField(created.body(), "id");
        pollExport(admin, exportId);
        String exportKey = ownerString("SELECT storage_key FROM export_job WHERE id = '" + exportId + "'");
        assertThat(exportKey).isNotBlank();
        assertThat(objectStorage.get(exportKey)).isNotEmpty();

        ownerExecute("UPDATE export_job SET finished_at = now() - interval '8 days' WHERE id = '" + exportId + "'");
        retentionService.run();
        assertThat(ownerString("SELECT status FROM export_job WHERE id = '" + exportId + "'"))
                .isEqualTo("EXPIRED");
        assertThat(ownerString("SELECT storage_key FROM export_job WHERE id = '" + exportId + "'"))
                .isNull();
        assertThatThrownBy(() -> objectStorage.get(exportKey)).isInstanceOf(RuntimeException.class);

        String csv = "name,phone,email\nGood One,9876530088,good@x.test\n,9876530089,bad@x.test\n";
        HttpResponse<String> uploaded = uploadCsv(admin, csv, "import-retention-key-0001");
        assertThat(uploaded.statusCode()).as(uploaded.body()).isEqualTo(201);
        String importId = extractField(uploaded.body(), "id");
        assertThat(call(
                                "POST",
                                "/api/v1/imports/" + importId + "/mapping",
                                "{\"columnMapping\":{\"name\":\"name\",\"phone\":\"phone\",\"email\":\"email\"}}",
                                admin,
                                null)
                        .statusCode())
                .isEqualTo(200);
        assertThat(call("POST", "/api/v1/imports/" + importId + "/validate", null, admin, null)
                        .statusCode())
                .isEqualTo(200);
        assertThat(call(
                                "POST",
                                "/api/v1/imports/" + importId + "/commit",
                                "{\"duplicateStrategy\":\"SKIP\",\"defaultSourceId\":\"" + SOURCE_ID + "\"}",
                                admin,
                                "import-retention-commit-01")
                        .statusCode())
                .isEqualTo(202);
        String done = pollImport(admin, importId);
        String errorFileId = extractField(done, "errorFileAttachmentId");
        assertThat(errorFileId).isNotBlank();

        long deadline = System.currentTimeMillis() + 5_000;
        while (System.currentTimeMillis() < deadline
                && count("SELECT count(*) FROM import_job WHERE id = '" + importId
                                + "' AND source_deleted_at IS NOT NULL")
                        == 0) {
            Thread.sleep(50);
        }
        assertThat(count("SELECT count(*) FROM import_job WHERE id = '" + importId
                        + "' AND source_deleted_at IS NOT NULL"))
                .isEqualTo(1);
        String sourceKey = ORG_ID + "/imports/" + importId + "/source.csv";
        assertThatThrownBy(() -> objectStorage.get(sourceKey)).isInstanceOf(RuntimeException.class);

        String errorKey = ownerString("SELECT storage_key FROM attachment WHERE id = '" + errorFileId + "'");
        assertThat(errorKey).isNotBlank();
        assertThat(objectStorage.get(errorKey)).isNotEmpty();
        ownerExecute("UPDATE import_job SET finished_at = now() - interval '31 days' WHERE id = '" + importId + "'");
        retentionService.run();
        assertThat(count("SELECT count(*) FROM attachment WHERE id = '" + errorFileId + "'"))
                .isZero();
        assertThat(count("SELECT count(*) FROM import_job WHERE id = '" + importId
                        + "' AND error_file_attachment_id IS NULL"))
                .isEqualTo(1);
        assertThat(count("SELECT count(*) FROM import_row_error WHERE import_job_id = '" + importId + "'"))
                .isZero();
        assertThatThrownBy(() -> objectStorage.get(errorKey)).isInstanceOf(RuntimeException.class);
    }

    private String pollExport(String bearer, String exportId) throws Exception {
        long deadline = System.currentTimeMillis() + 20_000;
        String last = "";
        while (System.currentTimeMillis() < deadline) {
            HttpResponse<String> response = call("GET", "/api/v1/exports/" + exportId, null, bearer, null);
            assertThat(response.statusCode()).as(response.body()).isEqualTo(200);
            last = response.body();
            if (last.contains("\"status\":\"COMPLETED\"") || last.contains("\"status\":\"FAILED\"")) {
                return last;
            }
            Thread.sleep(100);
        }
        throw new AssertionError("Export job did not finish in time: " + last);
    }

    private String pollImport(String bearer, String importId) throws Exception {
        return pollImport(bearer, importId, 20_000);
    }

    private String pollImportAdmin(String importId, long timeoutMs) throws Exception {
        long deadline = System.currentTimeMillis() + timeoutMs;
        String last = "";
        while (System.currentTimeMillis() < deadline) {
            String bearer = token(ADMIN_ID, ORG_ID, "ADMIN");
            HttpResponse<String> response = call("GET", "/api/v1/imports/" + importId, null, bearer, null);
            assertThat(response.statusCode()).as(response.body()).isEqualTo(200);
            last = response.body();
            if (last.contains("\"status\":\"COMPLETED\"") || last.contains("\"status\":\"FAILED\"")) {
                return last;
            }
            Thread.sleep(1000);
        }
        throw new AssertionError("Import job did not finish in time: " + last);
    }

    private String pollImport(String bearer, String importId, long timeoutMs) throws Exception {
        long deadline = System.currentTimeMillis() + timeoutMs;
        String last = "";
        while (System.currentTimeMillis() < deadline) {
            HttpResponse<String> response = call("GET", "/api/v1/imports/" + importId, null, bearer, null);
            assertThat(response.statusCode()).as(response.body()).isEqualTo(200);
            last = response.body();
            if (last.contains("\"status\":\"COMPLETED\"") || last.contains("\"status\":\"FAILED\"")) {
                return last;
            }
            Thread.sleep(100);
        }
        throw new AssertionError("Import job did not finish in time: " + last);
    }

    private HttpResponse<String> getRaw(String url) throws Exception {
        return http.send(HttpRequest.newBuilder(URI.create(url)).GET().build(), HttpResponse.BodyHandlers.ofString());
    }

    private static String replaceExpires(String url, String value) {
        return url.replaceAll("expires=[0-9]+", "expires=" + value);
    }

    private static String replaceSignature(String url) {
        return url.replaceAll("signature=[^&]+", "signature=0000000000000000");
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
        if (start < 0) {
            return "";
        }
        start += search.length();
        int end = json.indexOf("\"", start);
        return json.substring(start, end);
    }

    private String token(UUID userId, UUID orgId, String role) {
        return jwtService.generateAccessToken(userId, orgId, role, 0, UUID.randomUUID());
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

    private String ownerString(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            rs.next();
            return rs.getString(1);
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
