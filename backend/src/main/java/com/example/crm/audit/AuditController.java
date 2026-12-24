package com.example.crm.audit;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.format.DateTimeParseException;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class AuditController {

    private final AuditQueryService auditQueryService;
    private final JwtService jwtService;

    public AuditController(AuditQueryService auditQueryService, JwtService jwtService) {
        this.auditQueryService = auditQueryService;
        this.jwtService = jwtService;
    }

    @GetMapping("/api/v1/audit-events")
    public AuditQueryService.AuditEventPage list(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @RequestParam(required = false) String cursor,
            @RequestParam(defaultValue = "50") int limit,
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String actorUserId,
            @RequestParam(required = false) String entityType,
            @RequestParam(required = false) String from,
            @RequestParam(required = false) String to) {
        Jwt jwt = decodeAccessToken(authHeader);
        if (!"access".equals(jwtService.getTokenType(jwt))) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        UUID actorFilter = actorUserId == null || actorUserId.isBlank() ? null : parseUuid(actorUserId, "actorUserId");
        Instant fromInstant = parseInstant(from, "from");
        Instant toInstant = parseInstant(to, "to");
        return auditQueryService.list(
                jwtService.getUserId(jwt),
                jwtService.getOrgId(jwt),
                cursor,
                limit,
                action,
                actorFilter,
                entityType,
                fromInstant,
                toInstant);
    }

    private Jwt decodeAccessToken(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        try {
            return jwtService.decodeToken(authHeader.substring("Bearer ".length()));
        } catch (Exception e) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
    }

    private static UUID parseUuid(String value, String field) {
        try {
            return UUID.fromString(value.strip());
        } catch (IllegalArgumentException e) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", field + " must be a UUID.");
        }
    }

    private static Instant parseInstant(String value, String field) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return OffsetDateTime.parse(value.strip()).toInstant();
        } catch (DateTimeParseException e) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", field + " must be an ISO-8601 date-time.");
        }
    }
}
