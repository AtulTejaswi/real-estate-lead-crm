package com.example.crm.exports;

import com.example.crm.file.ObjectStorage;
import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEvent.ActorType;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.csv.CsvFiles;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Executor;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.core.JacksonException;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

/**
 * LEAD-07: filtered CSV export. Scope is applied on the server from the requester's role. Cells
 * that start like a formula get a leading apostrophe. Every export is audited, and the download
 * link is a short-lived signed link. Admin can export; a Manager needs the lead.export permission;
 * an Agent cannot export.
 */
@Service
public class ExportService {

    private static final Logger log = LoggerFactory.getLogger(ExportService.class);
    private static final String CREATE_SCOPE = "CREATE_EXPORT";
    private static final List<String> RESOURCES = List.of("LEADS", "FOLLOW_UPS", "SITE_VISITS");
    private static final Map<String, String> LEAD_SORT_FIELDS = Map.of(
            "createdAt", "l.created_at",
            "updatedAt", "l.updated_at",
            "nextFollowUpAt", "l.next_follow_up_at",
            "name", "l.name",
            "leadNumber", "l.lead_number",
            "priority", "l.priority",
            "stage", "s.name");

    private final JdbcTemplate jdbc;
    private final ObjectStorage storage;
    private final AuditEventWriter auditEventWriter;
    private final ObjectMapper objectMapper;
    private final Executor jobExecutor;
    private final TransactionTemplate tx;
    private final String signingKey;
    private final long ttlSeconds;

    public ExportService(
            JdbcTemplate jdbc,
            ObjectStorage storage,
            AuditEventWriter auditEventWriter,
            ObjectMapper objectMapper,
            @Qualifier("crmJobExecutor") Executor jobExecutor,
            PlatformTransactionManager transactionManager,
            @Value("${crm.files.signing-key:integration-test-files-signing-key-32-bytes!}") String signingKey,
            @Value("${crm.exports.download-ttl-seconds:900}") long ttlSeconds) {
        this.jdbc = jdbc;
        this.storage = storage;
        this.auditEventWriter = auditEventWriter;
        this.objectMapper = objectMapper;
        this.jobExecutor = jobExecutor;
        this.tx = new TransactionTemplate(transactionManager);
        this.signingKey = signingKey;
        this.ttlSeconds = ttlSeconds;
    }

    private record Actor(UUID orgId, UUID userId, String role, UUID teamId) {}

    private record Row(
            UUID id,
            UUID orgId,
            UUID requestedBy,
            String resource,
            String filtersJson,
            String sort,
            String status,
            Integer rowCount,
            String storageKey,
            Instant downloadExpiresAt,
            String failureReason,
            Instant createdAt,
            Instant startedAt,
            Instant finishedAt) {}

    private record CsvData(String csv, int rowCount) {}

    public record ExportJobResponse(
            UUID id,
            String resource,
            String status,
            Integer rowCount,
            String downloadUrl,
            Instant downloadExpiresAt,
            String failureReason,
            Instant createdAt,
            Instant startedAt,
            Instant finishedAt) {}

    public static final class SignedFile {
        private final String fileName;
        private final byte[] content;

        public SignedFile(String fileName, byte[] content) {
            this.fileName = fileName;
            this.content = content;
        }

        public String fileName() {
            return fileName;
        }

        public byte[] content() {
            return content;
        }
    }

