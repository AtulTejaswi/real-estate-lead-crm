package com.example.crm.privacy;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEventWriter;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * SET-04: retention purge (D7). For each organisation, erases lost leads whose last loss is older
 * than the organisation's retention months and archived leads older than the same period. Erasure
 * covers the lead row, timeline and history rows, and stored files. Audited as RETENTION_PURGED.
 */
@Service
public class RetentionService {

    private static final Logger log = LoggerFactory.getLogger(RetentionService.class);

    private final JdbcTemplate jdbc;
    private final PersonalDataErasureService erasureService;
    private final AuditEventWriter auditEventWriter;

    public RetentionService(
            JdbcTemplate jdbc, PersonalDataErasureService erasureService, AuditEventWriter auditEventWriter) {
        this.jdbc = jdbc;
        this.erasureService = erasureService;
        this.auditEventWriter = auditEventWriter;
    }

    /** Runs the purge for every organisation. Returns the number of leads erased. */
    @Transactional
    public int run() {
        List<UUID> orgIds =
                jdbc.query("SELECT id FROM organization ORDER BY id", (rs, rowNum) -> rs.getObject("id", UUID.class));
        int total = 0;
        for (UUID orgId : orgIds) {
            try {
                total += purge(orgId);
            } catch (RuntimeException e) {
                log.error("Retention purge failed for organisation {}", orgId, e);
            }
        }
        return total;
    }

    private int purge(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
        Integer months =
                jdbc.queryForObject("SELECT retention_months FROM organization WHERE id = ?", Integer.class, orgId);
        if (months == null) {
            return 0;
        }
        Instant cutoff = OffsetDateTime.now(ZoneOffset.UTC).minusMonths(months).toInstant();
        Timestamp cutoffTs = Timestamp.from(cutoff);
        List<UUID> leadIds = jdbc.query(
                "SELECT l.id FROM lead l LEFT JOIN pipeline_stage s ON s.organization_id = l.organization_id"
                        + " AND s.id = l.stage_id WHERE l.organization_id = ? AND ("
                        + "(s.category = 'LOST' AND COALESCE(l.lost_at, l.updated_at, l.created_at) < ?)"
                        + " OR (l.archived_at IS NOT NULL AND l.archived_at < ?))",
                (rs, rowNum) -> rs.getObject("id", UUID.class),
                orgId,
                cutoffTs,
                cutoffTs);
        if (leadIds.isEmpty()) {
            return 0;
        }
        int erased = erasureService.eraseLeads(orgId, leadIds);
        auditEventWriter.write(new AuditEvent(
                orgId,
                null,
                AuditEvent.ActorType.SYSTEM,
                "RETENTION_PURGED",
                "organization",
                orgId,
                null,
                null,
                "retention-job",
                Map.of("leadsErased", erased, "retentionMonths", months)));
        log.info("Retention purged {} leads for organisation {}", erased, orgId);
        return erased;
    }
}
