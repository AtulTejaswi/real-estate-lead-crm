package com.example.crm.identity;

import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.OptionalLong;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** TOTP MFA enrolment, TOTP verification and single-use recovery codes (AUTH-07). */
@Service
public class MfaService {

    private static final String RECOVERY_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int RECOVERY_CODE_COUNT = 10;
    private static final int RECOVERY_CODE_LENGTH = 10;
    private static final SecureRandom RANDOM = new SecureRandom();

    private final JdbcTemplate jdbc;
    private final PasswordHasher passwordHasher;
    private final SecretCipher secretCipher;

    public MfaService(JdbcTemplate jdbc, PasswordHasher passwordHasher, SecretCipher secretCipher) {
        this.jdbc = jdbc;
        this.passwordHasher = passwordHasher;
        this.secretCipher = secretCipher;
    }

    public record EnrollResult(String status, String otpAuthUri, String secret, List<String> recoveryCodes) {}

    private record Credential(UUID id, String secretEncrypted, int keyVersion, String status, Long lastUsedStep) {}

    private record RecoveryRow(UUID id, String codeHash) {}

    @Transactional
    public boolean hasActiveMfa(UUID orgId, UUID userId) {
        setTenantContext(orgId);
        Integer count = jdbc.queryForObject(
                "SELECT count(*) FROM mfa_credential WHERE organization_id = ? AND user_id = ? AND status = 'ACTIVE'",
                Integer.class,
                orgId,
                userId);
        return count != null && count > 0;
    }

