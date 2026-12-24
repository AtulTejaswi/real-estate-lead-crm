package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.example.crm.shared.web.ApiException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpStatus;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/**
 * S3 integration gate on PostgreSQL 18 with the runtime login under RLS: forgot returns the same
 * outcome for known and unknown accounts, reset tokens are single use and expire, reset revokes
 * sessions, and the password policy rejects weak passwords.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@Testcontainers(disabledWithoutDocker = true)
class PasswordResetTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final String NEW_PASSWORD = "another long unique passphrase 77";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111111");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222222");
    private static final UUID AGENT_ID = UUID.fromString("33333333-3333-7333-8333-333333333333");
    private static final UUID CURRENT_SESSION_ID = UUID.fromString("44444444-4444-7444-8444-444444444444");
    private static final UUID OTHER_SESSION_ID = UUID.fromString("55555555-5555-7555-8555-555555555555");
    private static final UUID FAMILY_ID = UUID.fromString("66666666-6666-7666-8666-666666666666");

    @Container
    static PostgreSQLContainer<?> postgres =
            new PostgreSQLContainer<>(DockerImageName.parse("postgres:18")).withInitScript("db/test-roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "crm_app");
        registry.add("spring.datasource.password", () -> "crm_app_test");
        registry.add("spring.flyway.user", () -> "crm_owner");
        registry.add("spring.flyway.password", () -> OWNER_PASSWORD);
    }

    @Autowired
    AuthService authService;

    @Autowired
    PasswordHasher passwordHasher;

    @BeforeEach
    void seed() {
        String hash = passwordHasher.hash(GOOD_PASSWORD);
        ownerExecute("TRUNCATE TABLE audit_event, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
        ownerExecute("INSERT INTO organization (id, name, slug) VALUES ('%s', 'Acme Realty', 'acme-realty')"
                .formatted(ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status)
                VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE')
                """.formatted(ADMIN_ID, ORG_ID, hash, AGENT_ID, ORG_ID, hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(ORG_ID, ADMIN_ID, ORG_ID, AGENT_ID));
        com.example.crm.shared.security.TenantTransactionManager.clearCurrentOrganization();
    }

    @Test
    void forgotPasswordHasSameOutcomeForKnownAndUnknownAccounts() {
        authService.forgotPassword("acme-realty", "nobody@acme.test");
        assertThat(ownerCount("SELECT count(*) FROM one_time_token WHERE purpose = 'PASSWORD_RESET'"))
                .isZero();

        authService.forgotPassword("acme-realty", "agent@acme.test");
        assertThat(ownerCount("SELECT count(*) FROM one_time_token WHERE purpose = 'PASSWORD_RESET'"))
                .isEqualTo(1);

        // Unknown organisation is also silent and writes no token.
        authService.forgotPassword("no-such-org", "agent@acme.test");
        assertThat(ownerCount("SELECT count(*) FROM one_time_token")).isEqualTo(1);
    }

    @Test
    void adminResetLinkIsSingleUseAndChangesPassword() {
        String token = adminResetLinkToken();

        assertThat(authService.resetPassword(token, NEW_PASSWORD)).isEqualTo(AuthService.PasswordResetResult.OK);
        assertThat(passwordMatches(AGENT_ID, NEW_PASSWORD)).isTrue();
        assertThat(passwordMatches(AGENT_ID, GOOD_PASSWORD)).isFalse();

        // Second use of the same token fails.
        assertThat(authService.resetPassword(token, "yet another long passphrase 88"))
                .isEqualTo(AuthService.PasswordResetResult.INVALID_TOKEN);
    }

    @Test
    void expiredResetTokenIsRejected() {
        String token = adminResetLinkToken();
        ownerExecute("UPDATE one_time_token SET created_at = now() - interval '2 hours', "
                + "expires_at = now() - interval '1 hour' WHERE purpose = 'ADMIN_RESET'");

        assertThat(authService.resetPassword(token, NEW_PASSWORD))
                .isEqualTo(AuthService.PasswordResetResult.INVALID_TOKEN);
        assertThat(passwordMatches(AGENT_ID, GOOD_PASSWORD)).isTrue();
    }

    @Test
    void resetRevokesAllSessionsAndRejectsWeakPasswords() {
        seedSessions("a", "b");
        String token = adminResetLinkToken();

        // Weak passwords fail the policy and do not consume the token.
        assertThat(authService.resetPassword(token, "a".repeat(11)))
                .isEqualTo(AuthService.PasswordResetResult.WEAK_PASSWORD);
        // Entry present in the bundled common-password blocklist.
        assertThat(authService.resetPassword(token, "films+pic+galeries"))
                .isEqualTo(AuthService.PasswordResetResult.WEAK_PASSWORD);

        assertThat(authService.resetPassword(token, NEW_PASSWORD)).isEqualTo(AuthService.PasswordResetResult.OK);
        assertThat(ownerCount("SELECT count(*) FROM refresh_session WHERE user_id = '%s' AND revoked_at IS NOT NULL"
                        .formatted(AGENT_ID)))
                .isEqualTo(2);
        assertThat(ownerCount("SELECT token_version FROM user_account WHERE id = '%s'".formatted(AGENT_ID)))
                .isEqualTo(1);
    }

    @Test
    void changePasswordRequiresCurrentPasswordAndRevokesOtherSessions() {
        seedSessions("c", "d");

        assertThat(authService.changePassword(AGENT_ID, ORG_ID, CURRENT_SESSION_ID, "wrong current", NEW_PASSWORD))
                .isEqualTo(AuthService.PasswordChangeResult.INVALID_CURRENT_PASSWORD);
        assertThat(authService.changePassword(AGENT_ID, ORG_ID, CURRENT_SESSION_ID, GOOD_PASSWORD, "short"))
                .isEqualTo(AuthService.PasswordChangeResult.WEAK_PASSWORD);

        assertThat(authService.changePassword(AGENT_ID, ORG_ID, CURRENT_SESSION_ID, GOOD_PASSWORD, NEW_PASSWORD))
                .isEqualTo(AuthService.PasswordChangeResult.OK);
        assertThat(passwordMatches(AGENT_ID, NEW_PASSWORD)).isTrue();
        assertThat(ownerCount("SELECT count(*) FROM refresh_session WHERE id = '%s' AND revoked_at IS NULL"
                        .formatted(CURRENT_SESSION_ID)))
                .isEqualTo(1);
        assertThat(ownerCount("SELECT count(*) FROM refresh_session WHERE id = '%s' AND revoked_at IS NULL"
                        .formatted(OTHER_SESSION_ID)))
                .isZero();
    }

    @Test
    void nonAdminCannotIssueResetLinkAndMissingUserIs404() {
        assertThatThrownBy(() -> authService.adminResetLink(AGENT_ID, ORG_ID, ADMIN_ID))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> assertThat(((ApiException) e).getStatus()).isEqualTo(HttpStatus.FORBIDDEN));
        assertThatThrownBy(() -> authService.adminResetLink(ADMIN_ID, ORG_ID, UUID.randomUUID()))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> assertThat(((ApiException) e).getStatus()).isEqualTo(HttpStatus.NOT_FOUND));
    }

    private String adminResetLinkToken() {
        AuthService.ResetLink link = authService.adminResetLink(ADMIN_ID, ORG_ID, AGENT_ID);
        assertThat(link.expiresAt()).isNotNull();
        assertThat(link.resetLink()).startsWith("http://localhost:5173/reset-password?token=");
        return link.resetLink().substring(link.resetLink().indexOf("token=") + "token=".length());
    }

    private void seedSessions(String hashA, String hashB) {
        ownerExecute("""
                INSERT INTO refresh_session
                    (id, organization_id, user_id, family_id, token_hash, device_name, created_at, expires_at)
                VALUES
                    ('%s', '%s', '%s', '%s', '%s', 'Current', now(), now() + interval '1 day'),
                    ('%s', '%s', '%s', '%s', '%s', 'Other', now(), now() + interval '1 day')
                """.formatted(
                        CURRENT_SESSION_ID,
                        ORG_ID,
                        AGENT_ID,
                        FAMILY_ID,
                        hashA.repeat(64),
                        OTHER_SESSION_ID,
                        ORG_ID,
                        AGENT_ID,
                        FAMILY_ID,
                        hashB.repeat(64)));
    }

    private boolean passwordMatches(UUID userId, String password) {
        String hash = ownerString("SELECT password_hash FROM user_account WHERE id = '%s'".formatted(userId));
        return passwordHasher.matches(password, hash);
    }

    private void ownerExecute(String sql) {
        try (Connection owner = ownerConnection();
                Statement statement = owner.createStatement()) {
            statement.execute(sql);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private int ownerCount(String sql) {
        try (Connection owner = ownerConnection();
                PreparedStatement statement = owner.prepareStatement(sql);
                ResultSet rs = statement.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private String ownerString(String sql) {
        try (Connection owner = ownerConnection();
                PreparedStatement statement = owner.prepareStatement(sql);
                ResultSet rs = statement.executeQuery()) {
            rs.next();
            return rs.getString(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private Connection ownerConnection() throws Exception {
        return DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
    }
}
