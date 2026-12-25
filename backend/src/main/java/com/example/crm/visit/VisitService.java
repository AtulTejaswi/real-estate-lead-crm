package com.example.crm.visit;

import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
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
 * Site visits (VISIT-01, VISIT-02): schedule a visit for a lead with an optional property,
 * warn on agent time overlap, edit, and record outcomes (completed, no-show, cancelled,
 * rescheduled) with feedback. Every step is written to the lead timeline.
 */
@Service
public class VisitService {

    private static final List<String> VISIT_STATUSES =
            List.of("SCHEDULED", "COMPLETED", "NO_SHOW", "CANCELLED", "RESCHEDULED");
    private static final List<String> OUTCOMES = List.of("COMPLETED", "NO_SHOW", "CANCELLED", "RESCHEDULED");
    private static final List<String> FINAL_STATUSES = List.of("COMPLETED", "NO_SHOW", "CANCELLED");
    private static final String CREATE_SCOPE = "SITE_VISIT_CREATE";
    /** Default visit slot used for the overlap warning (VISIT-01). */
    private static final long VISIT_SLOT_SECONDS = 3600L;

    private final JdbcTemplate jdbc;
    private final ObjectMapper objectMapper;

    public VisitService(JdbcTemplate jdbc, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.objectMapper = objectMapper;
    }

    private record Actor(UUID orgId, UUID userId, String role, UUID teamId) {}

    public record LeadRef(UUID id, String name, String leadNumber) {}

    public record UserRef(UUID id, String name) {}

    public record PropertyRef(UUID id, String name) {}

    public record PageMeta(int page, int size, long totalElements, int totalPages) {}

    public record SiteVisitView(
            UUID id,
            LeadRef lead,
            PropertyRef property,
            UserRef agent,
            Instant scheduledAt,
            String location,
            String status,
            String notes,
            String feedback,
            Instant outcomeAt,
            Instant createdAt,
            Instant updatedAt,
            int version) {}

    public record SiteVisitPage(List<SiteVisitView> items, PageMeta page) {}

