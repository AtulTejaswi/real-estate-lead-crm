package com.example.crm.savedview;

import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.sql.ResultSet;
import java.sql.SQLException;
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
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

/**
 * LEAD-10: saved filters per user. A view stores the filter map and sort of a list screen. Views
 * are private to the user who created them; another user's view id returns 404.
 */
@Service
public class SavedViewService {

    private static final List<String> RESOURCES = List.of("LEADS", "FOLLOW_UPS", "SITE_VISITS");

    private final JdbcTemplate jdbc;
    private final ObjectMapper objectMapper;

    public SavedViewService(JdbcTemplate jdbc, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.objectMapper = objectMapper;
    }

    public record SavedViewResponse(
            UUID id, String name, String resource, Map<String, Object> filters, String sort, boolean isDefault) {}

    @Transactional(readOnly = true)
    public List<SavedViewResponse> list(UUID orgId, UUID userId, String resource) {
        setTenant(orgId);
        String res = resource == null || resource.isBlank() ? null : normalizeResource(resource);
        List<Object> args = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT id, name, resource, filters::text AS filters, sort, is_default FROM saved_view "
                        + "WHERE organization_id = ? AND user_id = ?");
        args.add(orgId);
        args.add(userId);
        if (res != null) {
            sql.append(" AND resource = ?");
            args.add(res);
        }
        sql.append(" ORDER BY is_default DESC, lower(name)");
        return jdbc.query(sql.toString(), (rs, rowNum) -> map(rs), args.toArray());
    }

    @Transactional
    public SavedViewResponse create(UUID orgId, UUID userId, Map<String, Object> body) {
        setTenant(orgId);
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        String name = name(body);
        String resource = normalizeResource(requiredString(body, "resource"));
        Map<String, Object> filters = filters(body);
        String sort = optionalSort(body);
        boolean isDefault = Boolean.TRUE.equals(body.get("isDefault"));

        assertNameFree(orgId, userId, resource, name, null);
        UUID id = Uuids.v7();
        if (isDefault) {
            clearDefault(orgId, userId, resource);
        }
        jdbc.update(
                "INSERT INTO saved_view (id, organization_id, user_id, name, resource, filters, sort, is_default) "
                        + "VALUES (?,?,?,?,?,CAST(? AS jsonb),?,?)",
                id,
                orgId,
                userId,
                name,
                resource,
                toJson(filters),
                sort,
                isDefault);
        return load(orgId, userId, id);
    }

    @Transactional
    public SavedViewResponse update(UUID orgId, UUID userId, UUID id, Map<String, Object> body) {
        setTenant(orgId);
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        SavedViewResponse current = load(orgId, userId, id);
        String name = name(body);
        String resource = normalizeResource(requiredString(body, "resource"));
        Map<String, Object> filters = filters(body);
        String sort = optionalSort(body);
        boolean isDefault = Boolean.TRUE.equals(body.get("isDefault"));

        assertNameFree(orgId, userId, resource, name, id);
        if (isDefault) {
            clearDefault(orgId, userId, resource);
        }
        jdbc.update(
                "UPDATE saved_view SET name = ?, resource = ?, filters = CAST(? AS jsonb), sort = ?, "
                        + "is_default = ?, updated_at = now() WHERE organization_id = ? AND user_id = ? AND id = ?",
                name,
                resource,
                toJson(filters),
                sort,
                isDefault,
                orgId,
                userId,
                current.id());
        return load(orgId, userId, id);
    }

    @Transactional
    public void delete(UUID orgId, UUID userId, UUID id) {
        setTenant(orgId);
        int removed = jdbc.update(
                "DELETE FROM saved_view WHERE organization_id = ? AND user_id = ? AND id = ?", orgId, userId, id);
        if (removed == 0) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Saved view not found.");
        }
    }

    private SavedViewResponse load(UUID orgId, UUID userId, UUID id) {
        List<SavedViewResponse> rows = jdbc.query(
                "SELECT id, name, resource, filters::text AS filters, sort, is_default FROM saved_view "
                        + "WHERE organization_id = ? AND user_id = ? AND id = ?",
                (rs, rowNum) -> map(rs),
                orgId,
                userId,
                id);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Saved view not found.");
        }
        return rows.get(0);
    }

    private void assertNameFree(UUID orgId, UUID userId, String resource, String name, UUID exceptId) {
        Long cnt = jdbc.queryForObject(
                "SELECT count(*) FROM saved_view WHERE organization_id = ? AND user_id = ? AND resource = ? "
                        + "AND lower(name) = lower(?) AND (?::uuid IS NULL OR id <> ?::uuid)",
                Long.class,
                orgId,
                userId,
                resource,
                name,
                exceptId,
                exceptId);
        if (cnt != null && cnt > 0) {
            throw new ApiException(
                    HttpStatus.CONFLICT, "SAVED_VIEW_NAME_EXISTS", "A saved view with this name exists.");
        }
    }

    private void clearDefault(UUID orgId, UUID userId, String resource) {
        jdbc.update(
                "UPDATE saved_view SET is_default = false, updated_at = now() "
                        + "WHERE organization_id = ? AND user_id = ? AND resource = ? AND is_default",
                orgId,
                userId,
                resource);
    }

    private SavedViewResponse map(ResultSet rs) throws SQLException {
        return new SavedViewResponse(
                rs.getObject("id", UUID.class),
                rs.getString("name"),
                rs.getString("resource"),
                parseFilters(rs.getString("filters")),
                rs.getString("sort"),
                rs.getBoolean("is_default"));
    }

    private static String name(Map<String, Object> body) {
        String value = requiredString(body, "name").strip();
        if (value.isEmpty() || value.length() > 100) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "name must be 1 to 100 characters.");
        }
        return value;
    }

    private static String normalizeResource(String raw) {
        String value = raw == null ? "" : raw.strip().toUpperCase(Locale.ROOT);
        if (!RESOURCES.contains(value)) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "VALIDATION_FAILED",
                    "resource must be LEADS, FOLLOW_UPS or SITE_VISITS.");
        }
        return value;
    }

    private static String requiredString(Map<String, Object> body, String key) {
        Object raw = body.get(key);
        if (!(raw instanceof String s) || s.isBlank()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        return s.strip();
    }

    private static String optionalSort(Map<String, Object> body) {
        Object raw = body.get("sort");
        if (raw == null) {
            return null;
        }
        if (!(raw instanceof String s)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "sort must be a string.");
        }
        String value = s.strip();
        if (value.length() > 64) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "sort is too long.");
        }
        return value.isEmpty() ? null : value;
    }

    @SuppressWarnings("unchecked")
    private static Map<String, Object> filters(Map<String, Object> body) {
        Object raw = body.get("filters");
        if (!(raw instanceof Map<?, ?> map)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "filters must be an object.");
        }
        Map<String, Object> copy = new LinkedHashMap<>();
        for (Map.Entry<?, ?> entry : map.entrySet()) {
            copy.put(String.valueOf(entry.getKey()), entry.getValue());
        }
        return copy;
    }

    private String toJson(Map<String, Object> filters) {
        try {
            return objectMapper.writeValueAsString(filters);
        } catch (JacksonException e) {
            throw new IllegalStateException("Cannot serialise saved view filters.", e);
        }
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

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }
}
