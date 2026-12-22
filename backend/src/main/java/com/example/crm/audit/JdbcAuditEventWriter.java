package com.example.crm.audit;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Types;
import java.util.Map;
import java.util.UUID;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;

/**
 * Writes append-only audit events to {@code audit_event}. It runs on the caller's transaction, so
 * a failed audit write rolls back the business change. The app database login has INSERT and
 * SELECT only on this table.
 */
@Component
public class JdbcAuditEventWriter implements AuditEventWriter {

    private static final String INSERT_SQL = """
            INSERT INTO audit_event
                (id, organization_id, actor_user_id, actor_type, action, entity_type, entity_id,
                 ip, user_agent, trace_id, details)
            VALUES (?, ?, ?, ?, ?, ?, ?, CAST(? AS inet), ?, ?, CAST(? AS jsonb))
            """;

    private final JdbcTemplate jdbc;
    private final ObjectMapper objectMapper;

    public JdbcAuditEventWriter(JdbcTemplate jdbc, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.objectMapper = objectMapper;
    }

    @Override
    public void write(AuditEvent event) {
        String detailsJson = toJson(event.details());
        jdbc.update(INSERT_SQL, ps -> bind(ps, event, detailsJson));
    }

    private static void bind(PreparedStatement ps, AuditEvent event, String detailsJson) throws SQLException {
        ps.setObject(1, Uuids.v7());
        setUuid(ps, 2, event.organizationId());
        setUuid(ps, 3, event.actorUserId());
        ps.setString(4, event.actorType().name());
        ps.setString(5, event.action());
        ps.setString(6, event.entityType());
        setUuid(ps, 7, event.entityId());
        ps.setString(8, event.ip());
        ps.setString(9, event.userAgent());
        ps.setString(10, event.traceId());
        ps.setString(11, detailsJson);
    }

    private static void setUuid(PreparedStatement ps, int index, UUID value) throws SQLException {
        if (value == null) {
            ps.setNull(index, Types.OTHER);
        } else {
            ps.setObject(index, value);
        }
    }

    private String toJson(Map<String, Object> details) {
        try {
            return objectMapper.writeValueAsString(details);
        } catch (JacksonException ex) {
            throw new IllegalStateException("Cannot serialise audit details.", ex);
        }
    }
}
