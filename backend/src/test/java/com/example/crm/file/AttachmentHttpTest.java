package com.example.crm.file;

import static org.assertj.core.api.Assertions.assertThat;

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
 * Phase 6 integration gate for FILE-01 and FILE-02: upload type check by content, size limit,
 * metadata stripping, malware scan results, private download through expiring signed links,
 * parent scoping, cross-tenant isolation, idempotency, soft delete and timeline entries.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class AttachmentHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final String STORAGE_DIR =
            System.getProperty("java.io.tmpdir").replace('\\', '/') + "/crm-attachment-test-" + UUID.randomUUID();

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111191");
    private static final UUID OTHER_ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111192");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777741");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222901");
    private static final UUID MANAGER_ID = UUID.fromString("22222222-2222-7222-8222-222222222902");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222903");
    private static final UUID OTHER_AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222904");
    private static final UUID OTHER_ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222905");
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
        registry.add("crm.files.max-size-bytes", () -> "4096");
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
        ownerExecute(
                "INSERT INTO team (id, organization_id, name) VALUES ('%s', '%s', 'Team A')".formatted(TEAM_A, ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id) VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent2@acme.test', 'Priya Menon', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'admin@other.test', 'Other Admin', '%s', 'ACTIVE', NULL)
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
                        TEAM_A,
                        OTHER_ADMIN_ID,
                        OTHER_ORG_ID,
                        hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                """.formatted(
                        ORG_ID, ADMIN_ID,
                        ORG_ID, MANAGER_ID,
                        ORG_ID, AGENT_ID,
                        ORG_ID, OTHER_AGENT_ID,
                        OTHER_ORG_ID, OTHER_ADMIN_ID));
        ownerExecute("INSERT INTO lead_source (id, organization_id, name, active) VALUES ('%s', '%s', 'Website', true)"
                .formatted(SOURCE_ID, ORG_ID));
    }

    @Test
    void cleanUploadStripsExifScansServesSignedLinkAndRecordsActivity() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String leadId = createLead(admin, "9876520001");
        byte[] jpeg = jpegWithExif();

        HttpResponse<String> upload =
                upload(leadId, "LEAD", "site-photo.jpg", "image/jpeg", jpeg, admin, "attachment-key-clean-0001");
        assertThat(upload.statusCode()).as(upload.body()).isEqualTo(201);
        assertThat(upload.body())
                .contains("\"parentType\":\"LEAD\"")
                .contains("\"parentId\":\"" + leadId + "\"")
                .contains("\"fileName\":\"site-photo.jpg\"")
                .contains("\"contentType\":\"image/jpeg\"")
                .contains("\"scanStatus\":\"CLEAN\"");
        String attachmentId = extractField(upload.body(), "id");

        // The timeline records the upload.
        HttpResponse<String> activities = call("GET", "/api/v1/leads/" + leadId + "/activities", null, admin, null);
        assertThat(activities.statusCode()).isEqualTo(200);
        assertThat(activities.body()).contains("ATTACHMENT_ADDED", "site-photo.jpg");

        HttpResponse<String> urlResponse =
                call("GET", "/api/v1/attachments/" + attachmentId + "/download-url", null, admin, null);
        assertThat(urlResponse.statusCode()).as(urlResponse.body()).isEqualTo(200);
        String url = extractField(urlResponse.body(), "url");
        assertThat(url)
                .startsWith("http://localhost:" + port + "/api/v1/attachments/" + attachmentId + "/download-url?")
                .contains("expires=", "signature=");
        String expiresAt = extractField(urlResponse.body(), "expiresAt");
        assertThat(expiresAt).isNotBlank();

        // The signed link works without an Authorization header and returns the stripped bytes.
        HttpResponse<byte[]> downloaded = http.send(
                HttpRequest.newBuilder(URI.create(url)).GET().build(), HttpResponse.BodyHandlers.ofByteArray());
        assertThat(downloaded.statusCode()).isEqualTo(200);
        assertThat(downloaded.headers().firstValue("Content-Type").orElse("")).contains("image/jpeg");
        assertThat(downloaded.headers().firstValue("Content-Disposition").orElse(""))
                .contains("attachment");
        assertThat(downloaded.headers().firstValue("Cache-Control").orElse("")).contains("no-store");
        String stored = new String(downloaded.body(), StandardCharsets.ISO_8859_1);
        assertThat(stored).doesNotContain("SECRET-EXIF-LOCATION").startsWith("\u00ff\u00d8\u00ff\u00e0");
        assertThat(count("SELECT count(*) FROM attachment WHERE id = '" + attachmentId
                        + "' AND sha256 ~ '^[0-9a-f]{64}$' AND storage_key = '" + ORG_ID + "/" + attachmentId + "'"))
                .isEqualTo(1);

        // Expired and tampered links are rejected.
        HttpResponse<String> expired = getRaw(replaceExpires(url, "1"));
        assertThat(expired.statusCode()).isEqualTo(410);
        assertThat(expired.body()).contains("DOWNLOAD_LINK_EXPIRED");
        HttpResponse<String> tampered = getRaw(url + "0");
        assertThat(tampered.statusCode()).isEqualTo(403);
        assertThat(tampered.body()).contains("INVALID_DOWNLOAD_SIGNATURE");
        HttpResponse<String> wrongOrg = getRaw(url.replace(ORG_ID.toString(), OTHER_ORG_ID.toString()));
        assertThat(wrongOrg.statusCode()).isEqualTo(403);
        assertThat(wrongOrg.body()).contains("INVALID_DOWNLOAD_SIGNATURE");
        HttpResponse<String> noAuth =
                call("GET", "/api/v1/attachments/" + attachmentId + "/download-url", null, null, null);
        assertThat(noAuth.statusCode()).isEqualTo(401);
        assertThat(noAuth.body()).contains("UNAUTHENTICATED");

        // PNG text chunks are removed as well.
        byte[] png = pngWithTextChunk();
        HttpResponse<String> pngUpload =
                upload(leadId, "LEAD", "brochure.png", "image/png", png, admin, "attachment-key-png-0001");
        assertThat(pngUpload.statusCode()).as(pngUpload.body()).isEqualTo(201);
        String pngUrl = extractField(
                call(
                                "GET",
                                "/api/v1/attachments/" + extractField(pngUpload.body(), "id") + "/download-url",
                                null,
                                admin,
                                null)
                        .body(),
                "url");
        HttpResponse<byte[]> pngDownloaded = http.send(
                HttpRequest.newBuilder(URI.create(pngUrl)).GET().build(), HttpResponse.BodyHandlers.ofByteArray());
        assertThat(new String(pngDownloaded.body(), StandardCharsets.ISO_8859_1))
                .doesNotContain("SECRET-TEXT-CHUNK");
    }

    @Test
    void rejectsWrongTypesInfectedFilesAndOversizedFiles() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String leadId = createLead(admin, "9876520002");

        HttpResponse<String> wrongType = upload(
                leadId,
                "LEAD",
                "fake.png",
                "image/png",
                "this is not an image".getBytes(StandardCharsets.UTF_8),
                admin,
                "attachment-key-wrong-0001");
        assertThat(wrongType.statusCode()).isEqualTo(422);
        assertThat(wrongType.body()).contains("UNSUPPORTED_FILE_TYPE");

        byte[] eicarPdf = ("%PDF-1.4\nX5O!P%@AP[4\\PZX54(P^)7CC)7}$"
                        + "EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*\n%%EOF")
                .getBytes(StandardCharsets.US_ASCII);
        HttpResponse<String> infected = upload(
                leadId, "LEAD", "infected.pdf", "application/pdf", eicarPdf, admin, "attachment-key-infected-0001");
        assertThat(infected.statusCode()).as(infected.body()).isEqualTo(201);
        assertThat(infected.body()).contains("\"scanStatus\":\"INFECTED\"");
        String infectedId = extractField(infected.body(), "id");
        HttpResponse<String> infectedUrl =
                call("GET", "/api/v1/attachments/" + infectedId + "/download-url", null, admin, null);
        assertThat(infectedUrl.statusCode()).isEqualTo(409);
        assertThat(infectedUrl.body()).contains("ATTACHMENT_NOT_READY");

        byte[] oversized = new byte[5000];
        System.arraycopy("%PDF-1.4\n".getBytes(StandardCharsets.US_ASCII), 0, oversized, 0, 9);
        HttpResponse<String> tooLarge =
                upload(leadId, "LEAD", "big.pdf", "application/pdf", oversized, admin, "attachment-key-large-0001");
        assertThat(tooLarge.statusCode()).isEqualTo(413);
        assertThat(tooLarge.body()).contains("FILE_TOO_LARGE");

        HttpResponse<String> missingKey = uploadRaw(
                leadId,
                "LEAD",
                "no-key.pdf",
                "application/pdf",
                "%PDF-1.4".getBytes(StandardCharsets.US_ASCII),
                admin,
                null);
        assertThat(missingKey.statusCode()).isEqualTo(400);
        HttpResponse<String> shortKey = uploadRaw(
                leadId,
                "LEAD",
                "short-key.pdf",
                "application/pdf",
                "%PDF-1.4".getBytes(StandardCharsets.US_ASCII),
                admin,
                "short");
        assertThat(shortKey.statusCode()).isEqualTo(400);
    }

    @Test
    void enforcesParentScopeCrossTenantIdempotencyAndDelete() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String manager = token(MANAGER_ID, ORG_ID, "MANAGER");
        String agent = token(AGENT_ID, ORG_ID, "AGENT");
        String otherAgent = token(OTHER_AGENT_ID, ORG_ID, "AGENT");
        String otherAdmin = token(OTHER_ADMIN_ID, OTHER_ORG_ID, "ADMIN");
        String propertyId = extractField(
                call("POST", "/api/v1/properties", "{\"name\":\"Scope Towers\"}", admin, null)
                        .body(),
                "id");
        String leadId = createLead(admin, "9876520003");
        HttpResponse<String> assigned = call(
                "POST", "/api/v1/leads/" + leadId + "/assign", "{\"assigneeId\":\"" + AGENT_ID + "\"}", admin, "\"0\"");
        assertThat(assigned.statusCode()).as(assigned.body()).isEqualTo(200);
        String unassignedLeadId = createLead(admin, "9876520004");
        byte[] pdf = "%PDF-1.4 scope".getBytes(StandardCharsets.US_ASCII);

        // Organisation logo is Admin only (checked before idempotency lookup).
        String logoKey = "attachment-key-logo-0001";
        HttpResponse<String> logo =
                upload(ORG_ID.toString(), "ORGANIZATION_LOGO", "logo.pdf", "application/pdf", pdf, admin, logoKey);
        assertThat(logo.statusCode()).as(logo.body()).isEqualTo(201);
        assertThat(upload(ORG_ID.toString(), "ORGANIZATION_LOGO", "logo.pdf", "application/pdf", pdf, manager, logoKey)
                        .statusCode())
                .isEqualTo(403);
        assertThat(upload(ORG_ID.toString(), "ORGANIZATION_LOGO", "logo.pdf", "application/pdf", pdf, agent, logoKey)
                        .statusCode())
                .isEqualTo(403);
        assertThat(call(
                                "GET",
                                "/api/v1/attachments/" + extractField(logo.body(), "id") + "/download-url",
                                null,
                                agent,
                                null)
                        .statusCode())
                .isEqualTo(403);

        // Agent scope on leads: own lead allowed, unassigned or another agent's lead is 404.
        String key = "attachment-key-agent-0001";
        HttpResponse<String> agentUpload = upload(leadId, "LEAD", "own.pdf", "application/pdf", pdf, agent, key);
        assertThat(agentUpload.statusCode()).as(agentUpload.body()).isEqualTo(201);
        String attachmentId = extractField(agentUpload.body(), "id");
        // Idempotent replay returns the same record and stores it once.
        HttpResponse<String> replay = upload(leadId, "LEAD", "own.pdf", "application/pdf", pdf, agent, key);
        assertThat(replay.statusCode()).isEqualTo(201);
        assertThat(extractField(replay.body(), "id")).isEqualTo(attachmentId);
        assertThat(count("SELECT count(*) FROM attachment WHERE id = '" + attachmentId + "'"))
                .isEqualTo(1);
        // Another user with the same key is not served the first user's response (and lacks scope).
        assertThat(upload(leadId, "LEAD", "own.pdf", "application/pdf", pdf, otherAgent, key)
                        .statusCode())
                .isEqualTo(404);
        assertThat(upload(
                                unassignedLeadId,
                                "LEAD",
                                "other.pdf",
                                "application/pdf",
                                pdf,
                                agent,
                                "attachment-key-unassigned-01")
                        .statusCode())
                .isEqualTo(404);
        assertThat(call("GET", "/api/v1/attachments/" + attachmentId + "/download-url", null, otherAgent, null)
                        .statusCode())
                .isEqualTo(404);
        assertThat(upload(leadId, "LEAD", "mgr.pdf", "application/pdf", pdf, manager, "attachment-key-manager-0001")
                        .statusCode())
                .isEqualTo(201);

        // Properties accept uploads from any role in the organisation, but must exist.
        HttpResponse<String> propertyUpload = upload(
                propertyId, "PROPERTY", "plan.pdf", "application/pdf", pdf, agent, "attachment-key-property-0001");
        assertThat(propertyUpload.statusCode()).as(propertyUpload.body()).isEqualTo(201);
        assertThat(propertyUpload.body()).contains("\"parentType\":\"PROPERTY\"");
        assertThat(upload(
                                UUID.randomUUID().toString(),
                                "PROPERTY",
                                "plan.pdf",
                                "application/pdf",
                                pdf,
                                agent,
                                "attachment-key-missing-prop-1")
                        .statusCode())
                .isEqualTo(404);
        HttpResponse<String> badParent =
                upload(leadId, "VISIT", "plan.pdf", "application/pdf", pdf, admin, "attachment-key-bad-parent-01");
        assertThat(badParent.statusCode()).isEqualTo(422);
        assertThat(badParent.body()).contains("VALIDATION_FAILED");

        // Cross-tenant access returns 404.
        assertThat(call("GET", "/api/v1/attachments/" + attachmentId + "/download-url", null, otherAdmin, null)
                        .statusCode())
                .isEqualTo(404);
        assertThat(call("DELETE", "/api/v1/attachments/" + attachmentId, null, otherAdmin, null)
                        .statusCode())
                .isEqualTo(404);
        assertThat(upload(
                                propertyId,
                                "PROPERTY",
                                "plan.pdf",
                                "application/pdf",
                                pdf,
                                otherAdmin,
                                "attachment-key-cross-00001")
                        .statusCode())
                .isEqualTo(404);

        // Delete hides the attachment and blocks both new and previously issued signed links.
        String signedUrl = extractField(
                call("GET", "/api/v1/attachments/" + attachmentId + "/download-url", null, agent, null)
                        .body(),
                "url");
        assertThat(call("DELETE", "/api/v1/attachments/" + attachmentId, null, otherAgent, null)
                        .statusCode())
                .isEqualTo(404);
        assertThat(call("DELETE", "/api/v1/attachments/" + attachmentId, null, agent, null)
                        .statusCode())
                .isEqualTo(204);
        HttpResponse<String> afterDelete =
                call("GET", "/api/v1/attachments/" + attachmentId + "/download-url", null, agent, null);
        assertThat(afterDelete.statusCode()).isEqualTo(409);
        assertThat(afterDelete.body()).contains("ATTACHMENT_DELETED");
        HttpResponse<String> oldLink = getRaw(signedUrl);
        assertThat(oldLink.statusCode()).isEqualTo(409);
        assertThat(oldLink.body()).contains("ATTACHMENT_DELETED");
        assertThat(call("DELETE", "/api/v1/attachments/" + attachmentId, null, agent, null)
                        .statusCode())
                .isEqualTo(204);
        assertThat(count(
                        "SELECT count(*) FROM attachment WHERE id = '" + attachmentId + "' AND deleted_at IS NOT NULL"))
                .isEqualTo(1);
    }

    private static byte[] jpegWithExif() {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        out.writeBytes(new byte[] {(byte) 0xFF, (byte) 0xD8});
        writeSegment(out, 0xE1, "Exif\0\0SECRET-EXIF-LOCATION-12.34,56.78".getBytes(StandardCharsets.ISO_8859_1));
        writeSegment(out, 0xE0, "JFIF\0".getBytes(StandardCharsets.ISO_8859_1));
        out.writeBytes(new byte[] {(byte) 0xFF, (byte) 0xDA, 0x00, 0x02});
        out.writeBytes(new byte[] {1, 2, 3, 4});
        out.writeBytes(new byte[] {(byte) 0xFF, (byte) 0xD9});
        return out.toByteArray();
    }

    private static void writeSegment(ByteArrayOutputStream out, int marker, byte[] data) {
        out.writeBytes(new byte[] {(byte) 0xFF, (byte) marker});
        int length = data.length + 2;
        out.write((length >> 8) & 0xFF);
        out.write(length & 0xFF);
        out.writeBytes(data);
    }

    private static byte[] pngWithTextChunk() {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        out.writeBytes(new byte[] {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A});
        writePngChunk(out, "IHDR", new byte[13]);
        writePngChunk(out, "tEXt", "Comment\0SECRET-TEXT-CHUNK".getBytes(StandardCharsets.ISO_8859_1));
        writePngChunk(out, "IDAT", new byte[] {1, 2, 3});
        writePngChunk(out, "IEND", new byte[0]);
        return out.toByteArray();
    }

    private static void writePngChunk(ByteArrayOutputStream out, String type, byte[] data) {
        int length = data.length;
        out.writeBytes(
                new byte[] {(byte) (length >>> 24), (byte) (length >>> 16), (byte) (length >>> 8), (byte) length});
        out.writeBytes(type.getBytes(StandardCharsets.US_ASCII));
        out.writeBytes(data);
        out.writeBytes(new byte[] {0, 0, 0, 0});
    }

    private static String replaceExpires(String url, String value) {
        return url.replaceAll("expires=[0-9]+", "expires=" + value);
    }

    private String createLead(String bearer, String phone) throws Exception {
        HttpResponse<String> created = call(
                "POST",
                "/api/v1/leads",
                "{\"name\":\"Attachment Lead\",\"phone\":\"" + phone + "\",\"sourceId\":\"" + SOURCE_ID + "\"}",
                bearer,
                null,
                "attachment-lead-key-" + phone);
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        return extractField(created.body(), "id");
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
        return uploadRaw(parentId, parentType, fileName, contentType, content, bearer, idempotencyKey);
    }

    private HttpResponse<String> uploadRaw(
            String parentId,
            String parentType,
            String fileName,
            String contentType,
            byte[] content,
            String bearer,
            String idempotencyKey)
            throws Exception {
        String boundary = "----crmAttachmentBoundary";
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

    private HttpResponse<String> getRaw(String url) throws Exception {
        return http.send(HttpRequest.newBuilder(URI.create(url)).GET().build(), HttpResponse.BodyHandlers.ofString());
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

    private HttpResponse<String> call(String method, String path, String body, String bearer, String ifMatch)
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

    private void ownerExecute(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement()) {
            statement.execute(sql);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
