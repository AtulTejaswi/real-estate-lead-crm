package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.crm.shared.security.JwtService;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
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
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/** S3 HTTP contract tests on the real servlet stack with PostgreSQL 18 and RLS. */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class AuthPasswordHttpTest {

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

    @LocalServerPort
    int port;

    @Autowired
    JwtService jwtService;

    @Autowired
    PasswordHasher passwordHasher;

    private final HttpClient http = HttpClient.newHttpClient();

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
                        "a".repeat(64),
                        OTHER_SESSION_ID,
                        ORG_ID,
                        AGENT_ID,
                        FAMILY_ID,
                        "b".repeat(64)));
    }

    @Test
    void forgotReturns202WithEmptyBodyForKnownAndUnknownAccounts() throws Exception {
        HttpResponse<String> known = post(
                "/api/v1/auth/password/forgot",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"agent@acme.test\"}",
                null);
        HttpResponse<String> unknown = post(
                "/api/v1/auth/password/forgot",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"nobody@acme.test\"}",
                null);
        HttpResponse<String> badSlug = post(
                "/api/v1/auth/password/forgot",
                "{\"organizationSlug\":\"no-such\",\"email\":\"agent@acme.test\"}",
                null);

        assertThat(known.statusCode()).isEqualTo(202);
        assertThat(unknown.statusCode()).isEqualTo(202);
        assertThat(badSlug.statusCode()).isEqualTo(202);
        assertThat(known.body()).isEmpty();
        assertThat(unknown.body()).isEmpty();
        assertThat(badSlug.body()).isEmpty();
        assertThat(ownerCount("SELECT count(*) FROM one_time_token WHERE purpose = 'PASSWORD_RESET'"))
                .isEqualTo(1);
    }

    @Test
    void forgotResolvesTheWorkspaceFromEmailWhenSlugIsOmitted() throws Exception {
        HttpResponse<String> response = post("/api/v1/auth/password/forgot", "{\"email\":\"agent@acme.test\"}", null);
        assertThat(response.statusCode()).isEqualTo(202);
        assertThat(ownerCount("SELECT count(*) FROM one_time_token WHERE purpose = 'PASSWORD_RESET'"))
                .isEqualTo(1);
        HttpResponse<String> missing = post("/api/v1/auth/password/forgot", "{}", null);
        assertThat(missing.statusCode()).isEqualTo(400);
        assertThat(missing.body()).contains("\"code\":\"VALIDATION_FAILED\"");
    }

    @Test
    void adminResetLinkAndResetFlowOverHttp() throws Exception {
        String adminToken = jwtService.generateAccessToken(ADMIN_ID, ORG_ID, "ADMIN", 0, UUID.randomUUID());
        HttpResponse<String> linkResponse = post("/api/v1/users/" + AGENT_ID + "/reset-link", "{}", adminToken);
        assertThat(linkResponse.statusCode()).isEqualTo(200);
        String resetLink = extractField(linkResponse.body(), "resetLink");
        String token = resetLink.substring(resetLink.indexOf("token=") + "token=".length());

        // Weak password returns 422 and does not consume the token.
        HttpResponse<String> weak =
                post("/api/v1/auth/password/reset", "{\"token\":\"" + token + "\",\"newPassword\":\"short\"}", null);
        assertThat(weak.statusCode()).isEqualTo(422);

        HttpResponse<String> ok = post(
                "/api/v1/auth/password/reset",
                "{\"token\":\"" + token + "\",\"newPassword\":\"" + NEW_PASSWORD + "\"}",
                null);
        assertThat(ok.statusCode()).isEqualTo(204);
        assertThat(ownerString("SELECT password_hash FROM user_account WHERE id = '%s'".formatted(AGENT_ID)))
                .isNotNull();
        assertThat(passwordMatches(AGENT_ID, NEW_PASSWORD)).isTrue();

        HttpResponse<String> reuse = post(
                "/api/v1/auth/password/reset",
                "{\"token\":\"" + token + "\",\"newPassword\":\"" + NEW_PASSWORD + "\"}",
                null);
        assertThat(reuse.statusCode()).isEqualTo(400);
        assertThat(reuse.body()).contains("\"code\":\"INVALID_TOKEN\"");
    }

    @Test
    void mePasswordOverHttpRequiresCurrentPasswordAndRevokesOtherSessions() throws Exception {
        String agentToken = jwtService.generateAccessToken(AGENT_ID, ORG_ID, "AGENT", 0, CURRENT_SESSION_ID);
        HttpResponse<String> unauthenticated =
                post("/api/v1/me/password", "{\"currentPassword\":\"x\",\"newPassword\":\"y\"}", null);
        assertThat(unauthenticated.statusCode()).isEqualTo(401);

        HttpResponse<String> wrong = post(
                "/api/v1/me/password",
                "{\"currentPassword\":\"wrong current\",\"newPassword\":\"" + NEW_PASSWORD + "\"}",
                agentToken);
        assertThat(wrong.statusCode()).isEqualTo(400);
        assertThat(wrong.body()).contains("\"code\":\"INVALID_CURRENT_PASSWORD\"");

        HttpResponse<String> weak = post(
                "/api/v1/me/password",
                "{\"currentPassword\":\"" + GOOD_PASSWORD + "\",\"newPassword\":\"short\"}",
                agentToken);
        assertThat(weak.statusCode()).isEqualTo(422);

        HttpResponse<String> ok = post(
                "/api/v1/me/password",
                "{\"currentPassword\":\"" + GOOD_PASSWORD + "\",\"newPassword\":\"" + NEW_PASSWORD + "\"}",
                agentToken);
        assertThat(ok.statusCode()).isEqualTo(204);
        assertThat(passwordMatches(AGENT_ID, NEW_PASSWORD)).isTrue();
        assertThat(ownerCount("SELECT count(*) FROM refresh_session WHERE id = '%s' AND revoked_at IS NULL"
                        .formatted(CURRENT_SESSION_ID)))
                .isEqualTo(1);
        assertThat(ownerCount("SELECT count(*) FROM refresh_session WHERE id = '%s' AND revoked_at IS NULL"
                        .formatted(OTHER_SESSION_ID)))
                .isZero();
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
