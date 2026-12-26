package com.example.crm.lead;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEvent.ActorType;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.sql.Timestamp;
import java.time.Instant;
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
 * LEAD-08: bulk assign, stage change and tag add/remove. Admin and Manager only. Each lead is
 * checked for scope and permission on its own, and every applied change writes timeline, history
 * and an audit event. A failed lead does not stop the others.
 */
@Service
public class LeadBulkService {

    private static final String SCOPE = "BULK_LEADS";
    private static final List<String> ACTIONS = List.of("ASSIGN", "CHANGE_STAGE", "ADD_TAGS", "REMOVE_TAGS");

    private final JdbcTemplate jdbc;
    private final AuditEventWriter auditEventWriter;
    private final ObjectMapper objectMapper;

    public LeadBulkService(JdbcTemplate jdbc, AuditEventWriter auditEventWriter, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.auditEventWriter = auditEventWriter;
        this.objectMapper = objectMapper;
    }

    private record Actor(UUID orgId, UUID userId, String role, UUID teamId) {}

    private record LeadRow(UUID id, UUID assignedUserId, UUID stageId, String stageCategory, List<UUID> tagIds) {}

    public record BulkItemResult(UUID leadId, String status, String code, String message) {}

    public record BulkResponse(List<BulkItemResult> results, int succeeded, int failed) {}

