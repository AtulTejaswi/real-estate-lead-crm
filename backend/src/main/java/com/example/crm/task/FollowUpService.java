package com.example.crm.task;

import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.DateTimeException;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;

/**
 * Follow-up tasks (TASK-01..04): create with past-due confirmation, Today/Overdue/Upcoming views in
 * the organisation timezone, reschedule, complete with outcome and optional next task, cancel with
 * reason. Every change is written to the lead timeline and keeps the task row as history.
 */
@Service
public class FollowUpService {

    private static final List<String> TASK_TYPES =
            List.of("CALL", "WHATSAPP", "MEETING", "SITE_VISIT", "EMAIL", "OTHER");
    private static final List<String> TASK_STATUSES = List.of("OPEN", "COMPLETED", "CANCELLED");
    private static final List<String> VIEWS = List.of("overdue", "today", "upcoming", "all");
    private static final String CREATE_SCOPE = "FOLLOW_UP_CREATE";

    private final JdbcTemplate jdbc;
    private final ObjectMapper objectMapper;

    public FollowUpService(JdbcTemplate jdbc, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.objectMapper = objectMapper;
    }

    private record Actor(UUID orgId, UUID userId, String role, UUID teamId) {}

    public record LeadRef(UUID id, String name, String leadNumber) {}

    public record UserRef(UUID id, String name) {}

    public record PageMeta(int page, int size, long totalElements, int totalPages) {}

    public record FollowUpView(
            UUID id,
            LeadRef lead,
            UserRef assignee,
            String type,
            Instant dueAt,
            String status,
            String notes,
            String outcome,
            Instant completedAt,
            UserRef completedBy,
            String cancelledReason,
            Instant createdAt,
            Instant updatedAt,
            int version) {}

    public record FollowUpPage(List<FollowUpView> items, PageMeta page) {}

    public record CompleteResponse(FollowUpView task, FollowUpView nextTask) {}

    @Transactional(readOnly = true)
    public FollowUpPage list(
            UUID orgId, UUID userId, int page, int size, String view, UUID leadId, UUID assigneeId, String status) {
        Actor actor = loadActor(orgId, userId);
        if (page < 0 || size < 1 || size > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid page or size.");
        }
        String normalizedView =
                view == null || view.isBlank() ? "all" : view.strip().toLowerCase(Locale.ROOT);
        if (!VIEWS.contains(normalizedView)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid view.");
        }
        String normalizedStatus = null;
        if (status != null && !status.isBlank()) {
            normalizedStatus = status.strip().toUpperCase(Locale.ROOT);
            if (!TASK_STATUSES.contains(normalizedStatus)) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid status.");
            }
        }

