package com.example.crm.property;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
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
 * Properties (PROP-01, PROP-02). All roles read properties in their organisation; Admin and
 * Manager create, edit and archive. Linked leads are filtered by the viewer's lead scope.
 */
@Service
public class PropertyService {

    private static final List<String> STATUSES =
            List.of("PLANNED", "UNDER_CONSTRUCTION", "READY", "SOLD_OUT", "INACTIVE");

    private final JdbcTemplate jdbc;
    private final AuditEventWriter auditEventWriter;

    public PropertyService(JdbcTemplate jdbc, AuditEventWriter auditEventWriter) {
        this.jdbc = jdbc;
        this.auditEventWriter = auditEventWriter;
    }

    private record Actor(UUID orgId, UUID userId, String role, UUID teamId) {}

    public record TagRef(UUID id, String name) {}

    public record LeadRef(UUID id, String name, String leadNumber) {}

    public record PageMeta(int page, int size, long totalElements, int totalPages) {}

    public record PropertyView(
            UUID id,
            String name,
            TagRef propertyType,
            String location,
            BigDecimal priceMin,
            BigDecimal priceMax,
            String currency,
            String status,
            String reraRegistrationNumber,
            String notes,
            List<LeadRef> linkedLeads,
            Instant archivedAt,
            Instant createdAt,
            Instant updatedAt,
            int version) {}

    public record PropertyPage(List<PropertyView> items, PageMeta page) {}

    @Transactional(readOnly = true)
    public PropertyPage list(
            UUID orgId,
            UUID userId,
            int page,
            int size,
            String q,
            UUID propertyTypeId,
            String status,
            boolean includeArchived) {
        loadActor(orgId, userId);
        if (page < 0 || size < 1 || size > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid page or size.");
        }
        String normalizedStatus = null;
        if (status != null && !status.isBlank()) {
            normalizedStatus = status.strip().toUpperCase(Locale.ROOT);
            if (!STATUSES.contains(normalizedStatus)) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid status.");
            }
        }
        StringBuilder where = new StringBuilder(" WHERE p.organization_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        if (!includeArchived) {
            where.append(" AND p.archived_at IS NULL");
        }
        if (q != null && !q.isBlank()) {
            where.append(" AND p.name ILIKE ? ESCAPE '\\'");
            args.add("%" + escapeLike(q.strip()) + "%");
        }
        if (propertyTypeId != null) {
            where.append(" AND p.property_type_id = ?");
            args.add(propertyTypeId);
        }
        if (normalizedStatus != null) {
            where.append(" AND p.status = ?");
            args.add(normalizedStatus);
        }