    @Transactional
    public BulkResponse bulk(UUID orgId, UUID userId, String idempotencyKey, Map<String, Object> body) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        if (idempotencyKey == null
                || idempotencyKey.isBlank()
                || idempotencyKey.length() < 16
                || idempotencyKey.length() > 80) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Idempotency-Key is required.");
        }
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        if ("AGENT".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Agents cannot run bulk actions.");
        }
        String scope = scopeFor(actor.userId());
        BulkResponse cached = loadIdempotent(orgId, scope, idempotencyKey);
        if (cached != null) {
            return cached;
        }

        String action = requiredString(body, "action").toUpperCase(Locale.ROOT);
        if (!ACTIONS.contains(action)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "action is invalid.");
        }
        List<UUID> leadIds = uuidList(body, "leadIds", 1, 500);
        if (leadIds.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "leadIds is required.");
        }

        UUID assigneeId = null;
        UUID stageId = null;
        UUID lostReasonId = null;
        String reason = null;
        String stageName = null;
        String stageCategory = null;
        boolean requiresLostReason = false;
        List<UUID> tagIds = List.of();

        switch (action) {
            case "ASSIGN" -> {
                assigneeId = nullableUuid(body, "assigneeId");
                if (assigneeId != null) {
                    validateAssignee(actor, assigneeId);
                }
                reason = optionalString(body, "reason", 500);
            }
            case "CHANGE_STAGE" -> {
                stageId = requiredUuid(body, "stageId");
                Map<String, Object> stage = validateStage(actor, stageId);
                stageName = (String) stage.get("name");
                stageCategory = (String) stage.get("category");
                requiresLostReason = Boolean.TRUE.equals(stage.get("requires_lost_reason"))
                        || Boolean.TRUE.equals(jdbc.queryForObject(
                                "SELECT lost_requires_reason FROM organization WHERE id = ?",
                                Boolean.class,
                                actor.orgId()));
                reason = optionalString(body, "reason", 500);
                lostReasonId = nullableUuid(body, "lostReasonId");
                if ("LOST".equals(stageCategory)) {
                    if (lostReasonId != null) {
                        Long cnt = jdbc.queryForObject(
                                "SELECT count(*) FROM lost_reason WHERE organization_id = ? AND id = ?",
                                Long.class,
                                actor.orgId(),
                                lostReasonId);
                        if (cnt == null || cnt == 0) {
                            throw new ApiException(
                                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "lostReasonId is invalid.");
                        }
                    }
                } else {
                    lostReasonId = null;
                }
            }
            case "ADD_TAGS", "REMOVE_TAGS" -> {
                tagIds = uuidList(body, "tagIds", 1, 20);
                if (tagIds.isEmpty()) {
                    throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "tagIds is required.");
                }
                for (UUID tagId : tagIds) {
                    Long cnt = jdbc.queryForObject(
                            "SELECT count(*) FROM tag WHERE organization_id = ? AND id = ?",
                            Long.class,
                            actor.orgId(),
                            tagId);
                    if (cnt == null || cnt == 0) {
                        throw new ApiException(
                                HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "tagIds is invalid.");
                    }
                }
            }
            default ->
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "action is invalid.");
        }

        List<BulkItemResult> results = new ArrayList<>();
        int succeeded = 0;
        for (UUID leadId : leadIds) {
            BulkItemResult result = applyToLead(
                    actor,
                    action,
                    leadId,
                    assigneeId,
                    stageId,
                    stageName,
                    stageCategory,
                    requiresLostReason,
                    lostReasonId,
                    reason,
                    tagIds);
            results.add(result);
            if ("OK".equals(result.status())) {
                succeeded++;
            }
        }
        BulkResponse response = new BulkResponse(results, succeeded, results.size() - succeeded);
        storeIdempotent(orgId, scope, idempotencyKey, response);
        return response;
    }

    private BulkItemResult applyToLead(
            Actor actor,
            String action,
            UUID leadId,
            UUID assigneeId,
            UUID stageId,
            String stageName,
            String stageCategory,
            boolean requiresLostReason,
            UUID lostReasonId,
            String reason,
            List<UUID> tagIds) {
        LeadRow lead = loadLead(actor, leadId);
        if (lead == null) {
            return new BulkItemResult(leadId, "NOT_FOUND", "NOT_FOUND", "Lead not found.");
        }
        if (!assigneeInScope(actor, lead.assignedUserId())) {
            return new BulkItemResult(leadId, "NOT_FOUND", "NOT_FOUND", "Lead not found.");
        }
        return switch (action) {
            case "ASSIGN" -> bulkAssign(actor, lead, assigneeId, reason);
            case "CHANGE_STAGE" ->
                bulkStage(actor, lead, stageId, stageName, stageCategory, requiresLostReason, lostReasonId, reason);
            case "ADD_TAGS" -> bulkTags(actor, lead, tagIds, true);
            case "REMOVE_TAGS" -> bulkTags(actor, lead, tagIds, false);
            default -> new BulkItemResult(leadId, "INVALID", "VALIDATION_FAILED", "Unsupported action.");
        };
    }

    private BulkItemResult bulkAssign(Actor actor, LeadRow lead, UUID assigneeId, String reason) {
        if (assigneeId != null && assigneeId.equals(lead.assignedUserId())) {
            return new BulkItemResult(lead.id(), "OK", null, "Already assigned.");
        }
        Instant now = Instant.now();
        jdbc.update(
                "UPDATE lead SET assigned_user_id = ?, version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND id = ?",
                assigneeId,
                actor.userId(),
                actor.orgId(),
                lead.id());
        jdbc.update(
                "INSERT INTO lead_assignment_history (id, organization_id, lead_id, from_user_id, to_user_id, "
                        + "reason, assigned_by) VALUES (?,?,?,?,?,?,?)",
                Uuids.v7(),
                actor.orgId(),
                lead.id(),
                lead.assignedUserId(),
                assigneeId,
                reason,
                actor.userId());
        Map<String, Object> details = new LinkedHashMap<>();
        details.put(
                "fromUserId",
                lead.assignedUserId() == null ? null : lead.assignedUserId().toString());
        details.put("toUserId", assigneeId == null ? null : assigneeId.toString());
        details.put("bulk", true);
        writeActivity(
                actor, lead.id(), "ASSIGNED", now, assigneeId == null ? "Lead unassigned" : "Lead assigned", details);
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                ActorType.USER,
                "LEAD_ASSIGNED",
                "lead",
                lead.id(),
                null,
                null,
                traceId(),
                details));
        return new BulkItemResult(lead.id(), "OK", null, null);
    }

    private BulkItemResult bulkStage(
            Actor actor,
            LeadRow lead,
            UUID stageId,
            String stageName,
            String stageCategory,
            boolean requiresLostReason,
            UUID lostReasonId,
            String reason) {
        String currentCategory = lead.stageCategory() == null ? "OPEN" : lead.stageCategory();
        boolean closedMove = ("WON".equals(currentCategory) || "LOST".equals(currentCategory))
                && !stageCategory.equals(currentCategory);
        if (closedMove && (reason == null || reason.isBlank())) {
            return new BulkItemResult(
                    lead.id(), "INVALID", "VALIDATION_FAILED", "reason is required to move a closed lead.");
        }
        if ("LOST".equals(stageCategory) && requiresLostReason && lostReasonId == null) {
            return new BulkItemResult(lead.id(), "INVALID", "VALIDATION_FAILED", "lostReasonId is required.");
        }
        if (stageId.equals(lead.stageId())) {
            return new BulkItemResult(lead.id(), "OK", null, "Already in this stage.");
        }
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        sets.add("stage_id = ?");
        args.add(stageId);
        sets.add("lost_reason_id = ?");
        args.add("LOST".equals(stageCategory) ? lostReasonId : null);
        if ("WON".equals(stageCategory)) {
            sets.add("converted_at = COALESCE(converted_at, now())");
            sets.add("lost_at = null");
        } else if ("LOST".equals(stageCategory)) {
            sets.add("lost_at = now()");
            sets.add("converted_at = null");
        } else if (closedMove) {
            sets.add("converted_at = null");
            sets.add("lost_at = null");
        }
        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(lead.id());
        jdbc.update(
                "UPDATE lead SET " + String.join(", ", sets) + " WHERE organization_id = ? AND id = ?", args.toArray());
        jdbc.update(
                "INSERT INTO lead_stage_history (id, organization_id, lead_id, from_stage_id, to_stage_id, reason, "
                        + "lost_reason_id, changed_by) VALUES (?,?,?,?,?,?,?,?)",
                Uuids.v7(),
                actor.orgId(),
                lead.id(),
                lead.stageId(),
                stageId,
                reason,
                "LOST".equals(stageCategory) ? lostReasonId : null,
                actor.userId());
        Map<String, Object> details = new LinkedHashMap<>();
        details.put(
                "fromStageId", lead.stageId() == null ? null : lead.stageId().toString());
        details.put("toStageId", stageId.toString());
        if (reason != null) {
            details.put("reason", reason);
        }
        details.put("bulk", true);
        String type = closedMove && "OPEN".equals(stageCategory) ? "REOPENED" : "STAGE_CHANGED";
        writeActivity(actor, lead.id(), type, Instant.now(), "Stage changed to " + stageName, details);
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                ActorType.USER,
                closedMove && "OPEN".equals(stageCategory) ? "LEAD_REOPENED" : "LEAD_STAGE_CHANGED",
                "lead",
                lead.id(),
                null,
                null,
                traceId(),
                details));
        return new BulkItemResult(lead.id(), "OK", null, null);
    }

    private BulkItemResult bulkTags(Actor actor, LeadRow lead, List<UUID> tagIds, boolean add) {
        Set<UUID> next = new LinkedHashSet<>(lead.tagIds() == null ? List.of() : lead.tagIds());
        List<UUID> added = new ArrayList<>();
        List<UUID> removed = new ArrayList<>();
        for (UUID tagId : tagIds) {
            if (add) {
                if (next.add(tagId)) {
                    added.add(tagId);
                }
            } else if (next.remove(tagId)) {
                removed.add(tagId);
            }
        }
        if (added.isEmpty() && removed.isEmpty()) {
            return new BulkItemResult(lead.id(), "OK", null, "No tag changes.");
        }
        if (next.size() > 20) {
            return new BulkItemResult(lead.id(), "INVALID", "VALIDATION_FAILED", "A lead can have at most 20 tags.");
        }
        jdbc.update(
                "UPDATE lead SET tag_ids = ?::uuid[], version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND id = ?",
                toPgArray(new ArrayList<>(next)),
                actor.userId(),
                actor.orgId(),
                lead.id());
        Map<String, Object> details = new LinkedHashMap<>();
        details.put("addedTagIds", added.stream().map(UUID::toString).toList());
        details.put("removedTagIds", removed.stream().map(UUID::toString).toList());
        details.put("bulk", true);
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                ActorType.USER,
                "LEAD_TAGS_CHANGED",
                "lead",
                lead.id(),
                null,
                null,
                traceId(),
                details));
        return new BulkItemResult(lead.id(), "OK", null, null);
    }

    private void validateAssignee(Actor actor, UUID assigneeId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT team_id FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                actor.orgId(),
                assigneeId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assigneeId is invalid.");
        }
        if ("MANAGER".equals(actor.role())) {
            Object teamObj = rows.get(0).get("team_id");
            UUID targetTeam = teamObj instanceof UUID u ? u : null;
            if (actor.teamId() == null || !actor.teamId().equals(targetTeam)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assigneeId is out of scope.");
            }
        }
    }

    private Map<String, Object> validateStage(Actor actor, UUID stageId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT name, category, requires_lost_reason FROM pipeline_stage "
                        + "WHERE organization_id = ? AND id = ? AND active = true",
                actor.orgId(),
                stageId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "stageId is invalid.");
        }
        return rows.get(0);
    }

    private LeadRow loadLead(Actor actor, UUID leadId) {
        List<LeadRow> rows = jdbc.query(
                "SELECT l.id, l.assigned_user_id, l.stage_id, s.category AS stage_category, "
                        + "l.tag_ids AS tags "
                        + "FROM lead l LEFT JOIN pipeline_stage s ON s.organization_id = l.organization_id "
                        + "AND s.id = l.stage_id WHERE l.organization_id = ? AND l.id = ? "
                        + "AND l.merged_into_lead_id IS NULL",
                (rs, rowNum) -> {
                    List<UUID> tags = new ArrayList<>();
                    java.sql.Array arr = rs.getArray("tags");
                    if (arr != null) {
                        for (Object o : (Object[]) arr.getArray()) {
                            tags.add(UUID.fromString(String.valueOf(o)));
                        }
                    }
                    return new LeadRow(
                            rs.getObject("id", UUID.class),
                            rs.getObject("assigned_user_id", UUID.class),
                            rs.getObject("stage_id", UUID.class),
                            rs.getString("stage_category"),
                            tags);
                },
                actor.orgId(),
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

    private void writeActivity(
            Actor actor, UUID leadId, String type, Instant occurredAt, String summary, Map<String, Object> details) {
        jdbc.update(
                "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, occurred_at, "
                        + "summary, details) VALUES (?,?,?,?,?,?,?,CAST(? AS jsonb))",
                Uuids.v7(),
                actor.orgId(),
                leadId,
                type,
                actor.userId(),
                Timestamp.from(occurredAt),
                summary,
                toJson(details));
    }

    private static String scopeFor(UUID userId) {
        return SCOPE + ":" + userId;
    }

    private BulkResponse loadIdempotent(UUID orgId, String scope, String key) {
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
        try {
            return objectMapper.readValue(rows.get(0), BulkResponse.class);
        } catch (JacksonException e) {
            return null;
        }
    }

    private void storeIdempotent(UUID orgId, String scope, String key, BulkResponse response) {
        jdbc.update(
                "INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body) "
                        + "VALUES (?,?,?,CAST(? AS jsonb)) ON CONFLICT DO NOTHING",
                orgId,
                scope,
                key,
                toJson(response));
    }

    private String toJson(Object value) {
        try {
            return objectMapper.writeValueAsString(value);
        } catch (JacksonException e) {
            throw new IllegalStateException("Cannot serialise bulk response.", e);
        }
    }

    private static String requiredString(Map<String, Object> body, String key) {
        Object raw = body.get(key);
        if (!(raw instanceof String s) || s.isBlank()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        return s.strip();
    }

    private static String optionalString(Map<String, Object> body, String key, int max) {
        Object raw = body.get(key);
        if (raw == null) {
            return null;
        }
        if (!(raw instanceof String s)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a string.");
        }
        String value = s.strip();
        if (value.length() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is too long.");
        }
        return value.isEmpty() ? null : value;
    }

    private static UUID requiredUuid(Map<String, Object> body, String key) {
        UUID id = nullableUuid(body, key);
        if (id == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        return id;
    }

    private static UUID nullableUuid(Map<String, Object> body, String key) {
        Object raw = body.get(key);
        if (raw == null) {
            return null;
        }
        if (raw instanceof String s) {
            try {
                return UUID.fromString(s.strip());
            } catch (IllegalArgumentException e) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
            }
        }
        throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
    }

    private static List<UUID> uuidList(Map<String, Object> body, String key, int min, int max) {
        Object raw = body.get(key);
        if (!(raw instanceof List<?> list)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be an array.");
        }
        if (list.size() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " has too many items.");
        }
        Set<UUID> ids = new LinkedHashSet<>();
        for (Object item : list) {
            if (!(item instanceof String s)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must contain UUIDs.");
            }
            try {
                ids.add(UUID.fromString(s.strip()));
            } catch (IllegalArgumentException e) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must contain UUIDs.");
            }
        }
        if (ids.size() < min) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        return new ArrayList<>(ids);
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
