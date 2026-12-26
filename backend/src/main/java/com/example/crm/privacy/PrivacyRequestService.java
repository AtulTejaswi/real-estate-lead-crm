package com.example.crm.privacy;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.slf4j.MDC;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Phase 9: privacy requests (SET-05, STORE-01). Admin creates and handles requests. Completing an
 * ERASURE request erases the matching person's leads, files and history; completing a DO_NOT_CONTACT
 * request stops all contact on matching leads.
 */
@Service
public class PrivacyRequestService {

    private static final List<String> TYPES =
            List.of("ACCESS", "EXPORT", "CORRECTION", "ERASURE", "DO_NOT_CONTACT", "GRIEVANCE", "NOMINATION");
    private static final List<String> STATUSES = List.of("RECEIVED", "IN_PROGRESS", "COMPLETED", "REJECTED");

    private final JdbcTemplate jdbc;
    private final AuditEventWriter auditEventWriter;
    private final PersonalDataErasureService erasureService;

    public PrivacyRequestService(
            JdbcTemplate jdbc, AuditEventWriter auditEventWriter, PersonalDataErasureService erasureService) {
        this.jdbc = jdbc;
        this.auditEventWriter = auditEventWriter;
        this.erasureService = erasureService;
    }

    private record Actor(UUID orgId, UUID userId, String role) {}

    public record UserRef(UUID id, String name) {}

    public record PageMeta(int page, int size, long totalElements, int totalPages) {}

    public record PrivacyRequestView(
            UUID id,
            String type,
            String status,
            String subjectName,
            String subjectPhone,
            String subjectEmail,
            String details,
            String outcome,
            UserRef handledBy,
            Instant dueAt,
            Instant completedAt,
            Instant createdAt,
            Instant updatedAt,
            int version) {}

    public record PrivacyRequestPage(List<PrivacyRequestView> items, PageMeta page) {}

    @Transactional(readOnly = true)
    public PrivacyRequestPage list(UUID orgId, UUID userId, int page, int size, String statusRaw, String typeRaw) {
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        if (page < 0 || size < 1 || size > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid page or size.");
        }
        String status = optionalEnum(statusRaw, "status", STATUSES);
        String type = optionalEnum(typeRaw, "type", TYPES);
        StringBuilder where = new StringBuilder(" WHERE r.organization_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        if (status != null) {
            where.append(" AND r.status = ?");
            args.add(status);
        }
        if (type != null) {
            where.append(" AND r.type = ?");
            args.add(type);
        }
        Long total = jdbc.queryForObject("SELECT count(*) FROM privacy_request r" + where, Long.class, args.toArray());
        long totalElements = total == null ? 0 : total;
        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(size);
        pageArgs.add(page * size);
        List<PrivacyRequestView> items = jdbc.query(
                "SELECT r.id, r.type, r.status, r.subject_name, r.subject_phone, r.subject_email, r.details,"
                        + " r.outcome, r.handled_by, u.name AS handled_by_name, r.due_at, r.completed_at,"
                        + " r.created_at, r.updated_at, r.version"
                        + " FROM privacy_request r LEFT JOIN user_account u ON u.organization_id = r.organization_id"
                        + " AND u.id = r.handled_by"
                        + where
                        + " ORDER BY r.created_at DESC, r.id DESC LIMIT ? OFFSET ?",
                (rs, rowNum) -> mapRow(rs),
                pageArgs.toArray());
        int totalPages = totalElements == 0 ? 0 : (int) ((totalElements + size - 1) / size);
        return new PrivacyRequestPage(items, new PageMeta(page, size, totalElements, totalPages));
    }

    @Transactional(readOnly = true)
    public PrivacyRequestView get(UUID orgId, UUID userId, UUID requestId) {
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        PrivacyRequestView view = load(orgId, requestId);
        if (view == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Privacy request not found.");
        }
        return view;
    }

