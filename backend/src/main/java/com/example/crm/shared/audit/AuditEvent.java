package com.example.crm.shared.audit;

import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

/**
 * One append-only audit row. The shared kernel owns this contract so modules can write audit
 * events without depending on the audit module. Details must not contain passwords, tokens or
 * contact details (plan section 5, 8.1).
 */
public record AuditEvent(
        UUID organizationId,
        UUID actorUserId,
        ActorType actorType,
        String action,
        String entityType,
        UUID entityId,
        String ip,
        String userAgent,
        String traceId,
        Map<String, Object> details) {

    public enum ActorType {
        USER,
        PLATFORM,
        SYSTEM
    }

    public AuditEvent {
        Objects.requireNonNull(actorType, "actorType");
        action = requireText(action, "action", 100);
        entityType = optionalText(entityType, "entityType", 50);
        traceId = requireText(traceId, "traceId", 64);
        ip = optionalText(ip, "ip", 64);
        userAgent = optionalText(userAgent, "userAgent", 500);
        if (actorType == ActorType.USER) {
            Objects.requireNonNull(actorUserId, "actorUserId is required for USER events");
            Objects.requireNonNull(organizationId, "organizationId is required for USER events");
        }
        details = details == null ? Map.of() : Collections.unmodifiableMap(new LinkedHashMap<>(details));
    }

    private static String requireText(String value, String field, int maxLength) {
        Objects.requireNonNull(value, field + " is required");
        String text = value.strip();
        if (text.isEmpty() || text.codePointCount(0, text.length()) > maxLength) {
            throw new IllegalArgumentException(field + " must be 1 to " + maxLength + " characters");
        }
        return value;
    }

    private static String optionalText(String value, String field, int maxLength) {
        if (value != null && value.codePointCount(0, value.length()) > maxLength) {
            throw new IllegalArgumentException(field + " must be at most " + maxLength + " characters");
        }
        return value;
    }
}
