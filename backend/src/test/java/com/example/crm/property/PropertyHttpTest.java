package com.example.crm.property;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.crm.identity.PasswordHasher;
import com.example.crm.shared.security.JwtService;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.DriverManager;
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

/**
 * Phase 6 integration gate for PROP-01 and PROP-02: property records, validation, ETag
 * concurrency, archive, scope, lead interested-property links, property linked-lead visibility
 * and site visits linked to real properties.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Testcontainers(disabledWithoutDocker = true)
class PropertyHttpTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String GOOD_PASSWORD = "correct horse battery staple 42";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111181");
    private static final UUID OTHER_ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111182");
    private static final UUID TEAM_A = UUID.fromString("77777777-7777-7777-8777-777777777731");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222801");
    private static final UUID MANAGER_ID = UUID.fromString("22222222-2222-7222-8222-222222222802");
    private static final UUID AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222803");
    private static final UUID OTHER_AGENT_ID = UUID.fromString("22222222-2222-7222-8222-222222222804");
    private static final UUID OTHER_ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222805");
    private static final UUID SOURCE_ID = UUID.fromString("33333333-3333-7333-8333-333333333381");
    private static final UUID PROPERTY_TYPE_ID = UUID.fromString("88888888-8888-7888-8888-888888888881");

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
        registry.add("crm.files.scanner", () -> "stub");
        registry.add("crm.files.storage-dir", () -> System.getProperty("java.io.tmpdir") + "/crm-property-files");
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
        ownerExecute("""
                INSERT INTO organization (id, name, slug) VALUES
                    ('%s', 'Acme Realty', 'acme-realty'),
                    ('%s', 'Other Realty', 'other-realty')
                """.formatted(ORG_ID, OTHER_ORG_ID));
        ownerExecute(
                "INSERT INTO team (id, organization_id, name) VALUES ('%s', '%s', 'Team A')".formatted(TEAM_A, ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id) VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'agent2@acme.test', 'Priya Menon', '%s', 'ACTIVE', '%s'),
                    ('%s', '%s', 'admin@other.test', 'Other Admin', '%s', 'ACTIVE', NULL)
                """.formatted(
                        ADMIN_ID,
                        ORG_ID,
                        hash,
                        MANAGER_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        AGENT_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        OTHER_AGENT_ID,
                        ORG_ID,
                        hash,
                        TEAM_A,
                        OTHER_ADMIN_ID,
                        OTHER_ORG_ID,
                        hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                """.formatted(
                        ORG_ID, ADMIN_ID,
                        ORG_ID, MANAGER_ID,
                        ORG_ID, AGENT_ID,
                        ORG_ID, OTHER_AGENT_ID,
                        OTHER_ORG_ID, OTHER_ADMIN_ID));
        ownerExecute("INSERT INTO lead_source (id, organization_id, name, active) VALUES ('%s', '%s', 'Website', true)"
                .formatted(SOURCE_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO property_type (id, organization_id, name, active, created_by, updated_by) VALUES
                    ('%s', '%s', 'Apartment', true, '%s', '%s')
                """.formatted(PROPERTY_TYPE_ID, ORG_ID, ADMIN_ID, ADMIN_ID));
    }

    @Test
    void propertyCrudValidationArchiveAndScope() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String manager = token(MANAGER_ID, ORG_ID, "MANAGER");
        String agent = token(AGENT_ID, ORG_ID, "AGENT");
        String otherAdmin = token(OTHER_ADMIN_ID, OTHER_ORG_ID, "ADMIN");

        HttpResponse<String> created = call(
                "POST",
                "/api/v1/properties",
                "{\"name\":\"Green Villa\",\"propertyTypeId\":\"" + PROPERTY_TYPE_ID
                        + "\",\"location\":\"Pune\",\"priceMin\":500000,\"priceMax\":900000,"
                        + "\"currency\":\"INR\",\"status\":\"PLANNED\",\"reraRegistrationNumber\":\"RERA-1\","
                        + "\"notes\":\"Near park\"}",
                admin,
                null);
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        assertThat(created.headers().firstValue("ETag").orElse("")).isEqualTo("\"0\"");
        assertThat(created.body())
                .contains("\"name\":\"Green Villa\"")
                .contains("\"name\":\"Apartment\"")
                .contains("\"location\":\"Pune\"")
                .contains("\"priceMin\":500000")
                .contains("\"status\":\"PLANNED\"")
                .contains("\"linkedLeads\":[]")
                .contains("\"version\":0");
        String propertyId = extractField(created.body(), "id");

        assertThat(call("POST", "/api/v1/properties", "{\"location\":\"Pune\"}", admin, null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call("POST", "/api/v1/properties", "{\"name\":\"Bad\",\"priceMin\":-1}", admin, null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call("POST", "/api/v1/properties", "{\"name\":\"Bad\",\"priceMin\":10,\"priceMax\":5}", admin, null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call("POST", "/api/v1/properties", "{\"name\":\"Bad\",\"currency\":\"rupee\"}", admin, null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call("POST", "/api/v1/properties", "{\"name\":\"Bad\",\"status\":\"NOPE\"}", admin, null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call(
                                "POST",
                                "/api/v1/properties",
                                "{\"name\":\"Bad\",\"propertyTypeId\":\"" + UUID.randomUUID() + "\"}",
                                admin,
                                null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call("POST", "/api/v1/properties", "{\"name\":\"Forbidden\"}", agent, null)
                        .statusCode())
                .isEqualTo(403);

        HttpResponse<String> managerCreated =
                call("POST", "/api/v1/properties", "{\"name\":\"Lake View\"}", manager, null);
        assertThat(managerCreated.statusCode()).as(managerCreated.body()).isEqualTo(201);
        assertThat(managerCreated.body()).contains("\"currency\":\"INR\"", "\"status\":\"PLANNED\"");

        HttpResponse<String> list = call("GET", "/api/v1/properties?size=100", null, agent, null);
        assertThat(list.statusCode()).isEqualTo(200);
        assertThat(list.body()).contains("Green Villa", "Lake View").contains("\"totalElements\":2");
        HttpResponse<String> search = call("GET", "/api/v1/properties?q=Green", null, agent, null);
        assertThat(search.body()).contains("Green Villa").doesNotContain("Lake View");
        HttpResponse<String> byStatus = call("GET", "/api/v1/properties?status=READY", null, agent, null);
        assertThat(byStatus.body()).contains("\"totalElements\":0");
        assertThat(call("GET", "/api/v1/properties?status=NOPE", null, agent, null)
                        .statusCode())
                .isEqualTo(400);

        HttpResponse<String> detail = call("GET", "/api/v1/properties/" + propertyId, null, agent, null);
        assertThat(detail.statusCode()).isEqualTo(200);
        assertThat(detail.body()).contains("Green Villa", "\"linkedLeads\":[]");

        assertThat(call("PATCH", "/api/v1/properties/" + propertyId, "{\"name\":\"No ETag\"}", admin, null)
                        .statusCode())
                .isEqualTo(400);
        HttpResponse<String> stale =
                call("PATCH", "/api/v1/properties/" + propertyId, "{\"name\":\"Stale\"}", admin, "\"7\"");
        assertThat(stale.statusCode()).isEqualTo(412);
        assertThat(stale.body()).contains("RECORD_CHANGED");
        assertThat(call("PATCH", "/api/v1/properties/" + propertyId, "{\"name\":\"Agent edit\"}", agent, "\"0\"")
                        .statusCode())
                .isEqualTo(403);
        assertThat(call("PATCH", "/api/v1/properties/" + UUID.randomUUID(), "{\"name\":\"Missing\"}", admin, "\"0\"")
                        .statusCode())
                .isEqualTo(404);

        HttpResponse<String> patched = call(
                "PATCH",
                "/api/v1/properties/" + propertyId,
                "{\"name\":\"Green Villa 2\",\"status\":\"READY\",\"priceMin\":600000}",
                admin,
                "\"0\"");
        assertThat(patched.statusCode()).as(patched.body()).isEqualTo(200);
        assertThat(patched.headers().firstValue("ETag").orElse("")).isEqualTo("\"1\"");
        assertThat(patched.body()).contains("\"name\":\"Green Villa 2\"", "\"status\":\"READY\"", "\"version\":1");
        assertThat(call("PATCH", "/api/v1/properties/" + propertyId, "{\"name\":\"Stale again\"}", admin, "\"0\"")
                        .statusCode())
                .isEqualTo(412);

        assertThat(call("DELETE", "/api/v1/properties/" + propertyId, null, agent, "\"1\"")
                        .statusCode())
                .isEqualTo(403);
        assertThat(call("DELETE", "/api/v1/properties/" + propertyId, null, admin, "\"0\"")
                        .statusCode())
                .isEqualTo(412);
        HttpResponse<String> archived = call("DELETE", "/api/v1/properties/" + propertyId, null, admin, "\"1\"");
        assertThat(archived.statusCode()).isEqualTo(204);
        HttpResponse<String> archivedDetail = call("GET", "/api/v1/properties/" + propertyId, null, admin, null);
        assertThat(archivedDetail.body()).contains("\"version\":2").doesNotContain("\"archivedAt\":null");
        assertThat(call("GET", "/api/v1/properties?size=100", null, admin, null).body())
                .doesNotContain("Green Villa 2");
        assertThat(call("GET", "/api/v1/properties?size=100&includeArchived=true", null, admin, null)
                        .body())
                .contains("Green Villa 2");

        // Cross-tenant isolation.
        assertThat(call("GET", "/api/v1/properties/" + propertyId, null, otherAdmin, null)
                        .statusCode())
                .isEqualTo(404);
        assertThat(call("PATCH", "/api/v1/properties/" + propertyId, "{\"name\":\"Hack\"}", otherAdmin, "\"2\"")
                        .statusCode())
                .isEqualTo(404);
        assertThat(call("DELETE", "/api/v1/properties/" + propertyId, null, otherAdmin, "\"2\"")
                        .statusCode())
                .isEqualTo(404);
        assertThat(call("GET", "/api/v1/properties?size=100&includeArchived=true", null, otherAdmin, null)
                        .body())
                .contains("\"totalElements\":0");
    }

    @Test
    void linksLeadsAndVisitsToProperties() throws Exception {
        String admin = token(ADMIN_ID, ORG_ID, "ADMIN");
        String manager = token(MANAGER_ID, ORG_ID, "MANAGER");
        String agent = token(AGENT_ID, ORG_ID, "AGENT");
        String otherAgent = token(OTHER_AGENT_ID, ORG_ID, "AGENT");
        String otherAdmin = token(OTHER_ADMIN_ID, OTHER_ORG_ID, "ADMIN");

        String sunrise = extractField(
                call("POST", "/api/v1/properties", "{\"name\":\"Sunrise\"}", admin, null)
                        .body(),
                "id");
        String sunset = extractField(
                call("POST", "/api/v1/properties", "{\"name\":\"Sunset\"}", admin, null)
                        .body(),
                "id");
        String leadId = extractField(
                call(
                                "POST",
                                "/api/v1/leads",
                                "{\"name\":\"Property Lead\",\"phone\":\"9876512345\",\"sourceId\":\"" + SOURCE_ID
                                        + "\"}",
                                admin,
                                null,
                                "property-test-lead-key-0001")
                        .body(),
                "id");
        HttpResponse<String> assigned = call(
                "POST", "/api/v1/leads/" + leadId + "/assign", "{\"assigneeId\":\"" + AGENT_ID + "\"}", admin, "\"0\"");
        assertThat(assigned.statusCode()).as(assigned.body()).isEqualTo(200);

        // Agent cannot link properties; Admin can.
        assertThat(call(
                                "PUT",
                                "/api/v1/leads/" + leadId + "/properties",
                                "{\"propertyIds\":[\"" + sunrise + "\"]}",
                                agent,
                                null)
                        .statusCode())
                .isEqualTo(403);
        HttpResponse<String> linked = call(
                "PUT",
                "/api/v1/leads/" + leadId + "/properties",
                "{\"propertyIds\":[\"" + sunrise + "\",\"" + sunset + "\"]}",
                admin,
                null);
        assertThat(linked.statusCode()).as(linked.body()).isEqualTo(200);
        assertThat(linked.body())
                .contains("\"interestedPropertyIds\":[\"" + sunrise + "\",\"" + sunset + "\"]")
                .contains("\"version\":2");
        assertThat(count("SELECT count(*) FROM lead WHERE interested_property_ids @> ARRAY['" + sunrise + "'::uuid, '"
                        + sunset + "'::uuid]"))
                .isEqualTo(1);

        // Validation of the property id list.
        assertThat(call(
                                "PUT",
                                "/api/v1/leads/" + leadId + "/properties",
                                "{\"propertyIds\":[\"" + UUID.randomUUID() + "\"]}",
                                admin,
                                null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call(
                                "PUT",
                                "/api/v1/leads/" + leadId + "/properties",
                                "{\"propertyIds\":[\"" + sunrise + "\",\"" + sunrise + "\"]}",
                                manager,
                                null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call("PUT", "/api/v1/leads/" + leadId + "/properties", "{}", admin, null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call(
                                "PUT",
                                "/api/v1/leads/" + leadId + "/properties",
                                "{\"propertyIds\":[\"not-a-uuid\"]}",
                                admin,
                                null)
                        .statusCode())
                .isEqualTo(422);
        assertThat(call("PUT", "/api/v1/leads/" + leadId + "/properties", "{\"propertyIds\":[]}", otherAdmin, null)
                        .statusCode())
                .isEqualTo(404);

        // Linked leads are filtered by the viewer's lead scope.
        HttpResponse<String> adminDetail = call("GET", "/api/v1/properties/" + sunrise, null, admin, null);
        assertThat(adminDetail.statusCode()).isEqualTo(200);
        assertThat(adminDetail.body())
                .contains("\"linkedLeads\":[{")
                .contains(leadId)
                .contains("\"name\":\"Property Lead\"")
                .contains("\"leadNumber\":\"");
        HttpResponse<String> assignedAgentDetail = call("GET", "/api/v1/properties/" + sunrise, null, agent, null);
        assertThat(assignedAgentDetail.body()).contains(leadId);
        HttpResponse<String> otherAgentDetail = call("GET", "/api/v1/properties/" + sunrise, null, otherAgent, null);
        assertThat(otherAgentDetail.body()).contains("\"linkedLeads\":[]");

        // Visits accept only real properties and expose the property name.
        HttpResponse<String> visit = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + leadId + "\",\"agentId\":\"" + AGENT_ID + "\",\"propertyId\":\"" + sunrise
                        + "\",\"scheduledAt\":\"2099-07-01T10:00:00Z\",\"location\":\"Sunrise site\"}",
                agent,
                null,
                "property-visit-key-0001");
        assertThat(visit.statusCode()).as(visit.body()).isEqualTo(201);
        assertThat(visit.body()).contains("\"property\":{\"id\":\"" + sunrise + "\",\"name\":\"Sunrise\"}");
        String visitId = extractField(visit.body(), "id");

        HttpResponse<String> badPropertyVisit = call(
                "POST",
                "/api/v1/site-visits",
                "{\"leadId\":\"" + leadId + "\",\"agentId\":\"" + AGENT_ID + "\",\"propertyId\":\"" + UUID.randomUUID()
                        + "\",\"scheduledAt\":\"2099-07-02T10:00:00Z\",\"location\":\"Nowhere\"}",
                agent,
                null,
                "property-visit-key-0002");
        assertThat(badPropertyVisit.statusCode()).isEqualTo(422);
        assertThat(badPropertyVisit.body()).contains("propertyId is invalid");

        HttpResponse<String> moved =
                call("PATCH", "/api/v1/site-visits/" + visitId, "{\"propertyId\":\"" + sunset + "\"}", agent, "\"0\"");
        assertThat(moved.statusCode()).as(moved.body()).isEqualTo(200);
        assertThat(moved.body()).contains("\"property\":{\"id\":\"" + sunset + "\",\"name\":\"Sunset\"}");
        assertThat(call("PATCH", "/api/v1/site-visits/" + visitId, "{\"propertyId\":null}", agent, "\"1\"")
                        .body())
                .contains("\"property\":null");
        HttpResponse<String> badPatch = call(
                "PATCH",
                "/api/v1/site-visits/" + visitId,
                "{\"propertyId\":\"" + UUID.randomUUID() + "\"}",
                agent,
                "\"2\"");
        assertThat(badPatch.statusCode()).isEqualTo(422);

        HttpResponse<String> visitList = call("GET", "/api/v1/site-visits?size=100", null, admin, null);
        assertThat(visitList.statusCode()).isEqualTo(200);
        assertThat(visitList.body()).contains(visitId);

        // Moving a linked property to archive keeps the link list intact but blocks new links.
        call("DELETE", "/api/v1/properties/" + sunrise, null, admin, "\"0\"");
        assertThat(call(
                                "PUT",
                                "/api/v1/leads/" + leadId + "/properties",
                                "{\"propertyIds\":[\"" + sunrise + "\"]}",
                                admin,
                                null)
                        .statusCode())
                .isEqualTo(422);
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

    private String token(UUID userId, UUID orgId, String role) {
        return jwtService.generateAccessToken(userId, orgId, role, 0, UUID.randomUUID());
    }

    private HttpResponse<String> call(String method, String path, String body, String bearer, String ifMatch)
            throws Exception {
        return call(method, path, body, bearer, ifMatch, null);
    }

    private HttpResponse<String> call(
            String method, String path, String body, String bearer, String ifMatch, String idempotencyKey)
            throws Exception {
        HttpRequest.BodyPublisher publisher =
                body == null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(body);
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path));
        if (body != null) {
            builder.header("Content-Type", "application/json");
        }
        if (bearer != null) {
            builder.header("Authorization", "Bearer " + bearer);
        }
        if (ifMatch != null) {
            builder.header("If-Match", ifMatch);
        }
        if (idempotencyKey != null) {
            builder.header("Idempotency-Key", idempotencyKey);
        }
        builder.method(method, publisher);
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    private long count(String sql) {
        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            rs.next();
            return rs.getLong(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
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
