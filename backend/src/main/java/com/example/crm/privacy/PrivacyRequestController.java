package com.example.crm.privacy;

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

/** Phase 9: privacy request handling (SET-05). Admin only. */
@RestController
@RequestMapping("/api/v1/privacy-requests")
public class PrivacyRequestController {

    private final PrivacyRequestService privacyRequestService;
    private final JwtService jwtService;

    public PrivacyRequestController(PrivacyRequestService privacyRequestService, JwtService jwtService) {
        this.privacyRequestService = privacyRequestService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public PrivacyRequestService.PrivacyRequestPage list(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String type) {
        Jwt jwt = decode(authHeader);
        return privacyRequestService.list(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), page, size, status, type);
    }

    @PostMapping
    public ResponseEntity<PrivacyRequestService.PrivacyRequestView> create(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        PrivacyRequestService.PrivacyRequestView view =
                privacyRequestService.create(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), body);
        return ResponseEntity.status(HttpStatus.CREATED)
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @GetMapping("/{id}")
    public ResponseEntity<PrivacyRequestService.PrivacyRequestView> get(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        PrivacyRequestService.PrivacyRequestView view =
                privacyRequestService.get(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PatchMapping("/{id}")
    public ResponseEntity<PrivacyRequestService.PrivacyRequestView> update(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        PrivacyRequestService.PrivacyRequestView view =
                privacyRequestService.update(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    private Jwt decode(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
        try {
            return jwtService.decodeToken(authHeader.substring("Bearer ".length()));
        } catch (Exception e) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
    }

    private static String etag(int version) {
        return "\"" + version + "\"";
    }
}
