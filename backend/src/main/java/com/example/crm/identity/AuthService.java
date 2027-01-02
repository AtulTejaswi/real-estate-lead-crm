package com.example.crm.identity;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.security.UserContextReloader;
import com.example.crm.shared.web.ApiException;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import org.slf4j.MDC;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService implements UserContextReloader {

    private final JdbcTemplate jdbc;
    private final PasswordHasher passwordHasher;
    private final JwtService jwtService;
    private final RefreshSessionRepository refreshSessionRepository;
    private final PasswordPolicy passwordPolicy;
    private final EmailSender emailSender;
    private final String webBaseUrl;
    private final long resetLinkTtlMinutes;
    private final long refreshIdleTimeoutMinutes;
    private final MfaService mfaService;
    private final AuthThrottleService authThrottleService;
    private final AuditEventWriter auditEventWriter;
    private final long webRefreshTtlDays;
    private final long mobileRefreshTtlDays;

    private final java.util.Map<String, Long> pendingMfaJtis = new java.util.concurrent.ConcurrentHashMap<>();
    private final java.util.Map<String, Long> consumedMfaJtis = new java.util.concurrent.ConcurrentHashMap<>();
    private final Map<String, WorkspaceChallenge> pendingWorkspaceChallenges = new ConcurrentHashMap<>();

    private final String dummyHash;

    private record WorkspaceTarget(UUID orgId, UUID userId) {}

    private record WorkspaceChallenge(Instant expiresAt, Map<String, WorkspaceTarget> targetsBySlug) {}

    public AuthService(
            JdbcTemplate jdbc,
            PasswordHasher passwordHasher,
            JwtService jwtService,
            RefreshSessionRepository refreshSessionRepository,
            PasswordPolicy passwordPolicy,
            EmailSender emailSender,
            MfaService mfaService,
            AuthThrottleService authThrottleService,
            AuditEventWriter auditEventWriter,
            @Value("${crm.auth.web-base-url:http://localhost:5173}") String webBaseUrl,
            @Value("${crm.auth.reset-link-ttl-minutes:60}") long resetLinkTtlMinutes,
            @Value("${crm.auth.refresh-idle-timeout-minutes:15}") long refreshIdleTimeoutMinutes) {
            @Value("${crm.auth.refresh-token-ttl-web-days:14}") long webRefreshTtlDays,
            @Value("${crm.auth.refresh-token-ttl-mobile-days:30}") long mobileRefreshTtlDays) {
        this.jdbc = jdbc;
        this.passwordHasher = passwordHasher;
        this.jwtService = jwtService;
        this.refreshSessionRepository = refreshSessionRepository;
        this.passwordPolicy = passwordPolicy;
        this.emailSender = emailSender;
        this.mfaService = mfaService;
        this.authThrottleService = authThrottleService;
        this.auditEventWriter = auditEventWriter;
        this.webBaseUrl = webBaseUrl;
        this.resetLinkTtlMinutes = resetLinkTtlMinutes;
        this.refreshIdleTimeoutMinutes = refreshIdleTimeoutMinutes;
        this.webRefreshTtlDays = webRefreshTtlDays;
        this.mobileRefreshTtlDays = mobileRefreshTtlDays;
        this.dummyHash = passwordHasher.hash("crm-login-dummy-" + UUID.randomUUID());
    }

    public sealed interface LoginResult
            permits LoginResult.MfaRequired, LoginResult.TokenIssued, LoginResult.WorkspaceChoice {
        record MfaRequired(String mfaToken, Instant expiresAt) implements LoginResult {}

        record TokenIssued(String accessToken, String refreshToken, UUID userId, UUID orgId) implements LoginResult {}

        record WorkspaceOption(String name, String slug) {}

        record WorkspaceChoice(String workspaceToken, Instant expiresAt, List<WorkspaceOption> workspaces)
                implements LoginResult {}
    }

    private record Candidate(UUID orgId, String orgName, String orgSlug, UserContext user) {}

    private long refreshTtlDays(String clientType) {
        return "web".equals(clientType) ? webRefreshTtlDays : mobileRefreshTtlDays;
    }

    @Transactional
    public LoginResult login(
            String organizationSlug, String email, String password, String clientType, String clientIp) {
        if (email == null || email.isBlank() || password == null) {
            return null;
        }
        boolean slugGiven = organizationSlug != null && !organizationSlug.isBlank();
        String accountKey = AuthThrottleService.accountKey(slugGiven ? organizationSlug : "*", email);
        String ipKey = AuthThrottleService.ipKey(clientIp);
        authThrottleService.checkNotLocked(accountKey, ipKey);

        List<Candidate> candidates = new ArrayList<>();
        List<UUID> orgIds;
        if (slugGiven) {
            orgIds = jdbc.query(
                    "SELECT id FROM organization WHERE lower(slug) = lower(?) AND status = 'ACTIVE'",
                    (rs, rowNum) -> rs.getObject("id", UUID.class),
                    organizationSlug);
        } else {
            orgIds = jdbc.query(
                    "SELECT id FROM organization WHERE status = 'ACTIVE' ORDER BY created_at",
                    (rs, rowNum) -> rs.getObject("id", UUID.class));
        }
        boolean passwordMatched = false;
        for (UUID orgId : orgIds) {
            setTenantContext(orgId);
            List<UserContext> users = loadUsersByEmail(orgId, email);
            for (UserContext user : users) {
                if (user.passwordHash == null) {
                    continue;
                }
                if (!passwordHasher.matches(password, user.passwordHash)) {
                    continue;
                }
                passwordMatched = true;
                if (!"ACTIVE".equals(user.status)) {
                    continue;
                }
                List<Map<String, Object>> orgs =
                        jdbc.queryForList("SELECT name, slug FROM organization WHERE id = ?", orgId);
                String orgName = orgs.isEmpty() ? "" : (String) orgs.get(0).get("name");
                String orgSlug = orgs.isEmpty() ? "" : (String) orgs.get(0).get("slug");
                candidates.add(new Candidate(orgId, orgName, orgSlug, user));
            }
        }
        if (!passwordMatched) {
            // Spend the same password hashing cost so unknown emails and wrong passwords look alike.
            passwordHasher.matches(password, dummyHash);
        }
        if (candidates.isEmpty()) {
            authThrottleService.recordFailure(accountKey, ipKey);
            return null;
        }
        authThrottleService.recordSuccess(accountKey);

        if (candidates.size() == 1 || slugGiven) {
            Candidate chosen = candidates.get(0);
            // The loop above can leave another workspace in the tenant setting.
            setTenantContext(chosen.orgId());
            auditWorkspaceResolved(chosen.orgId(), slugGiven ? "SLUG" : "EMAIL", candidates.size());
            return continueSignIn(chosen.user(), clientType);
        }

        Instant now = Instant.now();
        pendingWorkspaceChallenges.values().removeIf(challenge -> now.isAfter(challenge.expiresAt()));
        UUID challengeId = UUID.randomUUID();
        String workspaceToken = jwtService.generateWorkspaceChallengeToken(email.strip(), challengeId);
        Instant expiresAt = now.plus(5, ChronoUnit.MINUTES);
        Map<String, WorkspaceTarget> targetsBySlug = new LinkedHashMap<>();
        List<LoginResult.WorkspaceOption> options = new ArrayList<>();
        for (Candidate candidate : candidates) {
            options.add(new LoginResult.WorkspaceOption(candidate.orgName(), candidate.orgSlug()));
            targetsBySlug.put(
                    candidate.orgSlug().toLowerCase(Locale.ROOT),
                    new WorkspaceTarget(candidate.orgId(), candidate.user().id));
        }
        pendingWorkspaceChallenges.put(challengeId.toString(), new WorkspaceChallenge(expiresAt, targetsBySlug));
        return new LoginResult.WorkspaceChoice(workspaceToken, expiresAt, options);
    }

    /** Second step of sign-in: pick one workspace after the password was already validated. */
    @Transactional
    public LoginResult chooseWorkspace(String workspaceToken, String organizationSlug, String clientType) {
        if (workspaceToken == null
                || workspaceToken.isBlank()
                || organizationSlug == null
                || organizationSlug.isBlank()) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "workspaceToken and organizationSlug are required.");
        }
        org.springframework.security.oauth2.jwt.Jwt jwt;
        try {
            jwt = jwtService.decodeToken(workspaceToken);
        } catch (Exception e) {
            throw invalidWorkspaceChoice();
        }
        String jti = jwtService.getChallengeId(jwt);
        WorkspaceChallenge challenge = jti == null ? null : pendingWorkspaceChallenges.get(jti);
        if (!"workspace".equals(jwtService.getTokenType(jwt))
                || challenge == null
                || Instant.now().isAfter(challenge.expiresAt())) {
            throw invalidWorkspaceChoice();
        }
        String slug = organizationSlug.strip().toLowerCase(Locale.ROOT);
        WorkspaceTarget target = challenge.targetsBySlug().get(slug);
        if (target == null) {
            throw invalidWorkspaceChoice();
        }
        setTenantContext(target.orgId());
        List<UserContext> users = loadUsersWithRole(target.orgId(), target.userId());
        if (users.isEmpty() || !"ACTIVE".equals(users.get(0).status)) {
            throw invalidWorkspaceChoice();
        }
        pendingWorkspaceChallenges.remove(jti);
        auditWorkspaceResolved(
                target.orgId(), "CHOOSER", challenge.targetsBySlug().size());
        return continueSignIn(users.get(0), clientType);
    }

    private static ApiException invalidWorkspaceChoice() {
        return new ApiException(
                HttpStatus.UNAUTHORIZED, "WORKSPACE_CHOICE_INVALID", "Sign in again to choose a workspace.");
    }

    /** Starts a session for a user who has just proved ownership, e.g. by accepting an invitation. */
    @Transactional
    public LoginResult startSessionForUser(UUID orgId, UUID userId, String clientType) {
        setTenantContext(orgId);
        List<UserContext> users = loadUsersWithRole(orgId, userId);
        if (users.isEmpty() || !"ACTIVE".equals(users.get(0).status)) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "INVALID_TOKEN", "This link is no longer valid. Request a new one.");
        }
        return continueSignIn(users.get(0), clientType);
    }

    private List<UserContext> loadUsersByEmail(UUID orgId, String email) {
        return jdbc.query(
                "SELECT u.id, u.organization_id, u.email, u.password_hash, u.status, u.mfa_required,"
                        + " u.token_version, r.code AS role FROM user_account u"
                        + " LEFT JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id"
                        + " LEFT JOIN role r ON r.id = ur.role_id"
                        + " WHERE u.organization_id = ? AND lower(u.email) = lower(?)",
                (rs, rowNum) -> new UserContext(
                        rs.getObject("id", UUID.class),
                        rs.getObject("organization_id", UUID.class),
                        rs.getString("email"),
                        rs.getString("password_hash"),
                        rs.getString("status"),
                        rs.getBoolean("mfa_required"),
                        rs.getInt("token_version"),
                        rs.getString("role")),
                orgId,
                email);
    }

    private LoginResult continueSignIn(UserContext user, String clientType) {
        if (mfaService.hasActiveMfa(user.orgId, user.id)) {
            UUID challengeId = UUID.randomUUID();
            String mfaToken = jwtService.generateMfaChallengeToken(user.id, user.orgId, challengeId);
            Instant expiresAt = Instant.now().plus(5, ChronoUnit.MINUTES);
            pendingMfaJtis.put(challengeId.toString(), expiresAt.toEpochMilli());
            return new LoginResult.MfaRequired(mfaToken, expiresAt);
        }
        return createSessionAndToken(user, clientType);
    }

    private void auditWorkspaceResolved(UUID orgId, String mode, int matches) {
        String traceId = MDC.get("traceId");
        auditEventWriter.write(new AuditEvent(
                orgId,
                null,
                AuditEvent.ActorType.SYSTEM,
                "LOGIN_WORKSPACE_RESOLVED",
                "organization",
                orgId,
                null,
                null,
                traceId == null || traceId.isBlank() ? "no-trace" : traceId,
                Map.of("mode", mode, "workspacesMatched", String.valueOf(matches))));
    }

    @Transactional
    public LoginResult.TokenIssued verifyMfa(String mfaToken, String code, String recoveryCode, String clientType) {
        if (mfaToken == null || mfaToken.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "mfaToken is required.");
        }
        boolean hasCode = code != null && !code.isBlank();
        boolean hasRecovery = recoveryCode != null && !recoveryCode.isBlank();
        if (hasCode == hasRecovery) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Provide code or recoveryCode.");
        }
        org.springframework.security.oauth2.jwt.Jwt jwt;
        try {
            jwt = jwtService.decodeToken(mfaToken);
        } catch (Exception e) {
            throw new ApiException(
                    HttpStatus.UNAUTHORIZED, "INVALID_MFA_TOKEN", "MFA challenge is invalid or expired.");
        }
        if (!"mfa".equals(jwtService.getTokenType(jwt))) {
            throw new ApiException(
                    HttpStatus.UNAUTHORIZED, "INVALID_MFA_TOKEN", "MFA challenge is invalid or expired.");
        }
        String jti = jwtService.getChallengeId(jwt);
        Long pendingUntil = jti == null ? null : pendingMfaJtis.get(jti);
        if (pendingUntil == null || consumedMfaJtis.containsKey(jti)) {
            throw new ApiException(
                    HttpStatus.UNAUTHORIZED, "INVALID_MFA_TOKEN", "MFA challenge is invalid or expired.");
        }
        if (Instant.now().toEpochMilli() > pendingUntil) {
            pendingMfaJtis.remove(jti);
            throw new ApiException(
                    HttpStatus.UNAUTHORIZED, "INVALID_MFA_TOKEN", "MFA challenge is invalid or expired.");
        }
        UUID userId = jwtService.getUserId(jwt);
        UUID orgId = jwtService.getOrgId(jwt);
        setTenantContext(orgId);
        List<UserContext> users = loadUsersWithRole(orgId, userId);
        if (users.isEmpty() || !"ACTIVE".equals(users.get(0).status)) {
            throw new ApiException(
                    HttpStatus.UNAUTHORIZED, "INVALID_MFA_TOKEN", "MFA challenge is invalid or expired.");
        }
        boolean valid = hasCode
                ? mfaService.verifyTotpCode(orgId, userId, code)
                : mfaService.verifyRecoveryCode(orgId, userId, recoveryCode);
        if (!valid) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_MFA_CODE", "Invalid verification code.");
        }
        pendingMfaJtis.remove(jti);
        consumedMfaJtis.put(jti, pendingUntil);
        return createSessionAndToken(users.get(0), clientType);
    }

    private List<UserContext> loadUsersWithRole(UUID orgId, UUID userId) {
        return jdbc.query(
                "SELECT u.id, u.organization_id, u.email, u.password_hash, u.status, u.mfa_required,"
                        + " u.token_version, r.code AS role FROM user_account u"
                        + " LEFT JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id"
                        + " LEFT JOIN role r ON r.id = ur.role_id"
                        + " WHERE u.organization_id = ? AND u.id = ?",
                (rs, rowNum) -> new UserContext(
                        rs.getObject("id", UUID.class),
                        rs.getObject("organization_id", UUID.class),
                        rs.getString("email"),
                        rs.getString("password_hash"),
                        rs.getString("status"),
                        rs.getBoolean("mfa_required"),
                        rs.getInt("token_version"),
                        rs.getString("role")),
                orgId,
                userId);
    }

    private LoginResult.TokenIssued createSessionAndToken(UserContext user, String clientType) {
        jdbc.update("UPDATE user_account SET token_version = token_version + 1 WHERE id = ?", user.id);

        UUID familyId = UUID.randomUUID();
        UUID newSessionId = UUID.randomUUID();
        RefreshSession newSession = new RefreshSession();
        newSession.setId(newSessionId);
        newSession.setOrganizationId(user.orgId);
        newSession.setUserId(user.id);
        newSession.setFamilyId(familyId);
        newSession.setCreatedAt(java.time.Instant.now());
        newSession.setLastUsedAt(java.time.Instant.now());
        newSession.setExpiresAt(
                java.time.Instant.now().plus(refreshTtlDays(clientType), java.time.temporal.ChronoUnit.DAYS));

        refreshSessionRepository.save(newSession);

        jdbc.update("UPDATE user_account SET last_login_at = now() WHERE id = ?", user.id);

        boolean restricted = user.mfaRequired && !mfaService.hasActiveMfa(user.orgId, user.id);
        String accessToken = jwtService.generateAccessToken(
                user.id, user.orgId, user.role, user.tokenVersion + 1, newSessionId, restricted);

        String refreshTokenValue = refreshSessionRepository.generateRefreshTokenValue();
        refreshSessionRepository.saveTokenHash(newSessionId, refreshTokenValue);

        return new LoginResult.TokenIssued(accessToken, refreshTokenValue, user.id, user.orgId);
    }

    @Transactional
    public LoginResult.TokenIssued refreshToken(String refreshTokenValue, String clientType) {
        UUID lookupOrgId = lookupRefreshOrg(refreshTokenValue);
        if (lookupOrgId == null) {
            return null;
        }
        setTenantContext(lookupOrgId);
        RefreshSession session = refreshSessionRepository.findByTokenHash(refreshTokenValue);
        if (session == null) {
            return null;
        }

        if (session.getRevokedAt() != null) {
            return null;
        }

        if (session.getExpiresAt().isBefore(Instant.now())) {
            return null;
        }

        Instant lastUsedAt = session.getLastUsedAt() != null ? session.getLastUsedAt() : session.getCreatedAt();
        if (refreshIdleTimeoutMinutes > 0
                && lastUsedAt != null
                && lastUsedAt
                        .plus(refreshIdleTimeoutMinutes, ChronoUnit.MINUTES)
                        .isBefore(Instant.now())) {
            // Idle timeout: end the session so it cannot be refreshed later.
            refreshSessionRepository.revoke(session.getId());
            return null;
        }

        if (session.getReplacedById() != null) {
            return null;
        }

        UUID userId = session.getUserId();
        UUID orgId = session.getOrgId();
        setTenantContext(orgId);
        int currentVersion = getUserTokenVersion(userId);

        jdbc.update("UPDATE user_account SET token_version = token_version + 1 WHERE id = ?", userId);

        UUID newSessionId = UUID.randomUUID();

        RefreshSession newSession = new RefreshSession();
        newSession.setId(newSessionId);
        newSession.setOrganizationId(orgId);
        newSession.setUserId(userId);
        newSession.setFamilyId(session.getFamilyId());
        newSession.setExpiresAt(
                java.time.Instant.now().plus(refreshTtlDays(clientType), java.time.temporal.ChronoUnit.DAYS));

        refreshSessionRepository.save(newSession);

        jdbc.update(
                "UPDATE refresh_session SET revoked_at = now(), replaced_by_id = ? WHERE organization_id = ? AND id = ?",
                newSessionId,
                orgId,
                session.getId());
        refreshSessionRepository.revokeFamily(session.getFamilyId(), session.getId());

        String newRefreshToken = refreshSessionRepository.generateRefreshTokenValue();
        refreshSessionRepository.saveTokenHash(newSessionId, newRefreshToken);

        List<UserContext> users = loadUsersWithRole(orgId, userId);
        if (users.isEmpty() || !"ACTIVE".equals(users.get(0).status)) {
            return null;
        }
        UserContext user = users.get(0);
        boolean restricted = user.mfaRequired && !mfaService.hasActiveMfa(orgId, userId);
        String accessToken =
                jwtService.generateAccessToken(userId, orgId, user.role, currentVersion + 1, newSessionId, restricted);

        return new LoginResult.TokenIssued(accessToken, newRefreshToken, userId, orgId);
    }

    public record OrganizationView(UUID id, String name, String slug, String timezone, String currency) {}

    public record MeView(
            UUID id,
            String email,
            String name,
            String phone,
            String role,
            UUID teamId,
            String teamName,
            OrganizationView organization,
            boolean mfaEnabled,
            boolean mfaRequired,
            List<String> permissions) {}

    @Transactional
    public MeView meView(UUID userId, UUID orgId) {
        setTenantContext(orgId);
        return loadMeView(userId, orgId);
    }

    @Transactional
    public MeView updateMe(UUID userId, UUID orgId, String name, String phone) {
        setTenantContext(orgId);
        if (name != null) {
            String clean = name.strip();
            if (clean.isEmpty() || clean.length() > 200) {
                throw new ApiException(
                        HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "name must be 1 to 200 characters.");
            }
            jdbc.update("UPDATE user_account SET name = ? WHERE id = ?", clean, userId);
        }
        if (phone != null) {
            if (phone.length() > 32) {
                throw new ApiException(
                        HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "phone must be at most 32 characters.");
            }
            jdbc.update("UPDATE user_account SET phone_e164 = ? WHERE id = ?", phone, userId);
        }
        return loadMeView(userId, orgId);
    }

    /**
     * STORE-01: a user asks for their own account to be deleted. Creates a privacy request of type
     * ERASURE for the Admin to handle. Only one open deletion request per user is allowed.
     */
    @Transactional
    public void requestAccountDeletion(UUID userId, UUID orgId, String reason) {
        String cleanReason = reason == null ? null : reason.strip();
        if (cleanReason != null && cleanReason.length() > 500) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "reason must be at most 500 characters.");
        }
        setTenantContext(orgId);
        List<Map<String, Object>> users = jdbc.queryForList(
                "SELECT name, email, phone_e164 FROM user_account WHERE organization_id = ? AND id = ?", orgId, userId);
        if (users.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
        Long open = jdbc.queryForObject(
                "SELECT count(*) FROM privacy_request WHERE organization_id = ? AND created_by = ? "
                        + "AND type = 'ERASURE' AND status IN ('RECEIVED', 'IN_PROGRESS')",
                Long.class,
                orgId,
                userId);
        if (open != null && open > 0) {
            throw new ApiException(
                    HttpStatus.CONFLICT, "CONFLICT", "A deletion request is already open for this account.");
        }
        Map<String, Object> user = users.get(0);
        String details = cleanReason == null || cleanReason.isEmpty()
                ? "Self-service account deletion request."
                : "Self-service account deletion request. Reason: " + cleanReason;
        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO privacy_request (id, organization_id, type, status, subject_name, subject_phone,"
                        + " subject_email, details, due_at, created_by, created_at, updated_at)"
                        + " VALUES (?, ?, 'ERASURE', 'RECEIVED', ?, ?, ?, ?, now() + interval '30 days', ?, now(), now())",
                id,
                orgId,
                user.get("name"),
                user.get("phone_e164"),
                user.get("email"),
                details,
                userId);
        String traceId = MDC.get("traceId");
        auditEventWriter.write(new AuditEvent(
                orgId,
                userId,
                AuditEvent.ActorType.USER,
                "PRIVACY_REQUEST_CREATED",
                "privacy_request",
                id,
                null,
                null,
                traceId == null || traceId.isBlank() ? "no-trace" : traceId,
                Map.of("type", "ERASURE")));
    }

    @Transactional(readOnly = true)
    public List<SessionView> listMySessions(UUID userId, UUID orgId, UUID currentSessionId) {
        setTenantContext(orgId);
        return jdbc.query(
                "SELECT id, device_name, user_agent, ip::text, created_at, last_used_at, expires_at"
                        + " FROM refresh_session"
                        + " WHERE organization_id = ? AND user_id = ? AND revoked_at IS NULL"
                        + " ORDER BY created_at DESC",
                (rs, rowNum) -> new SessionView(
                        rs.getObject("id", UUID.class),
                        rs.getString("device_name"),
                        rs.getString("user_agent"),
                        rs.getString("ip"),
                        rs.getTimestamp("created_at").toInstant(),
                        rs.getTimestamp("last_used_at") == null
                                ? null
                                : rs.getTimestamp("last_used_at").toInstant(),
                        rs.getTimestamp("expires_at").toInstant(),
                        rs.getObject("id", UUID.class).equals(currentSessionId)),
                orgId,
                userId);
    }

    @Transactional
    public void revokeMySession(UUID sessionId, UUID userId, UUID orgId) {
        setTenantContext(orgId);
        int updated = jdbc.update(
                "UPDATE refresh_session SET revoked_at = now()"
                        + " WHERE organization_id = ? AND id = ? AND user_id = ? AND revoked_at IS NULL",
                orgId,
                sessionId,
                userId);
        if (updated == 0) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Session not found.");
        }
    }

    private MeView loadMeView(UUID userId, UUID orgId) {
        List<Object[]> users = jdbc.query(
                "SELECT u.id, u.email, u.name, u.phone_e164, r.code AS role, u.team_id, t.name AS team_name,"
                        + " u.mfa_required, EXISTS (SELECT 1 FROM mfa_credential m"
                        + " WHERE m.organization_id = u.organization_id AND m.user_id = u.id"
                        + " AND m.status = 'ACTIVE') AS mfa_enabled"
                        + " FROM user_account u"
                        + " LEFT JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id"
                        + " LEFT JOIN role r ON r.id = ur.role_id"
                        + " LEFT JOIN team t ON t.organization_id = u.organization_id AND t.id = u.team_id"
                        + " WHERE u.organization_id = ? AND u.id = ?",
                (rs, rowNum) -> new Object[] {
                    rs.getObject("id", UUID.class),
                    rs.getString("email"),
                    rs.getString("name"),
                    rs.getString("phone_e164"),
                    rs.getString("role"),
                    rs.getObject("team_id", UUID.class),
                    rs.getString("team_name"),
                    rs.getBoolean("mfa_required"),
                    rs.getBoolean("mfa_enabled")
                },
                orgId,
                userId);
        if (users.isEmpty()) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "User not found.");
        }
        Object[] u = users.get(0);
        List<OrganizationView> orgs = jdbc.query(
                "SELECT id, name, slug, timezone, currency FROM organization WHERE id = ?",
                (rs, rowNum) -> new OrganizationView(
                        rs.getObject("id", UUID.class),
                        rs.getString("name"),
                        rs.getString("slug"),
                        rs.getString("timezone"),
                        rs.getString("currency")),
                orgId);
        OrganizationView org =
                orgs.isEmpty() ? new OrganizationView(orgId, "", "", "Asia/Kolkata", "INR") : orgs.get(0);
        List<String> permissions = jdbc.query(
                "SELECT p.code FROM user_role ur JOIN role_permission rp ON rp.role_id = ur.role_id"
                        + " JOIN permission p ON p.id = rp.permission_id"
                        + " WHERE ur.organization_id = ? AND ur.user_id = ? ORDER BY p.code",
                (rs, rowNum) -> rs.getString("code"),
                orgId,
                userId);
        return new MeView(
                (UUID) u[0],
                (String) u[1],
                (String) u[2],
                (String) u[3],
                (String) u[4],
                (UUID) u[5],
                (String) u[6],
                org,
                (Boolean) u[8],
                (Boolean) u[7],
                permissions);
    }

    @Transactional
    public String logout(String refreshTokenValue) {
        UUID orgId = lookupRefreshOrg(refreshTokenValue);
        RefreshSession session = null;
        if (orgId != null) {
            setTenantContext(orgId);
            session = refreshSessionRepository.findByTokenHash(refreshTokenValue);
        }
        if (session != null) {
            refreshSessionRepository.revoke(session.getId());
        }

        UUID userId = session != null ? session.getUserId() : null;
        if (userId != null) {
            jdbc.update("UPDATE user_account SET token_version = token_version + 1 WHERE id = ?", userId);
        }

        return "{}";
    }

    @Transactional
    public String logoutAll(String refreshTokenValue) {
        UUID orgId = lookupRefreshOrg(refreshTokenValue);
        RefreshSession session = null;
        if (orgId != null) {
            setTenantContext(orgId);
            session = refreshSessionRepository.findByTokenHash(refreshTokenValue);
        }
        if (session != null) {
            UUID userId = session.getUserId();
            refreshSessionRepository.revokeAllByUser(userId);
            jdbc.update("UPDATE user_account SET token_version = token_version + 1 WHERE id = ?", userId);
        }

        return "{}";
    }

    private UUID lookupRefreshOrg(String refreshTokenValue) {
        if (refreshTokenValue == null || refreshTokenValue.isBlank()) {
            return null;
        }
        List<UUID> orgs = jdbc.query(
                "SELECT organization_id FROM app.lookup_refresh_token(?)",
                (rs, rowNum) -> rs.getObject("organization_id", UUID.class),
                refreshTokenValue);
        return orgs.isEmpty() ? null : orgs.get(0);
    }

    public String getMe() {
        return "{}";
    }

    /**
     * Change own password (AUTH-05). Requires current password; revokes other sessions.
     */
    @Transactional
    public PasswordChangeResult changePassword(
            UUID userId, UUID orgId, UUID currentSessionId, String currentPassword, String newPassword) {
        setTenantContext(orgId);
        List<String> hashes = jdbc.query(
                "SELECT password_hash FROM user_account WHERE id = ?",
                (rs, rowNum) -> rs.getString("password_hash"),
                userId);
        if (hashes.isEmpty() || hashes.get(0) == null || !passwordHasher.matches(currentPassword, hashes.get(0))) {
            return PasswordChangeResult.INVALID_CURRENT_PASSWORD;
        }
        if (!passwordPolicy.violations(newPassword).isEmpty()) {
            return PasswordChangeResult.WEAK_PASSWORD;
        }
        jdbc.update("UPDATE user_account SET password_hash = ? WHERE id = ?", passwordHasher.hash(newPassword), userId);
        refreshSessionRepository.revokeAllByUserExcept(userId, currentSessionId);
        return PasswordChangeResult.OK;
    }

    /**
     * Forgot password (AUTH-04). Returns the same outcome for known and unknown accounts. When the
     * account exists, a single-use reset token is created and passed to the email adapter (no-op).
     */
    @Transactional
    public void forgotPassword(String organizationSlug, String email) {
        if (email == null || email.isBlank()) {
            return;
        }
        List<UUID> orgIds;
        if (organizationSlug != null && !organizationSlug.isBlank()) {
            orgIds = jdbc.query(
                    "SELECT id FROM organization WHERE lower(slug) = lower(?) AND status = 'ACTIVE'",
                    (rs, rowNum) -> rs.getObject("id", UUID.class),
                    organizationSlug);
        } else {
            orgIds = jdbc.query(
                    "SELECT id FROM organization WHERE status = 'ACTIVE' ORDER BY created_at",
                    (rs, rowNum) -> rs.getObject("id", UUID.class));
        }
        for (UUID orgId : orgIds) {
            setTenantContext(orgId);
            List<UUID> userIds = jdbc.query(
                    "SELECT id FROM user_account WHERE organization_id = ? AND lower(email) = lower(?) AND status = 'ACTIVE'",
                    (rs, rowNum) -> rs.getObject("id", UUID.class),
                    orgId,
                    email);
            for (UUID userId : userIds) {
                String tokenValue = createOneTimeToken(orgId, userId, "PASSWORD_RESET", null);
                emailSender.send(email, "Reset your password", resetLink(tokenValue));
            }
        }
    }

    /**
     * Reset password with a single-use token (AUTH-04, AUTH-05).
     */
    @Transactional
    public PasswordResetResult resetPassword(String tokenValue, String newPassword) {
        if (tokenValue == null || tokenValue.isBlank()) {
            return PasswordResetResult.INVALID_TOKEN;
        }
        String tokenHash = hashToken(tokenValue);
        List<TokenRow> tokens = jdbc.query(
                "SELECT organization_id, token_id, user_id, purpose, expires_at, used_at"
                        + " FROM app.lookup_one_time_token(?)",
                (rs, rowNum) -> new TokenRow(
                        rs.getObject("organization_id", UUID.class),
                        rs.getObject("token_id", UUID.class),
                        rs.getObject("user_id", UUID.class),
                        rs.getString("purpose"),
                        rs.getTimestamp("expires_at").toInstant(),
                        rs.getTimestamp("used_at") != null
                                ? rs.getTimestamp("used_at").toInstant()
                                : null),
                tokenHash);
        if (tokens.isEmpty()) {
            return PasswordResetResult.INVALID_TOKEN;
        }
        TokenRow token = tokens.get(0);
        if (!"PASSWORD_RESET".equals(token.purpose()) && !"ADMIN_RESET".equals(token.purpose())) {
            return PasswordResetResult.INVALID_TOKEN;
        }
        if (token.usedAt() != null || !token.expiresAt().isAfter(Instant.now())) {
            return PasswordResetResult.INVALID_TOKEN;
        }
        if (!passwordPolicy.violations(newPassword).isEmpty()) {
            return PasswordResetResult.WEAK_PASSWORD;
        }
        setTenantContext(token.organizationId());
        jdbc.update("UPDATE one_time_token SET used_at = now() WHERE id = ?", token.tokenId());
        jdbc.update(
                "UPDATE user_account SET password_hash = ?, token_version = token_version + 1 WHERE id = ?",
                passwordHasher.hash(newPassword),
                token.userId());
        refreshSessionRepository.revokeAllByUser(token.userId());
        return PasswordResetResult.OK;
    }

    /**
     * Admin issues a one-time password reset link (AUTH-04). Links are returned to the Admin.
     */
    @Transactional
    public ResetLink adminResetLink(UUID adminUserId, UUID adminOrgId, UUID targetUserId) {
        setTenantContext(adminOrgId);
        List<String> roles = jdbc.query(
                "SELECT r.code FROM user_role ur JOIN role r ON r.id = ur.role_id"
                        + " WHERE ur.organization_id = ? AND ur.user_id = ?",
                (rs, rowNum) -> rs.getString("code"),
                adminOrgId,
                adminUserId);
        if (!roles.contains("ADMIN")) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only an Admin can issue a reset link.");
        }
        List<UUID> targets = jdbc.query(
                "SELECT id FROM user_account WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> rs.getObject("id", UUID.class),
                adminOrgId,
                targetUserId);
        if (targets.isEmpty()) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "User not found.");
        }
        String tokenValue = createOneTimeToken(adminOrgId, targetUserId, "ADMIN_RESET", adminUserId);
        return new ResetLink(Instant.now().plus(resetLinkTtlMinutes, ChronoUnit.MINUTES), resetLink(tokenValue));
    }

    private String createOneTimeToken(UUID orgId, UUID userId, String purpose, UUID createdBy) {
        UUID tokenId = UUID.randomUUID();
        String tokenValue = randomToken();
        Instant expiresAt = Instant.now().plus(resetLinkTtlMinutes, ChronoUnit.MINUTES);
        jdbc.update(
                "INSERT INTO one_time_token"
                        + " (id, organization_id, user_id, purpose, token_hash, expires_at, created_by)"
                        + " VALUES (?, ?, ?, ?, ?, ?, ?)",
                tokenId,
                orgId,
                userId,
                purpose,
                hashToken(tokenValue),
                java.sql.Timestamp.from(expiresAt),
                createdBy);
        return tokenValue;
    }

    private String resetLink(String tokenValue) {
        return webBaseUrl + "/reset-password?token=" + tokenValue;
    }

    private void setTenantContext(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private static String randomToken() {
        byte[] bytes = new byte[32];
        new java.security.SecureRandom().nextBytes(bytes);
        return bytesToHex(bytes);
    }

    private String hashToken(String token) {
        try {
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(token.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            return bytesToHex(hash);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private static String bytesToHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }

    public enum PasswordChangeResult {
        OK,
        INVALID_CURRENT_PASSWORD,
        WEAK_PASSWORD
    }

    public enum PasswordResetResult {
        OK,
        INVALID_TOKEN,
        WEAK_PASSWORD
    }

    public record ResetLink(Instant expiresAt, String resetLink) {}

    public record SessionView(
            UUID id,
            String deviceName,
            String userAgent,
            String ip,
            Instant createdAt,
            Instant lastUsedAt,
            Instant expiresAt,
            boolean current) {}

    private record TokenRow(
            UUID organizationId, UUID tokenId, UUID userId, String purpose, Instant expiresAt, Instant usedAt) {}

    @Override
    @Transactional
    public void reloadUserContext(UUID userId, UUID orgId, int tokenVersion, UUID sessionId) {
        setTenantContext(orgId);
        String orgStatus = jdbc.queryForObject("SELECT status FROM organization WHERE id = ?", String.class, orgId);
        if (!"ACTIVE".equals(orgStatus)) {
            throw new IllegalStateException("Organisation is not active.");
        }
        String userSql = "SELECT u.id, u.organization_id, u.email, u.name, u.phone_e164, u.phone_raw, u.password_hash,"
                + " u.status, u.team_id, u.token_version, u.mfa_required, r.code AS role"
                + " FROM user_account u"
                + " LEFT JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id"
                + " LEFT JOIN role r ON r.id = ur.role_id"
                + " WHERE u.organization_id = ? AND u.id = ?";
        var user = jdbc.queryForObject(
                userSql,
                (rs, rowNum) -> {
                    UUID id = rs.getObject("id", UUID.class);
                    UUID org = rs.getObject("organization_id", UUID.class);
                    String email = rs.getString("email");
                    String name = rs.getString("name");
                    String phone = rs.getString("phone_e164");
                    String phoneRaw = rs.getString("phone_raw");
                    String pwHash = rs.getString("password_hash");
                    String status = rs.getString("status");
                    UUID teamId = rs.getObject("team_id", UUID.class);
                    int currentTokenVersion = rs.getInt("token_version");
                    boolean mfaRequired = rs.getBoolean("mfa_required");
                    return new UserContext(
                            id,
                            org,
                            email,
                            pwHash,
                            status,
                            mfaRequired,
                            currentTokenVersion,
                            rs.getString("role"),
                            name,
                            phone,
                            phoneRaw,
                            teamId);
                },
                orgId,
                userId);

        if (user == null) {
            throw new RuntimeException("User not found");
        }

        if (!"ACTIVE".equals(user.status)) {
            throw new IllegalStateException("User is not active.");
        }
        if (user.tokenVersion != tokenVersion) {
            throw new RuntimeException("Token version mismatch - user logged out from another device");
        }
    }

    private int getUserTokenVersion(UUID userId) {
        String sql = "SELECT token_version FROM user_account WHERE id = ?";
        return jdbc.queryForObject(sql, Integer.class, userId);
    }

    public static class UserContext {
        public final UUID id;
        public final UUID orgId;
        public final String email;
        public final String passwordHash;
        public final String status;
        public final boolean mfaRequired;
        public final int tokenVersion;
        public final String role;
        public final String name;
        public final String phone;
        public final String phoneRaw;
        public final UUID teamId;

        public UserContext(
                UUID id,
                UUID orgId,
                String email,
                String passwordHash,
                String status,
                boolean mfaRequired,
                int tokenVersion) {
            this(id, orgId, email, passwordHash, status, mfaRequired, tokenVersion, null);
        }

        public UserContext(
                UUID id,
                UUID orgId,
                String email,
                String passwordHash,
                String status,
                boolean mfaRequired,
                int tokenVersion,
                String role) {
            this.id = id;
            this.orgId = orgId;
            this.email = email;
            this.passwordHash = passwordHash;
            this.status = status;
            this.mfaRequired = mfaRequired;
            this.tokenVersion = tokenVersion;
            this.role = role;
            this.name = null;
            this.phone = null;
            this.phoneRaw = null;
            this.teamId = null;
        }

        public UserContext(
                UUID id,
                UUID orgId,
                String email,
                String passwordHash,
                String status,
                boolean mfaRequired,
                int tokenVersion,
                String role,
                String name,
                String phone,
                String phoneRaw,
                UUID teamId) {
            this.id = id;
            this.orgId = orgId;
            this.email = email;
            this.passwordHash = passwordHash;
            this.status = status;
            this.mfaRequired = mfaRequired;
            this.tokenVersion = tokenVersion;
            this.role = role;
            this.name = name;
            this.phone = phone;
            this.phoneRaw = phoneRaw;
            this.teamId = teamId;
        }
    }
}
