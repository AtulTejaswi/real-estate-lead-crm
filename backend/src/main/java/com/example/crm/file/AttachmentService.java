package com.example.crm.file;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.slf4j.MDC;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;

/**
 * Attachments (FILE-01, FILE-02): upload with content type check, size limit, malware scan and
 * image metadata removal; private storage; short-lived signed download links; soft delete.
 */
@Service
public class AttachmentService {

    private static final List<String> PARENT_TYPES = List.of("LEAD", "PROPERTY", "ORGANIZATION_LOGO", "IMPORT_JOB");
    private static final String CREATE_SCOPE = "ATTACHMENT_UPLOAD";

    private final JdbcTemplate jdbc;
    private final ObjectStorage storage;
    private final MalwareScanner scanner;
    private final AuditEventWriter auditEventWriter;
    private final ObjectMapper objectMapper;
    private final long maxSizeBytes;
    private final long ttlSeconds;
    private final String signingKey;

    public AttachmentService(
            JdbcTemplate jdbc,
            ObjectStorage storage,
            MalwareScanner scanner,
            AuditEventWriter auditEventWriter,
            ObjectMapper objectMapper,
            @Value("${crm.files.max-size-bytes:20971520}") long maxSizeBytes,
            @Value("${crm.files.download-ttl-seconds:900}") long ttlSeconds,
            @Value("${crm.files.signing-key:integration-test-files-signing-key-32-bytes!}") String signingKey) {
        this.jdbc = jdbc;
        this.storage = storage;
        this.scanner = scanner;
        this.auditEventWriter = auditEventWriter;
        this.objectMapper = objectMapper;
        this.maxSizeBytes = maxSizeBytes;
        this.ttlSeconds = ttlSeconds;
        this.signingKey = signingKey;
    }

    private record Actor(UUID orgId, UUID userId, String role, UUID teamId) {}

    private record Row(
            UUID id,
            UUID orgId,
            String parentType,
            UUID parentId,
            String fileName,
            String contentType,
            long sizeBytes,
            String storageKey,
            String scanStatus,
            Instant deletedAt,
            Instant createdAt) {}

    public record AttachmentView(
            UUID id,
            String parentType,
            UUID parentId,
            String fileName,
            String contentType,
            long sizeBytes,
            String scanStatus,
            Instant createdAt) {}

    public record DownloadUrlView(String url, Instant expiresAt) {}

    @SuppressWarnings("ArrayRecordComponent")
    public record StoredFile(String fileName, String contentType, byte[] content) {}