    @Transactional
    public EnrollResult enrol(UUID orgId, UUID userId, String action, String currentPassword, String code) {
        if (!"begin".equals(action) && !"confirm".equals(action)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "action must be begin or confirm.");
        }
        if (currentPassword == null || currentPassword.isEmpty()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "currentPassword is required.");
        }
        setTenantContext(orgId);

        List<String[]> users = jdbc.query(
                "SELECT email, password_hash FROM user_account WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> new String[] {rs.getString("email"), rs.getString("password_hash")},
                orgId,
                userId);
        if (users.isEmpty() || users.get(0)[1] == null || !passwordHasher.matches(currentPassword, users.get(0)[1])) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "INVALID_CURRENT_PASSWORD", "Current password is incorrect.");
        }
        String email = users.get(0)[0];
        List<Credential> existing = loadCredentials(orgId, userId);

        if ("begin".equals(action)) {
            if (!existing.isEmpty() && "ACTIVE".equals(existing.get(0).status())) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "MFA_ALREADY_ENABLED", "MFA is already enabled.");
            }
            String secret = Totp.generateSecret();
            byte[] encrypted = secretCipher.encrypt(secret.getBytes(StandardCharsets.US_ASCII));
            int keyVersion = secretCipher.currentKeyVersion();
            if (existing.isEmpty()) {
                jdbc.update(
                        "INSERT INTO mfa_credential"
                                + " (id, organization_id, user_id, secret_encrypted, key_version, status)"
                                + " VALUES (?, ?, ?, ?, ?, 'PENDING')",
                        Uuids.v7(),
                        orgId,
                        userId,
                        encrypted,
                        keyVersion);
            } else {
                jdbc.update(
                        "UPDATE mfa_credential SET secret_encrypted = ?, key_version = ?, status = 'PENDING',"
                                + " last_used_step = NULL, confirmed_at = NULL, updated_at = now(),"
                                + " version = version + 1 WHERE organization_id = ? AND id = ?",
                        encrypted,
                        keyVersion,
                        orgId,
                        existing.get(0).id());
            }
            String issuer = organizationName(orgId);
            String label = issuer + ":" + email;
            String otpAuthUri = "otpauth://totp/" + urlEncode(label)
                    + "?secret=" + secret
                    + "&issuer=" + urlEncode(issuer)
                    + "&algorithm=SHA1&digits=6&period=30";
            return new EnrollResult("PENDING", otpAuthUri, secret, null);
        }

        if (code == null || !code.matches("^[0-9]{6}$")) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "code must be 6 digits.");
        }
        if (existing.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "MFA_NOT_STARTED", "Start MFA enrolment before confirming.");
        }
        Credential credential = existing.get(0);
        if ("ACTIVE".equals(credential.status())) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "MFA_ALREADY_ENABLED", "MFA is already enabled.");
        }
        String secret = decryptSecret(credential);
        long lastUsedStep = credential.lastUsedStep() != null ? credential.lastUsedStep() : Long.MIN_VALUE;
        OptionalLong step = Totp.verify(secret, code, Instant.now(), lastUsedStep);
        if (step.isEmpty()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_CODE", "Invalid verification code.");
        }

        jdbc.update(
                "UPDATE mfa_credential SET status = 'ACTIVE', confirmed_at = now(), last_used_step = ?,"
                        + " updated_at = now(), version = version + 1 WHERE organization_id = ? AND id = ?",
                step.getAsLong(),
                orgId,
                credential.id());
        jdbc.update(
                "DELETE FROM mfa_recovery_code WHERE organization_id = ? AND mfa_credential_id = ?",
                orgId,
                credential.id());

        List<String> recoveryCodes = new ArrayList<>();
        for (int i = 0; i < RECOVERY_CODE_COUNT; i++) {
            String recoveryCode = generateRecoveryCode();
            recoveryCodes.add(recoveryCode);
            jdbc.update(
                    "INSERT INTO mfa_recovery_code (id, organization_id, mfa_credential_id, code_hash)"
                            + " VALUES (?, ?, ?, ?)",
                    Uuids.v7(),
                    orgId,
                    credential.id(),
                    passwordHasher.hash(recoveryCode));
        }
        return new EnrollResult("ACTIVE", null, null, recoveryCodes);
    }

    @Transactional
    public boolean verifyTotpCode(UUID orgId, UUID userId, String code) {
        if (code == null || !code.matches("^[0-9]{6}$")) {
            return false;
        }
        setTenantContext(orgId);
        List<Credential> credentials = loadCredentials(orgId, userId);
        if (credentials.isEmpty() || !"ACTIVE".equals(credentials.get(0).status())) {
            return false;
        }
        Credential credential = credentials.get(0);
        String secret = decryptSecret(credential);
        long lastUsedStep = credential.lastUsedStep() != null ? credential.lastUsedStep() : Long.MIN_VALUE;
        OptionalLong step = Totp.verify(secret, code, Instant.now(), lastUsedStep);
        if (step.isEmpty()) {
            return false;
        }
        int updated = jdbc.update(
                "UPDATE mfa_credential SET last_used_step = ?, updated_at = now()"
                        + " WHERE organization_id = ? AND id = ?"
                        + " AND (last_used_step IS NULL OR last_used_step < ?)",
                step.getAsLong(),
                orgId,
                credential.id(),
                step.getAsLong());
        return updated == 1;
    }

    @Transactional
    public boolean verifyRecoveryCode(UUID orgId, UUID userId, String recoveryCode) {
        if (recoveryCode == null) {
            return false;
        }
        String normalized = recoveryCode.trim().toUpperCase(Locale.ROOT).replaceAll("[^A-Z0-9]", "");
        if (normalized.isEmpty()) {
            return false;
        }
        setTenantContext(orgId);
        List<Credential> credentials = loadCredentials(orgId, userId);
        if (credentials.isEmpty() || !"ACTIVE".equals(credentials.get(0).status())) {
            return false;
        }
        UUID credentialId = credentials.get(0).id();
        List<RecoveryRow> rows = jdbc.query(
                "SELECT id, code_hash FROM mfa_recovery_code"
                        + " WHERE organization_id = ? AND mfa_credential_id = ? AND used_at IS NULL",
                (rs, rowNum) -> new RecoveryRow(rs.getObject("id", UUID.class), rs.getString("code_hash")),
                orgId,
                credentialId);
        for (RecoveryRow row : rows) {
            if (passwordHasher.matches(normalized, row.codeHash())) {
                int updated = jdbc.update(
                        "UPDATE mfa_recovery_code SET used_at = now()"
                                + " WHERE id = ? AND organization_id = ? AND used_at IS NULL",
                        row.id(),
                        orgId);
                if (updated == 1) {
                    return true;
                }
            }
        }
        return false;
    }

    private List<Credential> loadCredentials(UUID orgId, UUID userId) {
        return jdbc.query(
                "SELECT id, secret_encrypted, key_version, status, last_used_step FROM mfa_credential"
                        + " WHERE organization_id = ? AND user_id = ?",
                (rs, rowNum) -> new Credential(
                        rs.getObject("id", UUID.class),
                        java.util.Base64.getEncoder().encodeToString(rs.getBytes("secret_encrypted")),
                        rs.getInt("key_version"),
                        rs.getString("status"),
                        rs.getObject("last_used_step") != null ? rs.getLong("last_used_step") : null),
                orgId,
                userId);
    }

    private String decryptSecret(Credential credential) {
        byte[] encrypted = java.util.Base64.getDecoder().decode(credential.secretEncrypted());
        return new String(secretCipher.decrypt(credential.keyVersion(), encrypted), StandardCharsets.US_ASCII);
    }

    private String organizationName(UUID orgId) {
        List<String> names =
                jdbc.query("SELECT name FROM organization WHERE id = ?", (rs, rowNum) -> rs.getString("name"), orgId);
        return names.isEmpty() ? "Real Estate CRM" : names.get(0);
    }

    private static String generateRecoveryCode() {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < RECOVERY_CODE_LENGTH; i++) {
            sb.append(RECOVERY_ALPHABET.charAt(RANDOM.nextInt(RECOVERY_ALPHABET.length())));
        }
        return sb.toString();
    }

    private static String urlEncode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8).replace("+", "%20");
    }

    private void setTenantContext(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }
}
