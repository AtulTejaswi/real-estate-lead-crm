package com.example.crm.pipeline;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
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

/** Configuration lists: stages, sources, lost reasons, tags and property types. */
@Service
public class ConfigService {

    private static final List<String> STAGE_CATEGORIES = List.of("OPEN", "WON", "LOST");

    private final JdbcTemplate jdbc;
    private final AuditEventWriter auditEventWriter;

    public ConfigService(JdbcTemplate jdbc, AuditEventWriter auditEventWriter) {
        this.jdbc = jdbc;
        this.auditEventWriter = auditEventWriter;
    }

    private static String traceId() {
        String traceId = MDC.get("traceId");
        return traceId == null || traceId.isBlank() ? "no-trace" : traceId;
    }

    private void audit(Actor actor, String action, String entityType, UUID entityId, Map<String, Object> details) {
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                AuditEvent.ActorType.USER,
                action,
                entityType,
                entityId,
                null,
                null,
                traceId(),
                details));
    }

    public record NamedItem(UUID id, String name, boolean active, int sortOrder) {}

    public record StageView(
            UUID id,
            String name,
            String category,
            int sortOrder,
            boolean active,
            boolean requiresLostReason,
            long leadCount) {}

    public enum NamedList {
        SOURCES("lead_source", "source_id"),
        LOST_REASONS("lost_reason", "lost_reason_id"),
        TAGS("tag", null),
        PROPERTY_TYPES("property_type", "property_type_id");

        private final String table;
        private final String leadColumn;

        NamedList(String table, String leadColumn) {
            this.table = table;
            this.leadColumn = leadColumn;
        }
    }

    private record Actor(UUID orgId, UUID userId, String role) {}

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private Actor actor(UUID orgId, UUID userId) {
        setTenant(orgId);
        List<Actor> rows = jdbc.query(
                "SELECT r.code AS role FROM user_account u "
                        + "JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id "
                        + "JOIN role r ON r.id = ur.role_id "
                        + "WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE' LIMIT 1",
                (rs, rowNum) -> new Actor(orgId, userId, rs.getString("role")),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        return rows.get(0);
    }

    private static void requireAdmin(Actor actor) {
        if (!"ADMIN".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin can change configuration.");
        }
    }

    // ---------------------------------------------------------------- stages

    @Transactional(readOnly = true)
    public List<StageView> listStages(UUID orgId, UUID userId, boolean includeDisabled) {
        Actor actor = actor(orgId, userId);
        String sql = "SELECT s.id, s.name, s.category, s.position, s.active, s.requires_lost_reason, "
                + "(SELECT count(*) FROM lead l WHERE l.organization_id = s.organization_id AND l.stage_id = s.id) "
                + "AS lead_count FROM pipeline_stage s WHERE s.organization_id = ?"
                + (includeDisabled ? "" : " AND s.active = true")
                + " ORDER BY s.position, s.created_at, s.name";
        return jdbc.query(sql, (rs, rowNum) -> mapStage(rs), actor.orgId());
    }

    @Transactional
    public StageView createStage(UUID orgId, UUID userId, Map<String, Object> body) {
        Actor actor = actor(orgId, userId);
        requireAdmin(actor);
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        String name = requiredName(body.get("name"));
        String category = requiredCategory(body.get("category"));
        boolean active = optionalBoolean(body, "active", true);
        boolean requiresLostReason = optionalBoolean(body, "requiresLostReason", false);
        requireUniqueStageName(actor.orgId(), name, null);
        Integer nextPosition = jdbc.queryForObject(
                "SELECT COALESCE(max(position), -1) + 1 FROM pipeline_stage WHERE organization_id = ?",
                Integer.class,
                actor.orgId());
        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO pipeline_stage (id, organization_id, name, category, position, active, "
                        + "requires_lost_reason, created_by, updated_by) VALUES (?,?,?,?,?,?,?,?,?)",
                id,
                actor.orgId(),
                name,
                category,
                nextPosition == null ? 0 : nextPosition,
                active,
                requiresLostReason,
                actor.userId(),
                actor.userId());
        audit(
                actor,
                "STAGE_CREATED",
                "pipeline_stage",
                id,
                Map.of("name", name, "category", category, "requiresLostReason", requiresLostReason));
        return loadStage(actor.orgId(), id);
    }

    @Transactional
    public StageView updateStage(UUID orgId, UUID userId, UUID stageId, Map<String, Object> body) {
        Actor actor = actor(orgId, userId);
        requireAdmin(actor);
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        StageView current = findStage(actor.orgId(), stageId);
        if (current == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Stage not found.");
        }

        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        if (body.containsKey("name")) {
            String name = requiredName(body.get("name"));
            requireUniqueStageName(actor.orgId(), name, stageId);
            sets.add("name = ?");
            args.add(name);
        }
        boolean disabling = false;
        if (body.containsKey("active")) {
            boolean active = optionalBoolean(body, "active", current.active());
            sets.add("active = ?");
            args.add(active);
            disabling = current.active() && !active;
        }
        if (body.containsKey("requiresLostReason")) {
            sets.add("requires_lost_reason = ?");
            args.add(optionalBoolean(body, "requiresLostReason", current.requiresLostReason()));
        }
        if (sets.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }

        UUID moveTo = optionalUuid(body.get("moveLeadsToStageId"));
        if (disabling && current.leadCount() > 0) {
            if (moveTo == null) {
                throw new ApiException(
                        HttpStatus.CONFLICT,
                        "CONFLICT",
                        "Stage holds leads. Provide moveLeadsToStageId before disabling it.");
            }
            if (moveTo.equals(stageId)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "moveLeadsToStageId is invalid.");
            }
            StageView target = findStage(actor.orgId(), moveTo);
            if (target == null || !target.active()) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "moveLeadsToStageId is invalid.");
            }
            moveLeads(actor, stageId, moveTo, target.name());
        }

        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(stageId);
        jdbc.update(
                "UPDATE pipeline_stage SET " + String.join(", ", sets) + " WHERE organization_id = ? AND id = ?",
                args.toArray());
        Map<String, Object> details = new LinkedHashMap<>();
        for (String key : List.of("name", "active", "requiresLostReason", "moveLeadsToStageId")) {
            Object value = body.get(key);
            if (value != null) {
                details.put(key, value);
            }
        }
        audit(actor, "STAGE_UPDATED", "pipeline_stage", stageId, details);
        return loadStage(actor.orgId(), stageId);
    }

    private void moveLeads(Actor actor, UUID fromStageId, UUID toStageId, String targetName) {
        jdbc.update(
                "INSERT INTO lead_stage_history (id, organization_id, lead_id, from_stage_id, to_stage_id, reason, "
                        + "changed_by) SELECT gen_random_uuid(), l.organization_id, l.id, l.stage_id, ?, ?, ? "
                        + "FROM lead l WHERE l.organization_id = ? AND l.stage_id = ?",
                toStageId,
                "Stage disabled",
                actor.userId(),
                actor.orgId(),
                fromStageId);
        jdbc.update(
                "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, summary, details) "
                        + "SELECT gen_random_uuid(), l.organization_id, l.id, 'STAGE_CHANGED', ?, ?, "
                        + "jsonb_build_object('toStageId', ?::text) FROM lead l "
                        + "WHERE l.organization_id = ? AND l.stage_id = ?",
                actor.userId(),
                "Stage moved to " + targetName,
                toStageId.toString(),
                actor.orgId(),
                fromStageId);
        jdbc.update(
                "UPDATE lead SET stage_id = ?, version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND stage_id = ?",
                toStageId,
                actor.userId(),
                actor.orgId(),
                fromStageId);
    }

    @Transactional
    public void deleteStage(UUID orgId, UUID userId, UUID stageId) {
        Actor actor = actor(orgId, userId);
        requireAdmin(actor);
        StageView current = findStage(actor.orgId(), stageId);
        if (current == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Stage not found.");
        }
        if (current.leadCount() > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "CONFLICT", "Stage holds leads. Move them before deleting it.");
        }
        jdbc.update("DELETE FROM pipeline_stage WHERE organization_id = ? AND id = ?", actor.orgId(), stageId);
        audit(actor, "STAGE_DELETED", "pipeline_stage", stageId, Map.of("name", current.name()));
    }

    @Transactional
    public List<StageView> reorderStages(UUID orgId, UUID userId, Map<String, Object> body) {
        Actor actor = actor(orgId, userId);
        requireAdmin(actor);
        if (body == null || !(body.get("stageIds") instanceof List<?> list) || list.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "stageIds is required.");
        }
        List<UUID> ids = new ArrayList<>();
        Set<UUID> seen = new HashSet<>();
        for (Object o : list) {
            if (!(o instanceof String text)) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "stageIds must be UUIDs.");
            }
            UUID id;
            try {
                id = UUID.fromString(text);
            } catch (IllegalArgumentException e) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "stageIds must be UUIDs.");
            }
            if (!seen.add(id)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "stageIds contains duplicates.");
            }
            ids.add(id);
        }
        Set<UUID> existing = new HashSet<>(jdbc.queryForList(
                "SELECT id FROM pipeline_stage WHERE organization_id = ?", UUID.class, actor.orgId()));
        if (existing.size() != ids.size() || !existing.containsAll(ids)) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "VALIDATION_FAILED",
                    "stageIds must list every stage of the organisation exactly once.");
        }
        for (int i = 0; i < ids.size(); i++) {
            jdbc.update(
                    "UPDATE pipeline_stage SET position = ?, version = version + 1, updated_at = now(), updated_by = ? "
                            + "WHERE organization_id = ? AND id = ?",
                    i,
                    actor.userId(),
                    actor.orgId(),
                    ids.get(i));
        }
        audit(actor, "STAGES_REORDERED", "pipeline_stage", null, Map.of("count", ids.size()));
        return listStages(orgId, userId, true);
    }

    private StageView findStage(UUID orgId, UUID stageId) {
        List<StageView> rows = jdbc.query(
                "SELECT s.id, s.name, s.category, s.position, s.active, s.requires_lost_reason, "
                        + "(SELECT count(*) FROM lead l WHERE l.organization_id = s.organization_id AND l.stage_id = s.id) "
                        + "AS lead_count FROM pipeline_stage s WHERE s.organization_id = ? AND s.id = ?",
                (rs, rowNum) -> mapStage(rs),
                orgId,
                stageId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private StageView loadStage(UUID orgId, UUID stageId) {
        StageView view = findStage(orgId, stageId);
        if (view == null) {
            throw new IllegalStateException("Stage not found after write.");
        }
        return view;
    }

    private static StageView mapStage(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new StageView(
                rs.getObject("id", UUID.class),
                rs.getString("name"),
                rs.getString("category"),
                rs.getInt("position"),
                rs.getBoolean("active"),
                rs.getBoolean("requires_lost_reason"),
                rs.getLong("lead_count"));
    }

    private void requireUniqueStageName(UUID orgId, String name, UUID excludeId) {
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM pipeline_stage WHERE organization_id = ? AND lower(name) = lower(?) "
                        + "AND (?::uuid IS NULL OR id <> ?::uuid)",
                Long.class,
                orgId,
                name,
                excludeId,
                excludeId);
        if (count != null && count > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "CONFLICT", "A stage with this name already exists.");
        }
    }

    // ------------------------------------------------------ named config lists

    @Transactional(readOnly = true)
    public List<NamedItem> listNamed(UUID orgId, UUID userId, NamedList list) {
        Actor actor = actor(orgId, userId);
        return jdbc.query(
                "SELECT id, name, active, sort_order FROM " + list.table
                        + " WHERE organization_id = ? ORDER BY sort_order, lower(name)",
                (rs, rowNum) -> new NamedItem(
                        rs.getObject("id", UUID.class),
                        rs.getString("name"),
                        rs.getBoolean("active"),
                        rs.getInt("sort_order")),
                actor.orgId());
    }

    @Transactional
    public NamedItem createNamed(UUID orgId, UUID userId, NamedList list, Map<String, Object> body) {
        Actor actor = actor(orgId, userId);
        requireAdmin(actor);
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        String name = requiredName(body.get("name"));
        boolean active = optionalBoolean(body, "active", true);
        requireUniqueNamed(actor.orgId(), list, name, null);
        Integer nextSort = jdbc.queryForObject(
                "SELECT COALESCE(max(sort_order), -1) + 1 FROM " + list.table + " WHERE organization_id = ?",
                Integer.class,
                actor.orgId());
        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO " + list.table
                        + " (id, organization_id, name, active, sort_order, created_by, updated_by) "
                        + "VALUES (?,?,?,?,?,?,?)",
                id,
                actor.orgId(),
                name,
                active,
                nextSort == null ? 0 : nextSort,
                actor.userId(),
                actor.userId());
        audit(actor, list.name() + "_CREATED", list.table, id, Map.of("name", name));
        return loadNamed(actor.orgId(), list, id);
    }

    @Transactional
    public NamedItem updateNamed(UUID orgId, UUID userId, NamedList list, UUID id, Map<String, Object> body) {
        Actor actor = actor(orgId, userId);
        requireAdmin(actor);
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        NamedItem current = findNamed(actor.orgId(), list, id);
        if (current == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Item not found.");
        }
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        if (body.containsKey("name")) {
            String name = requiredName(body.get("name"));
            requireUniqueNamed(actor.orgId(), list, name, id);
            sets.add("name = ?");
            args.add(name);
        }
        if (body.containsKey("active")) {
            sets.add("active = ?");
            args.add(optionalBoolean(body, "active", current.active()));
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
        args.add(id);
        jdbc.update(
                "UPDATE " + list.table + " SET " + String.join(", ", sets) + " WHERE organization_id = ? AND id = ?",
                args.toArray());
        Map<String, Object> details = new LinkedHashMap<>();
        for (String key : List.of("name", "active")) {
            Object value = body.get(key);
            if (value != null) {
                details.put(key, value);
            }
        }
        audit(actor, list.name() + "_UPDATED", list.table, id, details);
        return loadNamed(actor.orgId(), list, id);
    }

    @Transactional
    public void deleteNamed(UUID orgId, UUID userId, NamedList list, UUID id) {
        Actor actor = actor(orgId, userId);
        requireAdmin(actor);
        NamedItem current = findNamed(actor.orgId(), list, id);
        if (current == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Item not found.");
        }
        if (isInUse(actor.orgId(), list, id)) {
            throw new ApiException(HttpStatus.CONFLICT, "CONFLICT", "Item is in use and cannot be deleted.");
        }
        jdbc.update("DELETE FROM " + list.table + " WHERE organization_id = ? AND id = ?", actor.orgId(), id);
        audit(actor, list.name() + "_DELETED", list.table, id, Map.of("name", current.name()));
    }

    private boolean isInUse(UUID orgId, NamedList list, UUID id) {
        Long count;
        if (list == NamedList.TAGS) {
            count = jdbc.queryForObject(
                    "SELECT count(*) FROM lead WHERE organization_id = ? AND ? = ANY(tag_ids)", Long.class, orgId, id);
        } else {
            count = jdbc.queryForObject(
                    "SELECT count(*) FROM lead WHERE organization_id = ? AND " + list.leadColumn + " = ?",
                    Long.class,
                    orgId,
                    id);
        }
        return count != null && count > 0;
    }

    private NamedItem findNamed(UUID orgId, NamedList list, UUID id) {
        List<NamedItem> rows = jdbc.query(
                "SELECT id, name, active, sort_order FROM " + list.table + " WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> new NamedItem(
                        rs.getObject("id", UUID.class),
                        rs.getString("name"),
                        rs.getBoolean("active"),
                        rs.getInt("sort_order")),
                orgId,
                id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private NamedItem loadNamed(UUID orgId, NamedList list, UUID id) {
        NamedItem item = findNamed(orgId, list, id);
        if (item == null) {
            throw new IllegalStateException("Item not found after write.");
        }
        return item;
    }

    private void requireUniqueNamed(UUID orgId, NamedList list, String name, UUID excludeId) {
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM " + list.table
                        + " WHERE organization_id = ? AND lower(name) = lower(?) "
                        + "AND (?::uuid IS NULL OR id <> ?::uuid)",
                Long.class,
                orgId,
                name,
                excludeId,
                excludeId);
        if (count != null && count > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "CONFLICT", "An item with this name already exists.");
        }
    }

    // ------------------------------------------------------------- validation

    private static String requiredName(Object value) {
        if (!(value instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "name is required.");
        }
        String name = text.strip();
        if (name.isEmpty() || name.length() > 100) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "name must be 1 to 100 characters.");
        }
        return name;
    }

    private static String requiredCategory(Object value) {
        String category = value == null ? "" : value.toString().strip().toUpperCase(Locale.ROOT);
        if (!STAGE_CATEGORIES.contains(category)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "category is invalid.");
        }
        return category;
    }

    private static boolean optionalBoolean(Map<String, Object> body, String key, boolean defaultValue) {
        if (!body.containsKey(key)) return defaultValue;
        Object v = body.get(key);
        if (v == null) return defaultValue;
        if (v instanceof Boolean b) return b;
        if (v instanceof String s) return Boolean.parseBoolean(s);
        throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a boolean.");
    }

    private static UUID optionalUuid(Object value) {
        if (value == null) return null;
        if (!(value instanceof String text)) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "moveLeadsToStageId must be a UUID.");
        }
        try {
            return UUID.fromString(text);
        } catch (IllegalArgumentException e) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "moveLeadsToStageId must be a UUID.");
        }
    }
}
