package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.crm.shared.security.JwtService;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.util.LinkedHashMap;
import java.util.Map;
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

/**
 * M-1 web session CSRF gate: web refresh, logout and logout-all require the X-CSRF-Token header
 * bound to the refresh cookie, and refresh cookies use SameSite=Strict.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class WebSessionCsrfTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";
    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111141");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222501");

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
        ownerExecute("TRUNCATE TABLE audit_event, auth_throttle, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
        ownerExecute("INSERT INTO organization (id, name, slug) VALUES ('%s', 'Acme Realty', 'acme-realty')"
                .formatted(ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status)
                VALUES ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE')
                """.formatted(ADMIN_ID, ORG_ID, hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                """.formatted(ORG_ID, ADMIN_ID));
    }

    @Test
    void webRefreshRequiresCsrfHeaderAndSetsStrictCookies() throws Exception {
        HttpResponse<String> login = login("web");
        assertThat(login.statusCode()).isEqualTo(200);
        assertThat(login.body()).doesNotContain("\"refreshToken\"");

        Map<String, String> first = setCookies(login);
        String firstRefresh = cookieValue(first, "refresh_token");
        String firstCsrf = cookieValue(first, "csrf_token");
        assertRefreshCookie(first.get("refresh_token"), firstRefresh, false);
        assertCsrfCookie(first.get("csrf_token"), false);
        assertThat(firstCsrf).isEqualTo(jwtService.generateCsrfToken(firstRefresh));

        String cookie1 = cookiePair(first.get("refresh_token"));
        HttpResponse<String> missingHeader = webPost("/api/v1/auth/refresh", cookie1, null, "web");
        assertCsrfRejected(missingHeader);

        HttpResponse<String> wrongHeader = webPost("/api/v1/auth/refresh", cookie1, "wrong-csrf", "web");
        assertCsrfRejected(wrongHeader);

        // A cookie request without X-Client-Type must not fall back to the mobile body flow.
        HttpResponse<String> defaultClientType = webPost("/api/v1/auth/refresh", cookie1, null, null);
        assertCsrfRejected(defaultClientType);

        HttpResponse<String> refreshed = webPost("/api/v1/auth/refresh", cookie1, firstCsrf, "web");
        assertThat(refreshed.statusCode()).as(refreshed.body()).isEqualTo(200);
        assertThat(refreshed.body()).contains("\"accessToken\"").doesNotContain("\"refreshToken\"");

        Map<String, String> second = setCookies(refreshed);
        String secondRefresh = cookieValue(second, "refresh_token");
        String secondCsrf = cookieValue(second, "csrf_token");
        assertThat(secondRefresh).isNotBlank().isNotEqualTo(firstRefresh);
        assertThat(secondCsrf)
                .isEqualTo(jwtService.generateCsrfToken(secondRefresh))
                .isNotEqualTo(firstCsrf);
        assertRefreshCookie(second.get("refresh_token"), secondRefresh, false);
        assertCsrfCookie(second.get("csrf_token"), false);

        // The old CSRF token no longer matches the rotated refresh cookie.
        String cookie2 = cookiePair(second.get("refresh_token"));
        assertCsrfRejected(webPost("/api/v1/auth/refresh", cookie2, firstCsrf, "web"));

        // Mobile body refresh does not need a CSRF header.
        HttpResponse<String> mobileLogin = login(null);
        assertThat(mobileLogin.statusCode()).isEqualTo(200);
        String mobileRefresh = field(mobileLogin.body(), "refreshToken");
        assertThat(mobileRefresh).isNotBlank();
        HttpResponse<String> mobileRefreshed = postJson(
                "/api/v1/auth/refresh",
                "{\"refreshToken\":\"" + mobileRefresh + "\"}",
                Map.of("X-Client-Type", "mobile"));
        assertThat(mobileRefreshed.statusCode()).as(mobileRefreshed.body()).isEqualTo(200);
        assertThat(mobileRefreshed.body()).contains("\"refreshToken\"");
    }

    @Test
    void apiRequestsKeepTheWebCsrfCookieSoReloadRefreshWorks() throws Exception {
        HttpResponse<String> login = login("web");
        Map<String, String> cookies = setCookies(login);
        String accessToken = field(login.body(), "accessToken");
        String csrf = cookieValue(cookies, "csrf_token");
        String cookiePair = cookiePair(cookies.get("refresh_token")) + "; csrf_token=" + csrf;

        HttpRequest meRequest = HttpRequest.newBuilder(URI.create("http://localhost:" + port + "/api/v1/me"))
                .header("Authorization", "Bearer " + accessToken)
                .header("Cookie", cookiePair)
                .GET()
                .build();
        HttpResponse<String> me = http.send(meRequest, HttpResponse.BodyHandlers.ofString());
        assertThat(me.statusCode()).as(me.body()).isEqualTo(200);
        assertThat(me.headers().allValues("Set-Cookie")).noneMatch(header -> header.startsWith("csrf_token="));

        // After a page reload the browser sends the stored cookies back; refresh still works.
        HttpResponse<String> refreshed = webPost("/api/v1/auth/refresh", cookiePair, csrf, "web");
        assertThat(refreshed.statusCode()).as(refreshed.body()).isEqualTo(200);
        assertThat(refreshed.body()).contains("\"accessToken\"");
    }

    @Test
    void webLogoutRequiresCsrfHeaderAndClearsStrictCookies() throws Exception {
        HttpResponse<String> login = login("web");
        Map<String, String> first = setCookies(login);
        String csrf1 = cookieValue(first, "csrf_token");
        String cookie1 = cookiePair(first.get("refresh_token"));

        assertCsrfRejected(webPost("/api/v1/auth/logout", cookie1, null, "web"));
        assertCsrfRejected(webPost("/api/v1/auth/logout", cookie1, "wrong-csrf", "web"));
        assertCsrfRejected(webPost("/api/v1/auth/logout", cookie1, null, null));

        // Rejected logout did not revoke the session, so a valid refresh still rotates it.
        HttpResponse<String> refreshed = webPost("/api/v1/auth/refresh", cookie1, csrf1, "web");
        assertThat(refreshed.statusCode()).as(refreshed.body()).isEqualTo(200);
        Map<String, String> second = setCookies(refreshed);
        String csrf2 = cookieValue(second, "csrf_token");
        String cookie2 = cookiePair(second.get("refresh_token"));

        assertCsrfRejected(webPost("/api/v1/auth/logout", cookie2, null, "web"));

        HttpResponse<String> logout = webPost("/api/v1/auth/logout", cookie2, csrf2, "web");
        assertThat(logout.statusCode()).isEqualTo(204);
        Map<String, String> cleared = setCookies(logout);
        assertRefreshCookie(cleared.get("refresh_token"), "", true);
        assertCsrfCookie(cleared.get("csrf_token"), true);

        // The refresh session is revoked; the CSRF check passes and the session lookup rejects it.
        HttpResponse<String> afterLogout = webPost("/api/v1/auth/refresh", cookie2, csrf2, "web");
        assertThat(afterLogout.statusCode()).isEqualTo(401);
        assertThat(afterLogout.body()).contains("\"code\":\"UNAUTHORIZED\"");

        // Logout-all uses the same cookie CSRF rule.
        HttpResponse<String> secondLogin = login("web");
        Map<String, String> third = setCookies(secondLogin);
        String cookie3 = cookiePair(third.get("refresh_token"));
        String csrf3 = cookieValue(third, "csrf_token");
        assertCsrfRejected(webPost("/api/v1/auth/logout-all", cookie3, null, "web"));
        HttpResponse<String> logoutAll = webPost("/api/v1/auth/logout-all", cookie3, csrf3, "web");
        assertThat(logoutAll.statusCode()).isEqualTo(204);
        assertRefreshCookie(setCookies(logoutAll).get("refresh_token"), "", true);

        // Mobile body logout does not need a CSRF header.
        HttpResponse<String> mobileLogin = login(null);
        String mobileRefresh = field(mobileLogin.body(), "refreshToken");
        HttpResponse<String> mobileLogout = postJson(
                "/api/v1/auth/logout",
                "{\"refreshToken\":\"" + mobileRefresh + "\"}",
                Map.of("X-Client-Type", "mobile"));
        assertThat(mobileLogout.statusCode()).isEqualTo(204);
    }

    private HttpResponse<String> login(String clientType) throws Exception {
        Map<String, String> headers = new LinkedHashMap<>();
        if (clientType != null) {
            headers.put("X-Client-Type", clientType);
        }
        return postJson(
                "/api/v1/auth/login",
                "{\"organizationSlug\":\"acme-realty\",\"email\":\"admin@acme.test\",\"password\":\"" + GOOD_PASSWORD
                        + "\"}",
                headers);
    }

    private HttpResponse<String> webPost(String path, String refreshCookiePair, String csrfToken, String clientType)
            throws Exception {
        Map<String, String> headers = new LinkedHashMap<>();
        if (clientType != null) {
            headers.put("X-Client-Type", clientType);
        }
        headers.put("Cookie", refreshCookiePair);
        if (csrfToken != null) {
            headers.put("X-CSRF-Token", csrfToken);
        }
        return postJson(path, null, headers);
    }

    private HttpResponse<String> postJson(String path, String body, Map<String, String> headers) throws Exception {
        HttpRequest.BodyPublisher publisher =
                body == null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(body);
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .header("Content-Type", "application/json")
                .POST(publisher);
        headers.forEach(builder::header);
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private static void assertCsrfRejected(HttpResponse<String> response) {
        assertThat(response.statusCode()).as(response.body()).isEqualTo(401);
        assertThat(response.body()).contains("\"code\":\"CSRF_INVALID\"");
    }

    private static void assertRefreshCookie(String setCookie, String expectedValue, boolean cleared) {
        assertThat(setCookie).isNotNull();
        assertThat(cookieValue(setCookie)).isEqualTo(expectedValue);
        assertThat(setCookie)
                .contains("HttpOnly")
                .contains("Secure")
                .contains("SameSite=Strict")
                .contains("Path=/api/v1/auth")
                .contains(cleared ? "Max-Age=0" : "Max-Age=2592000");
    }

    private static void assertCsrfCookie(String setCookie, boolean cleared) {
        assertThat(setCookie).isNotNull();
        assertThat(setCookie)
                .contains("Secure")
                .contains("SameSite=Strict")
                .contains("Path=/")
                .doesNotContain("HttpOnly")
                .contains(cleared ? "Max-Age=0" : "Max-Age=2592000");
    }

    private static Map<String, String> setCookies(HttpResponse<String> response) {
        Map<String, String> cookies = new LinkedHashMap<>();
        for (String header : response.headers().allValues("Set-Cookie")) {
            cookies.put(cookieName(header), header);
        }
        return cookies;
    }

    private static String cookieName(String setCookie) {
        return setCookie.substring(0, setCookie.indexOf('='));
    }

    private static String cookieValue(Map<String, String> cookies, String name) {
        String setCookie = cookies.get(name);
        return setCookie == null ? null : cookieValue(setCookie);
    }

    private static String cookieValue(String setCookie) {
        int start = setCookie.indexOf('=') + 1;
        int end = setCookie.indexOf(';');
        return setCookie.substring(start, end < 0 ? setCookie.length() : end);
    }

    private static String cookiePair(String setCookie) {
        return setCookie.substring(0, setCookie.indexOf(';'));
    }

    private static String field(String json, String name) {
        String search = "\"" + name + "\":\"";
        int start = json.indexOf(search);
        if (start < 0) {
            return "";
        }
        start += search.length();
        int end = json.indexOf('"', start);
        return json.substring(start, end);
    }

    private void ownerExecute(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement()) {
            statement.execute(sql);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
