package com.example.crm.identity;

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
@RequestMapping("/api/v1/users")
public class UserController {

    private final UserAdminService userAdminService;
    private final JwtService jwtService;

    public UserController(UserAdminService userAdminService, JwtService jwtService) {
        this.userAdminService = userAdminService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public UserAdminService.UserPage list(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) UUID teamId,
            @RequestParam(required = false) String role,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String q) {
        return userAdminService.listUsers(actor(authHeader), page, size, teamId, role, status, q);
    }

    @PostMapping
    public ResponseEntity<UserAdminService.UserView> invite(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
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
        String email = stringField(body, "email", true);
        String name = stringField(body, "name", true);
        String role = stringField(body, "role", true);
        UUID teamId = uuidField(body, "teamId");
        UserAdminService.UserView view = userAdminService.inviteUser(actor(authHeader), email, name, role, teamId);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @GetMapping("/{id}")
    public ResponseEntity<UserAdminService.UserView> get(
            @RequestHeader(value = "Authorization", required = false) String authHeader, @PathVariable("id") UUID id) {
        UserAdminService.UserView view = userAdminService.getUser(actor(authHeader), id);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PatchMapping("/{id}")
    public ResponseEntity<UserAdminService.UserView> update(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        boolean hasName = body.containsKey("name");
        String name = hasName ? stringField(body, "name", false) : null;
        boolean hasRole = body.containsKey("role");
        String role = hasRole ? stringField(body, "role", false) : null;
        boolean hasTeamId = body.containsKey("teamId");
        UUID teamId = hasTeamId ? uuidField(body, "teamId") : null;
        UserAdminService.UserView view = userAdminService.updateUser(
                actor(authHeader), id, ifMatch, hasName, name, hasRole, role, hasTeamId, teamId);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/{id}/activate")
    public ResponseEntity<UserAdminService.UserView> activate(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id) {
        UserAdminService.UserView view = userAdminService.activateUser(actor(authHeader), id, ifMatch);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    @PostMapping("/{id}/deactivate")
    public ResponseEntity<UserAdminService.UserView> deactivate(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @RequestHeader(value = "If-Match", required = false) String ifMatch,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        if (body == null || !body.containsKey("reassignToUserId")) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "VALIDATION_FAILED",
                    "reassignToUserId is required (use null when there is no open work).");
        }
        UUID reassignToUserId = uuidField(body, "reassignToUserId");
        UserAdminService.UserView view =
                userAdminService.deactivateUser(actor(authHeader), id, ifMatch, reassignToUserId);
        return ResponseEntity.ok()
                .header(HttpHeaders.ETAG, etag(view.version()))
                .body(view);
    }

    private UserAdminService.Actor actor(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        try {
            Jwt jwt = jwtService.decodeToken(authHeader.substring("Bearer ".length()));
            return userAdminService.requireActor(jwtService.getUserId(jwt), jwtService.getOrgId(jwt));
        } catch (ApiException e) {
            throw e;
        } catch (Exception e) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
    }

    private static String stringField(Map<String, Object> body, String key, boolean required) {
        Object value = body.get(key);
        if (value == null) {
            if (required) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
            }
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " cannot be null.");
        }
        if (!(value instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a string.");
        }
        return text;
    }

    private static UUID uuidField(Map<String, Object> body, String key) {
        Object value = body.get(key);
        if (value == null) {
            return null;
        }
        if (!(value instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
        }
        try {
            return UUID.fromString(text);
        } catch (IllegalArgumentException e) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
        }
    }

    private static String etag(int version) {
        return "\"" + version + "\"";
    }
}
