package com.example.crm.lead;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEvent.ActorType;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.slf4j.MDC;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;

/**
 * LEAD-13: merge a confirmed duplicate into a survivor (Admin or Manager), field by field.
 * History from both leads is kept: the survivor timeline receives a copy of the source timeline,
 * and tasks, visits and files are linked to the survivor. The source lead stays in storage as an
 * archived record that points at the survivor and is hidden from lists. The action is audited.
 */
@Service
public class LeadMergeService {

    private static final String SCOPE = "MERGE_LEAD";
    /** API field name -> column name on lead. */
    private static final Map<String, String> SCALAR_FIELDS = Map.ofEntries(
            Map.entry("name", "name"),
            Map.entry("alternatePhone", "alternate_phone_e164"),
            Map.entry("email", "email"),
            Map.entry("location", "location"),
            Map.entry("propertyTypeId", "property_type_id"),
            Map.entry("budgetMin", "budget_min"),
            Map.entry("budgetMax", "budget_max"),
            Map.entry("priority", "priority"),
            Map.entry("notes", "notes"),
            Map.entry("requirementBhk", "requirement_bhk"),
            Map.entry("requirementArea", "requirement_area"),
            Map.entry("purpose", "purpose"),
            Map.entry("possessionTimeline", "possession_timeline"),
            Map.entry("sourceId", "source_id"));

    private final JdbcTemplate jdbc;
    private final LeadService leadService;
    private final AuditEventWriter auditEventWriter;
    private final ObjectMapper objectMapper;

    public LeadMergeService(
            JdbcTemplate jdbc, LeadService leadService, AuditEventWriter auditEventWriter, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.leadService = leadService;
        this.auditEventWriter = auditEventWriter;
        this.objectMapper = objectMapper;
    }

    private record Actor(UUID orgId, UUID userId, String role, UUID teamId) {}

