package com.example.crm.identity;

import java.util.UUID;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * AUTH-09: reassigns open (non-archived) leads when a user is deactivated. It reads the lead
 * table directly so the identity module does not depend on the lead module.
 */
@Component
public class JdbcWorkReassignmentPort implements WorkReassignmentPort {

    private final JdbcTemplate jdbc;

    public JdbcWorkReassignmentPort(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public long countOpenWork(UUID orgId, UUID userId) {
        Long leads = jdbc.queryForObject(
                "SELECT count(*) FROM lead WHERE organization_id = ? AND assigned_user_id = ? AND archived_at IS NULL",
                Long.class,
                orgId,
                userId);
        return leads == null ? 0 : leads;
    }

    @Override
    public void reassignOpenWork(UUID orgId, UUID fromUserId, UUID toUserId) {
        jdbc.update(
                "INSERT INTO lead_assignment_history (id, organization_id, lead_id, from_user_id, to_user_id, "
                        + "reason, assigned_by) SELECT gen_random_uuid(), l.organization_id, l.id, ?, ?, "
                        + "'User deactivated', ? FROM lead l "
                        + "WHERE l.organization_id = ? AND l.assigned_user_id = ? AND l.archived_at IS NULL",
                fromUserId,
                toUserId,
                toUserId,
                orgId,
                fromUserId);
        jdbc.update(
                "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, summary, details) "
                        + "SELECT gen_random_uuid(), l.organization_id, l.id, 'ASSIGNED', ?, 'Lead reassigned', "
                        + "jsonb_build_object('fromUserId', ?::text, 'toUserId', ?::text) FROM lead l "
                        + "WHERE l.organization_id = ? AND l.assigned_user_id = ? AND l.archived_at IS NULL",
                toUserId,
                fromUserId.toString(),
                toUserId.toString(),
                orgId,
                fromUserId);
        jdbc.update(
                "UPDATE lead SET assigned_user_id = ?, version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND assigned_user_id = ? AND archived_at IS NULL",
                toUserId,
                toUserId,
                orgId,
                fromUserId);
    }
}
