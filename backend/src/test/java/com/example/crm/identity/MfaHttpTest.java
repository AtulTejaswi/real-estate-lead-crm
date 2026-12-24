package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/** S5 HTTP tests for TOTP MFA enrolment, challenge verification and recovery codes (AUTH-07). */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class MfaHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111111");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222222");
    private static final UUID AGENT_ID = UUID.fromString("33333333-3333-7333-8333-333333333333");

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

    @LocalServerPort
    int port;

    @Autowired
    PasswordHasher passwordHasher;

    private final HttpClient http = HttpClient.newHttpClient();

    @BeforeEach
    void seed() {
        String hash = passwordHasher.hash(GOOD_PASSWORD);
        ownerExecute("TRUNCATE TABLE audit_event, auth_throttle, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
        ownerExecute("INSERT INTO organization (id, name, slug) VALUES ('%s', 'Acme Realty', 'acme-realty')"
                .formatted(ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, mfa_required)
                VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', true),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', false)
                """.formatted(ADMIN_ID, ORG_ID, hash, AGENT_ID, ORG_ID, hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                """.formatted(ORG_ID, ADMIN_ID, ORG_ID, AGENT_ID));
    }

    @Test
    void adminEnrolsMfaThenVerifiesWithTotpAndSingleUseRecoveryCodes() throws Exception {
        // Login as Admin without active MFA: token is restricted to /me and /me/mfa.
        HttpResponse<String> login = login("admin@acme.test");
        assertThat(login.statusCode()).isEqualTo(200);
        assertThat(login.body()).contains("\"mfaRequired\":false");
        assertThat(login.body()).contains("\"mfaEnabled\":false");
        assertThat(login.body()).contains("\"mfaRequired\":true");
        String restrictedToken = extractField(login.body(), "accessToken");
        String refreshToken = extractField(login.body(), "refreshToken");
        assertThat(restrictedToken).isNotBlank();
        assertThat(refreshToken).isNotBlank();

        HttpResponse<String> blocked = get("/api/v1/users", restrictedToken);
        assertThat(blocked.statusCode()).isEqualTo(403);
        assertThat(blocked.body()).contains("\"code\":\"MFA_REQUIRED\"");

        HttpResponse<String> me = get("/api/v1/me", restrictedToken);
        assertThat(me.statusCode()).isEqualTo(200);
        assertThat(me.body()).contains("admin@acme.test");

        // Begin enrolment.
        HttpResponse<String> begin = post(
                "/api/v1/me/mfa",
                "{\"action\":\"begin\",\"currentPassword\":\"" + GOOD_PASSWORD + "\"}",
                restrictedToken);
        assertThat(begin.statusCode()).isEqualTo(200);
        assertThat(begin.body()).contains("\"status\":\"PENDING\"");
        String secret = extractField(begin.body(), "secret");
        assertThat(secret).isNotBlank();
        assertThat(extractField(begin.body(), "otpAuthUri")).startsWith("otpauth://totp/");

        // Wrong code does not activate MFA.
        long step = Instant.now().getEpochSecond() / 30;
        String currentCode = Totp.code(secret, step);
        String wrongCode = currentCode.equals("000000") ? "111111" : "000000";
        HttpResponse<String> wrongConfirm = post(
                "/api/v1/me/mfa",
                "{\"action\":\"confirm\",\"currentPassword\":\"" + GOOD_PASSWORD + "\",\"code\":\"" + wrongCode + "\"}",
                restrictedToken);
        assertThat(wrongConfirm.statusCode()).isEqualTo(400);
        assertThat(wrongConfirm.body()).contains("\"code\":\"INVALID_CODE\"");

        // Confirm with the current TOTP code; recovery codes are shown once.
        HttpResponse<String> confirm = post(
                "/api/v1/me/mfa",
                "{\"action\":\"confirm\",\"currentPassword\":\""
                        + GOOD_PASSWORD
                        + "\",\"code\":\""
                        + currentCode
                        + "\"}",
                restrictedToken);
        assertThat(confirm.statusCode()).isEqualTo(200);
        assertThat(confirm.body()).contains("\"status\":\"ACTIVE\"");
        List<String> recoveryCodes = extractRecoveryCodes(confirm.body());
        assertThat(recoveryCodes).hasSize(10).doesNotHaveDuplicates();

        // Secret is stored encrypted, and recovery codes are stored hashed.
        String storedSecret =
                ownerString("SELECT encode(secret_encrypted, 'escape') FROM mfa_credential WHERE user_id = '%s'"
                        .formatted(ADMIN_ID));
        assertThat(storedSecret).isNotEqualTo(secret);
        String storedHash = ownerString("SELECT code_hash FROM mfa_recovery_code ORDER BY created_at LIMIT 1");
        assertThat(storedHash).doesNotContain(recoveryCodes.get(0));
        assertThat(ownerCount("SELECT count(*) FROM mfa_credential WHERE status = 'ACTIVE'"))
                .isEqualTo(1);
        assertThat(ownerCount("SELECT count(*) FROM mfa_recovery_code WHERE used_at IS NULL"))
                .isEqualTo(10);

        // Refresh replaces the restricted token with a full token after enrolment.
        HttpResponse<String> refreshed =
                post("/api/v1/auth/refresh", "{\"refreshToken\":\"" + refreshToken + "\"}", null);
        assertThat(refreshed.statusCode()).isEqualTo(200);
        String fullToken = extractField(refreshed.body(), "accessToken");
        HttpResponse<String> users = get("/api/v1/users", fullToken);
        assertThat(users.statusCode()).isEqualTo(200);

        // Next login requires an MFA challenge.
        HttpResponse<String> secondLogin = login("admin@acme.test");
        assertThat(secondLogin.statusCode()).isEqualTo(200);
        assertThat(secondLogin.body()).contains("\"mfaRequired\":true");
        String mfaToken = extractField(secondLogin.body(), "mfaToken");
        assertThat(mfaToken).isNotBlank();

        // Wrong TOTP code is rejected.
        HttpResponse<String> wrongVerify = post(
                "/api/v1/auth/mfa/verify", "{\"mfaToken\":\"" + mfaToken + "\",\"code\":\"" + wrongCode + "\"}", null);
        assertThat(wrongVerify.statusCode()).isEqualTo(401);
        assertThat(wrongVerify.body()).contains("\"code\":\"INVALID_MFA_CODE\"");

        // The step used during enrolment cannot be replayed.
        HttpResponse<String> replayStep = post(
                "/api/v1/auth/mfa/verify",
                "{\"mfaToken\":\"" + mfaToken + "\",\"code\":\"" + currentCode + "\"}",
                null);
        assertThat(replayStep.statusCode()).isEqualTo(401);

        // The next step is accepted (within +/-1 step).
        String nextCode = Totp.code(secret, step + 1);
        HttpResponse<String> verified = post(
                "/api/v1/auth/mfa/verify", "{\"mfaToken\":\"" + mfaToken + "\",\"code\":\"" + nextCode + "\"}", null);
        assertThat(verified.statusCode()).isEqualTo(200);
        assertThat(verified.body()).contains("\"mfaRequired\":false");
        assertThat(extractField(verified.body(), "accessToken")).isNotBlank();

        // A used challenge token cannot be reused.
        HttpResponse<String> reusedChallenge = post(
                "/api/v1/auth/mfa/verify", "{\"mfaToken\":\"" + mfaToken + "\",\"code\":\"" + nextCode + "\"}", null);
        assertThat(reusedChallenge.statusCode()).isEqualTo(401);
        assertThat(reusedChallenge.body()).contains("\"code\":\"INVALID_MFA_TOKEN\"");

        // A recovery code works once.
        String recoveryChallenge = extractField(login("admin@acme.test").body(), "mfaToken");
        HttpResponse<String> recoveryOk = post(
                "/api/v1/auth/mfa/verify",
                "{\"mfaToken\":\"" + recoveryChallenge + "\",\"recoveryCode\":\"" + recoveryCodes.get(0) + "\"}",
                null);
        assertThat(recoveryOk.statusCode()).isEqualTo(200);

        String recoveryChallenge2 = extractField(login("admin@acme.test").body(), "mfaToken");
        HttpResponse<String> recoveryReused = post(
                "/api/v1/auth/mfa/verify",
                "{\"mfaToken\":\"" + recoveryChallenge2 + "\",\"recoveryCode\":\"" + recoveryCodes.get(0) + "\"}",
                null);
        assertThat(recoveryReused.statusCode()).isEqualTo(401);

        HttpResponse<String> secondRecovery = post(
                "/api/v1/auth/mfa/verify",
                "{\"mfaToken\":\"" + recoveryChallenge2 + "\",\"recoveryCode\":\"" + recoveryCodes.get(1) + "\"}",
                null);
        assertThat(secondRecovery.statusCode()).isEqualTo(200);
        assertThat(ownerCount("SELECT count(*) FROM mfa_recovery_code WHERE used_at IS NOT NULL"))
                .isEqualTo(2);
    }

    @Test
    void agentWithoutMfaGetsFullTokenAndEnrolmentNeedsCurrentPassword() throws Exception {
        HttpResponse<String> login = login("agent@acme.test");
        assertThat(login.statusCode()).isEqualTo(200);
        String token = extractField(login.body(), "accessToken");
        assertThat(login.body()).contains("\"mfaRequired\":false");
        assertThat(extractField(login.body(), "email")).isEqualTo("agent@acme.test");

        HttpResponse<String> me = get("/api/v1/me", token);
        assertThat(me.statusCode()).isEqualTo(200);
        assertThat(me.body()).contains("\"mfaEnabled\":false");

        HttpResponse<String> wrongPassword =
                post("/api/v1/me/mfa", "{\"action\":\"begin\",\"currentPassword\":\"not my password\"}", token);
        assertThat(wrongPassword.statusCode()).isEqualTo(400);
        assertThat(wrongPassword.body()).contains("\"code\":\"INVALID_CURRENT_PASSWORD\"");

        HttpResponse<String> badVerify =
                post("/api/v1/auth/mfa/verify", "{\"mfaToken\":\"\",\"code\":\"123456\"}", null);
        assertThat(badVerify.statusCode()).isEqualTo(400);

        HttpResponse<String> wrongLogin = post(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"agent@acme.test\",\"password\":\"wrong\"}",
                null);
        assertThat(wrongLogin.statusCode()).isEqualTo(401);
    }

    private HttpResponse<String> login(String email) throws Exception {
        return post(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"" + email + "\",\"password\":\"" + GOOD_PASSWORD
                        + "\"}",
                null);
    }

    private HttpResponse<String> post(String path, String body, String bearer) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(body));
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private HttpResponse<String> get(String path, String bearer) throws Exception {
        HttpRequest request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Authorization", "Bearer " + bearer)
                .GET()
                .build();
        return http.send(request, HttpResponse.BodyHandlers.ofString());
    }

    private static String extractField(String json, String field) {
        String search = "\"" + field + "\":\"";
        int start = json.indexOf(search);
        if (start < 0) {
            return "";
        }
        start += search.length();
        int end = json.indexOf("\"", start);
        return json.substring(start, end);
    }

    private static List<String> extractRecoveryCodes(String json) {
        List<String> codes = new ArrayList<>();
        int index = json.indexOf("\"recoveryCodes\"");
        if (index < 0) {
            return codes;
        }
        String array = json.substring(json.indexOf('[', index) + 1, json.indexOf(']', index));
        Matcher matcher = Pattern.compile("\"([^\"]+)\"").matcher(array);
        while (matcher.find()) {
            codes.add(matcher.group(1));
        }
        return codes;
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