    @Transactional
    public LeadService.LeadResponse merge(
            UUID orgId, UUID userId, UUID pathLeadId, String idempotencyKey, Map<String, Object> body) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        if (!"ADMIN".equals(actor.role()) && !"MANAGER".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin or Manager can merge leads.");
        }
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        UUID survivorId = requiredUuid(body, "survivorId");
        if (survivorId.equals(pathLeadId)) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "survivorId must be the other lead.");
        }
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            UUID cached = loadIdempotent(orgId, scopeFor(userId), idempotencyKey);
            if (cached != null) {
                return leadService.getLead(orgId, userId, cached);
            }
        }
        Map<String, String> choices = fieldChoices(body);

        Map<String, Object> source = loadRow(actor, pathLeadId);
        Map<String, Object> survivor = loadRow(actor, survivorId);
        if (source == null || survivor == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if (source.get("merged_into_lead_id") != null || survivor.get("merged_into_lead_id") != null) {
            throw new ApiException(HttpStatus.CONFLICT, "ALREADY_MERGED", "A lead in this merge was already merged.");
        }

        // Copy the chosen fields from the source onto the survivor.
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        List<String> fromSource = new ArrayList<>();
        for (Map.Entry<String, String> entry : SCALAR_FIELDS.entrySet()) {
            if ("SOURCE".equals(choices.get(entry.getKey()))) {
                sets.add(entry.getValue() + " = ?");
                args.add(source.get(entry.getValue()));
                fromSource.add(entry.getKey());
            }
        }
        if ("SOURCE".equals(choices.get("phone"))) {
            sets.add("phone_e164 = ?");
            args.add(source.get("phone_e164"));
            sets.add("phone_raw = ?");
            args.add(source.get("phone_raw"));
            fromSource.add("phone");
        }
        Object minObj =
                "SOURCE".equals(choices.get("budgetMin")) ? source.get("budget_min") : survivor.get("budget_min");
        Object maxObj =
                "SOURCE".equals(choices.get("budgetMax")) ? source.get("budget_max") : survivor.get("budget_max");
        if (minObj instanceof BigDecimal min && maxObj instanceof BigDecimal max && min.compareTo(max) > 0) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "budgetMin must be <= budgetMax.");
        }

        // Tags and interested properties are combined from both leads.
        List<UUID> tags = union(source.get("tag_ids"), survivor.get("tag_ids"));
        List<UUID> properties = union(source.get("interested_property_ids"), survivor.get("interested_property_ids"));
        sets.add("tag_ids = ?::uuid[]");
        args.add(toPgArray(tags));
        sets.add("interested_property_ids = ?::uuid[]");
        args.add(toPgArray(properties));
        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(survivorId);
        jdbc.update(
                "UPDATE lead SET " + String.join(", ", sets) + " WHERE organization_id = ? AND id = ?", args.toArray());

        // Keep history from both: copy the source timeline and history onto the survivor.
        copyActivities(actor, pathLeadId, survivorId);
        copyStageHistory(actor, pathLeadId, survivorId);
        copyAssignmentHistory(actor, pathLeadId, survivorId);
        jdbc.update(
                "UPDATE follow_up_task SET lead_id = ?, updated_at = now() WHERE organization_id = ? AND lead_id = ?",
                survivorId,
                actor.orgId(),
                pathLeadId);
        jdbc.update(
                "UPDATE site_visit SET lead_id = ?, updated_at = now() WHERE organization_id = ? AND lead_id = ?",
                survivorId,
                actor.orgId(),
                pathLeadId);
        jdbc.update(
                "UPDATE attachment SET parent_id = ? WHERE organization_id = ? AND parent_type = 'LEAD' AND parent_id = ?",
                survivorId,
                actor.orgId(),
                pathLeadId);

        int marked = jdbc.update(
                "UPDATE lead SET merged_into_lead_id = ?, merged_at = now(), "
                        + "archived_at = COALESCE(archived_at, now()), version = version + 1, updated_at = now(), "
                        + "updated_by = ? WHERE organization_id = ? AND id = ? AND merged_into_lead_id IS NULL",
                survivorId,
                actor.userId(),
                actor.orgId(),
                pathLeadId);
        if (marked == 0) {
            throw new ApiException(HttpStatus.CONFLICT, "ALREADY_MERGED", "A lead in this merge was already merged.");
        }

        Map<String, Object> details = new LinkedHashMap<>();
        details.put("mergedLeadId", pathLeadId.toString());
        details.put("mergedLeadNumber", source.get("lead_number"));
        details.put("fieldsFromSource", fromSource);
        jdbc.update(
                "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, occurred_at, "
                        + "summary, details) VALUES (?,?,?,?,?,?,?,CAST(? AS jsonb))",
                Uuids.v7(),
                actor.orgId(),
                survivorId,
                "DUPLICATE_MERGED",
                actor.userId(),
                Timestamp.from(java.time.Instant.now()),
                "Duplicate lead " + source.get("lead_number") + " merged into this lead",
                toJson(details));
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                ActorType.USER,
                "LEAD_MERGED",
                "lead",
                survivorId,
                null,
                null,
                traceId(),
                details));

        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            storeIdempotent(actor.orgId(), scopeFor(userId), idempotencyKey, survivorId);
        }
        return leadService.getLead(orgId, userId, survivorId);
    }

    private void copyActivities(Actor actor, UUID sourceId, UUID survivorId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT type, actor_user_id, occurred_at, summary, details::text AS details FROM lead_activity "
                        + "WHERE organization_id = ? AND lead_id = ? ORDER BY occurred_at, id",
                actor.orgId(),
                sourceId);
        for (Map<String, Object> row : rows) {
            jdbc.update(
                    "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, occurred_at, "
                            + "summary, details) VALUES (?,?,?,?,?,?,?,CAST(? AS jsonb))",
                    Uuids.v7(),
                    actor.orgId(),
                    survivorId,
                    row.get("type"),
                    row.get("actor_user_id"),
                    row.get("occurred_at"),
                    row.get("summary"),
                    row.get("details") == null ? "{}" : row.get("details"));
        }
    }

    private void copyStageHistory(Actor actor, UUID sourceId, UUID survivorId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT from_stage_id, to_stage_id, reason, lost_reason_id, changed_by, changed_at "
                        + "FROM lead_stage_history WHERE organization_id = ? AND lead_id = ? ORDER BY changed_at, id",
                actor.orgId(),
                sourceId);
        for (Map<String, Object> row : rows) {
            jdbc.update(
                    "INSERT INTO lead_stage_history (id, organization_id, lead_id, from_stage_id, to_stage_id, "
                            + "reason, lost_reason_id, changed_by, changed_at) VALUES (?,?,?,?,?,?,?,?,?)",
                    Uuids.v7(),
                    actor.orgId(),
                    survivorId,
                    row.get("from_stage_id"),
                    row.get("to_stage_id"),
                    row.get("reason"),
                    row.get("lost_reason_id"),
                    row.get("changed_by"),
                    row.get("changed_at"));
        }
    }

    private void copyAssignmentHistory(Actor actor, UUID sourceId, UUID survivorId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT from_user_id, to_user_id, reason, assigned_by, assigned_at FROM lead_assignment_history "
                        + "WHERE organization_id = ? AND lead_id = ? ORDER BY assigned_at, id",
                actor.orgId(),
                sourceId);
        for (Map<String, Object> row : rows) {
            jdbc.update(
                    "INSERT INTO lead_assignment_history (id, organization_id, lead_id, from_user_id, to_user_id, "
                            + "reason, assigned_by, assigned_at) VALUES (?,?,?,?,?,?,?,?)",
                    Uuids.v7(),
                    actor.orgId(),
                    survivorId,
                    row.get("from_user_id"),
                    row.get("to_user_id"),
                    row.get("reason"),
                    row.get("assigned_by"),
                    row.get("assigned_at"));
        }
    }

    private Map<String, Object> loadRow(Actor actor, UUID leadId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT l.id, l.lead_number, l.name, l.phone_e164, l.phone_raw, l.alternate_phone_e164, l.email, "
                        + "l.location, l.property_type_id, l.budget_min, l.budget_max, l.source_id, l.priority, "
                        + "l.notes, l.requirement_bhk, l.requirement_area, l.purpose, l.possession_timeline, "
                        + "l.tag_ids, l.interested_property_ids, l.assigned_user_id, l.merged_into_lead_id "
                        + "FROM lead l WHERE l.organization_id = ? AND l.id = ?",
                actor.orgId(),
                leadId);
        if (rows.isEmpty()) {
            return null;
        }
        Map<String, Object> row = rows.get(0);
        UUID assigned = (UUID) row.get("assigned_user_id");
        if (!inScope(actor, assigned)) {
            return null;
        }
        return row;
    }

    private boolean inScope(Actor actor, UUID assignedUserId) {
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

    private static List<UUID> union(Object a, Object b) {
        Set<UUID> ids = new LinkedHashSet<>();
        addArray(ids, a);
        addArray(ids, b);
        return new ArrayList<>(ids);
    }

    private static void addArray(Set<UUID> ids, Object value) {
        if (value instanceof java.sql.Array arr) {
            try {
                Object[] items = (Object[]) arr.getArray();
                if (items != null) {
                    for (Object item : items) {
                        if (item != null) ids.add(UUID.fromString(item.toString()));
                    }
                }
            } catch (java.sql.SQLException e) {
                throw new IllegalStateException("Cannot read the id array.", e);
            }
        }
    }

    private Map<String, String> fieldChoices(Map<String, Object> body) {
        Object raw = body.get("fieldChoices");
        Map<String, String> choices = new LinkedHashMap<>();
        if (raw == null) {
            return choices;
        }
        if (!(raw instanceof Map<?, ?> map)) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "fieldChoices must be an object.");
        }
        for (Map.Entry<?, ?> entry : map.entrySet()) {
            String field = String.valueOf(entry.getKey());
            String choice = entry.getValue() == null
                    ? ""
                    : String.valueOf(entry.getValue()).toUpperCase(Locale.ROOT);
            if (!"SURVIVOR".equals(choice) && !"SOURCE".equals(choice)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "fieldChoices." + field + " must be SURVIVOR or SOURCE.");
            }
            if ("SOURCE".equals(choice) && !SCALAR_FIELDS.containsKey(field) && !"phone".equals(field)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "Unknown merge field: " + field + ".");
            }
            choices.put(field, choice);
        }
        return choices;
    }

    private static String scopeFor(UUID userId) {
        return SCOPE + ":" + userId;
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
        int keyIdx = json.indexOf("\"leadId\"");
        if (keyIdx < 0) return null;
        int colon = json.indexOf(':', keyIdx);
        int start = json.indexOf('"', colon + 1);
        int end = json.indexOf('"', start + 1);
        try {
            return UUID.fromString(json.substring(start + 1, end));
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    private void storeIdempotent(UUID orgId, String scope, String key, UUID survivorId) {
        jdbc.update(
                "INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body) "
                        + "VALUES (?,?,?,CAST(? AS jsonb)) ON CONFLICT DO NOTHING",
                orgId,
                scope,
                key,
                "{\"leadId\":\"" + survivorId + "\"}");
    }

    private String toJson(Object value) {
        try {
            return objectMapper.writeValueAsString(value);
        } catch (JacksonException e) {
            throw new IllegalStateException("Cannot serialise merge details.", e);
        }
    }

    private static String toPgArray(List<UUID> ids) {
        if (ids == null || ids.isEmpty()) {
            return null;
        }
        StringBuilder sb = new StringBuilder("{");
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(ids.get(i));
        }
        return sb.append("}").toString();
    }

    private static UUID requiredUuid(Map<String, Object> body, String key) {
        Object raw = body.get(key);
        if (raw instanceof String s) {
            try {
                return UUID.fromString(s.strip());
            } catch (IllegalArgumentException e) {
                // fall through
            }
        }
        throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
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
