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
 * S4 integration gate on PostgreSQL 18 with the runtime login under RLS: invite links work once
 * and expire, duplicate emails return 409, the last active Admin cannot be demoted, teams delete
 * only when empty, stale ETags return 412, and Manager/Agent scopes are enforced.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@Testcontainers(disabledWithoutDocker = true)
class UserAdminTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";
    private static final String PASSWORD = "correct horse battery staple 42";
    private static final String NEW_PASSWORD = "another long unique passphrase 77";

    private static final UUID ORG_ID = UUID.fromString("11111111-1111-7111-8111-111111111111");
    private static final UUID ADMIN_ID = UUID.fromString("22222222-2222-7222-8222-222222222222");
    private static final UUID AGENT_ID = UUID.fromString("33333333-3333-7333-8333-333333333333");
    private static final UUID MANAGER_ID = UUID.fromString("44444444-4444-7444-8444-444444444444");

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
    UserAdminService userAdminService;

    @Autowired
    TeamService teamService;

    @Autowired
    PasswordHasher passwordHasher;

    @BeforeEach
    void seed() {
        String hash = passwordHasher.hash(PASSWORD);
        ownerExecute("TRUNCATE TABLE audit_event, mfa_recovery_code, mfa_credential, one_time_token, "
                + "refresh_session, user_role, user_account, team, organization CASCADE");
        ownerExecute("INSERT INTO organization (id, name, slug) VALUES ('%s', 'Acme Realty', 'acme-realty')"
                .formatted(ORG_ID));
        ownerExecute("""
                INSERT INTO team (id, organization_id, name) VALUES
                    ('77777777-7777-7777-8777-777777777777', '%s', 'Team A'),
                    ('88888888-8888-7888-8888-888888888888', '%s', 'Team B')
                """.formatted(ORG_ID, ORG_ID));
        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status, team_id)
                VALUES
                    ('%s', '%s', 'admin@acme.test', 'Asha Rao', '%s', 'ACTIVE', NULL),
                    ('%s', '%s', 'agent@acme.test', 'Ravi Kumar', '%s', 'ACTIVE', '77777777-7777-7777-8777-777777777777'),
                    ('%s', '%s', 'manager@acme.test', 'Meera Nair', '%s', 'ACTIVE', '77777777-7777-7777-8777-777777777777')
                """.formatted(ADMIN_ID, ORG_ID, hash, AGENT_ID, ORG_ID, hash, MANAGER_ID, ORG_ID, hash));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'ADMIN'
                UNION ALL
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'AGENT'
                UNION ALL
                SELECT '%s'::uuid, '%s'::uuid, id FROM role WHERE code = 'MANAGER'
                """.formatted(ORG_ID, ADMIN_ID, ORG_ID, AGENT_ID, ORG_ID, MANAGER_ID));
    }

    @Test
    void inviteLinkWorksOnceAndFailsAfterExpiry() {
        UserAdminService.Actor actor = admin();
        UserAdminService.UserView invited =
                userAdminService.inviteUser(actor, "new@acme.test", "New Person", "AGENT", null);

        assertThat(invited.status()).isEqualTo("INVITED");
        assertThat(invited.role()).isEqualTo("AGENT");
        assertThat(invited.activationLink()).startsWith("http://localhost:5173/accept-invitation?token=");
        String token = tokenFrom(invited.activationLink());

        assertThat(userAdminService.acceptInvitation(token, NEW_PASSWORD)).isEqualTo(UserAdminService.AcceptResult.OK);
        assertThat(ownerString("SELECT status FROM user_account WHERE id = '%s'".formatted(invited.id())))
                .isEqualTo("ACTIVE");
        assertThat(ownerString("SELECT password_hash FROM user_account WHERE id = '%s'".formatted(invited.id())))
                .isNotNull();
        assertThat(userAdminService.acceptInvitation(token, NEW_PASSWORD))
                .isEqualTo(UserAdminService.AcceptResult.INVALID_TOKEN);

        UserAdminService.UserView second =
                userAdminService.inviteUser(actor, "second@acme.test", "Second Person", "MANAGER", null);
        String secondToken = tokenFrom(second.activationLink());
        ownerExecute("UPDATE one_time_token SET created_at = now() - interval '8 days', "
                + "expires_at = now() - interval '1 day' WHERE purpose = 'INVITATION' AND user_id = '%s'"
                        .formatted(second.id()));
        assertThat(userAdminService.acceptInvitation(secondToken, NEW_PASSWORD))
                .isEqualTo(UserAdminService.AcceptResult.INVALID_TOKEN);
    }

    @Test
    void duplicateEmailReturns409() {
        UserAdminService.Actor actor = admin();
        userAdminService.inviteUser(actor, "dup@acme.test", "First", "AGENT", null);

        assertThatThrownBy(() -> userAdminService.inviteUser(actor, "DUP@acme.test", "Second", "AGENT", null))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> {
                    ApiException ex = (ApiException) e;
                    assertThat(ex.getStatus()).isEqualTo(HttpStatus.CONFLICT);
                    assertThat(ex.getCode()).isEqualTo("EMAIL_EXISTS");
                });
    }

    @Test
    void lastActiveAdminCannotBeDemoted() {
        UserAdminService.Actor actor = admin();
        assertThatThrownBy(() -> userAdminService.updateUser(
                        actor, ADMIN_ID, "\"0\"", false, null, true, "MANAGER", false, null))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> assertThat(((ApiException) e).getStatus()).isEqualTo(HttpStatus.UNPROCESSABLE_ENTITY));

        ownerExecute("""
                INSERT INTO user_account (id, organization_id, email, name, password_hash, status)
                VALUES ('99999999-9999-7999-8999-999999999999', '%s', 'admin2@acme.test', 'Second Admin', '%s', 'ACTIVE')
                """.formatted(ORG_ID, passwordHasher.hash(PASSWORD)));
        ownerExecute("""
                INSERT INTO user_role (organization_id, user_id, role_id)
                SELECT '%s'::uuid, '99999999-9999-7999-8999-999999999999'::uuid, id FROM role WHERE code = 'ADMIN'
                """.formatted(ORG_ID));

        UserAdminService.UserView updated =
                userAdminService.updateUser(actor, ADMIN_ID, "\"0\"", false, null, true, "MANAGER", false, null);
        assertThat(updated.role()).isEqualTo("MANAGER");
        assertThat(updated.version()).isEqualTo(1);
    }

    @Test
    void teamDeletesOnlyWhenEmpty() {
        UserAdminService.Actor actor = admin();
        TeamService.TeamView team = teamService.createTeam(actor, "Field");
        UserAdminService.UserView invited =
                userAdminService.inviteUser(actor, "member@acme.test", "Member", "AGENT", team.id());

        assertThatThrownBy(() -> teamService.deleteTeam(actor, team.id()))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> {
                    ApiException ex = (ApiException) e;
                    assertThat(ex.getStatus()).isEqualTo(HttpStatus.CONFLICT);
                    assertThat(ex.getCode()).isEqualTo("TEAM_NOT_EMPTY");
                });

        userAdminService.updateUser(actor, invited.id(), "\"0\"", false, null, false, null, true, null);
        teamService.deleteTeam(actor, team.id());
        assertThat(ownerCount("SELECT count(*) FROM team WHERE id = '%s'".formatted(team.id())))
                .isZero();
    }

    @Test
    void staleEtagReturns412AndActivateUsesIfMatch() {
        UserAdminService.Actor actor = admin();
        UserAdminService.UserView invited =
                userAdminService.inviteUser(actor, "etag@acme.test", "Etag User", "AGENT", null);

        UserAdminService.UserView renamed = userAdminService.updateUser(
                actor, invited.id(), "\"0\"", true, "Renamed User", false, null, false, null);
        assertThat(renamed.version()).isEqualTo(1);
        assertThat(renamed.name()).isEqualTo("Renamed User");

        assertThatThrownBy(() -> userAdminService.updateUser(
                        actor, invited.id(), "\"0\"", true, "Again", false, null, false, null))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> assertThat(((ApiException) e).getStatus()).isEqualTo(HttpStatus.PRECONDITION_FAILED));

        ownerExecute("UPDATE user_account SET status = 'DEACTIVATED' WHERE id = '%s'".formatted(AGENT_ID));
        assertThatThrownBy(() -> userAdminService.activateUser(actor, AGENT_ID, "\"5\""))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> assertThat(((ApiException) e).getStatus()).isEqualTo(HttpStatus.PRECONDITION_FAILED));

        UserAdminService.UserView activated = userAdminService.activateUser(actor, AGENT_ID, "\"0\"");
        assertThat(activated.status()).isEqualTo("ACTIVE");
        assertThat(activated.version()).isEqualTo(1);
    }

    @Test
    void managerSeesOnlyOwnTeamAndAgentIsForbidden() {
        UserAdminService.Actor manager = userAdminService.requireActor(MANAGER_ID, ORG_ID);
        UserAdminService.Actor agent = userAdminService.requireActor(AGENT_ID, ORG_ID);

        List<TeamService.TeamView> teams = teamService.listTeams(manager);
        assertThat(teams).extracting(TeamService.TeamView::name).containsExactly("Team A");

        UserAdminService.UserPage page = userAdminService.listUsers(manager, 0, 20, null, null, null, null);
        assertThat(page.items())
                .extracting(UserAdminService.UserView::email)
                .containsExactlyInAnyOrder("agent@acme.test", "manager@acme.test");

        assertThatThrownBy(() -> userAdminService.listUsers(agent, 0, 20, null, null, null, null))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> assertThat(((ApiException) e).getStatus()).isEqualTo(HttpStatus.FORBIDDEN));
        assertThatThrownBy(() -> userAdminService.inviteUser(manager, "x@acme.test", "X", "AGENT", null))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> assertThat(((ApiException) e).getStatus()).isEqualTo(HttpStatus.FORBIDDEN));
    }

    private UserAdminService.Actor admin() {
        return userAdminService.requireActor(ADMIN_ID, ORG_ID);
    }

    private static String tokenFrom(String link) {
        return link.substring(link.indexOf("token=") + "token=".length());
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