    @Transactional
    public AttachmentView upload(
            UUID orgId,
            UUID userId,
            String parentType,
            UUID parentId,
            String originalFileName,
            byte[] content,
            String idempotencyKey) {
        Actor actor = loadActor(orgId, userId);
        String scopedKey =
                idempotencyKey == null || idempotencyKey.isBlank() ? null : actor.userId() + ":" + idempotencyKey;
        if (scopedKey != null) {
            AttachmentView cached = loadIdempotent(actor.orgId(), scopedKey);
            if (cached != null) {
                return cached;
            }
        }
        String type = parentType == null ? "" : parentType.strip().toUpperCase(java.util.Locale.ROOT);
        if (!PARENT_TYPES.contains(type) || parentId == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "parentType and parentId are required.");
        }
        checkParent(actor, type, parentId);
        if (content == null || content.length == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "file is empty.");
        }
        if (content.length > maxSizeBytes) {
            throw new ApiException(HttpStatus.PAYLOAD_TOO_LARGE, "FILE_TOO_LARGE", "File is too large.");
        }
        String fileName = cleanFileName(originalFileName);
        ContentSniffer.Sniffed sniffed = ContentSniffer.inspect(fileName, content);
        MalwareScanner.Result scan;
        try {
            scan = scanner.scan(content);
        } catch (RuntimeException e) {
            scan = MalwareScanner.Result.FAILED;
        }
        String scanStatus = scan.name();
        UUID id = Uuids.v7();
        String storageKey = actor.orgId() + "/" + id;
        storage.put(storageKey, sniffed.bytes());
        jdbc.update(
                "INSERT INTO attachment (id, organization_id, parent_type, parent_id, file_name, content_type,"
                        + " size_bytes, storage_key, sha256, scan_status, uploaded_by)"
                        + " VALUES (?,?,?,?,?,?,?,?,?,?,?)",
                id,
                actor.orgId(),
                type,
                parentId,
                fileName,
                sniffed.contentType(),
                sniffed.bytes().length,
                storageKey,
                sha256(sniffed.bytes()),
                scanStatus,
                actor.userId());
        if ("LEAD".equals(type)) {
            String details;
            try {
                details = objectMapper.writeValueAsString(Map.of(
                        "attachmentId", id.toString(),
                        "contentType", sniffed.contentType(),
                        "sizeBytes", sniffed.bytes().length));
            } catch (JacksonException e) {
                throw new IllegalStateException("Cannot serialise activity details.", e);
            }
            jdbc.update(
                    "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, occurred_at,"
                            + " summary, details) VALUES (?,?,?,?,?,?,?,CAST(? AS jsonb))",
                    Uuids.v7(),
                    actor.orgId(),
                    parentId,
                    "ATTACHMENT_ADDED",
                    actor.userId(),
                    Timestamp.from(Instant.now()),
                    truncate("Attachment added: " + fileName, 500),
                    details);
        }
        audit(actor, "ATTACHMENT_UPLOADED", id, Map.of("parentType", type, "scanStatus", scanStatus));
        if (scopedKey != null) {
            storeIdempotent(actor.orgId(), scopedKey, id);
        }
        return loadView(actor.orgId(), id);
    }

    @Transactional(readOnly = true)
    public DownloadUrlView downloadUrl(UUID orgId, UUID userId, UUID attachmentId, String baseUrl) {
        Actor actor = loadActor(orgId, userId);
        Row row = loadRow(actor.orgId(), attachmentId);
        if (row == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Attachment not found.");
        }
        checkParent(actor, row.parentType(), row.parentId());
        if (row.deletedAt() != null) {
            throw new ApiException(HttpStatus.CONFLICT, "ATTACHMENT_DELETED", "The attachment was deleted.");
        }
        if (!"CLEAN".equals(row.scanStatus())) {
            throw new ApiException(
                    HttpStatus.CONFLICT, "ATTACHMENT_NOT_READY", "The attachment is not ready for download.");
        }
        Instant expiresAt = Instant.now().plusSeconds(ttlSeconds);
        long expires = expiresAt.getEpochSecond();
        String signature = sign(actor.orgId(), attachmentId, expires);
        String url = baseUrl + "/api/v1/attachments/" + attachmentId + "/download-url?org=" + actor.orgId()
                + "&expires=" + expires + "&signature=" + signature;
        return new DownloadUrlView(url, Instant.ofEpochSecond(expires));
    }

    /** Serves bytes for a signed link. The signature covers organisation, attachment and expiry. */
    @Transactional
    public StoredFile serveSigned(UUID attachmentId, String org, String expiresText, String signature) {
        if (org == null || expiresText == null || signature == null) {
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "INVALID_DOWNLOAD_SIGNATURE", "The download link is not valid.");
        }
        UUID orgId;
        long expires;
        try {
            orgId = UUID.fromString(org);
            expires = Long.parseLong(expiresText);
        } catch (IllegalArgumentException e) {
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "INVALID_DOWNLOAD_SIGNATURE", "The download link is not valid.");
        }
        if (Instant.now().getEpochSecond() > expires) {
            throw new ApiException(HttpStatus.GONE, "DOWNLOAD_LINK_EXPIRED", "The download link has expired.");
        }
        String expected = sign(orgId, attachmentId, expires);
        if (!MessageDigest.isEqual(
                expected.getBytes(StandardCharsets.US_ASCII), signature.getBytes(StandardCharsets.US_ASCII))) {
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "INVALID_DOWNLOAD_SIGNATURE", "The download link is not valid.");
        }
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
        Row row = loadRow(orgId, attachmentId);
        if (row == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Attachment not found.");
        }
        if (row.deletedAt() != null) {
            throw new ApiException(HttpStatus.CONFLICT, "ATTACHMENT_DELETED", "The attachment was deleted.");
        }
        if (!"CLEAN".equals(row.scanStatus())) {
            throw new ApiException(
                    HttpStatus.CONFLICT, "ATTACHMENT_NOT_READY", "The attachment is not ready for download.");
        }
        return new StoredFile(row.fileName(), row.contentType(), storage.get(row.storageKey()));
    }

    @Transactional
    public void delete(UUID orgId, UUID userId, UUID attachmentId) {
        Actor actor = loadActor(orgId, userId);
        Row row = loadRow(actor.orgId(), attachmentId);
        if (row == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Attachment not found.");
        }
        checkParent(actor, row.parentType(), row.parentId());
        if (row.deletedAt() != null) {
            return;
        }
        jdbc.update(
                "UPDATE attachment SET deleted_at = now() WHERE organization_id = ? AND id = ? AND deleted_at IS NULL",
                actor.orgId(),
                attachmentId);
        try {
            storage.delete(row.storageKey());
        } catch (RuntimeException e) {
            // The row is already hidden; a leftover object cannot be downloaded through the API.
        }
        audit(actor, "ATTACHMENT_DELETED", attachmentId, Map.of("parentType", row.parentType()));
    }

    private void checkParent(Actor actor, String parentType, UUID parentId) {
        switch (parentType) {
            case "LEAD" -> {
                List<UUID> assigned = jdbc.query(
                        "SELECT assigned_user_id FROM lead WHERE organization_id = ? AND id = ?",
                        (rs, rowNum) -> rs.getObject("assigned_user_id", UUID.class),
                        actor.orgId(),
                        parentId);
                if (assigned.isEmpty()) {
                    throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
                }
                if (!leadInScope(actor, assigned.get(0))) {
                    throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
                }
            }
            case "PROPERTY" -> {
                Long count = jdbc.queryForObject(
                        "SELECT count(*) FROM property WHERE organization_id = ? AND id = ?",
                        Long.class,
                        actor.orgId(),
                        parentId);
                if (count == null || count == 0) {
                    throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Property not found.");
                }
            }
            case "ORGANIZATION_LOGO" -> {
                if (!"ADMIN".equals(actor.role())) {
                    throw new ApiException(
                            HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin can attach the organisation logo.");
                }
                if (!actor.orgId().equals(parentId)) {
                    throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Organisation not found.");
                }
            }
            case "IMPORT_JOB" -> {
                if (!"ADMIN".equals(actor.role())) {
                    throw new ApiException(
                            HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin can read import error files.");
                }
                Long count = jdbc.queryForObject(
                        "SELECT count(*) FROM import_job WHERE organization_id = ? AND id = ?",
                        Long.class,
                        actor.orgId(),
                        parentId);
                if (count == null || count == 0) {
                    throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Import job not found.");
                }
            }
            default ->
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "parentType is invalid.");
        }
    }

    private boolean leadInScope(Actor actor, UUID assignedUserId) {
        if ("ADMIN".equals(actor.role())) {
            return true;
        }
        if ("AGENT".equals(actor.role())) {
            return actor.userId().equals(assignedUserId);
        }
        if ("MANAGER".equals(actor.role())) {
            if (assignedUserId == null) {
                return true;
            }
            if (actor.teamId() == null) {
                return false;
            }
            Long count = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND team_id = ?",
                    Long.class,
                    actor.orgId(),
                    assignedUserId,
                    actor.teamId());
            return count != null && count > 0;
        }
        return false;
    }

    private Actor loadActor(UUID orgId, UUID userId) {
        List<Actor> rows = jdbc.query(
                "SELECT u.id, u.team_id, r.code AS role FROM user_account u"
                        + " JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id"
                        + " JOIN role r ON r.id = ur.role_id"
                        + " WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE'",
                (rs, rowNum) -> new Actor(
                        orgId,
                        rs.getObject("id", UUID.class),
                        rs.getString("role"),
                        rs.getObject("team_id", UUID.class)),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
        return rows.get(0);
    }

    private Row loadRow(UUID orgId, UUID attachmentId) {
        List<Row> rows = jdbc.query(
                "SELECT id, organization_id, parent_type, parent_id, file_name, content_type, size_bytes,"
                        + " storage_key, scan_status, deleted_at, created_at FROM attachment"
                        + " WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> mapRow(rs),
                orgId,
                attachmentId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private Row mapRow(ResultSet rs) throws SQLException {
        Timestamp deleted = rs.getTimestamp("deleted_at");
        return new Row(
                rs.getObject("id", UUID.class),
                rs.getObject("organization_id", UUID.class),
                rs.getString("parent_type"),
                rs.getObject("parent_id", UUID.class),
                rs.getString("file_name"),
                rs.getString("content_type"),
                rs.getLong("size_bytes"),
                rs.getString("storage_key"),
                rs.getString("scan_status"),
                deleted == null ? null : deleted.toInstant(),
                rs.getTimestamp("created_at").toInstant());
    }

    private AttachmentView loadView(UUID orgId, UUID attachmentId) {
        Row row = loadRow(orgId, attachmentId);
        if (row == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Attachment not found.");
        }
        return new AttachmentView(
                row.id(),
                row.parentType(),
                row.parentId(),
                row.fileName(),
                row.contentType(),
                row.sizeBytes(),
                row.scanStatus(),
                row.createdAt());
    }

    private AttachmentView loadIdempotent(UUID orgId, String key) {
        List<String> rows = jdbc.query(
                "SELECT response_body::text FROM idempotency_record"
                        + " WHERE organization_id = ? AND scope = ? AND idempotency_key = ?",
                (rs, rowNum) -> rs.getString(1),
                orgId,
                CREATE_SCOPE,
                key);
        if (rows.isEmpty()) {
            return null;
        }
        String json = rows.get(0);
        int keyIdx = json.indexOf("\"attachmentId\"");
        if (keyIdx < 0) {
            return null;
        }
        int colon = json.indexOf(':', keyIdx);
        int start = json.indexOf('"', colon + 1);
        int end = json.indexOf('"', start + 1);
        if (colon < 0 || start < 0 || end < 0) {
            return null;
        }
        try {
            return loadView(orgId, UUID.fromString(json.substring(start + 1, end)));
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    private void storeIdempotent(UUID orgId, String key, UUID attachmentId) {
        jdbc.update(
                "INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body)"
                        + " VALUES (?,?,?,CAST(? AS jsonb)) ON CONFLICT DO NOTHING",
                orgId,
                CREATE_SCOPE,
                key,
                "{\"attachmentId\":\"" + attachmentId + "\"}");
    }

    private String sign(UUID orgId, UUID attachmentId, long expires) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(signingKey.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] digest = mac.doFinal((orgId + ":" + attachmentId + ":" + expires).getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (java.security.GeneralSecurityException e) {
            throw new IllegalStateException("Cannot sign the download link.", e);
        }
    }

    private void audit(Actor actor, String action, UUID attachmentId, Map<String, Object> details) {
        String traceId = MDC.get("traceId");
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                AuditEvent.ActorType.USER,
                action,
                "attachment",
                attachmentId,
                null,
                null,
                traceId == null || traceId.isBlank() ? "no-trace" : traceId,
                details));
    }

    private static String cleanFileName(String original) {
        if (original == null) {
            return "file";
        }
        String name = original.replace('\\', '/');
        int slash = name.lastIndexOf('/');
        if (slash >= 0) {
            name = name.substring(slash + 1);
        }
        name = name.strip();
        if (name.isEmpty()) {
            return "file";
        }
        return name.length() > 255 ? name.substring(0, 255) : name;
    }

    private static String sha256(byte[] content) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(content));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 is not available.", e);
        }
    }

    private static String truncate(String value, int max) {
        return value.length() > max ? value.substring(0, max) : value;
    }
}
