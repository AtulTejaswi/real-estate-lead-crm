package com.example.crm.identity;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseCookie;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RestController;
import tools.jackson.databind.ObjectMapper;

@RestController
public class AuthController {

    private static final String REFRESH_COOKIE = "refresh_token";
    private static final String CSRF_COOKIE = "csrf_token";
    private static final String CSRF_HEADER = "X-CSRF-Token";
    private static final String AUTH_COOKIE_PATH = "/api/v1/auth";

    private final AuthService authService;
    private final JwtService jwtService;
    private final UserAdminService userAdminService;
    private final MfaService mfaService;
    private final ObjectMapper objectMapper;
    private final long accessTtlMinutes;
    private final boolean cookieSecure;
    private final Duration refreshCookieMaxAge;

    public AuthController(
            AuthService authService,
            JwtService jwtService,
            UserAdminService userAdminService,
            MfaService mfaService,
            ObjectMapper objectMapper,
            @Value("${crm.auth.access-token-ttl-minutes:10}") long accessTtlMinutes,
            @Value("${crm.auth.cookie-secure:true}") boolean cookieSecure) {
            @Value("${crm.auth.refresh-token-ttl-web-days:14}") long webRefreshTtlDays) {
        this.authService = authService;
        this.jwtService = jwtService;
        this.userAdminService = userAdminService;
        this.mfaService = mfaService;
        this.objectMapper = objectMapper;
        this.accessTtlMinutes = accessTtlMinutes;
        this.cookieSecure = cookieSecure;
        this.refreshCookieMaxAge = Duration.ofDays(webRefreshTtlDays);
    }

