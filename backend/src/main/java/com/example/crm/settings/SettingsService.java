package com.example.crm.settings;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.web.ApiException;
import java.time.ZoneId;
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
 * Phase 9: organisation settings (SET-01..SET-04). Admin reads and updates the business profile,
 * timezone, currency, retention months, round-robin scope, lost-reason rule, support contact and
 * in-app help text. Updates use optimistic locking (If-Match).
 */
@Service
public class SettingsService {

    private static final List<String> ROUND_ROBIN_SCOPES = List.of("OFF", "ORGANIZATION", "BY_SOURCE");

    private final JdbcTemplate jdbc;
    private final AuditEventWriter auditEventWriter;

    public SettingsService(JdbcTemplate jdbc, AuditEventWriter auditEventWriter) {
        this.jdbc = jdbc;
        this.auditEventWriter = auditEventWriter;
    }

    private record Actor(UUID orgId, UUID userId, String role) {}

    public record SettingsView(
            String businessName,
            UUID logoAttachmentId,
            String timezone,
            String currency,
            int retentionMonths,
            String roundRobinScope,
            boolean lostRequiresReason,
            String supportContact,
            String helpText,
            int version) {}

    @Transactional(readOnly = true)
    public SettingsView get(UUID orgId, UUID userId) {
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        return load(orgId);
    }

    @Transactional
    public SettingsView update(UUID orgId, UUID userId, String ifMatch, Map<String, Object> body) {
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        SettingsView current = load(orgId);
        requireIfMatch(ifMatch, current.version());
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }

        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        List<String> changed = new ArrayList<>();

        if (body.containsKey("businessName")) {
            String name = requiredText(body, "businessName", 200);
            sets.add("name = ?");
            args.add(name);
            changed.add("businessName");
        }
        if (body.containsKey("timezone")) {
            String raw = requiredText(body, "timezone", 64);
            if (!ZoneId.getAvailableZoneIds().contains(raw)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "timezone must be an IANA name such as Asia/Kolkata.");
            }
            String canonical = ZoneId.of(raw).getId();
            sets.add("timezone = ?");
            args.add(canonical);
            changed.add("timezone");
        }
        if (body.containsKey("currency")) {
            Object raw = body.get("currency");
            if (!(raw instanceof String text)) {
                throw validation("currency must be a 3-letter code.");
            }
            String code = text.strip().toUpperCase(Locale.ROOT);
            if (!code.matches("^[A-Z]{3}$")) {
                throw validation("currency must be a 3-letter code.");
            }
            sets.add("currency = ?");
            args.add(code);
            changed.add("currency");
        }
        if (body.containsKey("retentionMonths")) {
            int months = requiredInt(body, "retentionMonths", 1, 120);
            sets.add("retention_months = ?");
            args.add(months);
            changed.add("retentionMonths");
        }
        if (body.containsKey("roundRobinScope")) {
            String scope = requiredEnum(body, "roundRobinScope", ROUND_ROBIN_SCOPES);
            sets.add("round_robin_scope = ?");
            args.add(scope);
            changed.add("roundRobinScope");
        }
        if (body.containsKey("lostRequiresReason")) {
            Object raw = body.get("lostRequiresReason");
            if (!(raw instanceof Boolean flag)) {
                throw validation("lostRequiresReason must be true or false.");
            }
            sets.add("lost_requires_reason = ?");
            args.add(flag);
            changed.add("lostRequiresReason");
        }
        if (body.containsKey("supportContact")) {
            String contact = optionalText(body, "supportContact", 500);
            sets.add("support_contact = ?");
            args.add(contact);
            changed.add("supportContact");
        }
        if (body.containsKey("helpText")) {
            String help = optionalText(body, "helpText", 20000);
            sets.add("help_text = ?");
            args.add(help);
            changed.add("helpText");
        }
        if (changed.isEmpty()) {
            throw validation("No supported settings field was supplied.");
        }

        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        args.add(orgId);
        args.add(current.version());
        int updated = jdbc.update(
                "UPDATE organization SET " + String.join(", ", sets) + " WHERE id = ? AND version = ?", args.toArray());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                AuditEvent.ActorType.USER,
                "SETTINGS_UPDATED",
                "organization",
                actor.orgId(),
                null,
                null,
                traceId(),
                Map.of("fields", changed)));
        return load(orgId);
    }

    private SettingsView load(UUID orgId) {
        List<SettingsView> rows = jdbc.query(
                "SELECT name, logo_attachment_id, timezone, currency, retention_months, round_robin_scope, "
                        + "lost_requires_reason, support_contact, help_text, version FROM organization WHERE id = ?",
                (rs, rowNum) -> new SettingsView(
                        rs.getString("name"),
                        rs.getObject("logo_attachment_id", UUID.class),
                        rs.getString("timezone"),
                        rs.getString("currency"),
                        rs.getInt("retention_months"),
                        rs.getString("round_robin_scope"),
                        rs.getBoolean("lost_requires_reason"),
                        rs.getString("support_contact"),
                        rs.getString("help_text"),
                        rs.getInt("version")),
                orgId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Organisation not found.");
        }
        return rows.get(0);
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
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin can manage settings.");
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

    private static int requiredInt(Map<String, Object> body, String key, int min, int max) {
        Object raw = body.get(key);
        if (raw instanceof Boolean || !(raw instanceof Number number)) {
            throw validation(key + " must be a whole number.");
        }
        double asDouble = number.doubleValue();
        if (asDouble != Math.rint(asDouble)) {
            throw validation(key + " must be a whole number.");
        }
        int value = number.intValue();
        if (value < min || value > max) {
            throw validation(key + " must be between " + min + " and " + max + ".");
        }
        return value;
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

    private static String traceId() {
        String traceId = MDC.get("traceId");
        return traceId == null || traceId.isBlank() ? "no-trace" : traceId;
    }
}
