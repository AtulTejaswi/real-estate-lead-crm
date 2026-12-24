package com.example.crm.lead;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/leads")
public class LeadController {

    private final LeadService leadService;
    private final JwtService jwtService;

    public LeadController(LeadService leadService, JwtService jwtService) {
        this.leadService = leadService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public List<LeadService.LeadView> list(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decode(authHeader);
        return leadService.listLeads(jwtService.getOrgId(jwt), jwtService.getUserId(jwt));
    }

    @PostMapping
    public ResponseEntity<LeadService.LeadView> create(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        String name = body == null ? null : (String) body.get("name");
        LeadService.LeadView view = leadService.createLead(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), name);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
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
}
