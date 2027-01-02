package com.example.crm.identity;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Pattern;
import org.slf4j.MDC;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** S4 user directory: listing, invitation, update, activation and invitation acceptance. */
@Service
public class UserAdminService {

    private static final Pattern EMAIL = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    private static final List<String> ROLES = List.of("ADMIN", "MANAGER", "AGENT");
    private static final List<String> STATUSES = List.of("INVITED", "ACTIVE", "DEACTIVATED");

    private static final String USER_COLUMNS = """
            SELECT u.id, u.email, u.name, u.phone_e164, u.team_id, t.name AS team_name, u.status,
                   u.last_login_at, u.created_at, u.updated_at, u.version, r.code AS role,
                   EXISTS (SELECT 1 FROM mfa_credential m
                           WHERE m.organization_id = u.organization_id AND m.user_id = u.id
                             AND m.status = 'ACTIVE') AS mfa_enabled
            FROM user_account u
            JOIN user_role ur ON ur.user_id = u.id AND ur.organization_id = u.organization_id
            JOIN role r ON r.id = ur.role_id
            LEFT JOIN team t ON t.organization_id = u.organization_id AND t.id = u.team_id
            """;

    private final JdbcTemplate jdbc;
    private final PasswordHasher passwordHasher;
    private final PasswordPolicy passwordPolicy;
    private final EmailSender emailSender;
    private final AuditEventWriter auditEventWriter;
    private final WorkReassignmentPort workReassignmentPort;
    private final String webBaseUrl;
    private final long invitationTtlDays;

    public UserAdminService(
            JdbcTemplate jdbc,
            PasswordHasher passwordHasher,
            PasswordPolicy passwordPolicy,
            EmailSender emailSender,
            AuditEventWriter auditEventWriter,
            WorkReassignmentPort workReassignmentPort,
            @Value("${crm.auth.web-base-url:http://localhost:5173}") String webBaseUrl,
            @Value("${crm.auth.invitation-link-ttl-days:7}") long invitationTtlDays) {
        this.jdbc = jdbc;
        this.passwordHasher = passwordHasher;
        this.passwordPolicy = passwordPolicy;
        this.emailSender = emailSender;
        this.auditEventWriter = auditEventWriter;
        this.workReassignmentPort = workReassignmentPort;
        this.webBaseUrl = webBaseUrl;
        this.invitationTtlDays = invitationTtlDays;
    }

    public record Actor(UUID userId, UUID orgId, String role, UUID teamId) {}

    public record UserView(
            UUID id,
            String email,
            String name,
            String phone,
            String role,
            UUID teamId,
            String teamName,
            String status,
            boolean mfaEnabled,
            Instant lastLoginAt,
            String activationLink,
            Instant createdAt,
            Instant updatedAt,
            int version) {}

    public record PageMeta(int page, int size, long totalElements, int totalPages) {}

    public record UserPage(List<UserView> items, PageMeta page) {}

    public enum AcceptResult {
        OK,
        INVALID_TOKEN,
        WEAK_PASSWORD
    }

