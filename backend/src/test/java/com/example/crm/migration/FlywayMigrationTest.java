package com.example.crm.migration;

import static org.assertj.core.api.Assertions.assertThat;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.Test;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/**
 * Migration gate (plan section 9, 12): Flyway must apply every migration cleanly on an empty
 * PostgreSQL 18 database as the non-superuser owner login (crm_owner), and be idempotent. Needs
 * Docker; skipped automatically when no Docker daemon is available. CI runs it on every pull
 * request.
 */
@Testcontainers(disabledWithoutDocker = true)
class FlywayMigrationTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";

    @Container
    static PostgreSQLContainer<?> postgres =
            new PostgreSQLContainer<>(DockerImageName.parse("postgres:18")).withInitScript("db/test-roles.sql");

    @Test
    void appliesAllMigrationsOnEmptyDatabaseAsOwnerAndIsIdempotent() throws Exception {
        Flyway flyway = Flyway.configure()
                .dataSource(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD)
                .locations("classpath:db/migration")
                .cleanDisabled(true)
                .load();

        flyway.migrate();

        assertThat(flyway.info().applied()).hasSize(14);
        assertThat(flyway.info().current().getVersion().getVersion()).isEqualTo("14");
        assertThat(flyway.info().pending()).isEmpty();

        flyway.migrate();
        assertThat(flyway.info().applied()).hasSize(14);

        try (Connection connection = DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD)) {
            assertThat(queryString(connection, "SELECT value FROM app_metadata WHERE key = 'schema_phase'"))
                    .isEqualTo("10");
            assertThat(queryInt(
                            connection, "SELECT count(*) FROM pg_extension WHERE extname IN ('pgcrypto', 'pg_trgm')"))
                    .isEqualTo(2);

            // Roles, permissions and role-permission seeds (docs/security/permission-matrix.md).
            assertThat(queryInt(connection, "SELECT count(*) FROM role")).isEqualTo(3);
            assertThat(queryInt(connection, "SELECT count(*) FROM permission")).isEqualTo(35);
            assertThat(queryInt(connection, "SELECT count(*) FROM role_permission"))
                    .isEqualTo(76);
            assertThat(queryInt(
                            connection,
                            "SELECT count(*) FROM role_permission rp JOIN role r ON r.id = rp.role_id "
                                    + "WHERE r.code = 'ADMIN'"))
                    .isEqualTo(34);
            assertThat(queryInt(
                            connection,
                            "SELECT count(*) FROM role_permission rp JOIN role r ON r.id = rp.role_id "
                                    + "JOIN permission p ON p.id = rp.permission_id "
                                    + "WHERE r.code = 'MANAGER' AND p.code = 'settings.write'"))
                    .isZero();
            assertThat(queryInt(
                            connection,
                            "SELECT count(*) FROM role_permission rp JOIN role r ON r.id = rp.role_id "
                                    + "JOIN permission p ON p.id = rp.permission_id "
                                    + "WHERE r.code = 'AGENT' AND p.code = 'lead.assign'"))
                    .isZero();

            // Row-level security is enabled on every tenant table.
            assertThat(
                            queryInt(
                                    connection,
                                    "SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND rowsecurity "
                                            + "AND tablename IN ('team', 'user_account', 'user_role', 'refresh_session', "
                                            + "'one_time_token', 'mfa_credential', 'mfa_recovery_code', 'audit_event', "
                                            + "'lead_source', 'pipeline_stage', 'lead', 'lost_reason', 'tag', "
                                            + "'property_type', 'lead_activity', 'lead_stage_history', "
                                            + "'lead_assignment_history', 'idempotency_record', "
                                            + "'follow_up_task', 'site_visit', 'notification', 'property', 'attachment', "
                                            + "'saved_view', 'import_job', 'import_row_error', 'export_job', 'privacy_request')"))
                    .isEqualTo(28);
            assertThat(
                            queryString(
                                    connection,
                                    "SELECT tableowner FROM pg_tables WHERE schemaname = 'public' AND tablename = 'user_account'"))
                    .isEqualTo("crm_owner");

            // Privileges: runtime logins are least-privilege; audit log is append-only.
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.audit_event', 'SELECT')"))
                    .isTrue();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.audit_event', 'INSERT')"))
                    .isTrue();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.audit_event', 'UPDATE')"))
                    .isFalse();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.audit_event', 'DELETE')"))
                    .isFalse();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.user_account', 'DELETE')"))
                    .isFalse();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_platform', 'public.user_account', 'SELECT')"))
                    .isFalse();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.organization', 'INSERT')"))
                    .isFalse();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.organization', 'UPDATE')"))
                    .isTrue();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.organization', 'DELETE')"))
                    .isFalse();
            assertThat(queryBoolean(
                            connection, "SELECT has_table_privilege('crm_app', 'public.privacy_request', 'DELETE')"))
                    .isFalse();
            assertThat(queryBoolean(
                            connection,
                            "SELECT has_function_privilege('public', 'app.lookup_refresh_token(text)', 'EXECUTE')"))
                    .isFalse();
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
