package com.example.crm.property;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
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
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/properties")
public class PropertyController {

    private final PropertyService propertyService;
    private final JwtService jwtService;

    public PropertyController(PropertyService propertyService, JwtService jwtService) {
        this.propertyService = propertyService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public PropertyService.PropertyPage list(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) UUID propertyTypeId,
            @RequestParam(required = false) String status,
            @RequestParam(defaultValue = "false") boolean includeArchived) {
        Jwt jwt = decode(authHeader);
        return propertyService.list(
                jwtService.getOrgId(jwt),
                jwtService.getUserId(jwt),
                page,
                size,
                q,
                propertyTypeId,
                status,
                includeArchived);
    }

    @PostMapping
    public ResponseEntity<PropertyService.PropertyView> create(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        PropertyService.PropertyView view =
                propertyService.create(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), body);
        return ResponseEntity.status(HttpStatus.CREATED)
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @GetMapping("/{id}")
    public ResponseEntity<PropertyService.PropertyView> get(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        PropertyService.PropertyView view =
                propertyService.get(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PatchMapping("/{id}")
    public ResponseEntity<PropertyService.PropertyView> update(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        PropertyService.PropertyView view =
                propertyService.update(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch, body);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> archive(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        propertyService.archive(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, ifMatch);
        return ResponseEntity.noContent().build();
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