    /** Resolves the caller from the database so role and team always come from current rows. */
    @Transactional
    public Actor requireActor(UUID userId, UUID orgId) {
        setTenantContext(orgId);
        List<Actor> rows = jdbc.query(
                """
                SELECT u.id, u.team_id, r.code
                FROM user_account u
                JOIN user_role ur ON ur.user_id = u.id AND ur.organization_id = u.organization_id
                JOIN role r ON r.id = ur.role_id
                WHERE u.organization_id = ? AND u.id = ?
                """,
                (rs, rowNum) -> new Actor(
                        rs.getObject("id", UUID.class),
                        orgId,
                        rs.getString("code"),
                        rs.getObject("team_id", UUID.class)),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        return rows.get(0);
    }

    @Transactional
    public UserPage listUsers(Actor actor, int page, int size, UUID teamId, String role, String status, String q) {
        setTenantContext(actor.orgId());
        if ("AGENT".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "You cannot list users.");
        }
        if (page < 0 || size < 1 || size > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid page or size.");
        }
        String normalizedRole = role == null ? null : role.toUpperCase(Locale.ROOT);
        if (normalizedRole != null && !ROLES.contains(normalizedRole)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid role filter.");
        }
        String normalizedStatus = status == null ? null : status.toUpperCase(Locale.ROOT);
        if (normalizedStatus != null && !STATUSES.contains(normalizedStatus)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid status filter.");
        }

        StringBuilder where = new StringBuilder(" WHERE u.organization_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());
        if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                where.append(" AND 1 = 0");
            } else {
                where.append(" AND u.team_id = ?");
                args.add(actor.teamId());
            }
        }
        if (teamId != null) {
            if ("MANAGER".equals(actor.role()) && !teamId.equals(actor.teamId())) {
                where.append(" AND 1 = 0");
            } else {
                where.append(" AND u.team_id = ?");
                args.add(teamId);
            }
        }
        if (normalizedRole != null) {
            where.append(" AND r.code = ?");
            args.add(normalizedRole);
        }
        if (normalizedStatus != null) {
            where.append(" AND u.status = ?");
            args.add(normalizedStatus);
        }
        if (q != null && !q.isBlank()) {
            String like = "%" + escapeLike(q.strip()) + "%";
            where.append(" AND (u.name ILIKE ? ESCAPE '\\' OR u.email ILIKE ? ESCAPE '\\')");
            args.add(like);
            args.add(like);
        }

