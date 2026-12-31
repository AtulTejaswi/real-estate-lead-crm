package com.example.crm.privacy;

import com.example.crm.file.ObjectStorage;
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
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * SET-04: retention purge (D7). For each organisation, erases lost leads whose last loss is older
 * than the organisation's retention months and archived leads older than the same period. Erasure
 * covers the lead row, timeline and history rows, and stored files. Audited as RETENTION_PURGED.
 *
 * <p>Also removes document files that are no longer needed: export CSVs after the configured
 * retention days, import source files when a job is finished, and import error files and row errors
 * after the error retention days. Expired idempotency responses are removed the same way.
 */
@Service
public class RetentionService {

    private static final Logger log = LoggerFactory.getLogger(RetentionService.class);

    private final JdbcTemplate jdbc;
    private final PersonalDataErasureService erasureService;
    private final AuditEventWriter auditEventWriter;
    private final ObjectStorage storage;
    private final int exportRetentionDays;
    private final int importErrorRetentionDays;
    private final int idempotencyRetentionDays;

    public RetentionService(
            JdbcTemplate jdbc,
            PersonalDataErasureService erasureService,
            AuditEventWriter auditEventWriter,
            ObjectStorage storage,
            @Value("${crm.exports.retention-days:7}") int exportRetentionDays,
            @Value("${crm.imports.error-retention-days:30}") int importErrorRetentionDays,
            @Value("${crm.idempotency.retention-days:7}") int idempotencyRetentionDays) {
        this.jdbc = jdbc;
        this.erasureService = erasureService;
        this.auditEventWriter = auditEventWriter;
        this.storage = storage;
        this.exportRetentionDays = exportRetentionDays;
        this.importErrorRetentionDays = importErrorRetentionDays;
        this.idempotencyRetentionDays = idempotencyRetentionDays;
    }

    /**
     * Runs the purge and document clean-up for every organisation. Returns the number of leads erased.
     * A transaction-scoped advisory lock skips the run when another API instance is already running it.
     */
    @Transactional
    public int run() {
        Boolean locked = jdbc.queryForObject(
                "SELECT pg_try_advisory_xact_lock(hashtext(?))", Boolean.class, "crm-retention-job");
        if (!Boolean.TRUE.equals(locked)) {
            log.info("Retention run skipped: another instance is already running it.");
            return 0;
        }
        List<UUID> orgIds =
                jdbc.query("SELECT id FROM organization ORDER BY id", (rs, rowNum) -> rs.getObject("id", UUID.class));
        int total = 0;
        for (UUID orgId : orgIds) {
            try {
                total += purge(orgId);
            } catch (RuntimeException e) {
                log.error("Retention purge failed for organisation {}", orgId, e);
            }
            try {
                cleanupExports(orgId);
            } catch (RuntimeException e) {
                log.error("Export file clean-up failed for organisation {}", orgId, e);
            }
            try {
                cleanupImports(orgId);
            } catch (RuntimeException e) {
                log.error("Import file clean-up failed for organisation {}", orgId, e);
            }
            try {
                cleanupIdempotency(orgId);
            } catch (RuntimeException e) {
                log.error("Idempotency clean-up failed for organisation {}", orgId, e);
            }
        }
        return total;
    }

    private int purge(UUID orgId) {
        setTenant(orgId);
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

    private void cleanupExports(UUID orgId) {
        setTenant(orgId);
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT id, storage_key FROM export_job WHERE organization_id = ? AND status = 'COMPLETED'"
                        + " AND storage_key IS NOT NULL AND finished_at IS NOT NULL"
                        + " AND finished_at < now() - (? * interval '1 day')",
                orgId,
                exportRetentionDays);
        for (Map<String, Object> row : rows) {
            deleteStoredObject((String) row.get("storage_key"));
            jdbc.update(
                    "UPDATE export_job SET status = 'EXPIRED', storage_key = NULL, updated_at = now()"
                            + " WHERE organization_id = ? AND id = ?",
                    orgId,
                    row.get("id"));
        }
    }

    private void cleanupImports(UUID orgId) {
        setTenant(orgId);
        // Old finished jobs from before the immediate source-file removal, or where removal failed.
        List<Map<String, Object>> sources = jdbc.queryForList(
                "SELECT id, storage_key FROM import_job WHERE organization_id = ? AND storage_key IS NOT NULL"
                        + " AND source_deleted_at IS NULL AND status IN ('COMPLETED', 'FAILED', 'CANCELLED')"
                        + " AND finished_at IS NOT NULL AND finished_at < now() - interval '1 hour'",
                orgId);
        for (Map<String, Object> row : sources) {
            deleteStoredObject((String) row.get("storage_key"));
            jdbc.update(
                    "UPDATE import_job SET source_deleted_at = now() WHERE organization_id = ? AND id = ?",
                    orgId,
                    row.get("id"));
        }
        List<Map<String, Object>> errors = jdbc.queryForList(
                "SELECT j.id, j.error_file_attachment_id, a.storage_key AS error_key FROM import_job j"
                        + " LEFT JOIN attachment a ON a.organization_id = j.organization_id"
                        + " AND a.id = j.error_file_attachment_id WHERE j.organization_id = ?"
                        + " AND j.status = 'COMPLETED' AND j.finished_at IS NOT NULL"
                        + " AND j.finished_at < now() - (? * interval '1 day')"
                        + " AND (j.error_file_attachment_id IS NOT NULL OR EXISTS (SELECT 1 FROM import_row_error e"
                        + " WHERE e.organization_id = j.organization_id AND e.import_job_id = j.id))",
                orgId,
                importErrorRetentionDays);
        for (Map<String, Object> row : errors) {
            Object attachmentId = row.get("error_file_attachment_id");
            deleteStoredObject((String) row.get("error_key"));
            jdbc.update(
                    "UPDATE import_job SET error_file_attachment_id = NULL, updated_at = now()"
                            + " WHERE organization_id = ? AND id = ?",
                    orgId,
                    row.get("id"));
            if (attachmentId != null) {
                jdbc.update("DELETE FROM attachment WHERE organization_id = ? AND id = ?", orgId, attachmentId);
            }
            jdbc.update(
                    "DELETE FROM import_row_error WHERE organization_id = ? AND import_job_id = ?",
                    orgId,
                    row.get("id"));
        }
    }

    private void cleanupIdempotency(UUID orgId) {
        setTenant(orgId);
        int deleted = jdbc.update(
                "DELETE FROM idempotency_record WHERE organization_id = ?"
                        + " AND created_at < now() - (? * interval '1 day')",
                orgId,
                idempotencyRetentionDays);
        if (deleted > 0) {
            log.info("Removed {} expired idempotency records for organisation {}", deleted, orgId);
        }
    }

    private void deleteStoredObject(String key) {
        if (key == null || key.isBlank()) {
            return;
        }
        try {
            storage.delete(key);
        } catch (RuntimeException e) {
            log.warn("Could not remove a retained document: {}", e.getMessage());
        }
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }
}
