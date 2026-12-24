package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.example.crm.shared.web.ApiException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.atomic.AtomicLong;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/** S6 integration tests for deactivation, last-Admin lock, reassignment port and transaction rollback. */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@Testcontainers(disabledWithoutDocker = true)
@Import(UserDeactivateTest.PortConfig.class)
class UserDeactivateTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String PASSWORD = "correct horse battery staple 42";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111111");
    private static final UUID OTHER_ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111112");
    private static final UUID ADMIN1_ID = UUID.fromString("22222222-2222-7222-8222-222222222221");
    private static final UUID ADMIN2_ID = UUID.fromString("22222222-2222-7222-8222-222222222222");
    private static final UUID AGENT_ID = UUID.fromString("33333333-3333-7333-8333-333333333331");
    private static final UUID MANAGER_ID = UUID.fromString("44444444-4444-7444-8444-444444444441");
    private static final UUID INVITED_ID = UUID.fromString("55555555-5555-7555-8555-555555555551");
    private static final UUID DEACTIVATED_ID = UUID.fromString("66666666-6666-7666-8666-666666666661");
    private static final UUID OTHER_ORG_USER_ID = UUID.fromString("77777777-7777-7777-8777-777777777771");
    private static final UUID AGENT_SESSION_ID = UUID.fromString("88888888-8888-7888-8888-888888888881");

    static final AtomicLong OPEN_WORK = new AtomicLong(0);
    static final List<String> PORT_CALLS = new CopyOnWriteArrayList<>();
    static volatile boolean FAIL_AFTER_REASSIGN = false;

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

    @TestConfiguration
    static class PortConfig {
        @Bean
        @Primary
        WorkReassignmentPort testWorkReassignmentPort(JdbcTemplate jdbc) {
            return new WorkReassignmentPort() {
                @Override
                public long countOpenWork(UUID orgId, UUID userId) {
                    PORT_CALLS.add("count:" + orgId + ":" + userId);
                    return OPEN_WORK.get();
                }

                @Override
                public void reassignOpenWork(UUID orgId, UUID fromUserId, UUID toUserId) {
                    PORT_CALLS.add("reassign:" + orgId + ":" + fromUserId + ":" + toUserId);
                    jdbc.update(
                            "INSERT INTO team (id, organization_id, name) VALUES (?, ?, ?)",
                            UUID.randomUUID(),
                            orgId,
                            "Reassign marker " + UUID.randomUUID());
                    if (FAIL_AFTER_REASSIGN) {
                        throw new IllegalStateException("Reassignment failed.");
                    }
                }
            };
        }
    }

    @Autowired
    UserAdminService userAdminService;

    @Autowired
    PasswordHasher passwordHasher;

    @BeforeEach
    void seed() {
        OPEN_WORK.set(0);
        PORT_CALLS.clear();
        FAIL_AFTER_REASSIGN = false;
        String hash = passwordHasher.hash(PASSWORD);
        ownerExecute("TRUNCATE TABLE audit_event, auth_throttle, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
        ownerExecute("""
                INSERT INTO organization (id, name, slug) VALUES
                    ('%s', 'Acme Realty', 'acme-realty'),
                    ('%s', 'Other Realty', 'other-realty')
                """.formatted(ORG_ID, OTHER_ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status)
                VALUES
                    ('%s', '%s', 'admin1@acme.test', 'Asha Rao', '%s', 'ACTIVE'),
                    ('%s', '%s', 'admin2@acme.test', 'Vikram Shah', '%s', 'ACTIVE'),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE'),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE'),
                    ('%s', '%s', 'invited@acme.test', 'Invited Person', NULL, 'INVITED'),
                    ('%s', '%s', 'gone@acme.test', 'Gone Person', '%s', 'DEACTIVATED'),
                    ('%s', '%s', 'other@other.test', 'Other User', '%s', 'ACTIVE')
                """.formatted(
                        ADMIN1_ID,
                        ORG_ID,
                        hash,
                        ADMIN2_ID,
                        ORG_ID,
                        hash,
                        AGENT_ID,
                        ORG_ID,
                        hash,
                        MANAGER_ID,
                        ORG_ID,
                        hash,
                        INVITED_ID,
                        ORG_ID,
                        DEACTIVATED_ID,
                        ORG_ID,
                        hash,
                        OTHER_ORG_USER_ID,
                        OTHER_ORG_ID,
                        hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                """.formatted(
                        ORG_ID, ADMIN1_ID,
                        ORG_ID, ADMIN2_ID,
                        ORG_ID, AGENT_ID,
                        ORG_ID, MANAGER_ID,
                        ORG_ID, INVITED_ID,
                        ORG_ID, DEACTIVATED_ID,
                        OTHER_ORG_ID, OTHER_ORG_USER_ID));
        ownerExecute("""
                INSERT INTO refresh_session (id, organization_id, user_id, family_id, token_hash, expires_at)
                VALUES ('%s', '%s', '%s', '%s', '%s', now() + interval '1 day')
                """.formatted(AGENT_SESSION_ID, ORG_ID, AGENT_ID, UUID.randomUUID(), "c".repeat(64)));
    }

    @Test
    void lastActiveAdminCannotBeDeactivatedButAnotherAdminCan() {
        UserAdminService.Actor admin2 = userAdminService.requireActor(ADMIN2_ID, ORG_ID);
        UserAdminService.UserView deactivated = userAdminService.deactivateUser(admin2, ADMIN1_ID, "\"0\"", null);
        assertThat(deactivated.status()).isEqualTo("DEACTIVATED");
        assertThat(deactivated.version()).isEqualTo(1);

        UserAdminService.Actor admin1 = userAdminService.requireActor(ADMIN1_ID, ORG_ID);
        // admin1 is deactivated, so requireActor would still resolve from the DB without a status
        // check; use a fresh actor row check via admin2 for the last-admin rule instead.
        assertThat(admin1.role()).isEqualTo("ADMIN");
        assertThatThrownBy(() -> userAdminService.deactivateUser(admin2, ADMIN2_ID, "\"0\"", null))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> {
                    ApiException ex = (ApiException) e;
                    assertThat(ex.getStatus()).isEqualTo(HttpStatus.UNPROCESSABLE_ENTITY);
                    assertThat(ex.getCode()).isEqualTo("LAST_ADMIN");
                });
    }

    @Test
    void targetMustBeActiveInSameOrgAndReassigneeMustBeValid() {
        UserAdminService.Actor admin = userAdminService.requireActor(ADMIN1_ID, ORG_ID);

        assertError(
                () -> userAdminService.deactivateUser(admin, INVITED_ID, "\"0\"", null),
                HttpStatus.UNPROCESSABLE_ENTITY,
                "INVALID_STATUS");
        assertError(
                () -> userAdminService.deactivateUser(admin, DEACTIVATED_ID, "\"0\"", null),
                HttpStatus.UNPROCESSABLE_ENTITY,
                "INVALID_STATUS");
        assertError(
                () -> userAdminService.deactivateUser(admin, OTHER_ORG_USER_ID, "\"0\"", null),
                HttpStatus.NOT_FOUND,
                "NOT_FOUND");
        assertError(
                () -> userAdminService.deactivateUser(admin, AGENT_ID, "\"9\"", null),
                HttpStatus.PRECONDITION_FAILED,
                "RECORD_CHANGED");
        assertError(
                () -> userAdminService.deactivateUser(admin, AGENT_ID, null, null),
                HttpStatus.BAD_REQUEST,
                "VALIDATION_FAILED");
        assertError(
                () -> userAdminService.deactivateUser(admin, AGENT_ID, "\"0\"", AGENT_ID),
                HttpStatus.UNPROCESSABLE_ENTITY,
                "INVALID_REASSIGNEE");
        assertError(
                () -> userAdminService.deactivateUser(admin, AGENT_ID, "\"0\"", INVITED_ID),
                HttpStatus.UNPROCESSABLE_ENTITY,
                "INVALID_REASSIGNEE");
        assertError(
                () -> userAdminService.deactivateUser(admin, AGENT_ID, "\"0\"", OTHER_ORG_USER_ID),
                HttpStatus.UNPROCESSABLE_ENTITY,
                "INVALID_REASSIGNEE");

        UserAdminService.Actor manager = userAdminService.requireActor(MANAGER_ID, ORG_ID);
        assertError(
                () -> userAdminService.deactivateUser(manager, AGENT_ID, "\"0\"", null),
                HttpStatus.FORBIDDEN,
                "FORBIDDEN");

        OPEN_WORK.set(1);
        assertError(
                () -> userAdminService.deactivateUser(admin, AGENT_ID, "\"0\"", null),
                HttpStatus.UNPROCESSABLE_ENTITY,
                "REASSIGNMENT_REQUIRED");
        assertThat(ownerString("SELECT status FROM user_account WHERE id = '%s'".formatted(AGENT_ID)))
                .isEqualTo("ACTIVE");
    }

    @Test
    void deactivationRevokesSessionsWritesAuditAndReassignmentRunsInSameTransaction() {
        UserAdminService.Actor admin = userAdminService.requireActor(ADMIN1_ID, ORG_ID);
        UserAdminService.UserView deactivated = userAdminService.deactivateUser(admin, AGENT_ID, "\"0\"", ADMIN2_ID);

        assertThat(deactivated.status()).isEqualTo("DEACTIVATED");
        assertThat(deactivated.version()).isEqualTo(1);
        assertThat(ownerCount("SELECT count(*) FROM refresh_session WHERE id = '%s' AND revoked_at IS NOT NULL"
                        .formatted(AGENT_SESSION_ID)))
                .isEqualTo(1);
        assertThat(ownerCount("SELECT token_version FROM user_account WHERE id = '%s'".formatted(AGENT_ID)))
                .isEqualTo(1);
        assertThat(ownerCount("SELECT count(*) FROM audit_event WHERE action = 'USER_DEACTIVATED'"))
                .isEqualTo(1);
        assertThat(ownerString("SELECT details::text FROM audit_event WHERE action = 'USER_DEACTIVATED'"))
                .contains(ADMIN2_ID.toString());
        assertThat(PORT_CALLS)
                .contains("count:" + ORG_ID + ":" + AGENT_ID)
                .contains("reassign:" + ORG_ID + ":" + AGENT_ID + ":" + ADMIN2_ID);
        // The port inserted a row in the caller's transaction, so it is visible after commit.
        assertThat(ownerCount("SELECT count(*) FROM team WHERE name LIKE 'Reassign marker%'"))
                .isEqualTo(1);

        // A port failure rolls back the marker row and the deactivation.
        OPEN_WORK.set(2);
        FAIL_AFTER_REASSIGN = true;
        assertThatThrownBy(() -> userAdminService.deactivateUser(admin, MANAGER_ID, "\"0\"", ADMIN2_ID))
                .isInstanceOf(IllegalStateException.class);
        assertThat(ownerString("SELECT status FROM user_account WHERE id = '%s'".formatted(MANAGER_ID)))
                .isEqualTo("ACTIVE");
        assertThat(ownerCount("SELECT count(*) FROM team WHERE name LIKE 'Reassign marker%'"))
                .isEqualTo(1);
        assertThat(ownerCount("SELECT count(*) FROM audit_event WHERE action = 'USER_DEACTIVATED'"))
                .isEqualTo(1);
    }

    private static void assertError(
            org.assertj.core.api.ThrowableAssert.ThrowingCallable call, HttpStatus status, String code) {
        assertThatThrownBy(call).isInstanceOf(ApiException.class).satisfies(e -> {
            ApiException ex = (ApiException) e;
            assertThat(ex.getStatus()).isEqualTo(status);
            assertThat(ex.getCode()).isEqualTo(code);
        });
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