    @PostMapping("/api/v1/auth/login")
    public ResponseEntity<String> login(
            @RequestBody(required = false) LoginRequest request,
            @RequestHeader(value = "X-Client-Type", defaultValue = "mobile") String clientType,
            HttpServletRequest httpRequest,
            HttpServletResponse response) {
        if (request == null || isBlank(request.email()) || request.password() == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "email and password are required.");
        }
        AuthService.LoginResult result = authService.login(
                request.organizationSlug(),
                request.email(),
                request.password(),
                clientType,
                httpRequest.getRemoteAddr());
        return loginResultResponse(result, clientType, response);
    }

    @PostMapping("/api/v1/auth/workspace")
    public ResponseEntity<String> chooseWorkspace(
            @RequestBody(required = false) WorkspaceLoginRequest request,
            @RequestHeader(value = "X-Client-Type", defaultValue = "mobile") String clientType,
            HttpServletResponse response) {
        if (request == null || isBlank(request.workspaceToken()) || isBlank(request.organizationSlug())) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "workspaceToken and organizationSlug are required.");
        }
        AuthService.LoginResult result =
                authService.chooseWorkspace(request.workspaceToken(), request.organizationSlug(), clientType);
        return loginResultResponse(result, clientType, response);
    }

    private ResponseEntity<String> loginResultResponse(
            AuthService.LoginResult result, String clientType, HttpServletResponse response) {
        if (result == null) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", "Invalid credentials.");
        }
        if (result instanceof AuthService.LoginResult.MfaRequired mfa) {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("mfaRequired", true);
            body.put("mfaToken", mfa.mfaToken());
            body.put("expiresAt", mfa.expiresAt().toString());
            return json(HttpStatus.OK, body);
        }
        if (result instanceof AuthService.LoginResult.WorkspaceChoice choice) {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("workspaceSelectionRequired", true);
            body.put("workspaceToken", choice.workspaceToken());
            body.put("expiresAt", choice.expiresAt().toString());
            body.put("workspaces", choice.workspaces());
            return json(HttpStatus.OK, body);
        }
        return tokenResponse((AuthService.LoginResult.TokenIssued) result, "web".equals(clientType), response);
    }

    @PostMapping("/api/v1/auth/mfa/verify")
    public ResponseEntity<String> verifyMfa(
            @RequestBody(required = false) MfaVerifyRequest request,
            @RequestHeader(value = "X-Client-Type", defaultValue = "mobile") String clientType,
            HttpServletResponse response) {
        if (request == null || isBlank(request.mfaToken())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "mfaToken is required.");
        }
        AuthService.LoginResult.TokenIssued token =
                authService.verifyMfa(request.mfaToken(), request.code(), request.recoveryCode(), clientType);
        return tokenResponse(token, "web".equals(clientType), response);
    }

    @PostMapping("/api/v1/me/mfa")
    public ResponseEntity<String> enrolMfa(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) MfaEnrollRequest request) {
        if (request == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Request body is required.");
        }
        Jwt jwt = decodeAccessToken(authHeader);
        MfaService.EnrollResult result = mfaService.enrol(
                jwtService.getOrgId(jwt),
                jwtService.getUserId(jwt),
                request.action(),
                request.currentPassword(),
                request.code());
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("status", result.status());
        if (result.otpAuthUri() != null) {
            body.put("otpAuthUri", result.otpAuthUri());
        }
        if (result.secret() != null) {
            body.put("secret", result.secret());
        }
        if (result.recoveryCodes() != null) {
            body.put("recoveryCodes", result.recoveryCodes());
        }
        return json(HttpStatus.OK, body);
    }

    @PostMapping("/api/v1/auth/refresh")
    public ResponseEntity<String> refresh(
            @RequestBody(required = false) RefreshRequest request,
            @RequestHeader(value = "X-Client-Type", defaultValue = "mobile") String clientType,
            @RequestHeader(value = CSRF_HEADER, required = false) String csrfHeader,
            HttpServletRequest httpRequest,
            HttpServletResponse response) {
        ResolvedRefreshToken resolved = resolveRefreshToken(clientType, request, httpRequest, csrfHeader);
        if (resolved == null) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "No refresh token.");
        }

        boolean web = "web".equals(clientType) || resolved.cookieBased();
        AuthService.LoginResult.TokenIssued token =
                authService.refreshToken(resolved.value(), web ? "web" : clientType);
        if (token == null) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Invalid refresh token.");
        }
        return tokenResponse(token, web, response);
    }

    @PostMapping("/api/v1/auth/logout")
    public ResponseEntity<Void> logout(
            @RequestBody(required = false) RefreshRequest request,
            @RequestHeader(value = "X-Client-Type", defaultValue = "mobile") String clientType,
            @RequestHeader(value = CSRF_HEADER, required = false) String csrfHeader,
            HttpServletRequest httpRequest,
            HttpServletResponse response) {
        ResolvedRefreshToken resolved = resolveRefreshToken(clientType, request, httpRequest, csrfHeader);
        if (resolved != null) {
            authService.logout(resolved.value());
        }

        clearWebCookies("web".equals(clientType) || (resolved != null && resolved.cookieBased()), response);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/api/v1/auth/logout-all")
    public ResponseEntity<Void> logoutAll(
            @RequestBody(required = false) RefreshRequest request,
            @RequestHeader(value = "X-Client-Type", defaultValue = "mobile") String clientType,
            @RequestHeader(value = CSRF_HEADER, required = false) String csrfHeader,
            HttpServletRequest httpRequest,
            HttpServletResponse response) {
        ResolvedRefreshToken resolved = resolveRefreshToken(clientType, request, httpRequest, csrfHeader);
        if (resolved != null) {
            authService.logoutAll(resolved.value());
        }

        clearWebCookies("web".equals(clientType) || (resolved != null && resolved.cookieBased()), response);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/api/v1/auth/password/forgot")
    public ResponseEntity<Void> forgotPassword(@RequestBody(required = false) ForgotPasswordRequest request) {
        if (request == null || isBlank(request.email())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "email is required.");
        }
        // Always the same response for known and unknown accounts.
        authService.forgotPassword(request.organizationSlug(), request.email());
        return ResponseEntity.status(HttpStatus.ACCEPTED).build();
    }

    @PostMapping("/api/v1/auth/password/reset")
    public ResponseEntity<Void> resetPassword(@RequestBody(required = false) ResetPasswordRequest request) {
        if (request == null || isBlank(request.token()) || request.newPassword() == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "token and newPassword are required.");
        }
        return switch (authService.resetPassword(request.token(), request.newPassword())) {
            case OK -> ResponseEntity.noContent().build();
            case WEAK_PASSWORD ->
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "WEAK_PASSWORD",
                        "Password does not meet the password policy.");
            case INVALID_TOKEN ->
                throw new ApiException(
                        HttpStatus.BAD_REQUEST, "INVALID_TOKEN", "This link is no longer valid. Request a new one.");
        };
    }

    @PostMapping("/api/v1/auth/invitations/accept")
    public ResponseEntity<String> acceptInvitation(
            @RequestBody(required = false) AcceptInvitationRequest request,
            @RequestHeader(value = "X-Client-Type", defaultValue = "mobile") String clientType,
            HttpServletResponse response) {
        if (request == null || isBlank(request.token()) || request.newPassword() == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "token and newPassword are required.");
        }
        UserAdminService.AcceptOutcome outcome =
                userAdminService.acceptInvitationOutcome(request.token(), request.newPassword());
        if (outcome.result() == UserAdminService.AcceptResult.WEAK_PASSWORD) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "WEAK_PASSWORD", "Password does not meet the password policy.");
        }
        if (outcome.result() != UserAdminService.AcceptResult.OK) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "INVALID_TOKEN", "This link is no longer valid. Request a new one.");
        }
        AuthService.LoginResult session =
                authService.startSessionForUser(outcome.orgId(), outcome.userId(), clientType);
        return loginResultResponse(session, clientType, response);
    }

    @GetMapping("/api/v1/me")
    public ResponseEntity<String> me(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decodeAccessToken(authHeader);
        return json(HttpStatus.OK, authService.meView(jwtService.getUserId(jwt), jwtService.getOrgId(jwt)));
    }

    @PatchMapping("/api/v1/me")
    public ResponseEntity<String> updateMe(
            @RequestHeader("Authorization") String authHeader, @RequestBody(required = false) UpdateMeRequest request) {
        if (request == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Request body is required.");
        }
        Jwt jwt = decodeAccessToken(authHeader);
        return json(
                HttpStatus.OK,
                authService.updateMe(
                        jwtService.getUserId(jwt), jwtService.getOrgId(jwt), request.name(), request.phone()));
    }

    @PostMapping("/api/v1/me/deletion-request")
    public ResponseEntity<Void> requestAccountDeletion(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) AccountDeletionRequest request) {
        Jwt jwt = decodeAccessToken(authHeader);
        authService.requestAccountDeletion(
                jwtService.getUserId(jwt), jwtService.getOrgId(jwt), request == null ? null : request.reason());
        return ResponseEntity.accepted().build();
    }

    @GetMapping("/api/v1/me/sessions")
    public ResponseEntity<String> listMySessions(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decodeAccessToken(authHeader);
        return json(
                HttpStatus.OK,
                authService.listMySessions(
                        jwtService.getUserId(jwt), jwtService.getOrgId(jwt), jwtService.getSessionId(jwt)));
    }

    @DeleteMapping("/api/v1/me/sessions/{id}")
    public ResponseEntity<Void> revokeMySession(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decodeAccessToken(authHeader);
        authService.revokeMySession(id, jwtService.getUserId(jwt), jwtService.getOrgId(jwt));
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/api/v1/me/password")
    public ResponseEntity<Void> changePassword(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) ChangePasswordRequest request) {
        if (request == null || request.currentPassword() == null || request.newPassword() == null) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "currentPassword and newPassword are required.");
        }
        Jwt jwt = decodeAccessToken(authHeader);
        UUID userId = jwtService.getUserId(jwt);
        UUID orgId = jwtService.getOrgId(jwt);
        UUID sessionId = jwtService.getSessionId(jwt);

        return switch (authService.changePassword(
                userId, orgId, sessionId, request.currentPassword(), request.newPassword())) {
            case OK -> ResponseEntity.noContent().build();
            case INVALID_CURRENT_PASSWORD ->
                throw new ApiException(
                        HttpStatus.BAD_REQUEST, "INVALID_CURRENT_PASSWORD", "Current password is incorrect.");
            case WEAK_PASSWORD ->
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "WEAK_PASSWORD", "Password does not meet the policy.");
        };
    }

    @PostMapping("/api/v1/users/{id}/reset-link")
    public ResponseEntity<ResetLinkResponse> createResetLink(
            @PathVariable("id") UUID id, @RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decodeAccessToken(authHeader);
        UUID adminUserId = jwtService.getUserId(jwt);
        UUID adminOrgId = jwtService.getOrgId(jwt);

        AuthService.ResetLink link = authService.adminResetLink(adminUserId, adminOrgId, id);
        return ResponseEntity.ok(new ResetLinkResponse(link.expiresAt().toString(), link.resetLink()));
    }

    private ResponseEntity<String> tokenResponse(
            AuthService.LoginResult.TokenIssued token, boolean web, HttpServletResponse response) {
        if (web) {
            setWebCookies(response, token.refreshToken());
        }
        response.setHeader("X-CSRF-Token", jwtService.generateCsrfToken(token.refreshToken()));
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("mfaRequired", false);
        body.put("accessToken", token.accessToken());
        body.put("tokenType", "Bearer");
        body.put("expiresIn", accessTtlMinutes * 60);
        if (!web) {
            body.put("refreshToken", token.refreshToken());
        }
        body.put("user", authService.meView(token.userId(), token.orgId()));
        return json(HttpStatus.OK, body);
    }

    private Jwt decodeAccessToken(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        try {
            return jwtService.decodeToken(authHeader.substring("Bearer ".length()));
        } catch (Exception e) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
    }

    private record ResolvedRefreshToken(String value, boolean cookieBased) {}

    private ResolvedRefreshToken resolveRefreshToken(
            String clientType, RefreshRequest request, HttpServletRequest httpRequest, String csrfHeader) {
        if (request != null && request.refreshToken() != null) {
            if ("web".equals(clientType)) {
                requireCsrfToken(request.refreshToken(), csrfHeader);
            }
            return new ResolvedRefreshToken(request.refreshToken(), false);
        }
        String cookieToken = null;
        Cookie[] cookies = httpRequest.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if (REFRESH_COOKIE.equals(c.getName())) {
                    cookieToken = c.getValue();
                }
            }
        }
        if (cookieToken == null) {
            return null;
        }
        // Cookie use needs the header even if X-Client-Type is left at its mobile default.
        requireCsrfToken(cookieToken, csrfHeader);
        return new ResolvedRefreshToken(cookieToken, true);
    }

    private void requireCsrfToken(String refreshToken, String csrfHeader) {
        String expected = jwtService.generateCsrfToken(refreshToken);
        if (csrfHeader == null
                || !MessageDigest.isEqual(
                        expected.getBytes(StandardCharsets.UTF_8), csrfHeader.getBytes(StandardCharsets.UTF_8))) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "CSRF_INVALID", "CSRF token is missing or invalid.");
        }
    }

    private void setWebCookies(HttpServletResponse response, String refreshToken) {
        addCookie(
                response,
                ResponseCookie.from(REFRESH_COOKIE, refreshToken)
                        .httpOnly(true)
                        .secure(cookieSecure)
                        .sameSite("Strict")
                        .path(AUTH_COOKIE_PATH)
                        .maxAge(refreshCookieMaxAge)
                        .build());
        addCookie(
                response,
                ResponseCookie.from(CSRF_COOKIE, jwtService.generateCsrfToken(refreshToken))
                        .httpOnly(false)
                        .secure(cookieSecure)
                        .sameSite("Strict")
                        .path("/")
                        .maxAge(refreshCookieMaxAge)
                        .build());
    }

    private void clearWebCookies(boolean web, HttpServletResponse response) {
        if (!web) {
            return;
        }
        addCookie(
                response,
                ResponseCookie.from(REFRESH_COOKIE, "")
                        .httpOnly(true)
                        .secure(cookieSecure)
                        .sameSite("Strict")
                        .path(AUTH_COOKIE_PATH)
                        .maxAge(Duration.ZERO)
                        .build());
        addCookie(
                response,
                ResponseCookie.from(CSRF_COOKIE, "")
                        .httpOnly(false)
                        .secure(cookieSecure)
                        .sameSite("Strict")
                        .path("/")
                        .maxAge(Duration.ZERO)
                        .build());
    }

    private static void addCookie(HttpServletResponse response, ResponseCookie cookie) {
        response.addHeader(HttpHeaders.SET_COOKIE, cookie.toString());
    }

    private ResponseEntity<String> json(HttpStatus status, Object body) {
        try {
            return ResponseEntity.status(status)
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(objectMapper.writeValueAsString(body));
        } catch (Exception e) {
            throw new IllegalStateException("Cannot serialize response.", e);
        }
    }

    private static boolean isBlank(String value) {
        return value == null || value.isBlank();
    }

    public record LoginRequest(String organizationSlug, String email, String password) {}

    public record WorkspaceLoginRequest(String workspaceToken, String organizationSlug) {}

    public record MfaVerifyRequest(String mfaToken, String code, String recoveryCode) {}

    public record MfaEnrollRequest(String action, String currentPassword, String code) {}

    public record RefreshRequest(String refreshToken) {}

    public record ForgotPasswordRequest(String organizationSlug, String email) {}

    public record ResetPasswordRequest(String token, String newPassword) {}

    public record AcceptInvitationRequest(String token, String newPassword) {}

    public record ChangePasswordRequest(String currentPassword, String newPassword) {}

    public record UpdateMeRequest(String name, String phone) {}

    public record AccountDeletionRequest(String reason) {}

    public record ResetLinkResponse(String expiresAt, String resetLink) {}
}
