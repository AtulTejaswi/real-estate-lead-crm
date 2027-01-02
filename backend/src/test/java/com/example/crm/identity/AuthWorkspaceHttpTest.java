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

/** Optional workspace login, workspace choice, generic errors and session lifetimes. */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class AuthWorkspaceHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";

    private static final UUID ACME_ID = UUID.fromString("11111111-1111-7111-8111-111111111111");
    private static final UUID BETA_ID = UUID.fromString("22222222-2222-7222-8222-222222222222");
    private static final UUID SOLO_USER_ID = UUID.fromString("33333333-3333-7333-8333-333333333333");
    private static final UUID MULTI_ACME_USER_ID = UUID.fromString("44444444-4444-7444-8444-444444444444");
    private static final UUID MULTI_BETA_USER_ID = UUID.fromString("55555555-5555-7555-8555-555555555555");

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
        ownerExecute("TRUNCATE TABLE audit_event, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization, auth_throttle CASCADE");
        ownerExecute("INSERT INTO organization (id, name, slug) VALUES "
                + "('%s', 'Acme Realty', 'acme-realty'), ('%s', 'Beta Homes', 'beta-homes')"
                        .formatted(ACME_ID, BETA_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, mfa_required)
                VALUES
                    ('%s', '%s', 'solo@acme.test', 'Solo Agent', '%s', 'ACTIVE', false),
                    ('%s', '%s', 'multi@test.test', 'Multi Agent', '%s', 'ACTIVE', false),
                    ('%s', '%s', 'multi@test.test', 'Multi Agent', '%s', 'ACTIVE', false)
                """.formatted(
                SOLO_USER_ID, ACME_ID, hash, MULTI_ACME_USER_ID, ACME_ID, hash, MULTI_BETA_USER_ID, BETA_ID, hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                """.formatted(
                        ACME_ID, SOLO_USER_ID,
                        ACME_ID, MULTI_ACME_USER_ID,
                        BETA_ID, MULTI_BETA_USER_ID));
    }

    @Test
    void emailAndPasswordOnlySignsInToASingleWorkspace() throws Exception {
        HttpResponse<String> response = post(
                "/api/v1/auth/login",
                "{\"email\":\"solo@acme.test\",\"password\":\"" + GOOD_PASSWORD + "\"}",
                null,
                "mobile");

        assertThat(response.statusCode()).isEqualTo(200);
        assertThat(response.body()).contains("\"mfaRequired\":false");
        assertThat(response.body()).contains("\"accessToken\"");
        assertThat(response.body()).contains("\"refreshToken\"");
        assertThat(ownerCount("SELECT count(*) FROM audit_event WHERE action = 'LOGIN_WORKSPACE_RESOLVED'"))
                .isEqualTo(1);
        // Audit details never contain the password or token.
        assertThat(ownerString(
                        "SELECT details::text FROM audit_event WHERE action = 'LOGIN_WORKSPACE_RESOLVED' LIMIT 1"))
                .doesNotContain(GOOD_PASSWORD)
                .contains("EMAIL");
    }

    @Test
    void sameEmailAndPasswordInTwoWorkspacesAsksForAWorkspaceAfterPasswordCheck() throws Exception {
        HttpResponse<String> response = post(
                "/api/v1/auth/login",
                "{\"email\":\"multi@test.test\",\"password\":\"" + GOOD_PASSWORD + "\"}",
                null,
                "mobile");

        assertThat(response.statusCode()).isEqualTo(200);
        assertThat(response.body()).contains("\"workspaceSelectionRequired\":true");
        assertThat(response.body()).contains("\"workspaceToken\"");
        assertThat(response.body()).contains("Acme Realty").contains("Beta Homes");
        assertThat(response.body()).doesNotContain("\"accessToken\"");
    }

    @Test
    void choosingAWorkspaceIssuesTheSessionForThatTenant() throws Exception {
        String login = post(
                        "/api/v1/auth/login",
                        "{\"email\":\"multi@test.test\",\"password\":\"" + GOOD_PASSWORD + "\"}",
                        null,
                        "mobile")
                .body();
        String workspaceToken = extractField(login, "workspaceToken");

        HttpResponse<String> chosen = post(
                "/api/v1/auth/workspace",
                "{\"workspaceToken\":\"" + workspaceToken + "\",\"organizationSlug\":\"beta-homes\"}",
                null,
                "mobile");

        assertThat(chosen.statusCode()).isEqualTo(200);
        assertThat(chosen.body()).contains("\"accessToken\"");
        String me = get("/api/v1/me", extractField(chosen.body(), "accessToken"));
        assertThat(me).contains("Beta Homes").contains("MANAGER");

        // The short-lived workspace token cannot be used twice.
        HttpResponse<String> replay = post(
                "/api/v1/auth/workspace",
                "{\"workspaceToken\":\"" + workspaceToken + "\",\"organizationSlug\":\"acme-realty\"}",
                null,
                "mobile");
        assertThat(replay.statusCode()).isEqualTo(401);
    }

    @Test
    void wrongPasswordGivesTheSameGenericErrorForKnownAndUnknownEmails() throws Exception {
        HttpResponse<String> known = post(
                "/api/v1/auth/login",
                "{\"email\":\"solo@acme.test\",\"password\":\"wrong password 123\"}",
                null,
                "mobile");
        HttpResponse<String> unknown = post(
                "/api/v1/auth/login",
                "{\"email\":\"nobody@acme.test\",\"password\":\"wrong password 123\"}",
                null,
                "mobile");

        assertThat(known.statusCode()).isEqualTo(401);
        assertThat(unknown.statusCode()).isEqualTo(401);
        assertThat(known.body()).contains("\"code\":\"INVALID_CREDENTIALS\"");
        assertThat(unknown.body()).contains("\"code\":\"INVALID_CREDENTIALS\"");
        assertThat(known.body()).isEqualTo(unknown.body());
    }

    @Test
    void repeatedFailuresAreRateLimited() throws Exception {
        HttpResponse<String> last = null;
        for (int i = 0; i < 6; i++) {
            last = post(
                    "/api/v1/auth/login",
                    "{\"email\":\"solo@acme.test\",\"password\":\"wrong password 123\"}",
                    null,
                    "mobile");
        }
        assertThat(last.statusCode()).isEqualTo(429);
        assertThat(last.body()).contains("\"code\":\"TOO_MANY_ATTEMPTS\"");
    }

    @Test
    void mobileSessionLastsThirtyDaysAndWebSessionLastsFourteenDays() throws Exception {
        HttpResponse<String> mobile = post(
                "/api/v1/auth/login",
                "{\"email\":\"solo@acme.test\",\"password\":\"" + GOOD_PASSWORD + "\"}",
                null,
                "mobile");
        assertThat(mobile.statusCode()).isEqualTo(200);
        assertThat(ownerCount("SELECT count(*) FROM refresh_session WHERE user_id = '" + SOLO_USER_ID
                        + "' AND expires_at > now() + interval '29 days' AND expires_at < now() + interval '31 days'"))
                .isEqualTo(1);

        HttpResponse<String> web = post(
                "/api/v1/auth/login",
                "{\"email\":\"solo@acme.test\",\"password\":\"" + GOOD_PASSWORD + "\"}",
                null,
                "web");
        assertThat(web.statusCode()).isEqualTo(200);
        assertThat(web.headers().allValues("set-cookie").toString()).contains("Max-Age=1209600");
        assertThat(ownerCount("SELECT count(*) FROM refresh_session WHERE user_id = '" + SOLO_USER_ID
                        + "' AND expires_at > now() + interval '13 days' AND expires_at < now() + interval '15 days'"))
                .isEqualTo(1);
    }

    private HttpResponse<String> post(String path, String body, String bearer, String clientType) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Content-Type", "application/json")
                .header("X-Client-Type", clientType)
                .POST(HttpRequest.BodyPublishers.ofString(body));
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private String get(String path, String bearer) throws Exception {
        HttpRequest request = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Authorization", "Bearer " + bearer)
                .GET()
                .build();
        return http.send(request, HttpResponse.BodyHandlers.ofString()).body();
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