        StringBuilder where = new StringBuilder(" WHERE t.organization_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());

        if ("AGENT".equals(actor.role())) {
            where.append(" AND (t.assignee_id = ? OR l.assigned_user_id = ?)");
            args.add(actor.userId());
            args.add(actor.userId());
        } else if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                where.append(" AND (l.assigned_user_id IS NULL OR t.assignee_id = ?)");
                args.add(actor.userId());
            } else {
                where.append(" AND (l.assigned_user_id IS NULL OR t.assignee_id = ? "
                        + "OR l.assigned_user_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?) "
                        + "OR t.assignee_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?))");
                args.add(actor.userId());
                args.add(actor.orgId());
                args.add(actor.teamId());
                args.add(actor.orgId());
                args.add(actor.teamId());
            }
        }

        if (leadId != null) {
            where.append(" AND t.lead_id = ?");
            args.add(leadId);
        }
        if (assigneeId != null) {
            where.append(" AND t.assignee_id = ?");
            args.add(assigneeId);
        }

        ZoneId zone = orgZone(actor.orgId());
        Instant startOfToday = ZonedDateTime.ofInstant(Instant.now(), zone)
                .toLocalDate()
                .atStartOfDay(zone)
                .toInstant();
        Instant startOfTomorrow =
                ZonedDateTime.ofInstant(startOfToday, zone).plusDays(1).toInstant();

        if (!"all".equals(normalizedView)) {
            if (normalizedStatus == null) {
                where.append(" AND t.status = 'OPEN'");
            }
            if ("overdue".equals(normalizedView)) {
                where.append(" AND t.due_at < ?");
                args.add(Timestamp.from(startOfToday));
            } else if ("today".equals(normalizedView)) {
                where.append(" AND t.due_at >= ? AND t.due_at < ?");
                args.add(Timestamp.from(startOfToday));
                args.add(Timestamp.from(startOfTomorrow));
            } else if ("upcoming".equals(normalizedView)) {
                where.append(" AND t.due_at >= ?");
                args.add(Timestamp.from(startOfTomorrow));
            }
        }
        if (normalizedStatus != null) {
            where.append(" AND t.status = ?");
            args.add(normalizedStatus);
        }

        String from = " FROM follow_up_task t"
                + " JOIN lead l ON l.organization_id = t.organization_id AND l.id = t.lead_id"
                + " JOIN user_account a ON a.organization_id = t.organization_id AND a.id = t.assignee_id";

        Long total = jdbc.queryForObject("SELECT count(*)" + from + where, Long.class, args.toArray());
        long totalElements = total == null ? 0 : total;

        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(size);
        pageArgs.add(page * size);

        String sql = "SELECT t.id, t.lead_id, l.name AS lead_name, l.lead_number, t.assignee_id, "
                + "a.name AS assignee_name, t.type, t.due_at, t.status, t.notes, t.outcome, t.completed_at, "
                + "t.completed_by, cb.name AS completed_by_name, t.cancelled_reason, t.created_at, t.updated_at, "
                + "t.version"
                + from
                + " LEFT JOIN user_account cb ON cb.organization_id = t.organization_id AND cb.id = t.completed_by"
                + where
                + " ORDER BY t.due_at ASC, t.id ASC LIMIT ? OFFSET ?";
        List<FollowUpView> items = jdbc.query(sql, (rs, rowNum) -> mapTask(rs), pageArgs.toArray());
        int totalPages = totalElements == 0 ? 0 : (int) ((totalElements + size - 1) / size);
        return new FollowUpPage(items, new PageMeta(page, size, totalElements, totalPages));
    }

    @Transactional
    public FollowUpView create(UUID orgId, UUID userId, Map<String, Object> body, String idempotencyKey) {
        Actor actor = loadActor(orgId, userId);
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            FollowUpView cached = loadIdempotent(actor.orgId(), idempotencyKey);
            if (cached != null) {
                return cached;
            }
        }
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        UUID leadId = requiredUuid(body, "leadId");
        String type = optionalEnum(body, "type", TASK_TYPES, null);
        if (type == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "type is required.");
        }
        Instant dueAt = requiredInstant(body, "dueAt");
        String notes = optionalText(body, "notes", 5000);
        boolean confirmPastDue = optionalBoolean(body, "confirmPastDue", false);

        LeadInfo lead = loadLeadInScope(actor, leadId);
        if (dueAt.isBefore(Instant.now()) && !confirmPastDue) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "PAST_DUE_CONFIRMATION_REQUIRED",
                    "dueAt is in the past. Set confirmPastDue=true to schedule it anyway.");
        }
        UUID assigneeId = resolveAssignee(actor, optionalUuid(body, "assigneeId"), lead.assignedUserId());

        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO follow_up_task (id, organization_id, lead_id, assignee_id, type, due_at, status, "
                        + "notes, created_by, updated_by) VALUES (?,?,?,?,?,?, 'OPEN', ?,?,?)",
                id,
                actor.orgId(),
                leadId,
                assigneeId,
                type,
                Timestamp.from(dueAt),
                notes,
                actor.userId(),
                actor.userId());
        writeActivity(
                actor.orgId(),
                leadId,
                "FOLLOW_UP_CREATED",
                actor.userId(),
                "Follow-up scheduled (" + type + ")",
                details("taskId", id.toString(), "type", type, "dueAt", dueAt.toString()));
        syncNextFollowUp(actor.orgId(), leadId);
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            storeIdempotent(actor.orgId(), idempotencyKey, id);
        }
        return loadTask(actor.orgId(), id);
    }

    @Transactional(readOnly = true)
    public FollowUpView get(UUID orgId, UUID userId, UUID taskId) {
        Actor actor = loadActor(orgId, userId);
        FollowUpView task = loadTask(actor.orgId(), taskId);
        if (task == null || !taskInScope(actor, task)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Follow-up not found.");
        }
        return task;
    }

    @Transactional
    public FollowUpView update(UUID orgId, UUID userId, UUID taskId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        FollowUpView current = loadTask(actor.orgId(), taskId);
        if (current == null || !taskInScope(actor, current)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Follow-up not found.");
        }
        requireIfMatch(ifMatch, current.version());
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        if (body.containsKey("type")) {
            String type = optionalEnum(body, "type", TASK_TYPES, null);
            if (type == null) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "type is invalid.");
            }
            sets.add("type = ?");
            args.add(type);
        }
        if (body.containsKey("notes")) {
            sets.add("notes = ?");
            args.add(optionalText(body, "notes", 5000));
        }
        if (body.containsKey("assigneeId")) {
            UUID assigneeId = requiredUuid(body, "assigneeId");
            UUID resolved =
                    resolveAssignee(actor, assigneeId, current.assignee().id());
            sets.add("assignee_id = ?");
            args.add(resolved);
        }
        if (sets.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(taskId);
        args.add(current.version());
        int updated = jdbc.update(
                "UPDATE follow_up_task SET " + String.join(", ", sets)
                        + " WHERE organization_id = ? AND id = ? AND version = ?",
                args.toArray());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        return loadTask(actor.orgId(), taskId);
    }

    @Transactional
    public FollowUpView reschedule(UUID orgId, UUID userId, UUID taskId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        FollowUpView current = loadTask(actor.orgId(), taskId);
        if (current == null || !taskInScope(actor, current)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Follow-up not found.");
        }
        requireIfMatch(ifMatch, current.version());
        if (!"OPEN".equals(current.status())) {
            throw new ApiException(HttpStatus.CONFLICT, "TASK_NOT_OPEN", "Only an open task can be rescheduled.");
        }
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        Instant dueAt = requiredInstant(body, "dueAt");
        String reason = optionalText(body, "reason", 500);
        boolean confirmPastDue = optionalBoolean(body, "confirmPastDue", false);
        if (dueAt.isBefore(Instant.now()) && !confirmPastDue) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "PAST_DUE_CONFIRMATION_REQUIRED",
                    "dueAt is in the past. Set confirmPastDue=true to schedule it anyway.");
        }
        int updated = jdbc.update(
                "UPDATE follow_up_task SET due_at = ?, version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND id = ? AND version = ?",
                Timestamp.from(dueAt),
                actor.userId(),
                actor.orgId(),
                taskId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        Map<String, Object> details = details(
                "taskId", taskId.toString(), "fromDueAt", current.dueAt().toString(), "toDueAt", dueAt.toString());
        if (reason != null) {
            details.put("reason", reason);
        }
        writeActivity(
                actor.orgId(),
                current.lead().id(),
                "FOLLOW_UP_RESCHEDULED",
                actor.userId(),
                "Follow-up rescheduled",
                details);
        syncNextFollowUp(actor.orgId(), current.lead().id());
        return loadTask(actor.orgId(), taskId);
    }

    @Transactional
    public CompleteResponse complete(UUID orgId, UUID userId, UUID taskId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        FollowUpView current = loadTask(actor.orgId(), taskId);
        if (current == null || !taskInScope(actor, current)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Follow-up not found.");
        }
        requireIfMatch(ifMatch, current.version());
        if (!"OPEN".equals(current.status())) {
            throw new ApiException(HttpStatus.CONFLICT, "TASK_NOT_OPEN", "Only an open task can be completed.");
        }
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        String outcome = requiredText(body, "outcome", 500);
        String note = optionalText(body, "note", 5000);
        Instant now = Instant.now();
        int updated = jdbc.update(
                "UPDATE follow_up_task SET status = 'COMPLETED', outcome = ?, completed_at = ?, completed_by = ?, "
                        + "version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND id = ? AND version = ?",
                outcome,
                Timestamp.from(now),
                actor.userId(),
                actor.userId(),
                actor.orgId(),
                taskId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        Map<String, Object> details = details("taskId", taskId.toString(), "type", current.type(), "outcome", outcome);
        if (note != null) {
            details.put("note", note);
        }
        writeActivity(
                actor.orgId(),
                current.lead().id(),
                "FOLLOW_UP_COMPLETED",
                actor.userId(),
                "Follow-up completed: " + truncate(outcome, 400),
                details);

        FollowUpView nextTask = null;
        Map<String, Object> scheduleNext = mapField(body, "scheduleNext");
        if (scheduleNext != null) {
            String nextType = optionalEnum(scheduleNext, "type", TASK_TYPES, null);
            if (nextType == null) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "scheduleNext.type is required.");
            }
            Instant nextDueAt = requiredInstant(scheduleNext, "dueAt");
            String nextNotes = optionalText(scheduleNext, "notes", 5000);
            UUID nextId = Uuids.v7();
            jdbc.update(
                    "INSERT INTO follow_up_task (id, organization_id, lead_id, assignee_id, type, due_at, status, "
                            + "notes, created_by, updated_by) VALUES (?,?,?,?,?,?, 'OPEN', ?,?,?)",
                    nextId,
                    actor.orgId(),
                    current.lead().id(),
                    current.assignee().id(),
                    nextType,
                    Timestamp.from(nextDueAt),
                    nextNotes,
                    actor.userId(),
                    actor.userId());
            writeActivity(
                    actor.orgId(),
                    current.lead().id(),
                    "FOLLOW_UP_CREATED",
                    actor.userId(),
                    "Follow-up scheduled (" + nextType + ")",
                    details(
                            "taskId",
                            nextId.toString(),
                            "type",
                            nextType,
                            "dueAt",
                            nextDueAt.toString(),
                            "fromTaskId",
                            taskId.toString()));
            nextTask = loadTask(actor.orgId(), nextId);
        }
        syncNextFollowUp(actor.orgId(), current.lead().id());
        return new CompleteResponse(loadTask(actor.orgId(), taskId), nextTask);
    }

    @Transactional
    public FollowUpView cancel(UUID orgId, UUID userId, UUID taskId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        FollowUpView current = loadTask(actor.orgId(), taskId);
        if (current == null || !taskInScope(actor, current)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Follow-up not found.");
        }
        requireIfMatch(ifMatch, current.version());
        if (!"OPEN".equals(current.status())) {
            throw new ApiException(HttpStatus.CONFLICT, "TASK_NOT_OPEN", "Only an open task can be cancelled.");
        }
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        String reason = requiredText(body, "reason", 500);
        int updated = jdbc.update(
                "UPDATE follow_up_task SET status = 'CANCELLED', cancelled_reason = ?, version = version + 1, "
                        + "updated_at = now(), updated_by = ? WHERE organization_id = ? AND id = ? AND version = ?",
                reason,
                actor.userId(),
                actor.orgId(),
                taskId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        Map<String, Object> details = details("taskId", taskId.toString(), "reason", reason);
        writeActivity(
                actor.orgId(),
                current.lead().id(),
                "FOLLOW_UP_CANCELLED",
                actor.userId(),
                "Follow-up cancelled",
                details);
        syncNextFollowUp(actor.orgId(), current.lead().id());
        return loadTask(actor.orgId(), taskId);
    }

    // ---------------------------------------------------------------- helpers

    private Actor loadActor(UUID orgId, UUID userId) {
        setTenant(orgId);
        List<Actor> rows = jdbc.query(
                "SELECT r.code AS role, u.team_id FROM user_account u "
                        + "JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id "
                        + "JOIN role r ON r.id = ur.role_id "
                        + "WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE' LIMIT 1",
                (rs, rowNum) -> new Actor(orgId, userId, rs.getString("role"), rs.getObject("team_id", UUID.class)),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        return rows.get(0);
    }

    private record LeadInfo(UUID id, String name, String leadNumber, UUID assignedUserId) {}

    private LeadInfo loadLeadInScope(Actor actor, UUID leadId) {
        List<LeadInfo> rows = jdbc.query(
                "SELECT id, name, lead_number, assigned_user_id FROM lead "
                        + "WHERE organization_id = ? AND id = ? AND archived_at IS NULL",
                (rs, rowNum) -> new LeadInfo(
                        rs.getObject("id", UUID.class),
                        rs.getString("name"),
                        rs.getString("lead_number"),
                        rs.getObject("assigned_user_id", UUID.class)),
                actor.orgId(),
                leadId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        LeadInfo lead = rows.get(0);
        if (!assigneeInScope(actor, lead.assignedUserId())) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        return lead;
    }

    private boolean taskInScope(Actor actor, FollowUpView task) {
        if ("ADMIN".equals(actor.role())) return true;
        if ("AGENT".equals(actor.role())) {
            if (actor.userId().equals(task.assignee().id())) return true;
        }
        if ("MANAGER".equals(actor.role()) && actor.teamId() != null) {
            Long cnt = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND team_id = ?",
                    Long.class,
                    actor.orgId(),
                    task.assignee().id(),
                    actor.teamId());
            if (cnt != null && cnt > 0) return true;
        }
        return assigneeInScope(actor, leadAssignee(actor.orgId(), task.lead().id()));
    }

    private UUID leadAssignee(UUID orgId, UUID leadId) {
        List<UUID> rows = jdbc.query(
                "SELECT assigned_user_id FROM lead WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> rs.getObject("assigned_user_id", UUID.class),
                orgId,
                leadId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private boolean assigneeInScope(Actor actor, UUID assignedUserId) {
        if ("ADMIN".equals(actor.role())) return true;
        if ("AGENT".equals(actor.role())) return actor.userId().equals(assignedUserId);
        if ("MANAGER".equals(actor.role())) {
            if (assignedUserId == null) return true;
            if (actor.teamId() == null) return false;
            Long cnt = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND team_id = ?",
                    Long.class,
                    actor.orgId(),
                    assignedUserId,
                    actor.teamId());
            return cnt != null && cnt > 0;
        }
        return false;
    }

    private UUID resolveAssignee(Actor actor, UUID requested, UUID leadAssignee) {
        if ("AGENT".equals(actor.role())) {
            if (requested != null && !requested.equals(actor.userId())) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assigneeId is out of scope.");
            }
            return actor.userId();
        }
        if (requested == null) {
            if (leadAssignee != null && userAssignable(actor, leadAssignee)) {
                return leadAssignee;
            }
            return actor.userId();
        }
        if (!userAssignable(actor, requested)) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assigneeId is invalid or out of scope.");
        }
        return requested;
    }

    private boolean userAssignable(Actor actor, UUID targetUserId) {
        List<UUID> teamRows = jdbc.query(
                "SELECT team_id FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                (rs, rowNum) -> rs.getObject("team_id", UUID.class),
                actor.orgId(),
                targetUserId);
        if (teamRows.isEmpty()) return false;
        if ("MANAGER".equals(actor.role())) {
            return actor.teamId() != null && actor.teamId().equals(teamRows.get(0));
        }
        return true;
    }

    private FollowUpView loadTask(UUID orgId, UUID taskId) {
        List<FollowUpView> rows = jdbc.query(
                "SELECT t.id, t.lead_id, l.name AS lead_name, l.lead_number, t.assignee_id, "
                        + "a.name AS assignee_name, t.type, t.due_at, t.status, t.notes, t.outcome, t.completed_at, "
                        + "t.completed_by, cb.name AS completed_by_name, t.cancelled_reason, t.created_at, "
                        + "t.updated_at, t.version FROM follow_up_task t "
                        + "JOIN lead l ON l.organization_id = t.organization_id AND l.id = t.lead_id "
                        + "JOIN user_account a ON a.organization_id = t.organization_id AND a.id = t.assignee_id "
                        + "LEFT JOIN user_account cb ON cb.organization_id = t.organization_id "
                        + "AND cb.id = t.completed_by "
                        + "WHERE t.organization_id = ? AND t.id = ?",
                (rs, rowNum) -> mapTask(rs),
                orgId,
                taskId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private FollowUpView mapTask(ResultSet rs) throws SQLException {
        UUID leadId = rs.getObject("lead_id", UUID.class);
        UUID assigneeId = rs.getObject("assignee_id", UUID.class);
        UUID completedById = rs.getObject("completed_by", UUID.class);
        return new FollowUpView(
                rs.getObject("id", UUID.class),
                new LeadRef(leadId, rs.getString("lead_name"), rs.getString("lead_number")),
                new UserRef(assigneeId, rs.getString("assignee_name")),
                rs.getString("type"),
                rs.getTimestamp("due_at").toInstant(),
                rs.getString("status"),
                rs.getString("notes"),
                rs.getString("outcome"),
                toInstant(rs.getTimestamp("completed_at")),
                completedById == null ? null : new UserRef(completedById, rs.getString("completed_by_name")),
                rs.getString("cancelled_reason"),
                rs.getTimestamp("created_at").toInstant(),
                rs.getTimestamp("updated_at").toInstant(),
                rs.getInt("version"));
    }

    private void syncNextFollowUp(UUID orgId, UUID leadId) {
        jdbc.update(
                "UPDATE lead SET next_follow_up_at = (SELECT min(due_at) FROM follow_up_task "
                        + "WHERE organization_id = ? AND lead_id = ? AND status = 'OPEN') "
                        + "WHERE organization_id = ? AND id = ?",
                orgId,
                leadId,
                orgId,
                leadId);
    }

    private void writeActivity(
            UUID orgId, UUID leadId, String type, UUID actorId, String summary, Map<String, Object> details) {
        String json;
        try {
            json = objectMapper.writeValueAsString(details == null ? Map.of() : details);
        } catch (JacksonException e) {
            throw new IllegalStateException("Cannot serialise activity details.", e);
        }
        jdbc.update(
                "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, occurred_at, "
                        + "summary, details) VALUES (?,?,?,?,?,?,?,CAST(? AS jsonb))",
                Uuids.v7(),
                orgId,
                leadId,
                type,
                actorId,
                Timestamp.from(Instant.now()),
                truncate(summary, 500),
                json);
    }

    private FollowUpView loadIdempotent(UUID orgId, String key) {
        List<String> rows = jdbc.query(
                "SELECT response_body::text FROM idempotency_record "
                        + "WHERE organization_id = ? AND scope = ? AND idempotency_key = ?",
                (rs, rowNum) -> rs.getString(1),
                orgId,
                CREATE_SCOPE,
                key);
        if (rows.isEmpty()) return null;
        String json = rows.get(0);
        int keyIdx = json.indexOf("\"taskId\"");
        if (keyIdx < 0) return null;
        int colon = json.indexOf(':', keyIdx);
        int start = json.indexOf('"', colon + 1);
        int end = json.indexOf('"', start + 1);
        if (colon < 0 || start < 0 || end < 0) return null;
        try {
            return loadTask(orgId, UUID.fromString(json.substring(start + 1, end)));
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    private void storeIdempotent(UUID orgId, String key, UUID taskId) {
        jdbc.update(
                "INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body) "
                        + "VALUES (?,?,?,CAST(? AS jsonb)) ON CONFLICT DO NOTHING",
                orgId,
                CREATE_SCOPE,
                key,
                "{\"taskId\":\"" + taskId + "\"}");
    }

    private ZoneId orgZone(UUID orgId) {
        List<String> rows = jdbc.query(
                "SELECT timezone FROM organization WHERE id = ?", (rs, rowNum) -> rs.getString("timezone"), orgId);
        String tz = rows.isEmpty() || rows.get(0) == null ? "Asia/Kolkata" : rows.get(0);
        try {
            return ZoneId.of(tz);
        } catch (DateTimeException e) {
            return ZoneId.of("Asia/Kolkata");
        }
    }

    private static Map<String, Object> details(String... pairs) {
        Map<String, Object> map = new LinkedHashMap<>();
        for (int i = 0; i + 1 < pairs.length; i += 2) {
            map.put(pairs[i], pairs[i + 1]);
        }
        return map;
    }

    private static String truncate(String value, int max) {
        return value.length() > max ? value.substring(0, max) : value;
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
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

    private static UUID requiredUuid(Map<String, Object> body, String key) {
        UUID value = optionalUuid(body, key);
        if (value == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        return value;
    }

    private static UUID optionalUuid(Map<String, Object> body, String key) {
        if (!body.containsKey(key) || body.get(key) == null) return null;
        if (!(body.get(key) instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
        }
        try {
            return UUID.fromString(text);
        } catch (IllegalArgumentException e) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
        }
    }

    private static Instant requiredInstant(Map<String, Object> body, String key) {
        Object raw = body.get(key);
        if (!(raw instanceof String text) || text.isBlank()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        try {
            return Instant.parse(text.strip());
        } catch (DateTimeParseException e) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a date-time.");
        }
    }

    private static String requiredText(Map<String, Object> body, String key, int max) {
        if (!(body.get(key) instanceof String text) || text.strip().isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        String value = text.strip();
        if (value.length() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is too long.");
        }
        return value;
    }

    private static String optionalText(Map<String, Object> body, String key, int max) {
        if (!body.containsKey(key) || body.get(key) == null) return null;
        if (!(body.get(key) instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a string.");
        }
        String value = text.strip();
        if (value.length() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is too long.");
        }
        return value.isEmpty() ? null : value;
    }

    private static String optionalEnum(
            Map<String, Object> body, String key, List<String> allowed, String defaultValue) {
        if (!body.containsKey(key) || body.get(key) == null) return defaultValue;
        String value = body.get(key).toString().strip().toUpperCase(Locale.ROOT);
        if (!allowed.contains(value)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is invalid.");
        }
        return value;
    }

    private static boolean optionalBoolean(Map<String, Object> body, String key, boolean defaultValue) {
        if (!body.containsKey(key) || body.get(key) == null) return defaultValue;
        Object value = body.get(key);
        if (value instanceof Boolean b) return b;
        if (value instanceof String s) return Boolean.parseBoolean(s);
        throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a boolean.");
    }

    @SuppressWarnings("unchecked")
    private static Map<String, Object> mapField(Map<String, Object> body, String key) {
        Object value = body.get(key);
        if (value == null) return null;
        if (!(value instanceof Map<?, ?> map)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be an object.");
        }
        return (Map<String, Object>) map;
    }

    private static Instant toInstant(Timestamp ts) {
        return ts == null ? null : ts.toInstant();
    }
}