    @Transactional(readOnly = true)
    public SiteVisitPage list(
            UUID orgId,
            UUID userId,
            int page,
            int size,
            UUID leadId,
            UUID propertyId,
            UUID agentId,
            String status,
            Instant from,
            Instant to) {
        Actor actor = loadActor(orgId, userId);
        if (page < 0 || size < 1 || size > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid page or size.");
        }
        StringBuilder where = new StringBuilder(" WHERE v.organization_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());

        if ("AGENT".equals(actor.role())) {
            where.append(" AND (v.agent_id = ? OR l.assigned_user_id = ?)");
            args.add(actor.userId());
            args.add(actor.userId());
        } else if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                where.append(" AND (l.assigned_user_id IS NULL OR v.agent_id = ?)");
                args.add(actor.userId());
            } else {
                where.append(" AND (l.assigned_user_id IS NULL OR v.agent_id = ? "
                        + "OR l.assigned_user_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?) "
                        + "OR v.agent_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?))");
                args.add(actor.userId());
                args.add(actor.orgId());
                args.add(actor.teamId());
                args.add(actor.orgId());
                args.add(actor.teamId());
            }
        }
        if (leadId != null) {
            where.append(" AND v.lead_id = ?");
            args.add(leadId);
        }
        if (propertyId != null) {
            where.append(" AND v.property_id = ?");
            args.add(propertyId);
        }
        if (agentId != null) {
            where.append(" AND v.agent_id = ?");
            args.add(agentId);
        }
        if (status != null && !status.isBlank()) {
            String normalized = status.strip().toUpperCase(Locale.ROOT);
            if (!VISIT_STATUSES.contains(normalized)) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid status.");
            }
            where.append(" AND v.status = ?");
            args.add(normalized);
        }
        if (from != null) {
            where.append(" AND v.scheduled_at >= ?");
            args.add(Timestamp.from(from));
        }
        if (to != null) {
            where.append(" AND v.scheduled_at <= ?");
            args.add(Timestamp.from(to));
        }

        String fromJoins = " FROM site_visit v"
                + " JOIN lead l ON l.organization_id = v.organization_id AND l.id = v.lead_id"
                + " JOIN user_account a ON a.organization_id = v.organization_id AND a.id = v.agent_id"
                + " LEFT JOIN property p ON p.organization_id = v.organization_id AND p.id = v.property_id";
        Long total = jdbc.queryForObject("SELECT count(*)" + fromJoins + where, Long.class, args.toArray());
        long totalElements = total == null ? 0 : total;

        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(size);
        pageArgs.add(page * size);

        String sql = "SELECT v.id, v.lead_id, l.name AS lead_name, l.lead_number, v.property_id, "
                + "p.name AS property_name, v.agent_id, "
                + "a.name AS agent_name, v.scheduled_at, v.location, v.status, v.notes, v.feedback, v.outcome_at, "
                + "v.created_at, v.updated_at, v.version"
                + fromJoins
                + where
                + " ORDER BY v.scheduled_at ASC, v.id ASC LIMIT ? OFFSET ?";
        List<SiteVisitView> items = jdbc.query(sql, (rs, rowNum) -> mapVisit(rs), pageArgs.toArray());
        int totalPages = totalElements == 0 ? 0 : (int) ((totalElements + size - 1) / size);
        return new SiteVisitPage(items, new PageMeta(page, size, totalElements, totalPages));
    }

    @Transactional
    public SiteVisitView create(UUID orgId, UUID userId, Map<String, Object> body, String idempotencyKey) {
        Actor actor = loadActor(orgId, userId);
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            SiteVisitView cached = loadIdempotent(actor.orgId(), idempotencyKey);
            if (cached != null) {
                return cached;
            }
        }
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        UUID leadId = requiredUuid(body, "leadId");
        UUID propertyId = optionalUuid(body, "propertyId");
        UUID agentId = requiredUuid(body, "agentId");
        Instant scheduledAt = requiredInstant(body, "scheduledAt");
        String location = requiredText(body, "location", 300);
        String notes = optionalText(body, "notes", 5000);
        boolean confirmOverlap = optionalBoolean(body, "confirmOverlap", false);

        loadLeadInScope(actor, leadId);
        validateProperty(actor, propertyId);
        validateAgent(actor, agentId, scheduledAt, null, confirmOverlap);

        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO site_visit (id, organization_id, lead_id, property_id, agent_id, scheduled_at, "
                        + "location, status, notes, created_by, updated_by) VALUES (?,?,?,?,?,?,?, 'SCHEDULED', ?,?,?)",
                id,
                actor.orgId(),
                leadId,
                propertyId,
                agentId,
                Timestamp.from(scheduledAt),
                location,
                notes,
                actor.userId(),
                actor.userId());
        writeActivity(
                actor.orgId(),
                leadId,
                "VISIT_SCHEDULED",
                actor.userId(),
                "Site visit scheduled",
                details(
                        "visitId",
                        id.toString(),
                        "scheduledAt",
                        scheduledAt.toString(),
                        "location",
                        truncate(location, 200)));
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            storeIdempotent(actor.orgId(), idempotencyKey, id);
        }
        return loadVisit(actor.orgId(), id);
    }

    @Transactional(readOnly = true)
    public SiteVisitView get(UUID orgId, UUID userId, UUID visitId) {
        Actor actor = loadActor(orgId, userId);
        SiteVisitView visit = loadVisit(actor.orgId(), visitId);
        if (visit == null || !visitInScope(actor, visit)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Site visit not found.");
        }
        return visit;
    }

    @Transactional
    public SiteVisitView update(UUID orgId, UUID userId, UUID visitId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        SiteVisitView current = loadVisit(actor.orgId(), visitId);
        if (current == null || !visitInScope(actor, current)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Site visit not found.");
        }
        requireIfMatch(ifMatch, current.version());
        if (FINAL_STATUSES.contains(current.status())) {
            throw new ApiException(HttpStatus.CONFLICT, "VISIT_FINALISED", "This visit already has a final outcome.");
        }
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        UUID agentId = current.agent().id();
        Instant scheduledAt = current.scheduledAt();
        UUID propertyId = current.property() == null ? null : current.property().id();
        boolean slotChanged = false;

        if (body.containsKey("propertyId")) {
            propertyId = optionalUuid(body, "propertyId");
            validateProperty(actor, propertyId);
            sets.add("property_id = ?");
            args.add(propertyId);
        }
        if (body.containsKey("agentId")) {
            agentId = requiredUuid(body, "agentId");
            sets.add("agent_id = ?");
            args.add(agentId);
            slotChanged = true;
        }
        if (body.containsKey("scheduledAt")) {
            scheduledAt = requiredInstant(body, "scheduledAt");
            sets.add("scheduled_at = ?");
            args.add(Timestamp.from(scheduledAt));
            slotChanged = true;
        }
        if (body.containsKey("location")) {
            String location = requiredText(body, "location", 300);
            sets.add("location = ?");
            args.add(location);
        }
        if (body.containsKey("notes")) {
            sets.add("notes = ?");
            args.add(optionalText(body, "notes", 5000));
        }
        if (sets.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        if (slotChanged) {
            boolean confirmOverlap = optionalBoolean(body, "confirmOverlap", false);
            validateAgent(actor, agentId, scheduledAt, visitId, confirmOverlap);
        }
        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(visitId);
        args.add(current.version());
        int updated = jdbc.update(
                "UPDATE site_visit SET " + String.join(", ", sets)
                        + " WHERE organization_id = ? AND id = ? AND version = ?",
                args.toArray());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        return loadVisit(actor.orgId(), visitId);
    }

    @Transactional
    public SiteVisitView recordOutcome(
            UUID orgId, UUID userId, UUID visitId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        SiteVisitView current = loadVisit(actor.orgId(), visitId);
        if (current == null || !visitInScope(actor, current)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Site visit not found.");
        }
        requireIfMatch(ifMatch, current.version());
        if (FINAL_STATUSES.contains(current.status())) {
            throw new ApiException(HttpStatus.CONFLICT, "VISIT_FINALISED", "This visit already has a final outcome.");
        }
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        String outcome = requiredText(body, "outcome", 40).toUpperCase(Locale.ROOT);
        if (!OUTCOMES.contains(outcome)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "outcome is invalid.");
        }
        String feedback = optionalText(body, "feedback", 5000);
        Instant now = Instant.now();
        Instant rescheduledAt = null;
        if ("RESCHEDULED".equals(outcome)) {
            rescheduledAt = requiredInstant(body, "rescheduledAt");
            validateAgent(actor, current.agent().id(), rescheduledAt, visitId, false);
            int updated = jdbc.update(
                    "UPDATE site_visit SET status = 'RESCHEDULED', scheduled_at = ?, feedback = ?, outcome_at = ?, "
                            + "version = version + 1, updated_at = now(), updated_by = ? "
                            + "WHERE organization_id = ? AND id = ? AND version = ?",
                    Timestamp.from(rescheduledAt),
                    feedback,
                    Timestamp.from(now),
                    actor.userId(),
                    actor.orgId(),
                    visitId,
                    current.version());
            if (updated == 0) {
                throw new ApiException(
                        HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
            }
        } else {
            int updated = jdbc.update(
                    "UPDATE site_visit SET status = ?, feedback = ?, outcome_at = ?, version = version + 1, "
                            + "updated_at = now(), updated_by = ? WHERE organization_id = ? AND id = ? AND version = ?",
                    outcome,
                    feedback,
                    Timestamp.from(now),
                    actor.userId(),
                    actor.orgId(),
                    visitId,
                    current.version());
            if (updated == 0) {
                throw new ApiException(
                        HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
            }
        }
        Map<String, Object> details = details(
                "visitId",
                visitId.toString(),
                "outcome",
                outcome,
                "scheduledAt",
                current.scheduledAt().toString());
        if (feedback != null) {
            details.put("feedback", feedback);
        }
        if (rescheduledAt != null) {
            details.put("rescheduledAt", rescheduledAt.toString());
        }
        writeActivity(
                actor.orgId(),
                current.lead().id(),
                "VISIT_OUTCOME",
                actor.userId(),
                "Site visit outcome: " + outcome,
                details);
        return loadVisit(actor.orgId(), visitId);
    }

    // ---------------------------------------------------------------- helpers

    private record LeadInfo(UUID id, String name, String leadNumber, UUID assignedUserId) {}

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

    private boolean visitInScope(Actor actor, SiteVisitView visit) {
        if ("ADMIN".equals(actor.role())) return true;
        if ("AGENT".equals(actor.role()) && actor.userId().equals(visit.agent().id())) return true;
        if ("MANAGER".equals(actor.role()) && actor.teamId() != null) {
            Long cnt = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND team_id = ?",
                    Long.class,
                    actor.orgId(),
                    visit.agent().id(),
                    actor.teamId());
            if (cnt != null && cnt > 0) return true;
        }
        return assigneeInScope(actor, leadAssignee(actor.orgId(), visit.lead().id()));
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

    private void validateProperty(Actor actor, UUID propertyId) {
        if (propertyId == null) {
            return;
        }
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM property WHERE organization_id = ? AND id = ?",
                Long.class,
                actor.orgId(),
                propertyId);
        if (count == null || count == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "propertyId is invalid.");
        }
    }

    private void validateAgent(
            Actor actor, UUID agentId, Instant scheduledAt, UUID excludeVisitId, boolean confirmOverlap) {
        List<UUID> teamRows = jdbc.query(
                "SELECT team_id FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                (rs, rowNum) -> rs.getObject("team_id", UUID.class),
                actor.orgId(),
                agentId);
        if (teamRows.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "agentId is invalid.");
        }
        if ("AGENT".equals(actor.role()) && !actor.userId().equals(agentId)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "agentId is out of scope.");
        }
        if ("MANAGER".equals(actor.role())) {
            UUID targetTeam = teamRows.get(0);
            if (actor.teamId() == null || !actor.teamId().equals(targetTeam)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "agentId is out of scope.");
            }
        }
        long slotSeconds = VISIT_SLOT_SECONDS;
        Instant slotStart = scheduledAt.minusSeconds(slotSeconds);
        Instant slotEnd = scheduledAt.plusSeconds(slotSeconds);
        List<Map<String, Object>> overlaps = jdbc.queryForList(
                "SELECT id, scheduled_at FROM site_visit WHERE organization_id = ? AND agent_id = ? "
                        + "AND status IN ('SCHEDULED','RESCHEDULED') AND scheduled_at > ? AND scheduled_at < ?"
                        + (excludeVisitId == null ? "" : " AND id <> ?"),
                excludeVisitId == null
                        ? new Object[] {actor.orgId(), agentId, Timestamp.from(slotStart), Timestamp.from(slotEnd)}
                        : new Object[] {
                            actor.orgId(), agentId, Timestamp.from(slotStart), Timestamp.from(slotEnd), excludeVisitId
                        });
        if (!overlaps.isEmpty() && !confirmOverlap) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "AGENT_TIME_OVERLAP",
                    "The agent has another visit at this time. Set confirmOverlap=true to schedule anyway.");
        }
    }

    private SiteVisitView loadVisit(UUID orgId, UUID visitId) {
        List<SiteVisitView> rows = jdbc.query(
                "SELECT v.id, v.lead_id, l.name AS lead_name, l.lead_number, v.property_id, "
                        + "p.name AS property_name, v.agent_id, "
                        + "a.name AS agent_name, v.scheduled_at, v.location, v.status, v.notes, v.feedback, "
                        + "v.outcome_at, v.created_at, v.updated_at, v.version FROM site_visit v "
                        + "JOIN lead l ON l.organization_id = v.organization_id AND l.id = v.lead_id "
                        + "JOIN user_account a ON a.organization_id = v.organization_id AND a.id = v.agent_id "
                        + "LEFT JOIN property p ON p.organization_id = v.organization_id AND p.id = v.property_id "
                        + "WHERE v.organization_id = ? AND v.id = ?",
                (rs, rowNum) -> mapVisit(rs),
                orgId,
                visitId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private SiteVisitView mapVisit(ResultSet rs) throws SQLException {
        UUID leadId = rs.getObject("lead_id", UUID.class);
        UUID agentId = rs.getObject("agent_id", UUID.class);
        UUID propertyId = rs.getObject("property_id", UUID.class);
        String propertyName = rs.getString("property_name");
        return new SiteVisitView(
                rs.getObject("id", UUID.class),
                new LeadRef(leadId, rs.getString("lead_name"), rs.getString("lead_number")),
                propertyId == null
                        ? null
                        : new PropertyRef(propertyId, propertyName == null ? "Property" : propertyName),
                new UserRef(agentId, rs.getString("agent_name")),
                rs.getTimestamp("scheduled_at").toInstant(),
                rs.getString("location"),
                rs.getString("status"),
                rs.getString("notes"),
                rs.getString("feedback"),
                toInstant(rs.getTimestamp("outcome_at")),
                rs.getTimestamp("created_at").toInstant(),
                rs.getTimestamp("updated_at").toInstant(),
                rs.getInt("version"));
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

    private SiteVisitView loadIdempotent(UUID orgId, String key) {
        List<String> rows = jdbc.query(
                "SELECT response_body::text FROM idempotency_record "
                        + "WHERE organization_id = ? AND scope = ? AND idempotency_key = ?",
                (rs, rowNum) -> rs.getString(1),
                orgId,
                CREATE_SCOPE,
                key);
        if (rows.isEmpty()) return null;
        String json = rows.get(0);
        int keyIdx = json.indexOf("\"visitId\"");
        if (keyIdx < 0) return null;
        int colon = json.indexOf(':', keyIdx);
        int start = json.indexOf('"', colon + 1);
        int end = json.indexOf('"', start + 1);
        if (colon < 0 || start < 0 || end < 0) return null;
        try {
            return loadVisit(orgId, UUID.fromString(json.substring(start + 1, end)));
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    private void storeIdempotent(UUID orgId, String key, UUID visitId) {
        jdbc.update(
                "INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body) "
                        + "VALUES (?,?,?,CAST(? AS jsonb)) ON CONFLICT DO NOTHING",
                orgId,
                CREATE_SCOPE,
                key,
                "{\"visitId\":\"" + visitId + "\"}");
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

    private static boolean optionalBoolean(Map<String, Object> body, String key, boolean defaultValue) {
        if (!body.containsKey(key) || body.get(key) == null) return defaultValue;
        Object value = body.get(key);
        if (value instanceof Boolean b) return b;
        if (value instanceof String s) return Boolean.parseBoolean(s);
        throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a boolean.");
    }

    private static Instant toInstant(Timestamp ts) {
        return ts == null ? null : ts.toInstant();
    }
}
