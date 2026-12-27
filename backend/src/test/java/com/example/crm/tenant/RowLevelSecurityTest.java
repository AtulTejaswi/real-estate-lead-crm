package com.example.crm.tenant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.List;
import java.util.UUID;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/**
 * Tenant isolation gate (ADR-0003, plan section 9): PostgreSQL row-level security must isolate
 * two organisations for the runtime login (crm_app) and fail closed when the tenant context is
 * missing. Needs Docker; skipped automatically when no Docker daemon is available.
 */
@Testcontainers(disabledWithoutDocker = true)
class RowLevelSecurityTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String APP_PASSWORD = "crm_app_test";
    private static final String PLATFORM_PASSWORD = "crm_platform_test";

    private static final UUID ORG_A = UUID.fromString("01950000-0000-7000-8000-0000000000a1");
    private static final UUID ORG_B = UUID.fromString("01950000-0000-7000-8000-0000000000b2");
    private static final UUID TEAM_A = UUID.fromString("01950000-0000-7000-8000-000000000101");
    private static final UUID TEAM_B = UUID.fromString("01950000-0000-7000-8000-000000000102");
    private static final UUID USER_A = UUID.fromString("01950000-0000-7000-8000-000000000201");
    private static final UUID USER_B = UUID.fromString("01950000-0000-7000-8000-000000000202");
    private static final UUID SESSION_A = UUID.fromString("01950000-0000-7000-8000-000000000301");
    private static final UUID SESSION_B = UUID.fromString("01950000-0000-7000-8000-000000000302");
    private static final UUID TOKEN_A = UUID.fromString("01950000-0000-7000-8000-000000000401");
    private static final UUID TOKEN_B = UUID.fromString("01950000-0000-7000-8000-000000000402");
    private static final UUID MFA_A = UUID.fromString("01950000-0000-7000-8000-000000000501");
    private static final UUID MFA_B = UUID.fromString("01950000-0000-7000-8000-000000000502");
    private static final UUID RECOVERY_A = UUID.fromString("01950000-0000-7000-8000-000000000601");
    private static final UUID RECOVERY_B = UUID.fromString("01950000-0000-7000-8000-000000000602");
    private static final UUID AUDIT_A = UUID.fromString("01950000-0000-7000-8000-000000000701");
    private static final UUID AUDIT_B = UUID.fromString("01950000-0000-7000-8000-000000000702");

    private static final String HASH_A = "a".repeat(64);
    private static final String HASH_B = "b".repeat(64);
    private static final String TOKEN_HASH_A = "c".repeat(64);
    private static final String TOKEN_HASH_B = "d".repeat(64);

    private static final List<String> TENANT_TABLES = List.of(
            "team",
            "user_account",
            "user_role",
            "refresh_session",
            "one_time_token",
            "mfa_credential",
            "mfa_recovery_code",
            "audit_event",
            "lead",
            "lead_source",
            "pipeline_stage",
            "lost_reason",
            "tag",
            "property_type",
            "lead_activity",
            "lead_stage_history",
            "lead_assignment_history",
            "idempotency_record",
            "follow_up_task",
            "site_visit",
            "notification",
            "property",
            "attachment",
            "privacy_request",
            "round_robin_state");

    @Container
    static PostgreSQLContainer<?> postgres =
            new PostgreSQLContainer<>(DockerImageName.parse("postgres:18")).withInitScript("db/test-roles.sql");

    @BeforeAll
    static void migrateAndSeed() throws Exception {
        Flyway flyway = Flyway.configure()
                .dataSource(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD)
                .locations("classpath:db/migration")
                .cleanDisabled(true)
                .load();
        flyway.migrate();

        try (Connection owner = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
                Statement statement = owner.createStatement()) {
            statement.execute("""
                    INSERT INTO organization (id, name, slug) VALUES
                        ('%s', 'Org A', 'org-a'),
                        ('%s', 'Org B', 'org-b')
                    """.formatted(ORG_A, ORG_B));
            statement.execute("""
                    INSERT INTO team (id, organization_id, name) VALUES
                        ('%s', '%s', 'Team A'),
                        ('%s', '%s', 'Team B')
                    """.formatted(TEAM_A, ORG_A, TEAM_B, ORG_B));
            statement.execute("""
                    INSERT INTO user_account
                        (id, organization_id, email, name, password_hash, status, team_id, created_by)
                    VALUES
                        ('%s', '%s', 'admin@a.test', 'Admin A', 'hash-a', 'ACTIVE', '%s', NULL),
                        ('%s', '%s', 'admin@b.test', 'Admin B', 'hash-b', 'ACTIVE', '%s', NULL)
                    """.formatted(USER_A, ORG_A, TEAM_A, USER_B, ORG_B, TEAM_B));
            statement.execute("""
                    INSERT INTO user_role (organization_id, user_id, role_id)
                    SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                    UNION ALL
                    SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                    """.formatted(ORG_A, USER_A, ORG_B, USER_B));
            statement.execute("""
                    INSERT INTO refresh_session
                        (id, organization_id, user_id, family_id, token_hash, device_name, created_at, expires_at)
                    VALUES
                        ('%s', '%s', '%s', '%s', '%s', 'Laptop A', now() - interval '1 hour', now() + interval '1 day'),
                        ('%s', '%s', '%s', '%s', '%s', 'Laptop B', now() - interval '1 hour', now() + interval '1 day')
                    """.formatted(
                            SESSION_A, ORG_A, USER_A, SESSION_A, HASH_A, SESSION_B, ORG_B, USER_B, SESSION_B, HASH_B));
            statement.execute(
                    """
                    INSERT INTO one_time_token
                        (id, organization_id, user_id, purpose, token_hash, expires_at)
                    VALUES
                        ('%s', '%s', '%s', 'INVITATION', '%s', now() + interval '1 day'),
                        ('%s', '%s', '%s', 'PASSWORD_RESET', '%s', now() + interval '1 hour')
                    """.formatted(TOKEN_A, ORG_A, USER_A, TOKEN_HASH_A, TOKEN_B, ORG_B, USER_B, TOKEN_HASH_B));
            statement.execute("""
                    INSERT INTO mfa_credential
                        (id, organization_id, user_id, secret_encrypted, status, confirmed_at)
                    VALUES
                        ('%s', '%s', '%s', decode('00112233', 'hex'), 'ACTIVE', now()),
                        ('%s', '%s', '%s', decode('44556677', 'hex'), 'ACTIVE', now())
                    """.formatted(MFA_A, ORG_A, USER_A, MFA_B, ORG_B, USER_B));
            statement.execute("""
                    INSERT INTO mfa_recovery_code (id, organization_id, mfa_credential_id, code_hash)
                    VALUES
                        ('%s', '%s', '%s', 'recovery-hash-a'),
                        ('%s', '%s', '%s', 'recovery-hash-b')
                    """.formatted(RECOVERY_A, ORG_A, MFA_A, RECOVERY_B, ORG_B, MFA_B));
            statement.execute("""
                    INSERT INTO audit_event
                        (id, organization_id, actor_user_id, actor_type, action, entity_type, trace_id)
                    VALUES
                        ('%s', '%s', '%s', 'USER', 'USER_INVITED', 'user', 'trace-a'),
                        ('%s', '%s', '%s', 'USER', 'USER_INVITED', 'user', 'trace-b'),
                        ('%s', NULL, NULL, 'SYSTEM', 'PLATFORM_EVENT', 'organization', 'trace-platform')
                    """.formatted(AUDIT_A, ORG_A, USER_A, AUDIT_B, ORG_B, USER_B, UUID.randomUUID()));
        }
    }

    @Test
    void appRoleIsNotOwnerAndCannotBypassOrDisableRls() throws Exception {
        try (Connection app = appConnection()) {
            assertThat(queryBoolean(app, "SELECT rolsuper OR rolbypassrls FROM pg_roles WHERE rolname = 'crm_app'"))
                    .isFalse();
            assertThat(queryString(
                            app,
                            "SELECT tableowner FROM pg_tables WHERE schemaname = 'public' "
                                    + "AND tablename = 'user_account'"))
                    .isEqualTo("crm_owner");
            assertThat(queryInt(
                            app,
                            "SELECT count(*) FROM pg_policies WHERE schemaname = 'public' "
                                    + "AND policyname = 'tenant_isolation'"))
                    .isEqualTo(29);
        }

        try (Connection app = appConnection()) {
            assertThatThrownBy(() -> execute(app, "ALTER TABLE user_account DISABLE ROW LEVEL SECURITY"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            app.rollback();
        }
    }

    @Test
    void missingOrMalformedTenantContextSeesNoRows() throws Exception {
        try (Connection app = appConnection()) {
            for (String table : TENANT_TABLES) {
                assertThat(queryInt(app, "SELECT count(*) FROM " + table))
                        .as("rows visible in %s without tenant context", table)
                        .isZero();
            }
            app.rollback();
        }

        for (String badValue : List.of("", "not-a-uuid", "' OR true --")) {
            try (Connection app = appConnection()) {
                setTenant(app, badValue);
                for (String table : TENANT_TABLES) {
                    assertThat(queryInt(app, "SELECT count(*) FROM " + table))
                            .as("rows visible in %s with tenant context [%s]", table, badValue)
                            .isZero();
                }
                app.rollback();
            }
        }
    }

    @Test
    void tenantSeesOnlyItsOwnRows() throws Exception {
        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());

            assertThat(queryString(app, "SELECT id::text FROM team")).isEqualTo(TEAM_A.toString());
            assertThat(queryString(app, "SELECT id::text FROM user_account")).isEqualTo(USER_A.toString());
            assertThat(queryInt(app, "SELECT count(*) FROM user_role")).isEqualTo(1);
            assertThat(queryString(app, "SELECT id::text FROM refresh_session")).isEqualTo(SESSION_A.toString());
            assertThat(queryString(app, "SELECT id::text FROM one_time_token")).isEqualTo(TOKEN_A.toString());
            assertThat(queryString(app, "SELECT id::text FROM mfa_credential")).isEqualTo(MFA_A.toString());
            assertThat(queryString(app, "SELECT id::text FROM mfa_recovery_code"))
                    .isEqualTo(RECOVERY_A.toString());
            // Other tests add audit events to Org A, so check visibility by id and organisation.
            assertThat(queryInt(app, "SELECT count(*) FROM audit_event WHERE id = '" + AUDIT_A + "'"))
                    .isEqualTo(1);
            assertThat(queryInt(app, "SELECT count(*) FROM audit_event WHERE id = '" + AUDIT_B + "'"))
                    .isZero();
            assertThat(queryInt(app, "SELECT count(*) FROM audit_event WHERE organization_id IS NULL"))
                    .isZero();
            assertThat(queryInt(app, "SELECT count(*) FROM audit_event WHERE organization_id <> '" + ORG_A + "'"))
                    .isZero();
            app.rollback();
        }

        try (Connection app = appConnection()) {
            setTenant(app, ORG_B.toString());
            assertThat(queryString(app, "SELECT id::text FROM team")).isEqualTo(TEAM_B.toString());
            assertThat(queryString(app, "SELECT id::text FROM user_account")).isEqualTo(USER_B.toString());
            assertThat(queryInt(app, "SELECT count(*) FROM audit_event WHERE id = '" + AUDIT_B + "'"))
                    .isEqualTo(1);
            assertThat(queryInt(app, "SELECT count(*) FROM audit_event WHERE id = '" + AUDIT_A + "'"))
                    .isZero();
            assertThat(queryInt(app, "SELECT count(*) FROM audit_event WHERE organization_id <> '" + ORG_B + "'"))
                    .isZero();
            app.rollback();
        }
    }

    @Test
    void crossTenantUpdatesDeletesAndInsertsAreBlocked() throws Exception {
        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());
            assertThat(execute(app, "UPDATE team SET name = 'Hijacked' WHERE id = '" + TEAM_B + "'"))
                    .isZero();
            assertThat(execute(app, "DELETE FROM team WHERE id = '" + TEAM_B + "'"))
                    .isZero();
            assertThat(execute(app, "UPDATE user_account SET name = 'Hijacked' WHERE id = '" + USER_B + "'"))
                    .isZero();
            app.rollback();
        }

        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());
            assertThatThrownBy(() -> execute(
                            app,
                            "INSERT INTO team (id, organization_id, name) VALUES ('" + UUID.randomUUID() + "', '"
                                    + ORG_B + "', 'Injected')"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            app.rollback();
        }

        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());
            assertThatThrownBy(() -> execute(
                            app,
                            "INSERT INTO audit_event (id, organization_id, actor_type, action, trace_id) "
                                    + "VALUES ('" + UUID.randomUUID() + "', '" + ORG_B
                                    + "', 'SYSTEM', 'INJECTED', 'trace-inject')"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            app.rollback();
        }
    }

    @Test
    void compositeForeignKeyStopsCrossTenantTeamLink() throws Exception {
        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());
            // Org A user pointing at Org B's team: the row is visible in the RLS check but the
            // composite foreign key (organization_id, team_id) has no matching row.
            assertThatThrownBy(() -> execute(
                            app,
                            "INSERT INTO user_account (id, organization_id, email, name, status, team_id) "
                                    + "VALUES ('" + UUID.randomUUID() + "', '" + ORG_A + "', 'new@a.test', "
                                    + "'New User', 'INVITED', '" + TEAM_B + "')"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("23503"));
            app.rollback();
        }
    }

    @Test
    void auditEventIsAppendOnlyForAppRole() throws Exception {
        UUID eventId = UUID.randomUUID();
        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());
            assertThat(execute(
                            app,
                            "INSERT INTO audit_event (id, organization_id, actor_type, action, entity_type, trace_id) "
                                    + "VALUES ('" + eventId + "', '" + ORG_A
                                    + "', 'SYSTEM', 'TEST_EVENT', 'user', 'trace-test')"))
                    .isEqualTo(1);
            app.commit();
        }

        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());
            assertThatThrownBy(() ->
                            execute(app, "UPDATE audit_event SET action = 'CHANGED' WHERE id = '" + eventId + "'"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            app.rollback();
        }

        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());
            assertThatThrownBy(() -> execute(app, "DELETE FROM audit_event WHERE id = '" + eventId + "'"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            app.rollback();
        }

        try (Connection app = appConnection()) {
            assertThatThrownBy(() -> execute(
                            app,
                            "INSERT INTO audit_event (id, organization_id, actor_type, action, trace_id) "
                                    + "VALUES ('" + UUID.randomUUID() + "', '" + ORG_A
                                    + "', 'SYSTEM', 'NO_CONTEXT', 'trace-none')"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            app.rollback();
        }

        // The original row is unchanged and visible only to its own tenant.
        try (Connection app = appConnection()) {
            setTenant(app, ORG_A.toString());
            assertThat(queryString(app, "SELECT action FROM audit_event WHERE id = '" + eventId + "'"))
                    .isEqualTo("TEST_EVENT");
            app.rollback();
        }
        try (Connection app = appConnection()) {
            setTenant(app, ORG_B.toString());
            assertThat(queryInt(app, "SELECT count(*) FROM audit_event WHERE id = '" + eventId + "'"))
                    .isZero();
            app.rollback();
        }
    }

    @Test
    void tokenLookupFunctionsWorkWithoutTenantContext() throws Exception {
        try (Connection app = appConnection()) {
            // No tenant context yet: direct reads see nothing.
            assertThat(queryInt(app, "SELECT count(*) FROM refresh_session")).isZero();

            UUID lookedUpOrg;
            try (PreparedStatement ps = app.prepareStatement(
                    "SELECT organization_id, session_id, user_id, family_id FROM app.lookup_refresh_token(?)")) {
                ps.setString(1, HASH_B);
                try (ResultSet rs = ps.executeQuery()) {
                    assertThat(rs.next()).isTrue();
                    lookedUpOrg = rs.getObject("organization_id", UUID.class);
                    assertThat(lookedUpOrg).isEqualTo(ORG_B);
                    assertThat(rs.getObject("session_id", UUID.class)).isEqualTo(SESSION_B);
                    assertThat(rs.getObject("user_id", UUID.class)).isEqualTo(USER_B);
                    assertThat(rs.getObject("family_id", UUID.class)).isEqualTo(SESSION_B);
                    assertThat(rs.next()).isFalse();
                }
            }
            app.rollback();

            // With the context set from the lookup, the row is readable and Org A stays hidden.
            try (Connection scoped = appConnection()) {
                setTenant(scoped, lookedUpOrg.toString());
                assertThat(queryString(scoped, "SELECT id::text FROM refresh_session"))
                        .isEqualTo(SESSION_B.toString());
                assertThat(queryInt(scoped, "SELECT count(*) FROM refresh_session WHERE id = '" + SESSION_A + "'"))
                        .isZero();
                scoped.rollback();
            }
        }

        try (Connection app = appConnection()) {
            try (PreparedStatement ps = app.prepareStatement(
                    "SELECT organization_id, token_id, user_id, purpose FROM app.lookup_one_time_token(?)")) {
                ps.setString(1, TOKEN_HASH_B);
                try (ResultSet rs = ps.executeQuery()) {
                    assertThat(rs.next()).isTrue();
                    assertThat(rs.getObject("organization_id", UUID.class)).isEqualTo(ORG_B);
                    assertThat(rs.getObject("token_id", UUID.class)).isEqualTo(TOKEN_B);
                    assertThat(rs.getObject("user_id", UUID.class)).isEqualTo(USER_B);
                    assertThat(rs.getString("purpose")).isEqualTo("PASSWORD_RESET");
                    assertThat(rs.next()).isFalse();
                }
            }
            app.rollback();
        }
    }

    @Test
    void platformLoginCannotReadTenantDataOrCallLookupFunctions() throws Exception {
        try (Connection platform =
                DriverManager.getConnection(postgres.getJdbcUrl(), "crm_platform", PLATFORM_PASSWORD)) {
            assertThatThrownBy(() -> queryInt(platform, "SELECT count(*) FROM user_account"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            assertThatThrownBy(() -> queryInt(platform, "SELECT count(*) FROM refresh_session"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            assertThatThrownBy(() -> queryInt(platform, "SELECT count(*) FROM organization"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            assertThatThrownBy(() -> {
                        try (PreparedStatement ps =
                                platform.prepareStatement("SELECT * FROM app.lookup_refresh_token(?)")) {
                            ps.setString(1, HASH_B);
                            ps.executeQuery();
                        }
                    })
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
        }
    }

    @Test
    void referenceTablesAreReadOnlyForAppRole() throws Exception {
        try (Connection app = appConnection()) {
            assertThat(queryInt(app, "SELECT count(*) FROM role")).isEqualTo(3);
            assertThat(queryInt(app, "SELECT count(*) FROM permission")).isEqualTo(35);
            assertThat(queryInt(app, "SELECT count(*) FROM role_permission")).isEqualTo(76);
            assertThat(queryString(app, "SELECT slug FROM organization ORDER BY slug LIMIT 1"))
                    .isEqualTo("org-a");
            app.rollback();
        }

        try (Connection app = appConnection()) {
            assertThatThrownBy(() -> execute(
                            app,
                            "INSERT INTO organization (id, name, slug) VALUES ('" + UUID.randomUUID()
                                    + "', 'Rogue', 'rogue')"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            app.rollback();
        }

        try (Connection app = appConnection()) {
            assertThatThrownBy(() -> execute(app, "UPDATE role SET name = 'Changed' WHERE code = 'ADMIN'"))
                    .isInstanceOf(SQLException.class)
                    .satisfies(error ->
                            assertThat(((SQLException) error).getSQLState()).isEqualTo("42501"));
            app.rollback();
        }
    }

    private static Connection appConnection() throws SQLException {
        Connection connection = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_app", APP_PASSWORD);
        connection.setAutoCommit(false);
        return connection;
    }

    private static void setTenant(Connection connection, String organizationId) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement("SELECT set_config('app.organization_id', ?, true)")) {
            ps.setString(1, organizationId);
            ps.execute();
        }
    }

    private static int execute(Connection connection, String sql) throws SQLException {
        try (Statement statement = connection.createStatement()) {
            return statement.executeUpdate(sql);
        }
    }

    private static int queryInt(Connection connection, String sql) throws SQLException {
        try (Statement statement = connection.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            assertThat(rs.next()).isTrue();
            return rs.getInt(1);
        }
    }

    private static String queryString(Connection connection, String sql) throws SQLException {
        try (Statement statement = connection.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            assertThat(rs.next()).isTrue();
            return rs.getString(1);
        }
    }

    private static boolean queryBoolean(Connection connection, String sql) throws SQLException {
        try (Statement statement = connection.createStatement();
                ResultSet rs = statement.executeQuery(sql)) {
            assertThat(rs.next()).isTrue();
            return rs.getBoolean(1);
        }
    }
}
