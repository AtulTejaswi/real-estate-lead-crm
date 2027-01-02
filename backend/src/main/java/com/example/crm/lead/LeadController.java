package com.example.crm.lead;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/leads")
public class LeadController {

    private final LeadService leadService;
    private final LeadJourneyService leadJourneyService;
    private final JwtService jwtService;

    public LeadController(LeadService leadService, LeadJourneyService leadJourneyService, JwtService jwtService) {
        this.leadService = leadService;
        this.leadJourneyService = leadJourneyService;
        this.jwtService = jwtService;
    }

    @GetMapping("/{id}/journey")
    public LeadJourneyService.Journey journey(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        return leadJourneyService.journey(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
    }

    @GetMapping
    public LeadService.LeadPage list(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) UUID stageId,
            @RequestParam(required = false) String stageCategory,
            @RequestParam(required = false) UUID sourceId,
            @RequestParam(required = false) String location,
            @RequestParam(required = false) UUID assignedUserId,
            @RequestParam(required = false) Boolean unassigned,
            @RequestParam(required = false) String priority,
            @RequestParam(required = false) UUID tagId,
            @RequestParam(required = false) Instant createdFrom,
            @RequestParam(required = false) Instant createdTo,
            @RequestParam(required = false) Boolean hasNextFollowUp,
            @RequestParam(required = false) Integer untouchedDays,
            @RequestParam(required = false) Boolean archived) {
        Jwt jwt = decode(authHeader);
        UUID orgId = jwtService.getOrgId(jwt);
        UUID userId = jwtService.getUserId(jwt);
        return leadService.listLeads(
                orgId,
                userId,
                page,
                size,
                sort,
                q,
                stageId,
                stageCategory,
                sourceId,
                location,
                assignedUserId,
                unassigned,
                priority,
                tagId,
                createdFrom,
                createdTo,
                hasNextFollowUp,
                untouchedDays,
                archived);
    }

    @PostMapping
    public ResponseEntity<LeadService.LeadResponse> create(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @RequestBody(required = false) Map<String, Object> body) {
        if (idempotencyKey == null
                || idempotencyKey.isBlank()
                || idempotencyKey.length() < 16
                || idempotencyKey.length() > 80) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Idempotency-Key is required.");
        }
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        Jwt jwt = decode(authHeader);
        LeadService.LeadResponse view =
                leadService.createLead(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), body, idempotencyKey);
        return ResponseEntity.status(HttpStatus.CREATED)
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/duplicate-check")
    public LeadService.DuplicateCheckResponse duplicateCheck(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        String phone = body == null ? null : (String) body.get("phone");
        String email = body == null ? null : (String) body.get("email");
        UUID exclude = null;
        if (body != null && body.get("excludeLeadId") instanceof String s) {
            try {
                exclude = UUID.fromString(s);
            } catch (IllegalArgumentException ignored) {
                // ignore malformed excludeLeadId
            }
        }
        return leadService.duplicateCheck(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), phone, email, exclude);
    }

    @GetMapping("/{id}")
    public ResponseEntity<LeadService.LeadResponse> get(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        LeadService.LeadResponse view = leadService.getLead(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PatchMapping("/{id}")
    public ResponseEntity<LeadService.LeadResponse> update(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        LeadService.LeadResponse view =
                leadService.updateLead(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/{id}/archive")
    public ResponseEntity<LeadService.LeadResponse> archive(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        LeadService.LeadResponse view =
                leadService.archiveLead(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/{id}/restore")
    public ResponseEntity<LeadService.LeadResponse> restore(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        LeadService.LeadResponse view =
                leadService.restoreLead(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        leadService.deleteLead(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{id}/assign")
    public ResponseEntity<LeadService.LeadResponse> assign(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        UUID assigneeId = null;
        if (body != null) {
            Object raw = body.get("assigneeId");
            if (raw instanceof String s) {
                try {
                    assigneeId = UUID.fromString(s);
                } catch (IllegalArgumentException e) {
                    throw new ApiException(
                            HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assigneeId must be a UUID.");
                }
            } else if (raw != null) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assigneeId must be a UUID or null.");
            }
        }
        String reason = null;
        if (body != null && body.get("reason") instanceof String r) {
            reason = r.strip();
        }
        LeadService.LeadResponse view = leadService.assignLead(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, assigneeId, reason);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/{id}/stage")
    public ResponseEntity<LeadService.LeadResponse> changeStage(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        LeadService.LeadResponse view =
                leadService.changeStage(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/{id}/notes")
    public ResponseEntity<LeadService.ActivityResponse> addNote(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        LeadService.ActivityResponse view =
                leadService.addNote(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, body);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PostMapping("/{id}/contacts")
    public ResponseEntity<LeadService.ActivityResponse> logContact(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        LeadService.ActivityResponse view =
                leadService.logContact(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, body);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PutMapping("/{id}/properties")
    public ResponseEntity<LeadService.LeadResponse> setInterestedProperties(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        LeadService.LeadResponse view =
                leadService.setInterestedProperties(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, body);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @GetMapping("/{id}/activities")
    public LeadService.ActivityPage listActivities(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestParam(required = false) String cursor,
            @RequestParam(required = false) Integer limit) {
        Jwt jwt = decode(authHeader);
        return leadService.listActivities(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, cursor, limit);
    }

    private Jwt decode(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        try {
            return jwtService.decodeToken(authHeader.substring("Bearer ".length()));
        } catch (Exception e) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
    }

    private static String etag(int version) {
        return "\"" + version + "\"";
    }
}
