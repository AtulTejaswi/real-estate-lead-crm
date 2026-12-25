package com.example.crm.visit;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/site-visits")
public class VisitController {

    private final VisitService visitService;
    private final JwtService jwtService;

    public VisitController(VisitService visitService, JwtService jwtService) {
        this.visitService = visitService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public VisitService.SiteVisitPage list(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) UUID leadId,
            @RequestParam(required = false) UUID propertyId,
            @RequestParam(required = false) UUID agentId,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) Instant from,
            @RequestParam(required = false) Instant to) {
        Jwt jwt = decode(authHeader);
        return visitService.list(
                jwtService.getOrgId(jwt),
                jwtService.getUserId(jwt),
                page,
                size,
                leadId,
                propertyId,
                agentId,
                status,
                from,
                to);
    }

    @PostMapping
    public ResponseEntity<VisitService.SiteVisitView> create(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @RequestBody(required = false) Map<String, Object> body) {
        requireIdempotencyKey(idempotencyKey);
        Jwt jwt = decode(authHeader);
        VisitService.SiteVisitView view =
                visitService.create(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), body, idempotencyKey);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @GetMapping("/{id}")
    public ResponseEntity<VisitService.SiteVisitView> get(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        VisitService.SiteVisitView view = visitService.get(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PatchMapping("/{id}")
    public ResponseEntity<VisitService.SiteVisitView> update(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        VisitService.SiteVisitView view =
                visitService.update(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/{id}/outcome")
    public VisitService.SiteVisitView outcome(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return visitService.recordOutcome(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
    }

    private static void requireIdempotencyKey(String key) {
        if (key == null || key.isBlank() || key.length() < 16 || key.length() > 80) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Idempotency-Key is required.");
        }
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
