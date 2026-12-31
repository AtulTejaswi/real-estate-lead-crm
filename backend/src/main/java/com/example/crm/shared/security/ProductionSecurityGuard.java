package com.example.crm.shared.security;

import java.util.Base64;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/**
 * Refuses to start the production profile with the local example secrets. All secrets must be real
 * random values from the host secret store (see docs/runbooks/staging-deploy.md).
 */
@Component
@Profile("prod")
public class ProductionSecurityGuard {

    static final String DEFAULT_JWT_SECRET = "integration-test-jwt-secret-32-bytes-long!";
    static final String DEFAULT_SIGNING_KEY = "integration-test-files-signing-key-32-bytes!";
    static final String DEFAULT_MFA_KEY = "MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=";
    static final String DEFAULT_FILES_KEY = DEFAULT_MFA_KEY;

    public ProductionSecurityGuard(
            @Value("${crm.auth.jwt-secret}") String jwtSecret,
            @Value("${crm.files.signing-key}") String signingKey,
            @Value("${crm.auth.mfa-encryption-key}") String mfaKey,
            @Value("${crm.files.encryption-key}") String filesKey,
            @Value("${crm.files.scanner:clamav}") String scanner,
            @Value("${crm.auth.web-base-url}") String webBaseUrl,
            @Value("${crm.mail.host:}") String mailHost,
            @Value("${crm.mail.from:}") String mailFrom) {
        validate(jwtSecret, signingKey, mfaKey, filesKey, scanner, webBaseUrl, mailHost, mailFrom);
    }

    static void validate(
            String jwtSecret,
            String signingKey,
            String mfaKey,
            String filesKey,
            String scanner,
            String webBaseUrl,
            String mailHost,
            String mailFrom) {
        requireStrongSecret("crm.auth.jwt-secret (AUTH_JWT_SECRET)", jwtSecret, DEFAULT_JWT_SECRET, 32);
        requireStrongSecret("crm.files.signing-key (FILES_SIGNING_KEY)", signingKey, DEFAULT_SIGNING_KEY, 32);
        requireBase64Key("crm.auth.mfa-encryption-key (MFA_ENCRYPTION_KEY)", mfaKey, DEFAULT_MFA_KEY);
        requireBase64Key("crm.files.encryption-key (FILES_ENCRYPTION_KEY)", filesKey, DEFAULT_FILES_KEY);
        if (!"clamav".equalsIgnoreCase(scanner == null ? "" : scanner.strip())) {
            throw new IllegalStateException("crm.files.scanner must be clamav in production.");
        }
        if (webBaseUrl == null || !webBaseUrl.strip().startsWith("https://")) {
            throw new IllegalStateException("crm.auth.web-base-url (WEB_BASE_URL) must use https in production.");
        }
        if (mailHost == null || mailHost.isBlank() || mailHost.contains("change-me")) {
            throw new IllegalStateException(
                    "crm.mail.host (MAIL_HOST) must be configured in production so account emails are delivered.");
        }
        if (mailFrom == null || !mailFrom.contains("@") || mailFrom.contains("change-me")) {
            throw new IllegalStateException("crm.mail.from (MAIL_FROM) must be a real sender address in production.");
        }
    }

    private static void requireStrongSecret(String name, String value, String defaultValue, int minLength) {
        String clean = value == null ? "" : value.strip();
        if (clean.length() < minLength
                || clean.equals(defaultValue)
                || clean.contains("integration-test")
                || clean.contains("change-me")
                || clean.contains("example")) {
            throw new IllegalStateException(name + " must be a strong random value in production.");
        }
        if (clean.startsWith("MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=")) {
            throw new IllegalStateException(name + " must be a strong random value in production.");
        }
    }

    private static void requireBase64Key(String name, String value, String defaultValue) {
        String clean = value == null ? "" : value.strip();
        if (clean.isEmpty() || clean.equals(defaultValue)) {
            throw new IllegalStateException(name + " must be a random 32-byte base64 key in production.");
        }
        try {
            byte[] decoded = Base64.getDecoder().decode(clean);
            if (decoded.length != 32) {
                throw new IllegalStateException(name + " must be a random 32-byte base64 key in production.");
            }
        } catch (IllegalArgumentException e) {
            throw new IllegalStateException(name + " must be a random 32-byte base64 key in production.");
        }
    }
}
