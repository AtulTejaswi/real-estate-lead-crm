package com.example.crm.task;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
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
@RequestMapping("/api/v1/follow-ups")
public class FollowUpController {

    private final FollowUpService followUpService;
    private final JwtService jwtService;

    public FollowUpController(FollowUpService followUpService, JwtService jwtService) {
        this.followUpService = followUpService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public FollowUpService.FollowUpPage list(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String view,
            @RequestParam(required = false) UUID leadId,
            @RequestParam(required = false) UUID assigneeId,
            @RequestParam(required = false) String status) {
        Jwt jwt = decode(authHeader);
        return followUpService.list(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), page, size, view, leadId, assigneeId, status);
    }

    @PostMapping
    public ResponseEntity<FollowUpService.FollowUpView> create(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @RequestBody(required = false) Map<String, Object> body) {
        requireIdempotencyKey(idempotencyKey);
        Jwt jwt = decode(authHeader);
        FollowUpService.FollowUpView view =
                followUpService.create(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), body, idempotencyKey);
        return ResponseEntity.status(HttpStatus.CREATED)
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @GetMapping("/{id}")
    public ResponseEntity<FollowUpService.FollowUpView> get(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        FollowUpService.FollowUpView view =
                followUpService.get(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PatchMapping("/{id}")
    public ResponseEntity<FollowUpService.FollowUpView> update(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        FollowUpService.FollowUpView view =
                followUpService.update(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/{id}/reschedule")
    public FollowUpService.FollowUpView reschedule(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return followUpService.reschedule(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
    }

    @PostMapping("/{id}/complete")
    public FollowUpService.CompleteResponse complete(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return followUpService.complete(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
    }

    @PostMapping("/{id}/cancel")
    public FollowUpService.FollowUpView cancel(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return followUpService.cancel(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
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