    @Transactional
    public ExportJobResponse createExport(
            UUID orgId, UUID userId, String baseUrl, String idempotencyKey, Map<String, Object> body) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        if (idempotencyKey == null
                || idempotencyKey.isBlank()
                || idempotencyKey.length() < 16
                || idempotencyKey.length() > 80) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Idempotency-Key is required.");
        }
        requireExportPermission(actor);
        String scope = CREATE_SCOPE + ":" + userId;
        UUID cachedId = loadIdempotent(orgId, scope, idempotencyKey);
        if (cachedId != null) {
            return loadResponse(actor, cachedId, baseUrl);
        }
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        String resource = body.get("resource") instanceof String s ? s.strip().toUpperCase(Locale.ROOT) : "";
        if (!RESOURCES.contains(resource)) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "VALIDATION_FAILED",
                    "resource must be LEADS, FOLLOW_UPS or SITE_VISITS.");
        }
        Map<String, Object> filters = new LinkedHashMap<>();
        if (body.get("filters") != null) {
            if (!(body.get("filters") instanceof Map<?, ?> map)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "filters must be an object.");
            }
            for (Map.Entry<?, ?> e : map.entrySet()) {
                filters.put(String.valueOf(e.getKey()), e.getValue());
            }
        }
        String sort = null;
        if (body.get("sort") != null) {
            if (!(body.get("sort") instanceof String s) || s.strip().length() > 64) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "sort is invalid.");
            }
            sort = s.strip().isEmpty() ? null : s.strip();
        }
        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO export_job (id, organization_id, requested_by, resource, filters, sort, status) "
                        + "VALUES (?,?,?,?,CAST(? AS jsonb),?, 'QUEUED')",
                id,
                orgId,
                userId,
                resource,
                toJson(filters),
                sort);
        storeIdempotent(orgId, scope, idempotencyKey, id);
        auditEventWriter.write(new AuditEvent(
                orgId,
                userId,
                ActorType.USER,
                "EXPORT_REQUESTED",
                "export_job",
                id,
                null,
                null,
                traceId(),
                Map.of("resource", resource, "exportId", id.toString())));
        ExportJobResponse response = loadResponse(actor, id, baseUrl);
        runAfterCommit(() -> jobExecutor.execute(() -> processJob(orgId, id, userId)));
        return response;
    }

    @Transactional
    public ExportJobResponse getExport(UUID orgId, UUID userId, UUID exportId, String baseUrl) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        requireExportPermission(actor);
        return loadResponse(actor, exportId, baseUrl);
    }

    /** Resumes jobs that were queued or running when the API stopped (job restart mid-way). */
    @EventListener(ApplicationReadyEvent.class)
    public void resumePendingJobs() {
        List<Map<String, Object>> pending;
        try {
            pending =
                    jdbc.queryForList("SELECT organization_id, id, requested_by FROM app.lookup_pending_export_jobs()");
        } catch (RuntimeException e) {
            log.warn("Could not look up pending export jobs: {}", e.getMessage());
            return;
        }
        for (Map<String, Object> row : pending) {
            UUID orgId = (UUID) row.get("organization_id");
            UUID id = (UUID) row.get("id");
            UUID requestedBy = (UUID) row.get("requested_by");
            jobExecutor.execute(() -> processJob(orgId, id, requestedBy));
        }
    }

    /** Serves bytes for a signed download link. The signature covers organisation, export and expiry. */
    public SignedFile serveSigned(UUID exportId, String org, String expiresText, String signature) {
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
        String expected = sign(orgId, exportId, expires);
        if (!MessageDigest.isEqual(
                expected.getBytes(StandardCharsets.US_ASCII), signature.getBytes(StandardCharsets.US_ASCII))) {
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "INVALID_DOWNLOAD_SIGNATURE", "The download link is not valid.");
        }
        Row row = tx.execute(status -> {
            setTenant(orgId);
            return loadRow(orgId, exportId);
        });
        if (row == null || !"COMPLETED".equals(row.status()) || row.storageKey() == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Export not found.");
        }
        byte[] bytes = storage.get(row.storageKey());
        return new SignedFile("export-" + row.resource().toLowerCase(Locale.ROOT) + "-" + exportId + ".csv", bytes);
    }

    private void processJob(UUID orgId, UUID exportId, UUID requestedBy) {
        try {
            Row started = tx.execute(status -> {
                setTenant(orgId);
                Row row = loadRow(orgId, exportId);
                if (row == null || !("QUEUED".equals(row.status()) || "RUNNING".equals(row.status()))) {
                    return null;
                }
                jdbc.update(
                        "UPDATE export_job SET status = 'RUNNING', started_at = COALESCE(started_at, now()), "
                                + "updated_at = now() WHERE organization_id = ? AND id = ?",
                        orgId,
                        exportId);
                return loadRow(orgId, exportId);
            });
            if (started == null) {
                return;
            }
            Actor actor = tx.execute(status -> {
                setTenant(orgId);
                return loadActor(orgId, requestedBy);
            });
            CsvData data = tx.execute(status -> {
                setTenant(orgId);
                return buildCsv(actor, started);
            });
            if (data == null) {
                return;
            }
            String key = orgId + "/exports/" + exportId + ".csv";
            storage.put(key, data.csv().getBytes(StandardCharsets.UTF_8));
            tx.executeWithoutResult(status -> {
                setTenant(orgId);
                jdbc.update(
                        "UPDATE export_job SET status = 'COMPLETED', row_count = ?, storage_key = ?, "
                                + "download_expires_at = now() + make_interval(secs => ?::double precision), finished_at = now(), "
                                + "updated_at = now() WHERE organization_id = ? AND id = ?",
                        data.rowCount(),
                        key,
                        ttlSeconds,
                        orgId,
                        exportId);
                Map<String, Object> details = new LinkedHashMap<>();
                details.put("exportId", exportId.toString());
                details.put("resource", started.resource());
                details.put("rowCount", data.rowCount());
                auditEventWriter.write(new AuditEvent(
                        orgId,
                        requestedBy,
                        ActorType.USER,
                        "EXPORT_COMPLETED",
                        "export_job",
                        exportId,
                        null,
                        null,
                        traceId(),
                        details));
            });
        } catch (RuntimeException e) {
            Throwable root = e;
            while (root.getCause() != null) {
                root = root.getCause();
            }
            log.warn("Export job {} failed: {} / root: {}", exportId, e.getMessage(), root.getMessage());
            failJob(orgId, exportId, requestedBy, e);
        }
    }

    private void failJob(UUID orgId, UUID exportId, UUID requestedBy, RuntimeException error) {
        try {
            tx.executeWithoutResult(status -> {
                setTenant(orgId);
                String reason = error.getMessage() == null ? error.getClass().getSimpleName() : error.getMessage();
                if (reason.length() > 500) {
                    reason = reason.substring(0, 500);
                }
                jdbc.update(
                        "UPDATE export_job SET status = 'FAILED', failure_reason = ?, finished_at = now(), "
                                + "updated_at = now() WHERE organization_id = ? AND id = ?",
                        reason,
                        orgId,
                        exportId);
                auditEventWriter.write(new AuditEvent(
                        orgId,
                        requestedBy,
                        ActorType.USER,
                        "EXPORT_FAILED",
                        "export_job",
                        exportId,
                        null,
                        null,
                        traceId(),
                        Map.of("exportId", exportId.toString())));
            });
        } catch (RuntimeException e) {
            log.warn("Could not mark export job {} as failed: {}", exportId, e.getMessage());
        }
    }

    private CsvData buildCsv(Actor actor, Row job) {
        Map<String, Object> filters = parseFilters(job.filtersJson());
        return switch (job.resource()) {
            case "LEADS" -> buildLeadsCsv(actor, filters, job.sort());
            case "FOLLOW_UPS" -> buildFollowUpsCsv(actor, filters);
            case "SITE_VISITS" -> buildVisitsCsv(actor, filters);
            default -> throw new IllegalStateException("Unknown export resource.");
        };
    }

    private CsvData buildLeadsCsv(Actor actor, Map<String, Object> filters, String sort) {
        StringBuilder where = new StringBuilder(" WHERE l.organization_id = ? AND l.merged_into_lead_id IS NULL");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());
        appendLeadScope(actor, where, args);
        appendLeadFilters(filters, where, args);
        boolean archived = bool(filters.get("archived"), false);
        if (!archived) {
            where.append(" AND l.archived_at IS NULL");
        }
        String order = leadSort(sort);
        String sql = "SELECT l.lead_number, l.name, l.phone_e164, l.alternate_phone_e164, l.email, l.location, "
                + "s.name AS stage_name, src.name AS source_name, u.name AS assigned_name, l.priority, l.notes, "
                + "(SELECT string_agg(t.name, '; ' ORDER BY t.name) FROM tag t "
                + "WHERE t.organization_id = l.organization_id AND t.id = ANY(l.tag_ids)) AS tag_names, "
                + "l.next_follow_up_at, l.created_at "
                + "FROM lead l "
                + "LEFT JOIN pipeline_stage s ON s.organization_id = l.organization_id AND s.id = l.stage_id "
                + "LEFT JOIN lead_source src ON src.organization_id = l.organization_id AND src.id = l.source_id "
                + "LEFT JOIN user_account u ON u.organization_id = l.organization_id AND u.id = l.assigned_user_id"
                + where
                + " ORDER BY "
                + order;
        List<String> headers = List.of(
                "Lead Number",
                "Name",
                "Phone",
                "Alternate Phone",
                "Email",
                "Location",
                "Stage",
                "Source",
                "Assigned To",
                "Priority",
                "Notes",
                "Tags",
                "Next Follow-up",
                "Created At");
        List<List<String>> rows = jdbc.query(
                sql,
                (rs, rowNum) -> List.of(
                        str(rs, "lead_number"),
                        str(rs, "name"),
                        str(rs, "phone_e164"),
                        str(rs, "alternate_phone_e164"),
                        str(rs, "email"),
                        str(rs, "location"),
                        str(rs, "stage_name"),
                        str(rs, "source_name"),
                        str(rs, "assigned_name"),
                        str(rs, "priority"),
                        str(rs, "notes"),
                        str(rs, "tag_names"),
                        time(rs, "next_follow_up_at"),
                        time(rs, "created_at")),
                args.toArray());
        return new CsvData(CsvFiles.toCsv(headers, rows), rows.size());
    }

    private CsvData buildFollowUpsCsv(Actor actor, Map<String, Object> filters) {
        StringBuilder where = new StringBuilder(" WHERE f.organization_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());
        if ("AGENT".equals(actor.role())) {
            where.append(" AND f.assignee_id = ?");
            args.add(actor.userId());
        } else if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                where.append(" AND f.assignee_id = ?");
                args.add(actor.userId());
            } else {
                where.append(
                        " AND (f.assignee_id = ? OR f.assignee_id IN (SELECT id FROM user_account WHERE organization_id = ? AND team_id = ?))");
                args.add(actor.userId());
                args.add(actor.orgId());
                args.add(actor.teamId());
            }
        }
        if (filters.get("status") instanceof String status && !status.isBlank()) {
            where.append(" AND f.status = ?");
            args.add(status.strip().toUpperCase(Locale.ROOT));
        }
        String sql = "SELECT f.id, l.lead_number, l.name AS lead_name, f.type, f.status, f.due_at, "
                + "u.name AS assignee_name, f.notes FROM follow_up_task f "
                + "JOIN lead l ON l.organization_id = f.organization_id AND l.id = f.lead_id "
                + "LEFT JOIN user_account u ON u.organization_id = f.organization_id AND u.id = f.assignee_id"
                + where
                + " ORDER BY f.due_at ASC";
        List<String> headers =
                List.of("Follow-up ID", "Lead Number", "Lead", "Type", "Status", "Due At", "Assignee", "Notes");
        List<List<String>> rows = jdbc.query(
                sql,
                (rs, rowNum) -> List.of(
                        str(rs, "id"),
                        str(rs, "lead_number"),
                        str(rs, "lead_name"),
                        str(rs, "type"),
                        str(rs, "status"),
                        time(rs, "due_at"),
                        str(rs, "assignee_name"),
                        str(rs, "notes")),
                args.toArray());
        return new CsvData(CsvFiles.toCsv(headers, rows), rows.size());
    }

    private CsvData buildVisitsCsv(Actor actor, Map<String, Object> filters) {
        StringBuilder where = new StringBuilder(" WHERE v.organization_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());
        if ("AGENT".equals(actor.role())) {
            where.append(" AND v.agent_id = ?");
            args.add(actor.userId());
        } else if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                where.append(" AND v.agent_id = ?");
                args.add(actor.userId());
            } else {
                where.append(
                        " AND (v.agent_id = ? OR v.agent_id IN (SELECT id FROM user_account WHERE organization_id = ? AND team_id = ?))");
                args.add(actor.userId());
                args.add(actor.orgId());
                args.add(actor.teamId());
            }
        }
        if (filters.get("status") instanceof String status && !status.isBlank()) {
            where.append(" AND v.status = ?");
            args.add(status.strip().toUpperCase(Locale.ROOT));
        }
        String sql = "SELECT v.id, l.lead_number, l.name AS lead_name, u.name AS agent_name, v.scheduled_at, "
                + "v.status, v.location, v.feedback FROM site_visit v "
                + "JOIN lead l ON l.organization_id = v.organization_id AND l.id = v.lead_id "
                + "LEFT JOIN user_account u ON u.organization_id = v.organization_id AND u.id = v.agent_id"
                + where
                + " ORDER BY v.scheduled_at ASC";
        List<String> headers =
                List.of("Visit ID", "Lead Number", "Lead", "Agent", "Scheduled At", "Status", "Location", "Feedback");
        List<List<String>> rows = jdbc.query(
                sql,
                (rs, rowNum) -> List.of(
                        str(rs, "id"),
                        str(rs, "lead_number"),
                        str(rs, "lead_name"),
                        str(rs, "agent_name"),
                        time(rs, "scheduled_at"),
                        str(rs, "status"),
                        str(rs, "location"),
                        str(rs, "feedback")),
                args.toArray());
        return new CsvData(CsvFiles.toCsv(headers, rows), rows.size());
    }

    private void appendLeadScope(Actor actor, StringBuilder where, List<Object> args) {
        if ("AGENT".equals(actor.role())) {
            where.append(" AND l.assigned_user_id = ?");
            args.add(actor.userId());
        } else if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                where.append(" AND 1 = 0");
            } else {
                where.append(" AND (l.assigned_user_id IS NULL OR l.assigned_user_id IN ("
                        + "SELECT u.id FROM user_account u WHERE u.organization_id = ? AND u.team_id = ?))");
                args.add(actor.orgId());
                args.add(actor.teamId());
            }
        }
    }

    private void appendLeadFilters(Map<String, Object> f, StringBuilder where, List<Object> args) {
        if (f.get("q") instanceof String q && !q.isBlank()) {
            String like = "%" + escapeLike(q.strip()) + "%";
            where.append(" AND (l.name ILIKE ? ESCAPE '\\' OR l.phone_e164 ILIKE ? ESCAPE '\\' "
                    + "OR COALESCE(l.email,'') ILIKE ? ESCAPE '\\' OR l.lead_number ILIKE ? ESCAPE '\\')");
            args.add(like);
            args.add(like);
            args.add(like);
            args.add(like);
        }
        if (f.get("stageId") != null) {
            where.append(" AND l.stage_id = ?");
            args.add(UUID.fromString(String.valueOf(f.get("stageId"))));
        }
        if (f.get("stageCategory") instanceof String sc && !sc.isBlank()) {
            where.append(" AND s.category = ?");
            args.add(sc.strip().toUpperCase(Locale.ROOT));
        }
        if (f.get("sourceId") != null) {
            where.append(" AND l.source_id = ?");
            args.add(UUID.fromString(String.valueOf(f.get("sourceId"))));
        }
        if (f.get("location") instanceof String loc && !loc.isBlank()) {
            where.append(" AND COALESCE(l.location,'') ILIKE ? ESCAPE '\\'");
            args.add("%" + escapeLike(loc.strip()) + "%");
        }
        if (f.get("assignedUserId") != null) {
            where.append(" AND l.assigned_user_id = ?");
            args.add(UUID.fromString(String.valueOf(f.get("assignedUserId"))));
        }
        if (bool(f.get("unassigned"), false)) {
            where.append(" AND l.assigned_user_id IS NULL");
        }
        if (f.get("priority") instanceof String pr && !pr.isBlank()) {
            where.append(" AND l.priority = ?");
            args.add(pr.strip().toUpperCase(Locale.ROOT));
        }
        if (f.get("tagId") != null) {
            where.append(" AND ? = ANY(l.tag_ids)");
            args.add(UUID.fromString(String.valueOf(f.get("tagId"))));
        }
        if (f.get("createdFrom") != null) {
            where.append(" AND l.created_at >= ?");
            args.add(Timestamp.from(Instant.parse(String.valueOf(f.get("createdFrom")))));
        }
        if (f.get("createdTo") != null) {
            where.append(" AND l.created_at <= ?");
            args.add(Timestamp.from(Instant.parse(String.valueOf(f.get("createdTo")))));
        }
        if (f.containsKey("hasNextFollowUp") && f.get("hasNextFollowUp") != null) {
            if (bool(f.get("hasNextFollowUp"), true)) {
                where.append(" AND l.next_follow_up_at IS NOT NULL");
            } else {
                where.append(" AND l.next_follow_up_at IS NULL");
            }
        }
        if (f.get("untouchedDays") != null) {
            int days = Integer.parseInt(String.valueOf(f.get("untouchedDays")));
            if (days < 1 || days > 3650) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "untouchedDays is invalid.");
            }
            where.append(" AND COALESCE((SELECT max(a.occurred_at) FROM lead_activity a "
                    + "WHERE a.organization_id = l.organization_id AND a.lead_id = l.id), l.created_at) "
                    + "< now() - (? * interval '1 day')");
            args.add(days);
        }
    }

    private static String leadSort(String sort) {
        if (sort == null || sort.isBlank()) {
            return "l.created_at DESC";
        }
        String[] parts = sort.split(":", 2);
        String column = LEAD_SORT_FIELDS.get(parts[0]);
        if (column == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "sort is invalid.");
        }
        String dir = parts.length > 1 && "desc".equalsIgnoreCase(parts[1]) ? "DESC" : "ASC";
        return column + " " + dir;
    }

    private ExportJobResponse loadResponse(Actor actor, UUID exportId, String baseUrl) {
        Row row = loadRow(actor.orgId(), exportId);
        if (row == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Export not found.");
        }
        if ("MANAGER".equals(actor.role()) && !actor.userId().equals(row.requestedBy())) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Export not found.");
        }
        String downloadUrl = null;
        Instant expiresAt = row.downloadExpiresAt();
        if ("COMPLETED".equals(row.status())
                && row.storageKey() != null
                && expiresAt != null
                && Instant.now().isBefore(expiresAt)) {
            long expires = expiresAt.getEpochSecond();
            downloadUrl = baseUrl + "/api/v1/exports/" + exportId + "?org=" + actor.orgId() + "&expires=" + expires
                    + "&signature=" + sign(actor.orgId(), exportId, expires);
        }
        return new ExportJobResponse(
                row.id(),
                row.resource(),
                row.status(),
                row.rowCount(),
                downloadUrl,
                expiresAt,
                row.failureReason(),
                row.createdAt(),
                row.startedAt(),
                row.finishedAt());
    }

    private Row loadRow(UUID orgId, UUID exportId) {
        List<Row> rows = jdbc.query(
                "SELECT id, organization_id, requested_by, resource, filters::text AS filters, sort, status, "
                        + "row_count, storage_key, download_expires_at, failure_reason, created_at, started_at, "
                        + "finished_at FROM export_job WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> mapRow(rs),
                orgId,
                exportId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private static Row mapRow(ResultSet rs) throws SQLException {
        return new Row(
                rs.getObject("id", UUID.class),
                rs.getObject("organization_id", UUID.class),
                rs.getObject("requested_by", UUID.class),
                rs.getString("resource"),
                rs.getString("filters"),
                rs.getString("sort"),
                rs.getString("status"),
                (Integer) rs.getObject("row_count"),
                rs.getString("storage_key"),
                instant(rs.getTimestamp("download_expires_at")),
                rs.getString("failure_reason"),
                instant(rs.getTimestamp("created_at")),
                instant(rs.getTimestamp("started_at")),
                instant(rs.getTimestamp("finished_at")));
    }

    private void requireExportPermission(Actor actor) {
        if ("ADMIN".equals(actor.role())) {
            return;
        }
        if ("MANAGER".equals(actor.role())) {
            Long cnt = jdbc.queryForObject(
                    "SELECT count(*) FROM role_permission rp JOIN role r ON r.id = rp.role_id "
                            + "JOIN permission p ON p.id = rp.permission_id "
                            + "WHERE r.code = 'MANAGER' AND p.code = 'lead.export'",
                    Long.class);
            if (cnt != null && cnt > 0) {
                return;
            }
        }
        throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "You do not have permission to export leads.");
    }

    private UUID loadIdempotent(UUID orgId, String scope, String key) {
        List<String> rows = jdbc.query(
                "SELECT response_body::text FROM idempotency_record "
                        + "WHERE organization_id = ? AND scope = ? AND idempotency_key = ?",
                (rs, rowNum) -> rs.getString(1),
                orgId,
                scope,
                key);
        if (rows.isEmpty()) {
            return null;
        }
        String json = rows.get(0);
        int idx = json.indexOf("\"exportId\"");
        if (idx < 0) return null;
        int colon = json.indexOf(':', idx);
        int start = json.indexOf('"', colon + 1);
        int end = json.indexOf('"', start + 1);
        try {
            return UUID.fromString(json.substring(start + 1, end));
        } catch (IllegalArgumentException | StringIndexOutOfBoundsException e) {
            return null;
        }
    }

    private void storeIdempotent(UUID orgId, String scope, String key, UUID exportId) {
        jdbc.update(
                "INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body) "
                        + "VALUES (?,?,?,CAST(? AS jsonb)) ON CONFLICT DO NOTHING",
                orgId,
                scope,
                key,
                "{\"exportId\":\"" + exportId + "\"}");
    }

    private Map<String, Object> parseFilters(String json) {
        if (json == null || json.isBlank()) {
            return Map.of();
        }
        try {
            return objectMapper.readValue(json, new TypeReference<Map<String, Object>>() {});
        } catch (JacksonException e) {
            return Map.of();
        }
    }

    private String toJson(Object value) {
        try {
            return objectMapper.writeValueAsString(value);
        } catch (JacksonException e) {
            throw new IllegalStateException("Cannot serialise export filters.", e);
        }
    }

    private String sign(UUID orgId, UUID exportId, long expires) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(signingKey.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] digest =
                    mac.doFinal(("export:" + orgId + ":" + exportId + ":" + expires).getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("Cannot sign the download link.", e);
        }
    }

    private static String str(ResultSet rs, String column) throws SQLException {
        String value = rs.getString(column);
        return value == null ? "" : value;
    }

    private static String time(ResultSet rs, String column) throws SQLException {
        Timestamp ts = rs.getTimestamp(column);
        return ts == null ? "" : ts.toInstant().toString();
    }

    private static Instant instant(Timestamp ts) {
        return ts == null ? null : ts.toInstant();
    }

    private static boolean bool(Object value, boolean def) {
        if (value == null) return def;
        if (value instanceof Boolean b) return b;
        return Boolean.parseBoolean(String.valueOf(value));
    }

    private static String escapeLike(String value) {
        return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    private static void runAfterCommit(Runnable task) {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    task.run();
                }
            });
        } else {
            task.run();
        }
    }

    private static String traceId() {
        String traceId = MDC.get("traceId");
        return traceId == null || traceId.isBlank() ? "no-trace" : traceId;
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private Actor loadActor(UUID orgId, UUID userId) {
        List<Actor> rows = jdbc.query(
                "SELECT r.code AS role, u.team_id FROM user_account u "
                        + "JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id "
                        + "JOIN role r ON r.id = ur.role_id "
                        + "WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE' LIMIT 1",
                (rs, rowNum) -> new Actor(orgId, userId, rs.getString("role"), rs.getObject("team_id", UUID.class)),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
        return rows.get(0);
    }
}
