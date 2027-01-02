package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.example.crm.shared.audit.AuditEventWriter;
import java.util.Map;
import java.util.UUID;
import javax.sql.DataSource;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/**
 * AUTH-02 integration gate on PostgreSQL 18: a fresh install has no usable account; the
 * bootstrap command creates the organisation and first Admin once; a second run fails; audit
 * events are written in the same transaction.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@Testcontainers(disabledWithoutDocker = true)
class BootstrapAdminTest {

    private static final String PASSWORD = "correct horse battery staple 42";

    @Container
    static PostgreSQLContainer<?> postgres =
            new PostgreSQLContainer<>(DockerImageName.parse("postgres:18")).withInitScript("db/test-roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "crm_owner");
        registry.add("spring.datasource.password", () -> "crm_owner_test");
        registry.add("spring.flyway.user", () -> "crm_owner");
        registry.add("spring.flyway.password", () -> "crm_owner_test");
    }

    @Autowired
    BootstrapAdminService service;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    PasswordHasher passwordHasher;

    @Autowired
    DataSource dataSource;

    @BeforeEach
    void cleanDatabase() {
        jdbc.execute("TRUNCATE TABLE audit_event, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
    }

    @Test
    void freshInstallHasNoUsableAccount() {
        assertThat(count("organization")).isZero();
        assertThat(count("user_account")).isZero();
        assertThat(count("user_role")).isZero();
        assertThat(count("audit_event")).isZero();
        assertThat(jdbc.queryForObject("SELECT count(*) FROM user_account WHERE status = 'ACTIVE'", Integer.class))
                .isZero();
        // Only the reference seeds exist; no default admin or password is seeded by migrations.
        assertThat(count("role")).isEqualTo(3);
        assertThat(count("permission")).isEqualTo(35);
    }

    @Test
    void createsOrganisationAndFirstAdminInOneTransaction() {
        BootstrapResult result = service.bootstrap(validRequest());

        assertThat(result.organizationId()).isNotNull();
        assertThat(result.adminUserId()).isNotNull();
        assertThat(result.organizationSlug()).isEqualTo("acme-realty");
        assertThat(result.traceId()).startsWith("bootstrap-");
        assertThat(result.organizationId().version()).isEqualTo(7);
        assertThat(result.adminUserId().version()).isEqualTo(7);

        Map<String, Object> organization = jdbc.queryForMap(
                "SELECT name, slug, status, timezone, currency FROM organization WHERE id = ?",
                result.organizationId());
        assertThat(organization.get("name")).isEqualTo("Acme Realty");
        assertThat(organization.get("slug")).isEqualTo("acme-realty");
        assertThat(organization.get("status")).isEqualTo("ACTIVE");
        assertThat(organization.get("timezone")).isEqualTo("Asia/Kolkata");
        assertThat(organization.get("currency")).isEqualTo("INR");

        Map<String, Object> admin = jdbc.queryForMap(
                "SELECT email, name, status, mfa_required, password_hash, token_version, team_id "
                        + "FROM user_account WHERE id = ?",
                result.adminUserId());
        assertThat(admin.get("email")).isEqualTo("asha@acme.test");
        assertThat(admin.get("name")).isEqualTo("Asha Rao");
        assertThat(admin.get("status")).isEqualTo("ACTIVE");
        assertThat(admin.get("mfa_required")).isEqualTo(false);
        assertThat(admin.get("token_version")).isEqualTo(0);
        assertThat(admin.get("team_id")).isNull();
        String passwordHash = (String) admin.get("password_hash");
        assertThat(passwordHash).isNotBlank().isNotEqualTo(PASSWORD).doesNotContain(PASSWORD);
        assertThat(passwordHasher.matches(PASSWORD, passwordHash)).isTrue();

        assertThat(jdbc.queryForObject(
                        "SELECT r.code FROM user_role ur JOIN role r ON r.id = ur.role_id WHERE ur.user_id = ?",
                        String.class,
                        result.adminUserId()))
                .isEqualTo("ADMIN");

        Map<String, Object> audit =
                jdbc.queryForMap("SELECT organization_id, actor_user_id, actor_type, action, entity_type, entity_id, "
                        + "trace_id, details::text AS details FROM audit_event");
        assertThat(audit.get("organization_id")).isEqualTo(result.organizationId());
        assertThat(audit.get("actor_user_id")).isNull();
        assertThat(audit.get("actor_type")).isEqualTo("SYSTEM");
        assertThat(audit.get("action")).isEqualTo(BootstrapAdminService.AUDIT_ACTION);
        assertThat(audit.get("entity_type")).isEqualTo("organization");
        assertThat(audit.get("entity_id")).isEqualTo(result.organizationId());
        assertThat(audit.get("trace_id")).isEqualTo(result.traceId());
        String details = (String) audit.get("details");
        assertThat(details).contains(result.adminUserId().toString());
        assertThat(details).doesNotContain("asha@acme.test", PASSWORD);
    }

    @Test
    void secondRunIsRefusedAndLeavesDataUnchanged() {
        BootstrapResult first = service.bootstrap(validRequest());

        BootstrapRequest second = new BootstrapRequest(
                "Other Realty", "other-realty", "Other Admin", "other@other.test", PASSWORD, null, null);
        assertThatThrownBy(() -> service.bootstrap(second))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("already run");

        assertThat(count("organization")).isEqualTo(1);
        assertThat(count("user_account")).isEqualTo(1);
        assertThat(count("user_role")).isEqualTo(1);
        assertThat(count("audit_event")).isEqualTo(1);
        assertThat(jdbc.queryForObject("SELECT slug FROM organization", String.class))
                .isEqualTo("acme-realty");
        assertThat(jdbc.queryForObject("SELECT id FROM organization", UUID.class))
                .isEqualTo(first.organizationId());
        assertThat(jdbc.queryForObject("SELECT email FROM user_account", String.class))
                .isEqualTo("asha@acme.test");
    }

    @Test
    void weakOrCommonPasswordsAreRejectedWithoutWritingRows() {
        BootstrapRequest shortPassword = new BootstrapRequest(
                "Acme Realty", "acme-realty", "Asha Rao", "asha@acme.test", "short-pass", null, null);
        assertThatThrownBy(() -> service.bootstrap(shortPassword))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("between 12 and 128");

        BootstrapRequest commonPassword = new BootstrapRequest(
                "Acme Realty", "acme-realty", "Asha Rao", "asha@acme.test", "unbelievable", null, null);
        assertThatThrownBy(() -> service.bootstrap(commonPassword))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("too common");

        assertNothingWritten();
    }

    @Test
    void invalidInputsAreRejectedWithoutWritingRows() {
        assertThatThrownBy(() -> service.bootstrap(new BootstrapRequest(
                        "Acme Realty", "Bad Slug!", "Asha Rao", "asha@acme.test", PASSWORD, null, null)))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("slug");
        assertThatThrownBy(() -> service.bootstrap(new BootstrapRequest(
                        "Acme Realty", "acme-realty", "Asha Rao", "not-an-email", PASSWORD, null, null)))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("email");
        assertThatThrownBy(() -> service.bootstrap(new BootstrapRequest(
                        "Acme Realty", "acme-realty", "Asha Rao", "asha@acme.test", PASSWORD, "Mars/Phobos", null)))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("timezone");
        assertThatThrownBy(() -> service.bootstrap(new BootstrapRequest(
                        "Acme Realty", "acme-realty", "Asha Rao", "asha@acme.test", PASSWORD, null, "rupee")))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("Currency");
        assertThatThrownBy(() -> service.bootstrap(
                        new BootstrapRequest("   ", "acme-realty", "Asha Rao", "asha@acme.test", PASSWORD, null, null)))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("Organisation name");
        assertThatThrownBy(() -> service.bootstrap(new BootstrapRequest(
                        "Acme Realty", "acme-realty", "A".repeat(201), "asha@acme.test", PASSWORD, null, null)))
                .isInstanceOf(BootstrapException.class)
                .hasMessageContaining("Admin name");

        assertNothingWritten();
    }

    @Test
    void storesCustomTimezoneAndCurrency() {
        BootstrapResult result = service.bootstrap(new BootstrapRequest(
                "Acme Realty", "acme-realty", "Asha Rao", "asha@acme.test", PASSWORD, "America/New_York", "usd"));

        Map<String, Object> organization =
                jdbc.queryForMap("SELECT timezone, currency FROM organization WHERE id = ?", result.organizationId());
        assertThat(organization.get("timezone")).isEqualTo("America/New_York");
        assertThat(organization.get("currency")).isEqualTo("USD");
    }

    @Test
    void auditWriteFailureRollsBackOrganisationAndAdmin() {
        AuditEventWriter failingWriter = event -> {
            throw new IllegalStateException("audit store unavailable");
        };
        BootstrapAdminService failingService =
                new BootstrapAdminService(jdbc, new PasswordPolicy(), passwordHasher, failingWriter);
        TransactionTemplate transaction = new TransactionTemplate(new DataSourceTransactionManager(dataSource));

        assertThatThrownBy(() -> transaction.executeWithoutResult(status -> failingService.bootstrap(validRequest())))
                .isInstanceOf(IllegalStateException.class)
                .hasMessage("audit store unavailable");

        assertNothingWritten();
    }

    private static BootstrapRequest validRequest() {
        return new BootstrapRequest("Acme Realty", "acme-realty", "Asha Rao", "Asha@Acme.TEST", PASSWORD, null, null);
    }

    private void assertNothingWritten() {
        assertThat(count("organization")).isZero();
        assertThat(count("user_account")).isZero();
        assertThat(count("user_role")).isZero();
        assertThat(count("audit_event")).isZero();
    }

    private int count(String table) {
        Integer count = jdbc.queryForObject("SELECT count(*) FROM " + table, Integer.class);
        return count == null ? 0 : count;
    }
}