        String fromJoins = """
                 FROM user_account u
                 JOIN user_role ur ON ur.user_id = u.id AND ur.organization_id = u.organization_id
                 JOIN role r ON r.id = ur.role_id
                """;
        Long total = jdbc.queryForObject("SELECT count(*)" + fromJoins + where, Long.class, args.toArray());
        long totalElements = total == null ? 0 : total;

        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(size);
        pageArgs.add(page * size);
        List<UserView> items = jdbc.query(
                USER_COLUMNS + where + " ORDER BY u.name, u.id LIMIT ? OFFSET ?",
                (rs, rowNum) -> mapUser(rs),
                pageArgs.toArray());
        int totalPages = totalElements == 0 ? 0 : (int) ((totalElements + size - 1) / size);
        return new UserPage(items, new PageMeta(page, size, totalElements, totalPages));
    }

    @Transactional
    public UserView getUser(Actor actor, UUID targetId) {
        setTenantContext(actor.orgId());
        UserView target = loadUser(actor.orgId(), targetId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "User not found."));
        switch (actor.role()) {
            case "ADMIN" -> {
                // any user in the organisation
            }
            case "MANAGER" -> {
                if (actor.teamId() == null || !actor.teamId().equals(target.teamId())) {
                    throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "User not found.");
                }
            }
            default -> {
                if (!actor.userId().equals(targetId)) {
                    throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "User not found.");
                }
            }
        }
        return target;
    }

    @Transactional
    public UserView inviteUser(Actor actor, String email, String name, String role, UUID teamId) {
        setTenantContext(actor.orgId());
        requireAdmin(actor);
        String cleanEmail = cleanEmail(email);
        String cleanName = cleanName(name);
        String cleanRole = cleanRole(role);
        validateTeam(actor.orgId(), teamId);

        Long existing = jdbc.queryForObject(
                "SELECT count(*) FROM user_account WHERE organization_id = ? AND lower(email) = lower(?)",
                Long.class,
                actor.orgId(),
                cleanEmail);
        if (existing != null && existing > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "EMAIL_EXISTS", "A user with this email already exists.");
        }

        UUID userId = Uuids.v7();
        try {
            jdbc.update("""
                    INSERT INTO user_account
                        (id, organization_id, email, name, status, password_hash, team_id, mfa_required, created_by)
                    VALUES (?, ?, ?, ?, 'INVITED', NULL, ?, ?, ?)
                    """, userId, actor.orgId(), cleanEmail, cleanName, teamId, false, actor.userId());
            jdbc.update(
                    "INSERT INTO user_role (organization_id, user_id, role_id) VALUES (?, ?, ?)",
                    actor.orgId(),
                    userId,
                    roleId(cleanRole));
        } catch (DuplicateKeyException e) {
            throw new ApiException(HttpStatus.CONFLICT, "EMAIL_EXISTS", "A user with this email already exists.");
        }

        String token = createInvitationToken(actor, userId);
        String activationLink = webBaseUrl + "/accept-invitation?token=" + token;
        emailSender.send(cleanEmail, "Activate your account", activationLink);
        audit(actor, "USER_INVITED", userId, Map.of("role", cleanRole));

        UserView created =
                loadUser(actor.orgId(), userId).orElseThrow(() -> new IllegalStateException("Invited user not found."));
        return withActivationLink(created, activationLink);
    }

    @Transactional
    public UserView updateUser(
            Actor actor,
            UUID targetId,
            String ifMatch,
            boolean hasName,
            String name,
            boolean hasRole,
            String role,
            boolean hasTeamId,
            UUID teamId) {
        setTenantContext(actor.orgId());
        requireAdmin(actor);
        requireIfMatchPresent(ifMatch);
        UserView target = loadUser(actor.orgId(), targetId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "User not found."));
        requireIfMatchMatches(ifMatch, target.version());

        String newName = target.name();
        if (hasName) {
            newName = cleanName(name);
        }
        String newRole = target.role();
        if (hasRole) {
            newRole = cleanRole(role);
        }
        UUID newTeamId = target.teamId();
        if (hasTeamId) {
            validateTeam(actor.orgId(), teamId);
            newTeamId = teamId;
        }
        if (!hasName && !hasRole && !hasTeamId) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }

        if (hasRole && "ADMIN".equals(target.role()) && "ACTIVE".equals(target.status()) && !"ADMIN".equals(newRole)) {
            List<UUID> activeAdmins = lockActiveAdmins(actor.orgId());
            if (activeAdmins.size() <= 1) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "LAST_ADMIN", "The last active Admin cannot be demoted.");
            }
        }

        int updated = jdbc.update("""
                UPDATE user_account
                SET name = ?, team_id = ?, version = version + 1, updated_at = now(), updated_by = ?
                WHERE organization_id = ? AND id = ? AND version = ?
                """, newName, newTeamId, actor.userId(), actor.orgId(), targetId, target.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        if (!newRole.equals(target.role())) {
            jdbc.update("DELETE FROM user_role WHERE organization_id = ? AND user_id = ?", actor.orgId(), targetId);
            jdbc.update(
                    "INSERT INTO user_role (organization_id, user_id, role_id) VALUES (?, ?, ?)",
                    actor.orgId(),
                    targetId,
                    roleId(newRole));
        }
        audit(actor, "USER_UPDATED", targetId, Map.of("role", newRole));
        return loadUser(actor.orgId(), targetId)
                .orElseThrow(() -> new IllegalStateException("Updated user not found."));
    }

    @Transactional
    public UserView activateUser(Actor actor, UUID targetId, String ifMatch) {
        setTenantContext(actor.orgId());
        requireAdmin(actor);
        requireIfMatchPresent(ifMatch);
        UserView target = loadUser(actor.orgId(), targetId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "User not found."));
        requireIfMatchMatches(ifMatch, target.version());
        if (!"DEACTIVATED".equals(target.status())) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "INVALID_STATUS", "Only a deactivated user can be activated.");
        }
        String passwordHash = jdbc.queryForObject(
                "SELECT password_hash FROM user_account WHERE organization_id = ? AND id = ?",
                String.class,
                actor.orgId(),
                targetId);
        if (passwordHash == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "INVALID_STATUS",
                    "A user without a password must accept an invitation instead.");
        }
        int updated = jdbc.update("""
                UPDATE user_account
                SET status = 'ACTIVE', version = version + 1, updated_at = now(), updated_by = ?
                WHERE organization_id = ? AND id = ? AND version = ? AND status = 'DEACTIVATED'
                """, actor.userId(), actor.orgId(), targetId, target.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        audit(actor, "USER_ACTIVATED", targetId, Map.of());
        return loadUser(actor.orgId(), targetId)
                .orElseThrow(() -> new IllegalStateException("Activated user not found."));
    }

    /** Deactivates an active user, reassigns open work in the same transaction and ends sessions. */
    @Transactional
    public UserView deactivateUser(Actor actor, UUID targetId, String ifMatch, UUID reassignToUserId) {
        setTenantContext(actor.orgId());
        requireAdmin(actor);
        requireIfMatchPresent(ifMatch);
        UserView target = loadUser(actor.orgId(), targetId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "User not found."));
        requireIfMatchMatches(ifMatch, target.version());
        if (!"ACTIVE".equals(target.status())) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "INVALID_STATUS", "Only an active user can be deactivated.");
        }

        // Lock the target row and the active Admin rows so two concurrent last-Admin actions
        // cannot both pass the check.
        jdbc.query(
                "SELECT id FROM user_account WHERE organization_id = ? AND id = ? FOR UPDATE",
                (rs, rowNum) -> rs.getObject("id", UUID.class),
                actor.orgId(),
                targetId);
        if ("ADMIN".equals(target.role())) {
            List<UUID> activeAdmins = lockActiveAdmins(actor.orgId());
            if (activeAdmins.size() <= 1) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "LAST_ADMIN", "The last active Admin cannot be deactivated.");
            }
        }

        if (reassignToUserId != null) {
            if (reassignToUserId.equals(targetId)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "INVALID_REASSIGNEE",
                        "Work cannot be reassigned to the deactivated user.");
            }
            if (!isActiveUser(actor.orgId(), reassignToUserId)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "INVALID_REASSIGNEE",
                        "Reassignment target must be an active user in this organisation.");
            }
        }

        long openWork = workReassignmentPort.countOpenWork(actor.orgId(), targetId);
        if (openWork > 0 && reassignToUserId == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "REASSIGNMENT_REQUIRED",
                    "Open work must be reassigned before deactivation.");
        }
        if (reassignToUserId != null) {
            workReassignmentPort.reassignOpenWork(actor.orgId(), targetId, reassignToUserId);
        }

        int updated = jdbc.update("""
                UPDATE user_account
                SET status = 'DEACTIVATED', token_version = token_version + 1,
                    version = version + 1, updated_at = now(), updated_by = ?
                WHERE organization_id = ? AND id = ? AND version = ? AND status = 'ACTIVE'
                """, actor.userId(), actor.orgId(), targetId, target.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        jdbc.update(
                "UPDATE refresh_session SET revoked_at = now()"
                        + " WHERE organization_id = ? AND user_id = ? AND revoked_at IS NULL",
                actor.orgId(),
                targetId);

        Map<String, Object> details = new java.util.LinkedHashMap<>();
        details.put("reassignedTo", reassignToUserId == null ? null : reassignToUserId.toString());
        details.put("openWorkReassigned", openWork);
        audit(actor, "USER_DEACTIVATED", targetId, details);
        return loadUser(actor.orgId(), targetId)
                .orElseThrow(() -> new IllegalStateException("Deactivated user not found."));
    }

    /** Result of accepting an invitation. On OK the controller starts a session for the user. */
    public record AcceptOutcome(AcceptResult result, UUID userId, UUID orgId) {}

    @Transactional
    public AcceptOutcome acceptInvitationOutcome(String tokenValue, String newPassword) {
        Accepted accepted = acceptInvitationInternal(tokenValue, newPassword);
        return new AcceptOutcome(accepted.result(), accepted.userId(), accepted.orgId());
    }

    private record Accepted(AcceptResult result, UUID userId, UUID orgId) {}

    @Transactional
    public AcceptResult acceptInvitation(String tokenValue, String newPassword) {
        return acceptInvitationInternal(tokenValue, newPassword).result();
    }

    private Accepted acceptInvitationInternal(String tokenValue, String newPassword) {
        if (tokenValue == null || tokenValue.isBlank()) {
            return new Accepted(AcceptResult.INVALID_TOKEN, null, null);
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
            return new Accepted(AcceptResult.INVALID_TOKEN, null, null);
        }
        TokenRow token = tokens.get(0);
        if (!"INVITATION".equals(token.purpose())
                || token.usedAt() != null
                || !token.expiresAt().isAfter(Instant.now())) {
            return new Accepted(AcceptResult.INVALID_TOKEN, null, null);
        }
        if (!passwordPolicy.violations(newPassword).isEmpty()) {
            return new Accepted(AcceptResult.WEAK_PASSWORD, null, null);
        }
        setTenantContext(token.organizationId());
        int used = jdbc.update(
                "UPDATE one_time_token SET used_at = now() WHERE id = ? AND used_at IS NULL", token.tokenId());
        if (used == 0) {
            return new Accepted(AcceptResult.INVALID_TOKEN, null, null);
        }
        int activated = jdbc.update("""
                UPDATE user_account
                SET password_hash = ?, status = 'ACTIVE', version = version + 1, updated_at = now()
                WHERE organization_id = ? AND id = ? AND status = 'INVITED'
                """, passwordHasher.hash(newPassword), token.organizationId(), token.userId());
        if (activated == 0) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "INVALID_TOKEN", "This link is no longer valid. Request a new one.");
        }
        auditEventWriter.write(new AuditEvent(
                token.organizationId(),
                token.userId(),
                AuditEvent.ActorType.USER,
                "INVITATION_ACCEPTED",
                "user_account",
                token.userId(),
                null,
                null,
                traceId(),
                Map.of()));
        return new Accepted(AcceptResult.OK, token.userId(), token.organizationId());
    }

    private String createInvitationToken(Actor actor, UUID userId) {
        UUID tokenId = Uuids.v7();
        byte[] bytes = new byte[32];
        new SecureRandom().nextBytes(bytes);
        String tokenValue = bytesToHex(bytes);
        Instant expiresAt = Instant.now().plus(invitationTtlDays, ChronoUnit.DAYS);
        jdbc.update(
                """
                INSERT INTO one_time_token
                    (id, organization_id, user_id, purpose, token_hash, expires_at, created_by)
                VALUES (?, ?, ?, 'INVITATION', ?, ?, ?)
                """,
                tokenId,
                actor.orgId(),
                userId,
                hashToken(tokenValue),
                java.sql.Timestamp.from(expiresAt),
                actor.userId());
        return tokenValue;
    }

    private List<UUID> lockActiveAdmins(UUID orgId) {
        return jdbc.query("""
                SELECT u.id
                FROM user_account u
                JOIN user_role ur ON ur.user_id = u.id AND ur.organization_id = u.organization_id
                JOIN role r ON r.id = ur.role_id
                WHERE u.organization_id = ? AND u.status = 'ACTIVE' AND r.code = 'ADMIN'
                FOR UPDATE OF u
                """, (rs, rowNum) -> rs.getObject("id", UUID.class), orgId);
    }

    private boolean isActiveUser(UUID orgId, UUID userId) {
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                Long.class,
                orgId,
                userId);
        return count != null && count > 0;
    }

    private java.util.Optional<UserView> loadUser(UUID orgId, UUID id) {
        List<UserView> rows = jdbc.query(
                USER_COLUMNS + " WHERE u.organization_id = ? AND u.id = ?", (rs, rowNum) -> mapUser(rs), orgId, id);
        return rows.stream().findFirst();
    }

    private UserView withActivationLink(UserView view, String activationLink) {
        return new UserView(
                view.id(),
                view.email(),
                view.name(),
                view.phone(),
                view.role(),
                view.teamId(),
                view.teamName(),
                view.status(),
                view.mfaEnabled(),
                view.lastLoginAt(),
                activationLink,
                view.createdAt(),
                view.updatedAt(),
                view.version());
    }

    private static UserView mapUser(ResultSet rs) throws SQLException {
        java.sql.Timestamp lastLogin = rs.getTimestamp("last_login_at");
        return new UserView(
                rs.getObject("id", UUID.class),
                rs.getString("email"),
                rs.getString("name"),
                rs.getString("phone_e164"),
                rs.getString("role"),
                rs.getObject("team_id", UUID.class),
                rs.getString("team_name"),
                rs.getString("status"),
                rs.getBoolean("mfa_enabled"),
                lastLogin == null ? null : lastLogin.toInstant(),
                null,
                rs.getTimestamp("created_at").toInstant(),
                rs.getTimestamp("updated_at").toInstant(),
                rs.getInt("version"));
    }

    private void validateTeam(UUID orgId, UUID teamId) {
        if (teamId == null) {
            return;
        }
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM team WHERE organization_id = ? AND id = ?", Long.class, orgId, teamId);
        if (count == null || count == 0) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "INVALID_TEAM", "Team not found in this organisation.");
        }
    }

    private UUID roleId(String role) {
        UUID id = jdbc.queryForObject("SELECT id FROM role WHERE code = ?", UUID.class, role);
        if (id == null) {
            throw new IllegalStateException("Role missing: " + role);
        }
        return id;
    }

    private static void requireAdmin(Actor actor) {
        if (!"ADMIN".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only an Admin can perform this action.");
        }
    }

    private static void requireIfMatchPresent(String ifMatch) {
        if (ifMatch == null || ifMatch.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "If-Match is required.");
        }
    }

    private static void requireIfMatchMatches(String ifMatch, int version) {
        String trimmed = ifMatch.strip();
        if (!trimmed.matches("^\"[0-9]+\"$")) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_IF_MATCH", "If-Match must be a quoted version.");
        }
        int expected = Integer.parseInt(trimmed.substring(1, trimmed.length() - 1));
        if (expected != version) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
    }

    private static String cleanEmail(String email) {
        if (email == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "email is required.");
        }
        String clean = email.strip().toLowerCase(Locale.ROOT);
        if (clean.length() < 3 || clean.length() > 254 || !EMAIL.matcher(clean).matches()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "email is invalid.");
        }
        return clean;
    }

    private static String cleanName(String name) {
        if (name == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "name is required.");
        }
        String clean = name.strip();
        if (clean.isEmpty() || clean.length() > 200) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "name must be 1 to 200 characters.");
        }
        return clean;
    }

    private static String cleanRole(String role) {
        if (role == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "role is required.");
        }
        String clean = role.strip().toUpperCase(Locale.ROOT);
        if (!ROLES.contains(clean)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "role is invalid.");
        }
        return clean;
    }

    private static String escapeLike(String value) {
        return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    private void audit(Actor actor, String action, UUID entityId, Map<String, Object> details) {
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                AuditEvent.ActorType.USER,
                action,
                "user_account",
                entityId,
                null,
                null,
                traceId(),
                details));
    }

    private static String traceId() {
        String traceId = MDC.get("traceId");
        return traceId == null || traceId.isBlank() ? "no-trace" : traceId;
    }

    private void setTenantContext(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private static String hashToken(String token) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            return bytesToHex(md.digest(token.getBytes(StandardCharsets.UTF_8)));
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

    private record TokenRow(
            UUID organizationId, UUID tokenId, UUID userId, String purpose, Instant expiresAt, Instant usedAt) {}
}
