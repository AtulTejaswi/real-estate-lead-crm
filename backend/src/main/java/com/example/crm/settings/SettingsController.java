package com.example.crm.settings;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.util.Map;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** Phase 9: organisation settings (SET-01..SET-04). Admin only. */
@RestController
@RequestMapping("/api/v1/settings")
public class SettingsController {

    private final SettingsService settingsService;
    private final JwtService jwtService;

    public SettingsController(SettingsService settingsService, JwtService jwtService) {
        this.settingsService = settingsService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public ResponseEntity<SettingsService.SettingsView> get(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decode(authHeader);
        SettingsService.SettingsView view = settingsService.get(jwtService.getOrgId(jwt), jwtService.getUserId(jwt));
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PatchMapping
    public ResponseEntity<SettingsService.SettingsView> update(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        SettingsService.SettingsView view =
                settingsService.update(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ifMatch, body);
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
