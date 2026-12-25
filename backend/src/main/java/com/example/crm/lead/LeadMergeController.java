package com.example.crm.lead;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** LEAD-13: merge a confirmed duplicate into a survivor (Admin or Manager). */
@RestController
@RequestMapping("/api/v1/leads")
public class LeadMergeController {

    private final LeadMergeService leadMergeService;
    private final JwtService jwtService;

    public LeadMergeController(LeadMergeService leadMergeService, JwtService jwtService) {
        this.leadMergeService = leadMergeService;
        this.jwtService = jwtService;
    }

    @PostMapping("/{id}/merge")
    public ResponseEntity<LeadService.LeadResponse> merge(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        LeadService.LeadResponse view =
                leadMergeService.merge(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, idempotencyKey, body);
        return ResponseEntity.ok().body(view);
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
}
