package com.example.crm.audit;

import com.example.crm.shared.web.ApiException;
import java.nio.charset.StandardCharsets;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

/** ACT-03 base: Admin-only, own-tenant, cursor-paged audit log. */
@Service
public class AuditQueryService {

    private static final int MAX_LIMIT = 100;

    private final JdbcTemplate jdbc;
    private final ObjectMapper objectMapper;

    public AuditQueryService(JdbcTemplate jdbc, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.objectMapper = objectMapper;
    }

    public record AuditActorView(UUID id, String name, String type) {}

    public record AuditEventView(
            UUID id,
            Instant occurredAt,
            AuditActorView actor,
            String action,
            String entityType,
            UUID entityId,
            String ip,
            String traceId,
            Map<String, Object> details) {}

    public record AuditEventPage(List<AuditEventView> items, String nextCursor) {}

    private record Cursor(Instant occurredAt, UUID id) {}

    private record Row(
            UUID id,
            Instant occurredAt,
            UUID actorUserId,
            String actorType,
            String actorName,
            String action,
            String entityType,
            UUID entityId,
            String ip,
            String traceId,
            String detailsJson) {}

    @Transactional
    public AuditEventPage list(
            UUID actorUserId,
            UUID orgId,
            String cursorToken,
            int limit,
            String action,
            UUID actorFilter,
            String entityType,
            Instant from,
            Instant to) {
        setTenantContext(orgId);
        List<String> roles = jdbc.query("""
                SELECT r.code
                FROM user_role ur
                JOIN role r ON r.id = ur.role_id
                WHERE ur.organization_id = ? AND ur.user_id = ?
                """, (rs, rowNum) -> rs.getString("code"), orgId, actorUserId);
        if (!roles.contains("ADMIN")) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only an Admin can read the audit log.");
        }
        if (limit < 1 || limit > MAX_LIMIT) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "limit must be between 1 and 100.");
        }
        if (from != null && to != null && from.isAfter(to)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "from must not be after to.");
        }
        Cursor cursor = cursorToken == null || cursorToken.isBlank() ? null : decodeCursor(cursorToken);

        StringBuilder sql = new StringBuilder("""
                SELECT e.id, e.occurred_at, e.actor_user_id, e.actor_type, u.name AS actor_name,
                       e.action, e.entity_type, e.entity_id, host(e.ip) AS ip, e.trace_id,
                       e.details::text AS details_json
                FROM audit_event e
                LEFT JOIN user_account u
                       ON u.organization_id = e.organization_id AND u.id = e.actor_user_id
                WHERE e.organization_id = ?
                """);
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        if (action != null && !action.isBlank()) {
            sql.append(" AND e.action = ?");
            args.add(action.strip());
        }
        if (actorFilter != null) {
            sql.append(" AND e.actor_user_id = ?");
            args.add(actorFilter);
        }
        if (entityType != null && !entityType.isBlank()) {
            sql.append(" AND e.entity_type = ?");
            args.add(entityType.strip());
        }
        if (from != null) {
            sql.append(" AND e.occurred_at >= ?");
            args.add(Timestamp.from(from));
        }
        if (to != null) {
            sql.append(" AND e.occurred_at <= ?");
            args.add(Timestamp.from(to));
        }
        if (cursor != null) {
            sql.append(" AND (e.occurred_at, e.id) < (?, ?)");
            args.add(Timestamp.from(cursor.occurredAt()));
            args.add(cursor.id());
        }
        sql.append(" ORDER BY e.occurred_at DESC, e.id DESC LIMIT ?");
        args.add(limit + 1);

        List<Row> rows = jdbc.query(sql.toString(), (rs, rowNum) -> mapRow(rs), args.toArray());
        boolean hasMore = rows.size() > limit;
        List<Row> pageRows = hasMore ? rows.subList(0, limit) : rows;
        List<AuditEventView> items = new ArrayList<>();
        for (Row row : pageRows) {
            String actorName = row.actorName();
            if (actorName == null) {
                actorName = "USER".equals(row.actorType()) ? "Unknown user" : "System";
            }
            items.add(new AuditEventView(
                    row.id(),
                    row.occurredAt(),
                    new AuditActorView(row.actorUserId(), actorName, row.actorType()),
                    row.action(),
                    row.entityType(),
                    row.entityId(),
                    row.ip(),
                    row.traceId(),
                    parseDetails(row.detailsJson())));
        }
        String nextCursor = null;
        if (hasMore && !pageRows.isEmpty()) {
            Row last = pageRows.get(pageRows.size() - 1);
            nextCursor = encodeCursor(new Cursor(last.occurredAt(), last.id()));
        }
        return new AuditEventPage(items, nextCursor);
    }

    private Row mapRow(ResultSet rs) throws SQLException {
        return new Row(
                rs.getObject("id", UUID.class),
                rs.getTimestamp("occurred_at").toInstant(),
                rs.getObject("actor_user_id", UUID.class),
                rs.getString("actor_type"),
                rs.getString("actor_name"),
                rs.getString("action"),
                rs.getString("entity_type"),
                rs.getObject("entity_id", UUID.class),
                rs.getString("ip"),
                rs.getString("trace_id"),
                rs.getString("details_json"));
    }

    private Map<String, Object> parseDetails(String json) {
        if (json == null || json.isBlank()) {
            return Map.of();
        }
        try {
            return objectMapper.readValue(json, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            return Map.of();
        }
    }

    private static String encodeCursor(Cursor cursor) {
        String raw = cursor.occurredAt().toString() + "|" + cursor.id();
        return Base64.getUrlEncoder().withoutPadding().encodeToString(raw.getBytes(StandardCharsets.UTF_8));
    }

    private static Cursor decodeCursor(String token) {
        try {
            String raw = new String(Base64.getUrlDecoder().decode(token), StandardCharsets.UTF_8);
            int split = raw.indexOf('|');
            if (split <= 0) {
                throw new IllegalArgumentException("Missing cursor separator.");
            }
            return new Cursor(Instant.parse(raw.substring(0, split)), UUID.fromString(raw.substring(split + 1)));
        } catch (Exception e) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid cursor.");
        }
    }

    private void setTenantContext(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }
}