    @Transactional
    public PrivacyRequestView create(UUID orgId, UUID userId, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        String type = requiredEnum(body, "type", TYPES);
        String subjectName = requiredText(body, "subjectName", 200);
        String subjectPhone = optionalText(body, "subjectPhone", 32);
        String subjectEmail = optionalText(body, "subjectEmail", 254);
        if (subjectEmail != null && !subjectEmail.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            throw validation("subjectEmail is invalid.");
        }
        String details = optionalText(body, "details", 5000);

        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO privacy_request (id, organization_id, type, status, subject_name, subject_phone,"
                        + " subject_email, details, due_at, created_by, created_at, updated_at)"
                        + " VALUES (?, ?, ?, 'RECEIVED', ?, ?, ?, ?, now() + interval '30 days', ?, now(), now())",
                id,
                orgId,
                type,
                subjectName,
                subjectPhone,
                subjectEmail,
                details,
                userId);
        auditEventWriter.write(new AuditEvent(
                orgId,
                userId,
                AuditEvent.ActorType.USER,
                "PRIVACY_REQUEST_CREATED",
                "privacy_request",
                id,
                null,
                null,
                traceId(),
                Map.of("type", type)));
        return load(orgId, id);
    }

    @Transactional
    public PrivacyRequestView update(
            UUID orgId, UUID userId, UUID requestId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        PrivacyRequestView current = load(orgId, requestId);
        if (current == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Privacy request not found.");
        }
        requireIfMatch(ifMatch, current.version());
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        boolean hasStatus = body.containsKey("status");
        boolean hasOutcome = body.containsKey("outcome");
        if (!hasStatus && !hasOutcome) {
            throw validation("status or outcome is required.");
        }
        String newStatus = hasStatus ? requiredEnum(body, "status", STATUSES) : current.status();
        String newOutcome = hasOutcome ? optionalText(body, "outcome", 5000) : current.outcome();
        Instant completedAt = "COMPLETED".equals(newStatus)
                ? ("COMPLETED".equals(current.status()) && current.completedAt() != null
                        ? current.completedAt()
                        : Instant.now())
                : null;

        int updated = jdbc.update(
                "UPDATE privacy_request SET status = ?, outcome = ?, handled_by = ?, completed_at = ?,"
                        + " version = version + 1, updated_at = now()"
                        + " WHERE organization_id = ? AND id = ? AND version = ?",
                newStatus,
                newOutcome,
                actor.userId(),
                completedAt == null ? null : java.sql.Timestamp.from(completedAt),
                orgId,
                requestId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }

        boolean justCompleted = !"COMPLETED".equals(current.status()) && "COMPLETED".equals(newStatus);
        if (justCompleted && "ERASURE".equals(current.type())) {
            int erased = erasureService.eraseMatchingLeads(orgId, current.subjectPhone(), current.subjectEmail());
            auditEventWriter.write(new AuditEvent(
                    orgId,
                    userId,
                    AuditEvent.ActorType.USER,
                    "PRIVACY_ERASURE_COMPLETED",
                    "privacy_request",
                    requestId,
                    null,
                    null,
                    traceId(),
                    Map.of("leadsErased", erased)));
        } else if (justCompleted && "DO_NOT_CONTACT".equals(current.type())) {
            int marked = erasureService.markDoNotContact(orgId, current.subjectPhone(), current.subjectEmail());
            auditEventWriter.write(new AuditEvent(
                    orgId,
                    userId,
                    AuditEvent.ActorType.USER,
                    "PRIVACY_DO_NOT_CONTACT_COMPLETED",
                    "privacy_request",
                    requestId,
                    null,
                    null,
                    traceId(),
                    Map.of("leadsUpdated", marked)));
        }
        auditEventWriter.write(new AuditEvent(
                orgId,
                userId,
                AuditEvent.ActorType.USER,
                "PRIVACY_REQUEST_UPDATED",
                "privacy_request",
                requestId,
                null,
                null,
                traceId(),
                Map.of("type", current.type(), "status", newStatus)));
        return load(orgId, requestId);
    }

