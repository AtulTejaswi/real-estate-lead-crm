package com.example.crm.identity;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.slf4j.MDC;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** S4 teams: list, create, rename and delete (delete only when empty). */
@Service
public class TeamService {

    private final JdbcTemplate jdbc;
    private final AuditEventWriter auditEventWriter;

    public TeamService(JdbcTemplate jdbc, AuditEventWriter auditEventWriter) {
        this.jdbc = jdbc;
        this.auditEventWriter = auditEventWriter;
    }

    public record TeamView(UUID id, String name, int memberCount, boolean active) {}

    @Transactional
    public List<TeamView> listTeams(UserAdminService.Actor actor) {
        setTenantContext(actor.orgId());
        if ("AGENT".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "You cannot list teams.");
        }
        String sql = """
                SELECT t.id, t.name, t.active,
                       (SELECT count(*) FROM user_account u
                        WHERE u.organization_id = t.organization_id AND u.team_id = t.id) AS member_count
                FROM team t
                WHERE t.organization_id = ?
                """;
        if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                return List.of();
            }
            return jdbc.query(
                    sql + " AND t.id = ? ORDER BY t.name",
                    (rs, rowNum) -> new TeamView(
                            rs.getObject("id", UUID.class),
                            rs.getString("name"),
                            rs.getInt("member_count"),
                            rs.getBoolean("active")),
                    actor.orgId(),
                    actor.teamId());
        }
        return jdbc.query(
                sql + " ORDER BY t.name",
                (rs, rowNum) -> new TeamView(
                        rs.getObject("id", UUID.class),
                        rs.getString("name"),
                        rs.getInt("member_count"),
                        rs.getBoolean("active")),
                actor.orgId());
    }

    @Transactional
    public TeamView createTeam(UserAdminService.Actor actor, String name) {
        setTenantContext(actor.orgId());
        requireAdmin(actor);
        String cleanName = cleanName(name);
        Long duplicates = jdbc.queryForObject(
                "SELECT count(*) FROM team WHERE organization_id = ? AND lower(name) = lower(?)",
                Long.class,
                actor.orgId(),
                cleanName);
        if (duplicates != null && duplicates > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "TEAM_EXISTS", "A team with this name already exists.");
        }
        UUID teamId = Uuids.v7();
        jdbc.update("""
                INSERT INTO team (id, organization_id, name, active, created_by)
                VALUES (?, ?, ?, true, ?)
                """, teamId, actor.orgId(), cleanName, actor.userId());
        audit(actor, "TEAM_CREATED", teamId, Map.of());
        return new TeamView(teamId, cleanName, 0, true);
    }

    @Transactional
    public TeamView updateTeam(UserAdminService.Actor actor, UUID teamId, String name) {
        setTenantContext(actor.orgId());
        requireAdmin(actor);
        String cleanName = cleanName(name);
        loadTeam(actor, teamId);
        Long duplicates = jdbc.queryForObject(
                "SELECT count(*) FROM team WHERE organization_id = ? AND lower(name) = lower(?) AND id <> ?",
                Long.class,
                actor.orgId(),
                cleanName,
                teamId);
        if (duplicates != null && duplicates > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "TEAM_EXISTS", "A team with this name already exists.");
        }
        jdbc.update("""
                UPDATE team
                SET name = ?, version = version + 1, updated_at = now(), updated_by = ?
                WHERE organization_id = ? AND id = ?
                """, cleanName, actor.userId(), actor.orgId(), teamId);
        audit(actor, "TEAM_RENAMED", teamId, Map.of());
        return loadTeam(actor, teamId);
    }

    @Transactional
    public void deleteTeam(UserAdminService.Actor actor, UUID teamId) {
        setTenantContext(actor.orgId());
        requireAdmin(actor);
        loadTeam(actor, teamId);
        Long members = jdbc.queryForObject(
                "SELECT count(*) FROM user_account WHERE organization_id = ? AND team_id = ?",
                Long.class,
                actor.orgId(),
                teamId);
        if (members != null && members > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "TEAM_NOT_EMPTY", "A team must be empty before deletion.");
        }
        jdbc.update("DELETE FROM team WHERE organization_id = ? AND id = ?", actor.orgId(), teamId);
        audit(actor, "TEAM_DELETED", teamId, Map.of());
    }

    private void setTenantContext(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private TeamView loadTeam(UserAdminService.Actor actor, UUID teamId) {
        List<TeamView> rows = jdbc.query(
                """
                SELECT t.id, t.name, t.active,
                       (SELECT count(*) FROM user_account u
                        WHERE u.organization_id = t.organization_id AND u.team_id = t.id) AS member_count
                FROM team t
                WHERE t.organization_id = ? AND t.id = ?
                """,
                (rs, rowNum) -> new TeamView(
                        rs.getObject("id", UUID.class),
                        rs.getString("name"),
                        rs.getInt("member_count"),
                        rs.getBoolean("active")),
                actor.orgId(),
                teamId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Team not found.");
        }
        return rows.get(0);
    }

    private static void requireAdmin(UserAdminService.Actor actor) {
        if (!"ADMIN".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only an Admin can manage teams.");
        }
    }

    private static String cleanName(String name) {
        if (name == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "name is required.");
        }
        String clean = name.strip();
        if (clean.isEmpty() || clean.length() > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "name must be 1 to 100 characters.");
        }
        return clean;
    }

    private void audit(UserAdminService.Actor actor, String action, UUID entityId, Map<String, Object> details) {
        String traceId = MDC.get("traceId");
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                AuditEvent.ActorType.USER,
                action,
                "team",
                entityId,
                null,
                null,
                traceId == null || traceId.isBlank() ? "no-trace" : traceId,
                details));
    }
}
