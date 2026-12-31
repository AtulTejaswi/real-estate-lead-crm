package com.example.crm.shared.security;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import org.junit.jupiter.api.Test;

class ProductionSecurityGuardTest {

    private static final String KEY_32 =
            Base64.getEncoder().encodeToString("fedcba9876543210fedcba9876543210".getBytes(StandardCharsets.UTF_8));
    private static final String JWT = "jwt-secret-value-for-test-that-is-long-enough-1234567890";
    private static final String SIGN = "files-signing-value-for-test-that-is-long-enough-12345";
    private static final String MAIL_HOST = "smtp.example.com";
    private static final String MAIL_FROM = "no-reply@example.com";

    @Test
    void acceptsStrongProductionSecrets() {
        assertThatCode(() -> ProductionSecurityGuard.validate(
                        JWT, SIGN, KEY_32, KEY_32, "clamav", "https://crm.example.com", MAIL_HOST, MAIL_FROM))
                .doesNotThrowAnyException();
    }

    @Test
    void rejectsDefaultOrWeakSecretsAndNonHttpsBaseUrl() {
        assertThatThrownBy(() -> ProductionSecurityGuard.validate(
                        ProductionSecurityGuard.DEFAULT_JWT_SECRET,
                        SIGN,
                        KEY_32,
                        KEY_32,
                        "clamav",
                        "https://crm.test",
                        MAIL_HOST,
                        MAIL_FROM))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("AUTH_JWT_SECRET");
        assertThatThrownBy(() -> ProductionSecurityGuard.validate(
                        JWT,
                        "change-me-local-only",
                        KEY_32,
                        KEY_32,
                        "clamav",
                        "https://crm.test",
                        MAIL_HOST,
                        MAIL_FROM))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("FILES_SIGNING_KEY");
        assertThatThrownBy(() -> ProductionSecurityGuard.validate(
                        JWT,
                        SIGN,
                        ProductionSecurityGuard.DEFAULT_MFA_KEY,
                        KEY_32,
                        "clamav",
                        "https://crm.test",
                        MAIL_HOST,
                        MAIL_FROM))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("MFA_ENCRYPTION_KEY");
        assertThatThrownBy(() -> ProductionSecurityGuard.validate(
                        JWT, SIGN, KEY_32, "not-base64!!", "clamav", "https://crm.test", MAIL_HOST, MAIL_FROM))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("FILES_ENCRYPTION_KEY");
        assertThatThrownBy(() -> ProductionSecurityGuard.validate(
                        JWT, SIGN, KEY_32, KEY_32, "stub", "https://crm.test", MAIL_HOST, MAIL_FROM))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("clamav");
        assertThatThrownBy(() -> ProductionSecurityGuard.validate(
                        JWT, SIGN, KEY_32, KEY_32, "clamav", "http://crm.test", MAIL_HOST, MAIL_FROM))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("https");
    }

    @Test
    void rejectsMissingMailConfiguration() {
        assertThatThrownBy(() -> ProductionSecurityGuard.validate(
                        JWT, SIGN, KEY_32, KEY_32, "clamav", "https://crm.test", "", MAIL_FROM))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("MAIL_HOST");
        assertThatThrownBy(() -> ProductionSecurityGuard.validate(
                        JWT, SIGN, KEY_32, KEY_32, "clamav", "https://crm.test", MAIL_HOST, "not-an-email"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("MAIL_FROM");
    }
}