        String from = " FROM property p"
                + " LEFT JOIN property_type pt ON pt.organization_id = p.organization_id"
                + " AND pt.id = p.property_type_id";
        Long total = jdbc.queryForObject("SELECT count(*)" + from + where, Long.class, args.toArray());
        long totalElements = total == null ? 0 : total;

        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(size);
        pageArgs.add(page * size);
        String sql = "SELECT p.id, p.name, p.property_type_id, pt.name AS type_name, p.location,"
                + " p.price_min, p.price_max, p.currency, p.status, p.rera_registration_number, p.notes,"
                + " p.archived_at, p.created_at, p.updated_at, p.version"
                + from
                + where
                + " ORDER BY p.created_at DESC, p.id DESC LIMIT ? OFFSET ?";
        List<PropertyView> items = jdbc.query(sql, (rs, rowNum) -> mapProperty(rs, List.of()), pageArgs.toArray());
        int totalPages = totalElements == 0 ? 0 : (int) ((totalElements + size - 1) / size);
        return new PropertyPage(items, new PageMeta(page, size, totalElements, totalPages));
    }

    @Transactional(readOnly = true)
    public PropertyView get(UUID orgId, UUID userId, UUID propertyId) {
        Actor actor = loadActor(orgId, userId);
        PropertyView property = loadProperty(actor.orgId(), propertyId);
        if (property == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Property not found.");
        }
        return withLinkedLeads(property, linkedLeads(actor, propertyId));
    }

    @Transactional
    public PropertyView create(UUID orgId, UUID userId, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        requireAdminOrManager(actor, "create");
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        String name = requiredText(body, "name", 200);
        UUID propertyTypeId = optionalUuid(body, "propertyTypeId");
        validatePropertyType(actor.orgId(), propertyTypeId);
        String location = optionalText(body, "location", 300);
        BigDecimal priceMin = optionalMoney(body, "priceMin");
        BigDecimal priceMax = optionalMoney(body, "priceMax");
        checkPriceRange(priceMin, priceMax);
        String currency = optionalCurrency(body, "currency", orgCurrency(actor.orgId()));
        String status = optionalEnum(body, "status", STATUSES, "PLANNED");
        String rera = optionalText(body, "reraRegistrationNumber", 100);
        String notes = optionalText(body, "notes", 20000);

        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO property (id, organization_id, name, property_type_id, location, price_min,"
                        + " price_max, currency, status, rera_registration_number, notes, created_by,"
                        + " updated_by) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)",
                id,
                actor.orgId(),
                name,
                propertyTypeId,
                location,
                priceMin,
                priceMax,
                currency,
                status,
                rera,
                notes,
                actor.userId(),
                actor.userId());
        audit(actor, "PROPERTY_CREATED", id, Map.of("name", name, "status", status));
        return loadProperty(actor.orgId(), id);
    }

    @Transactional
    public PropertyView update(UUID orgId, UUID userId, UUID propertyId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        requireAdminOrManager(actor, "edit");
        PropertyView current = loadProperty(actor.orgId(), propertyId);
        if (current == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Property not found.");
        }
        requireIfMatch(ifMatch, current.version());
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        if (body.containsKey("name")) {
            sets.add("name = ?");
            args.add(requiredText(body, "name", 200));
        }
        if (body.containsKey("propertyTypeId")) {
            UUID propertyTypeId = optionalUuid(body, "propertyTypeId");
            validatePropertyType(actor.orgId(), propertyTypeId);
            sets.add("property_type_id = ?");
            args.add(propertyTypeId);
        }
        if (body.containsKey("location")) {
            sets.add("location = ?");
            args.add(optionalText(body, "location", 300));
        }
        BigDecimal priceMin = current.priceMin();
        BigDecimal priceMax = current.priceMax();
        if (body.containsKey("priceMin")) {
            priceMin = optionalMoney(body, "priceMin");
            sets.add("price_min = ?");
            args.add(priceMin);
        }
        if (body.containsKey("priceMax")) {
            priceMax = optionalMoney(body, "priceMax");
            sets.add("price_max = ?");
            args.add(priceMax);
        }
        checkPriceRange(priceMin, priceMax);
        if (body.containsKey("currency")) {
            sets.add("currency = ?");
            args.add(optionalCurrency(body, "currency", current.currency()));
        }
        if (body.containsKey("status")) {
            String status = requiredEnum(body, "status", STATUSES);
            sets.add("status = ?");
            args.add(status);
        }
        if (body.containsKey("reraRegistrationNumber")) {
            sets.add("rera_registration_number = ?");
            args.add(optionalText(body, "reraRegistrationNumber", 100));
        }
        if (body.containsKey("notes")) {
            sets.add("notes = ?");
            args.add(optionalText(body, "notes", 20000));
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
        args.add(propertyId);
        args.add(current.version());
        int updated = jdbc.update(
                "UPDATE property SET " + String.join(", ", sets)
                        + " WHERE organization_id = ? AND id = ? AND version = ?",
                args.toArray());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        audit(actor, "PROPERTY_UPDATED", propertyId, Map.of("version", current.version() + 1));
        return loadProperty(actor.orgId(), propertyId);
    }

    @Transactional
    public void archive(UUID orgId, UUID userId, UUID propertyId, String ifMatch) {
        Actor actor = loadActor(orgId, userId);
        requireAdminOrManager(actor, "archive");
        PropertyView current = loadProperty(actor.orgId(), propertyId);
        if (current == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Property not found.");
        }
        requireIfMatch(ifMatch, current.version());
        int updated = jdbc.update(
                "UPDATE property SET archived_at = COALESCE(archived_at, now()), version = version + 1,"
                        + " updated_at = now(), updated_by = ?"
                        + " WHERE organization_id = ? AND id = ? AND version = ?",
                actor.userId(),
                actor.orgId(),
                propertyId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        audit(actor, "PROPERTY_ARCHIVED", propertyId, Map.of("version", current.version() + 1));
    }

    private PropertyView loadProperty(UUID orgId, UUID propertyId) {
        List<PropertyView> rows = jdbc.query(
                "SELECT p.id, p.name, p.property_type_id, pt.name AS type_name, p.location,"
                        + " p.price_min, p.price_max, p.currency, p.status, p.rera_registration_number,"
                        + " p.notes, p.archived_at, p.created_at, p.updated_at, p.version"
                        + " FROM property p LEFT JOIN property_type pt ON pt.organization_id = p.organization_id"
                        + " AND pt.id = p.property_type_id WHERE p.organization_id = ? AND p.id = ?",
                (rs, rowNum) -> mapProperty(rs, List.of()),
                orgId,
                propertyId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private PropertyView withLinkedLeads(PropertyView p, List<LeadRef> linked) {
        return new PropertyView(
                p.id(),
                p.name(),
                p.propertyType(),
                p.location(),
                p.priceMin(),
                p.priceMax(),
                p.currency(),
                p.status(),
                p.reraRegistrationNumber(),
                p.notes(),
                linked,
                p.archivedAt(),
                p.createdAt(),
                p.updatedAt(),
                p.version());
    }

    /** PROP-02: linked leads, filtered by the viewer's lead scope. */
    private List<LeadRef> linkedLeads(Actor actor, UUID propertyId) {
        StringBuilder sql = new StringBuilder("SELECT l.id, l.name, l.lead_number FROM lead l"
                + " WHERE l.organization_id = ? AND ? = ANY(l.interested_property_ids)");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());
        args.add(propertyId);
        if ("AGENT".equals(actor.role())) {
            sql.append(" AND l.assigned_user_id = ?");
            args.add(actor.userId());
        } else if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                sql.append(" AND l.assigned_user_id IS NULL");
            } else {
                sql.append(" AND (l.assigned_user_id IS NULL OR l.assigned_user_id IN"
                        + " (SELECT u.id FROM user_account u WHERE u.organization_id = ? AND u.team_id = ?))");
                args.add(actor.orgId());
                args.add(actor.teamId());
            }
        }
        sql.append(" ORDER BY l.created_at DESC, l.id DESC");
        return jdbc.query(
                sql.toString(),
                (rs, rowNum) ->
                        new LeadRef(rs.getObject("id", UUID.class), rs.getString("name"), rs.getString("lead_number")),
                args.toArray());
    }

    private PropertyView mapProperty(ResultSet rs, List<LeadRef> linkedLeads) throws SQLException {
        UUID typeId = rs.getObject("property_type_id", UUID.class);
        TagRef type = typeId == null ? null : new TagRef(typeId, rs.getString("type_name"));
        return new PropertyView(
                rs.getObject("id", UUID.class),
                rs.getString("name"),
                type,
                rs.getString("location"),
                rs.getBigDecimal("price_min"),
                rs.getBigDecimal("price_max"),
                rs.getString("currency"),
                rs.getString("status"),
                rs.getString("rera_registration_number"),
                rs.getString("notes"),
                linkedLeads,
                toInstant(rs.getTimestamp("archived_at")),
                rs.getTimestamp("created_at").toInstant(),
                rs.getTimestamp("updated_at").toInstant(),
                rs.getInt("version"));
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

    private static void requireAdminOrManager(Actor actor, String action) {
        if (!"ADMIN".equals(actor.role()) && !"MANAGER".equals(actor.role())) {
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin or Manager can " + action + " properties.");
        }
    }

    private void validatePropertyType(UUID orgId, UUID propertyTypeId) {
        if (propertyTypeId == null) {
            return;
        }
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM property_type WHERE organization_id = ? AND id = ?",
                Long.class,
                orgId,
                propertyTypeId);
        if (count == null || count == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "propertyTypeId is invalid.");
        }
    }

    private String orgCurrency(UUID orgId) {
        List<String> rows =
                jdbc.query("SELECT currency FROM organization WHERE id = ?", (rs, rowNum) -> rs.getString(1), orgId);
        String currency = rows.isEmpty() ? null : rows.get(0);
        return currency == null || currency.isBlank() ? "INR" : currency;
    }

    private void audit(Actor actor, String action, UUID propertyId, Map<String, Object> details) {
        String traceId = MDC.get("traceId");
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                AuditEvent.ActorType.USER,
                action,
                "property",
                propertyId,
                null,
                null,
                traceId == null || traceId.isBlank() ? "no-trace" : traceId,
                details));
    }

    private static void checkPriceRange(BigDecimal min, BigDecimal max) {
        if (min != null && max != null && min.compareTo(max) > 0) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "priceMin must not exceed priceMax.");
        }
    }

    private static String requiredText(Map<String, Object> body, String key, int max) {
        Object raw = body.get(key);
        if (!(raw instanceof String text) || text.strip().isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        String value = text.strip();
        if (value.length() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is too long.");
        }
        return value;
    }

    private static String optionalText(Map<String, Object> body, String key, int max) {
        if (!body.containsKey(key)) {
            return null;
        }
        Object raw = body.get(key);
        if (raw == null) {
            return null;
        }
        if (!(raw instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be text.");
        }
        String value = text.strip();
        if (value.length() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is too long.");
        }
        return value.isEmpty() ? null : value;
    }

    private static String optionalCurrency(Map<String, Object> body, String key, String fallback) {
        if (!body.containsKey(key) || body.get(key) == null) {
            return fallback;
        }
        Object raw = body.get(key);
        if (!(raw instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be text.");
        }
        String value = text.strip().toUpperCase(Locale.ROOT);
        if (!value.matches("^[A-Z]{3}$")) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a 3-letter code.");
        }
        return value;
    }

    private static BigDecimal optionalMoney(Map<String, Object> body, String key) {
        if (!body.containsKey(key) || body.get(key) == null) {
            return null;
        }
        Object raw = body.get(key);
        if (raw instanceof Boolean || !(raw instanceof Number number)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a number.");
        }
        BigDecimal value;
        try {
            value = new BigDecimal(number.toString());
        } catch (NumberFormatException e) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a number.");
        }
        if (value.signum() < 0) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must not be negative.");
        }
        if (value.scale() > 2) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must have at most 2 decimals.");
        }
        return value;
    }

    private static String optionalEnum(Map<String, Object> body, String key, List<String> allowed, String fallback) {
        if (!body.containsKey(key) || body.get(key) == null) {
            return fallback;
        }
        return requiredEnum(body, key, allowed);
    }

    private static String requiredEnum(Map<String, Object> body, String key, List<String> allowed) {
        Object raw = body.get(key);
        if (!(raw instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is invalid.");
        }
        String value = text.strip().toUpperCase(Locale.ROOT);
        if (!allowed.contains(value)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is invalid.");
        }
        return value;
    }

    private static UUID optionalUuid(Map<String, Object> body, String key) {
        if (!body.containsKey(key) || body.get(key) == null) {
            return null;
        }
        Object raw = body.get(key);
        if (!(raw instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
        }
        try {
            return UUID.fromString(text);
        } catch (IllegalArgumentException e) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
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

    private static String escapeLike(String value) {
        return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    private static Instant toInstant(Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toInstant();
    }
}