    private PrivacyRequestView load(UUID orgId, UUID requestId) {
        List<PrivacyRequestView> rows = jdbc.query(
                "SELECT r.id, r.type, r.status, r.subject_name, r.subject_phone, r.subject_email, r.details,"
                        + " r.outcome, r.handled_by, u.name AS handled_by_name, r.due_at, r.completed_at,"
                        + " r.created_at, r.updated_at, r.version"
                        + " FROM privacy_request r LEFT JOIN user_account u ON u.organization_id = r.organization_id"
                        + " AND u.id = r.handled_by WHERE r.organization_id = ? AND r.id = ?",
                (rs, rowNum) -> mapRow(rs),
                orgId,
                requestId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private static PrivacyRequestView mapRow(ResultSet rs) throws SQLException {
        UUID handledById = rs.getObject("handled_by", UUID.class);
        String handledByName = rs.getString("handled_by_name");
        UserRef handledBy =
                handledById == null ? null : new UserRef(handledById, handledByName == null ? "" : handledByName);
        return new PrivacyRequestView(
                rs.getObject("id", UUID.class),
                rs.getString("type"),
                rs.getString("status"),
                rs.getString("subject_name"),
                rs.getString("subject_phone"),
                rs.getString("subject_email"),
                rs.getString("details"),
                rs.getString("outcome"),
                handledBy,
                toInstant(rs.getTimestamp("due_at")),
                toInstant(rs.getTimestamp("completed_at")),
                toInstant(rs.getTimestamp("created_at")),
                toInstant(rs.getTimestamp("updated_at")),
                rs.getInt("version"));
    }

    private Actor loadActor(UUID orgId, UUID userId) {
        List<Actor> rows = jdbc.query(
                "SELECT r.code AS role FROM user_account u "
                        + "JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id "
                        + "JOIN role r ON r.id = ur.role_id "
                        + "WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE' LIMIT 1",
                (rs, rowNum) -> new Actor(orgId, userId, rs.getString("role")),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
        return rows.get(0);
    }

    private static void requireAdmin(Actor actor) {
        if (!"ADMIN".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin can handle privacy requests.");
        }
    }

    private static void requireIfMatch(String ifMatch, int version) {
        if (ifMatch == null || ifMatch.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "If-Match is required.");
        }
        String trimmed = ifMatch.strip();
        if (!trimmed.matches("^\"[0-9]+\"$")) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_IF_MATCH", "If-Match must be a quoted version.");
        }
        int expected = Integer.parseInt(trimmed.substring(1, trimmed.length() - 1));
        if (expected != version) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
    }

    private static ApiException validation(String detail) {
        return new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", detail);
    }

    private static String requiredText(Map<String, Object> body, String key, int max) {
        Object raw = body.get(key);
        if (!(raw instanceof String text) || text.strip().isEmpty()) {
            throw validation(key + " is required.");
        }
        String value = text.strip();
        if (value.length() > max) {
            throw validation(key + " is too long.");
        }
        return value;
    }

    private static String optionalText(Map<String, Object> body, String key, int max) {
        Object raw = body.get(key);
        if (raw == null) {
            return null;
        }
        if (!(raw instanceof String text)) {
            throw validation(key + " must be text.");
        }
        String value = text.strip();
        if (value.length() > max) {
            throw validation(key + " is too long.");
        }
        return value.isEmpty() ? null : value;
    }

    private static String requiredEnum(Map<String, Object> body, String key, List<String> allowed) {
        Object raw = body.get(key);
        if (!(raw instanceof String text)) {
            throw validation(key + " is invalid.");
        }
        String value = text.strip().toUpperCase(Locale.ROOT);
        if (!allowed.contains(value)) {
            throw validation(key + " is invalid.");
        }
        return value;
    }

    private static String optionalEnum(String raw, String key, List<String> allowed) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String value = raw.strip().toUpperCase(Locale.ROOT);
        if (!allowed.contains(value)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", key + " is invalid.");
        }
        return value;
    }

    private static Instant toInstant(java.sql.Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toInstant();
    }

    private static String traceId() {
        String traceId = MDC.get("traceId");
        return traceId == null || traceId.isBlank() ? "no-trace" : traceId;
    }
}
