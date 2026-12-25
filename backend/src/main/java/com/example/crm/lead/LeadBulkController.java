package com.example.crm.lead;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** LEAD-08: bulk assign, stage change and tag changes. */
@RestController
@RequestMapping("/api/v1/leads")
public class LeadBulkController {

    private final LeadBulkService leadBulkService;
    private final JwtService jwtService;

    public LeadBulkController(LeadBulkService leadBulkService, JwtService jwtService) {
        this.leadBulkService = leadBulkService;
        this.jwtService = jwtService;
    }

    @PostMapping("/bulk")
    public LeadBulkService.BulkResponse bulk(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return leadBulkService.bulk(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), idempotencyKey, body);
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
