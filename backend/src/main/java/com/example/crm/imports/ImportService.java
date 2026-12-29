package com.example.crm.imports;

import com.example.crm.file.ObjectStorage;
import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEvent.ActorType;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.csv.CsvFiles;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Savepoint;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Executor;
import java.util.function.Supplier;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.core.JacksonException;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

/**
 * LEAD-06: CSV import. The steps are upload, map columns, validate, commit and result. Commit runs
 * as a background job; good rows are saved one by one so a bad row does not undo good ones. The
 * job stores the last finished row, so a job that stops mid-way resumes after a restart. Rows that
 * fail are written to an error CSV, stored as a private attachment.
 */
@Service
public class ImportService {

    private static final Logger log = LoggerFactory.getLogger(ImportService.class);
    private static final String UPLOAD_SCOPE = "CREATE_IMPORT";
    private static final String COMMIT_SCOPE = "IMPORT_COMMIT";
    private static final int MAX_ROWS = 50_000;
    private static final long MAX_BYTES = 10L * 1024 * 1024;
    private static final Set<String> TARGETS = Set.of(
            "name",
            "phone",
            "alternatePhone",
            "email",
            "location",
            "priority",
            "notes",
            "requirementBhk",
            "requirementArea",
            "purpose",
            "possessionTimeline",
            "doNotContact",
            "sourceId",
            "budgetMin",
            "budgetMax");
    private static final List<String> PRIORITIES = List.of("LOW", "MEDIUM", "HIGH", "URGENT");
    private static final List<String> PURPOSES = List.of("BUY", "RENT", "INVEST");

    private static final int COMMIT_BATCH_SIZE = 250;

    private final JdbcTemplate jdbc;
    private final ObjectStorage storage;
    private final AuditEventWriter auditEventWriter;
    private final ObjectMapper objectMapper;
    private final Executor jobExecutor;
    private final TransactionTemplate tx;

    public ImportService(
            JdbcTemplate jdbc,
            ObjectStorage storage,
            AuditEventWriter auditEventWriter,
            ObjectMapper objectMapper,
            @Qualifier("crmJobExecutor") Executor jobExecutor,
            PlatformTransactionManager transactionManager) {
        this.jdbc = jdbc;
        this.storage = storage;
        this.auditEventWriter = auditEventWriter;
        this.objectMapper = objectMapper;
        this.jobExecutor = jobExecutor;
        this.tx = new TransactionTemplate(transactionManager);
    }

    private record Actor(UUID orgId, UUID userId, String role) {}

    private record Table(List<String> headers, List<List<String>> rows) {}

    private record RowError(int rowNumber, String columnName, String code, String message) {}

    private record JobRow(
            UUID id,
            UUID orgId,
            UUID createdBy,
            String status,
            String fileName,
            String storageKey,
            String columnMappingJson,
            String duplicateStrategy,
            UUID defaultSourceId,
            UUID defaultAssigneeId,
            Integer totalRows,
            Integer validRows,
            Integer errorRows,
            Integer duplicateRows,
            Integer importedRows,
            int lastProcessedRow,
            String failureReason,
            UUID errorFileAttachmentId,
            Instant createdAt,
            Instant startedAt,
            Instant finishedAt,
            int version) {}

    public record ImportJobResponse(
            UUID id,
            String status,
            Map<String, String> columnMapping,
            Integer totalRows,
            Integer validRows,
            Integer errorRows,
            Integer duplicateRows,
            Integer importedRows,
            String failureReason,
            UUID errorFileAttachmentId,
            Instant createdAt,
            Instant startedAt,
            Instant finishedAt,
            int version) {}

    public record ImportRowError(Integer rowNumber, String columnName, String code, String message) {}

    public record DuplicateSample(Integer rowNumber, String matchedOn, String existingLeadNumber) {}

    public record ImportValidateResponse(
            ImportJobResponse job, List<ImportRowError> sampleErrors, List<DuplicateSample> duplicateSample) {}

    // ------------------------------------------------------------------ upload

    @Transactional
    public ImportJobResponse createImport(
            UUID orgId, UUID userId, String idempotencyKey, String fileName, byte[] bytes) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        if (idempotencyKey == null
                || idempotencyKey.isBlank()
                || idempotencyKey.length() < 16
                || idempotencyKey.length() > 80) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Idempotency-Key is required.");
        }
        String scope = UPLOAD_SCOPE + ":" + userId;
        UUID cached = loadIdempotent(orgId, scope, idempotencyKey);
        if (cached != null) {
            return loadJobResponse(orgId, cached);
        }
        if (bytes == null || bytes.length == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The file is empty.");
        }
        if (bytes.length > MAX_BYTES) {
            throw new ApiException(HttpStatus.PAYLOAD_TOO_LARGE, "FILE_TOO_LARGE", "The file is larger than 10 MB.");
        }
        String safeName = cleanFileName(fileName);
        Table table = parseTable(bytes);

        UUID id = Uuids.v7();
        String key = orgId + "/imports/" + id + "/source.csv";
        storage.put(key, bytes);
        jdbc.update(
                "INSERT INTO import_job (id, organization_id, created_by, status, file_name, storage_key, total_rows) "
                        + "VALUES (?,?,?, 'UPLOADED', ?, ?, ?)",
                id,
                orgId,
                userId,
                safeName,
                key,
                table.rows().size());
        storeIdempotent(orgId, scope, idempotencyKey, id);
        audit(
                orgId,
                userId,
                "IMPORT_UPLOADED",
                id,
                Map.of("fileName", safeName, "totalRows", table.rows().size()));
        return loadJobResponse(orgId, id);
    }

    // ---------------------------------------------------------------- mapping

    @Transactional
    public ImportJobResponse setMapping(UUID orgId, UUID userId, UUID importId, Map<String, Object> body) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        JobRow job = loadJob(orgId, importId);
        if (job == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Import job not found.");
        }
        if (!"UPLOADED".equals(job.status()) && !"MAPPED".equals(job.status())) {
            throw new ApiException(
                    HttpStatus.CONFLICT, "INVALID_JOB_STATE", "The import job cannot accept a mapping now.");
        }
        if (body == null || !(body.get("columnMapping") instanceof Map<?, ?> mappingRaw)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "columnMapping is required.");
        }
        Table table = parseTable(storage.get(job.storageKey()));
        Set<String> headers = new HashSet<>(table.headers());
        Map<String, String> mapping = new LinkedHashMap<>();
        Set<String> usedTargets = new HashSet<>();
        for (Map.Entry<?, ?> entry : mappingRaw.entrySet()) {
            String column = String.valueOf(entry.getKey());
            if (!headers.contains(column)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "columnMapping contains a column that is not in the file: " + column);
            }
            Object targetRaw = entry.getValue();
            if (targetRaw == null) {
                mapping.put(column, null);
                continue;
            }
            if (!(targetRaw instanceof String target) || !TARGETS.contains(target)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "Unsupported target field for column " + column);
            }
            if (!usedTargets.add(target)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "A target field is mapped twice: " + target);
            }
            mapping.put(column, target);
        }
        if (!usedTargets.contains("name") || !usedTargets.contains("phone")) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The name and phone columns must be mapped.");
        }
        jdbc.update(
                "UPDATE import_job SET column_mapping = CAST(? AS jsonb), status = 'MAPPED', updated_at = now(), "
                        + "version = version + 1 WHERE organization_id = ? AND id = ?",
                toJson(mapping),
                orgId,
                importId);
        audit(orgId, userId, "IMPORT_MAPPED", importId, Map.of("mappedColumns", mapping.size()));
        return loadJobResponse(orgId, importId);
    }

    // --------------------------------------------------------------- validate

    @Transactional
    public ImportValidateResponse validate(UUID orgId, UUID userId, UUID importId) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        JobRow job = loadJob(orgId, importId);
        if (job == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Import job not found.");
        }
        if (!"MAPPED".equals(job.status()) && !"VALIDATED".equals(job.status())) {
            throw new ApiException(HttpStatus.CONFLICT, "INVALID_JOB_STATE", "Map the columns before validation.");
        }
        if (job.columnMappingJson() == null) {
            throw new ApiException(HttpStatus.CONFLICT, "INVALID_JOB_STATE", "Map the columns before validation.");
        }
        Map<String, String> mapping = parseMapping(job.columnMappingJson());
        Table table = parseTable(storage.get(job.storageKey()));
        Map<String, Integer> headerIndex = new HashMap<>();
        for (int i = 0; i < table.headers().size(); i++) {
            headerIndex.put(table.headers().get(i), i);
        }

        Set<UUID> sourceIds = new HashSet<>(
                jdbc.queryForList("SELECT id FROM lead_source WHERE organization_id = ?", UUID.class, orgId));
        Map<String, String> phones = new HashMap<>();
        Map<String, String> emails = new HashMap<>();
        jdbc.query(
                "SELECT lead_number, phone_e164, email FROM lead "
                        + "WHERE organization_id = ? AND merged_into_lead_id IS NULL AND archived_at IS NULL",
                rs -> {
                    String number = rs.getString("lead_number");
                    String phone = rs.getString("phone_e164");
                    String email = rs.getString("email");
                    if (phone != null) phones.putIfAbsent(phone, number);
                    if (email != null) emails.putIfAbsent(email.toLowerCase(Locale.ROOT), number);
                },
                orgId);
        Map<String, Integer> seenPhones = new HashMap<>();
        Map<String, Integer> seenEmails = new HashMap<>();

        jdbc.update("DELETE FROM import_row_error WHERE organization_id = ? AND import_job_id = ?", orgId, importId);

        List<RowError> errors = new ArrayList<>();
        List<ImportRowError> sampleErrors = new ArrayList<>();
        List<DuplicateSample> duplicateSample = new ArrayList<>();
        int validRows = 0;
        int errorRows = 0;
        int duplicateRows = 0;
        for (int i = 0; i < table.rows().size(); i++) {
            int rowNumber = i + 2;
            Map<String, String> values = mappedValues(table.rows().get(i), mapping, headerIndex);
            List<RowError> rowErrors = new ArrayList<>();
            Map<String, Object> parsed = parseRow(values, sourceIds, rowNumber, rowErrors);
            if (!rowErrors.isEmpty()) {
                errorRows++;
                for (RowError error : rowErrors) {
                    errors.add(error);
                    if (sampleErrors.size() < 100) {
                        sampleErrors.add(new ImportRowError(
                                error.rowNumber(), error.columnName(), error.code(), error.message()));
                    }
                }
                continue;
            }
            validRows++;
            String phone = (String) parsed.get("phone");
            String email = (String) parsed.get("email");
            String matchedOn = null;
            String existingNumber = null;
            if (phone != null && phones.containsKey(phone)) {
                matchedOn = "PHONE";
                existingNumber = phones.get(phone);
            } else if (email != null && emails.containsKey(email)) {
                matchedOn = "EMAIL";
                existingNumber = emails.get(email);
            } else if (phone != null && seenPhones.containsKey(phone)) {
                matchedOn = "PHONE";
                existingNumber = "row " + seenPhones.get(phone);
            } else if (email != null && seenEmails.containsKey(email)) {
                matchedOn = "EMAIL";
                existingNumber = "row " + seenEmails.get(email);
            }
            if (phone != null) seenPhones.putIfAbsent(phone, rowNumber);
            if (email != null) seenEmails.putIfAbsent(email, rowNumber);
            if (matchedOn != null) {
                duplicateRows++;
                if (duplicateSample.size() < 50) {
                    duplicateSample.add(new DuplicateSample(rowNumber, matchedOn, existingNumber));
                }
            }
        }
        for (RowError error : errors) {
            insertRowError(orgId, importId, error.rowNumber(), error.columnName(), error.code(), error.message());
        }
        jdbc.update(
                "UPDATE import_job SET total_rows = ?, valid_rows = ?, error_rows = ?, duplicate_rows = ?, "
                        + "status = 'VALIDATED', failure_reason = null, updated_at = now(), version = version + 1 "
                        + "WHERE organization_id = ? AND id = ?",
                table.rows().size(),
                validRows,
                errorRows,
                duplicateRows,
                orgId,
                importId);
        audit(
                orgId,
                userId,
                "IMPORT_VALIDATED",
                importId,
                Map.of("validRows", validRows, "errorRows", errorRows, "duplicateRows", duplicateRows));
        return new ImportValidateResponse(loadJobResponse(orgId, importId), sampleErrors, duplicateSample);
    }

    // ----------------------------------------------------------------- commit

    @Transactional
    public ImportJobResponse commit(
            UUID orgId, UUID userId, UUID importId, String idempotencyKey, Map<String, Object> body) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        if (idempotencyKey == null
                || idempotencyKey.isBlank()
                || idempotencyKey.length() < 16
                || idempotencyKey.length() > 80) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Idempotency-Key is required.");
        }
        String scope = COMMIT_SCOPE + ":" + userId;
        UUID cached = loadIdempotent(orgId, scope, idempotencyKey);
        if (cached != null) {
            if (cached.equals(importId)) {
                return loadJobResponse(orgId, importId);
            }
            throw new ApiException(
                    HttpStatus.CONFLICT, "IDEMPOTENCY_KEY_REUSED", "Idempotency-Key was used for another import.");
        }
        JobRow job = loadJob(orgId, importId);
        if (job == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Import job not found.");
        }
        if (!"VALIDATED".equals(job.status())) {
            throw new ApiException(
                    HttpStatus.CONFLICT, "INVALID_JOB_STATE", "The import job is not validated or is already running.");
        }
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        String strategy = "SKIP";
        if (body.get("duplicateStrategy") != null) {
            if (!(body.get("duplicateStrategy") instanceof String s)
                    || (!"SKIP".equals(s) && !"IMPORT_ANYWAY".equals(s))) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "duplicateStrategy must be SKIP or IMPORT_ANYWAY.");
            }
            strategy = s;
        }
        UUID defaultSourceId = null;
        if (body.get("defaultSourceId") != null) {
            defaultSourceId = parseUuid(body.get("defaultSourceId"), "defaultSourceId");
            Long cnt = jdbc.queryForObject(
                    "SELECT count(*) FROM lead_source WHERE organization_id = ? AND id = ?",
                    Long.class,
                    orgId,
                    defaultSourceId);
            if (cnt == null || cnt == 0) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "defaultSourceId is invalid.");
            }
        }
        UUID defaultAssigneeId = null;
        if (body.get("defaultAssigneeId") != null) {
            defaultAssigneeId = parseUuid(body.get("defaultAssigneeId"), "defaultAssigneeId");
            Long cnt = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                    Long.class,
                    orgId,
                    defaultAssigneeId);
            if (cnt == null || cnt == 0) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "defaultAssigneeId is invalid.");
            }
        }
        jdbc.update(
                "UPDATE import_job SET status = 'COMMITTING', duplicate_strategy = ?, default_source_id = ?, "
                        + "default_assignee_id = ?, started_at = now(), finished_at = null, failure_reason = null, "
                        + "imported_rows = 0, error_file_attachment_id = null, last_processed_row = 0, "
                        + "updated_at = now(), version = version + 1 WHERE organization_id = ? AND id = ?",
                strategy,
                defaultSourceId,
                defaultAssigneeId,
                orgId,
                importId);
        storeIdempotent(orgId, scope, idempotencyKey, importId);
        audit(
                orgId,
                userId,
                "IMPORT_SUBMITTED",
                importId,
                Map.of("importJobId", importId.toString(), "duplicateStrategy", strategy));
        ImportJobResponse response = loadJobResponse(orgId, importId);
        runAfterCommit(() -> jobExecutor.execute(() -> processImport(orgId, importId, userId)));
        return response;
    }

    // ----------------------------------------------------------------- read

    @Transactional(readOnly = true)
    public ImportJobResponse getImport(UUID orgId, UUID userId, UUID importId) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        requireAdmin(actor);
        return loadJobResponse(orgId, importId);
    }

    /** Resumes import jobs that were committing when the API stopped (job restart mid-way). */
    @EventListener(ApplicationReadyEvent.class)
    public void resumePendingJobs() {
        List<Map<String, Object>> pending;
        try {
            pending = jdbc.queryForList("SELECT organization_id, id, created_by FROM app.lookup_pending_import_jobs()");
        } catch (RuntimeException e) {
            log.warn("Could not look up pending import jobs: {}", e.getMessage());
            return;
        }
        for (Map<String, Object> row : pending) {
            UUID orgId = (UUID) row.get("organization_id");
            UUID id = (UUID) row.get("id");
            UUID createdBy = (UUID) row.get("created_by");
            jobExecutor.execute(() -> processImport(orgId, id, createdBy));
        }
    }

    // -------------------------------------------------------------- worker

    private void processImport(UUID orgId, UUID importId, UUID userId) {
        try {
            JobRow job = inTx(orgId, () -> {
                JobRow row = loadJob(orgId, importId);
                return row != null && "COMMITTING".equals(row.status()) ? row : null;
            });
            if (job == null) {
                return;
            }
            Table table = parseTable(storage.get(job.storageKey()));
            Map<String, String> mapping = parseMapping(job.columnMappingJson());
            Map<String, Integer> headerIndex = new HashMap<>();
            for (int i = 0; i < table.headers().size(); i++) {
                headerIndex.put(table.headers().get(i), i);
            }
            Set<Integer> invalidRows = new HashSet<>(inTx(
                    orgId,
                    () -> jdbc.queryForList(
                            "SELECT DISTINCT row_number FROM import_row_error WHERE organization_id = ? "
                                    + "AND import_job_id = ? AND code IN ('VALIDATION_FAILED', 'INVALID_SOURCE')",
                            Integer.class,
                            orgId,
                            importId)));
            Set<UUID> sourceIds = new HashSet<>(inTx(
                    orgId,
                    () -> jdbc.queryForList(
                            "SELECT id FROM lead_source WHERE organization_id = ?", UUID.class, orgId)));
            Set<UUID> activeSourceIds = new HashSet<>(inTx(
                    orgId,
                    () -> jdbc.queryForList(
                            "SELECT id FROM lead_source WHERE organization_id = ? AND active = true",
                            UUID.class,
                            orgId)));
            UUID defaultStageId = inTx(orgId, () -> defaultStageId(orgId));
            Map<String, String> knownPhones = new HashMap<>();
            Map<String, String> knownEmails = new HashMap<>();
            if ("SKIP".equals(job.duplicateStrategy())) {
                inTx(orgId, () -> loadDuplicateKeys(orgId, knownPhones, knownEmails));
            }

            // last_processed_row is a spreadsheet row number (header is row 1, first data row is 2).
            // Rows are committed in batches so a 50,000-row import does not pay one fsync per row.
            // Each row still runs inside its own savepoint, so one bad row cannot undo its neighbours.
            int startIndex = job.lastProcessedRow() <= 0 ? 0 : job.lastProcessedRow() - 1;
            for (int from = startIndex; from < table.rows().size(); from += COMMIT_BATCH_SIZE) {
                int fromIndex = from;
                int toIndex = Math.min(table.rows().size(), from + COMMIT_BATCH_SIZE);
                inTx(
                        orgId,
                        () -> processImportBatch(
                                orgId,
                                importId,
                                userId,
                                job,
                                table.rows(),
                                mapping,
                                headerIndex,
                                invalidRows,
                                sourceIds,
                                activeSourceIds,
                                defaultStageId,
                                knownPhones,
                                knownEmails,
                                fromIndex,
                                toIndex));
            }
            finishImport(orgId, importId, userId);
            removeSourceFile(orgId, importId);
        } catch (RuntimeException e) {
            log.warn("Import job {} failed: {}", importId, e.getMessage());
            failImport(orgId, importId, userId, e);
            removeSourceFile(orgId, importId);
        }
    }

    private void processImportBatch(
            UUID orgId,
            UUID importId,
            UUID userId,
            JobRow job,
            List<List<String>> rows,
            Map<String, String> mapping,
            Map<String, Integer> headerIndex,
            Set<Integer> invalidRows,
            Set<UUID> sourceIds,
            Set<UUID> activeSourceIds,
            UUID defaultStageId,
            Map<String, String> knownPhones,
            Map<String, String> knownEmails,
            int fromIndex,
            int toIndex) {
        int batchImported = 0;
        Connection connection = DataSourceUtils.getConnection(jdbc.getDataSource());
        try {
            for (int i = fromIndex; i < toIndex; i++) {
                int rowNumber = i + 2;
                if (invalidRows.contains(rowNumber)) {
                    continue;
                }
                Savepoint savepoint = connection.setSavepoint();
                try {
                    int added = importRow(
                            orgId,
                            importId,
                            userId,
                            job,
                            rows.get(i),
                            mapping,
                            headerIndex,
                            rowNumber,
                            sourceIds,
                            activeSourceIds,
                            defaultStageId,
                            knownPhones,
                            knownEmails);
                    connection.releaseSavepoint(savepoint);
                    batchImported += added;
                } catch (Exception e) {
                    try {
                        connection.rollback(savepoint);
                    } catch (SQLException rollbackError) {
                        throw new IllegalStateException("Cannot roll back failed import row.", rollbackError);
                    }
                    insertImportFailure(orgId, importId, rowNumber, e);
                }
            }
            jdbc.update(
                    "UPDATE import_job SET last_processed_row = ?, imported_rows = imported_rows + ?, "
                            + "updated_at = now() WHERE organization_id = ? AND id = ?",
                    toIndex + 1,
                    batchImported,
                    orgId,
                    importId);
        } catch (SQLException e) {
            throw new IllegalStateException("Cannot isolate an import row.", e);
        } finally {
            DataSourceUtils.releaseConnection(connection, jdbc.getDataSource());
        }
    }

    /** Imports one row. Returns 1 when a lead was created. */
    private int importRow(
            UUID orgId,
            UUID importId,
            UUID userId,
            JobRow job,
            List<String> row,
            Map<String, String> mapping,
            Map<String, Integer> headerIndex,
            int rowNumber,
            Set<UUID> sourceIds,
            Set<UUID> activeSourceIds,
            UUID defaultStageId,
            Map<String, String> knownPhones,
            Map<String, String> knownEmails) {
        Map<String, String> values = mappedValues(row, mapping, headerIndex);
        List<RowError> rowErrors = new ArrayList<>();
        Map<String, Object> parsed = parseRow(values, sourceIds, rowNumber, rowErrors);
        if (!rowErrors.isEmpty()) {
            RowError first = rowErrors.get(0);
            insertRowError(orgId, importId, rowNumber, first.columnName(), first.code(), first.message());
            return 0;
        }
        UUID sourceId = (UUID) parsed.get("sourceId");
        if (sourceId == null) {
            sourceId = job.defaultSourceId();
        }
        if (sourceId == null) {
            insertRowError(orgId, importId, rowNumber, "sourceId", "SOURCE_REQUIRED", "A source is required.");
            return 0;
        }
        if (!activeSourceIds.contains(sourceId)) {
            insertRowError(orgId, importId, rowNumber, null, "IMPORT_FAILED", "sourceId is invalid.");
            return 0;
        }

        String phoneE164 = (String) parsed.get("phone");
        String email = (String) parsed.get("email");
        if ("SKIP".equals(job.duplicateStrategy())) {
            String duplicateOf = null;
            if (phoneE164 != null && knownPhones.containsKey(phoneE164)) {
                duplicateOf = knownPhones.get(phoneE164);
            } else if (email != null && knownEmails.containsKey(email)) {
                duplicateOf = knownEmails.get(email);
            }
            if (duplicateOf != null) {
                insertRowError(orgId, importId, rowNumber, "phone", "DUPLICATE_SKIPPED", "Duplicate of " + duplicateOf);
                return 0;
            }
        }

        String leadNumber = insertImportedLead(orgId, userId, job, parsed, sourceId, defaultStageId, phoneE164, email);
        if (phoneE164 != null) {
            knownPhones.putIfAbsent(phoneE164, leadNumber);
        }
        if (email != null) {
            knownEmails.putIfAbsent(email, leadNumber);
        }
        return 1;
    }

    private String insertImportedLead(
            UUID orgId,
            UUID userId,
            JobRow job,
            Map<String, Object> parsed,
            UUID sourceId,
            UUID defaultStageId,
            String phoneE164,
            String email) {
        UUID id = Uuids.v7();
        Long seq = jdbc.queryForObject("SELECT nextval('lead_number_seq')", Long.class);
        String leadNumber = String.format(Locale.ROOT, "L-%06d", seq == null ? 1 : seq);
        UUID assignedUserId = job.defaultAssigneeId();
        jdbc.update(
                "INSERT INTO lead (id, organization_id, lead_number, name, phone_e164, phone_raw, alternate_phone_e164, "
                        + "email, location, property_type_id, budget_min, budget_max, currency, source_id, stage_id, "
                        + "status, assigned_user_id, priority, notes, requirement_bhk, requirement_area, purpose, "
                        + "possession_timeline, consent_status, consent_recorded_at, do_not_contact, tag_ids, "
                        + "interested_property_ids, created_by, updated_by, imported_at) "
                        + "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?::uuid[],?,?,?, now())",
                id,
                orgId,
                leadNumber,
                parsed.get("name"),
                phoneE164,
                parsed.get("phoneRaw"),
                parsed.get("alternatePhoneRaw"),
                email,
                parsed.get("location"),
                null,
                parsed.get("budgetMin"),
                parsed.get("budgetMax"),
                "INR",
                sourceId,
                defaultStageId,
                "NEW",
                assignedUserId,
                parsed.getOrDefault("priority", "MEDIUM"),
                parsed.get("notes"),
                parsed.get("requirementBhk"),
                parsed.get("requirementArea"),
                parsed.get("purpose"),
                parsed.get("possessionTimeline"),
                "UNKNOWN",
                null,
                Boolean.TRUE.equals(parsed.get("doNotContact")),
                null,
                null,
                userId,
                userId);

        Instant now = Instant.now();
        insertLeadActivity(orgId, id, "CREATED", userId, now, "Lead created", "{}");
        if (assignedUserId != null) {
            jdbc.update(
                    "INSERT INTO lead_assignment_history (id, organization_id, lead_id, from_user_id, to_user_id, "
                            + "reason, assigned_by) VALUES (?,?,?,?,?,?,?)",
                    Uuids.v7(),
                    orgId,
                    id,
                    null,
                    assignedUserId,
                    null,
                    userId);
            insertLeadActivity(
                    orgId,
                    id,
                    "ASSIGNED",
                    userId,
                    now,
                    "Lead assigned",
                    toJson(Map.of("toUserId", assignedUserId.toString())));
        }
        return leadNumber;
    }

    private void insertLeadActivity(
            UUID orgId,
            UUID leadId,
            String type,
            UUID actorId,
            Instant occurredAt,
            String summary,
            String detailsJson) {
        jdbc.update(
                "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, occurred_at, "
                        + "summary, details, prior_activity_id) VALUES (?,?,?,?,?,?,?,CAST(? AS jsonb),?)",
                Uuids.v7(),
                orgId,
                leadId,
                type,
                actorId,
                Timestamp.from(occurredAt),
                summary,
                detailsJson,
                null);
    }

    private UUID defaultStageId(UUID orgId) {
        setTenant(orgId);
        List<UUID> rows = jdbc.query(
                "SELECT id FROM pipeline_stage WHERE organization_id = ? AND category = 'OPEN' "
                        + "AND active = true ORDER BY position, created_at LIMIT 1",
                (rs, rowNum) -> rs.getObject("id", UUID.class),
                orgId);
        if (!rows.isEmpty()) {
            return rows.get(0);
        }
        UUID id = Uuids.v7();
        jdbc.update(
                "INSERT INTO pipeline_stage (id, organization_id, name, category, position, active, created_by, updated_by) "
                        + "VALUES (?,?,?,?,0,true,?,?)",
                id,
                orgId,
                "New",
                "OPEN",
                null,
                null);
        return id;
    }

    private void loadDuplicateKeys(UUID orgId, Map<String, String> phones, Map<String, String> emails) {
        jdbc.query(
                "SELECT lead_number, phone_e164, email FROM lead "
                        + "WHERE organization_id = ? AND merged_into_lead_id IS NULL AND archived_at IS NULL",
                rs -> {
                    String number = rs.getString("lead_number");
                    String phone = rs.getString("phone_e164");
                    String email = rs.getString("email");
                    if (phone != null) {
                        phones.putIfAbsent(phone, number);
                    }
                    if (email != null) {
                        emails.putIfAbsent(email.toLowerCase(Locale.ROOT), number);
                    }
                },
                orgId);
    }

    private void insertImportFailure(UUID orgId, UUID importId, int rowNumber, Exception error) {
        String message;
        if (error instanceof ApiException api) {
            message = api.getMessage() == null ? api.getCode() : api.getMessage();
        } else {
            message = error.getMessage() == null ? error.getClass().getSimpleName() : error.getMessage();
        }
        insertRowError(orgId, importId, rowNumber, null, "IMPORT_FAILED", message);
    }

    private void finishImport(UUID orgId, UUID importId, UUID userId) {
        inTx(orgId, () -> {
            JobRow job = loadJob(orgId, importId);
            List<Map<String, Object>> errorRows = jdbc.queryForList(
                    "SELECT row_number, column_name, code, message FROM import_row_error "
                            + "WHERE organization_id = ? AND import_job_id = ? ORDER BY row_number, id",
                    orgId,
                    importId);
            UUID errorFileId = null;
            if (!errorRows.isEmpty()) {
                List<List<String>> csvRows = new ArrayList<>();
                for (Map<String, Object> row : errorRows) {
                    csvRows.add(List.of(
                            String.valueOf(row.get("row_number")),
                            row.get("column_name") == null ? "" : String.valueOf(row.get("column_name")),
                            String.valueOf(row.get("code")),
                            row.get("message") == null ? "" : String.valueOf(row.get("message"))));
                }
                byte[] errorBytes = CsvFiles.toCsv(List.of("Row", "Column", "Code", "Message"), csvRows)
                        .getBytes(StandardCharsets.UTF_8);
                String errorKey = orgId + "/imports/" + importId + "/errors.csv";
                storage.put(errorKey, errorBytes);
                errorFileId = Uuids.v7();
                jdbc.update(
                        "INSERT INTO attachment (id, organization_id, parent_type, parent_id, file_name, content_type, "
                                + "size_bytes, storage_key, sha256, scan_status, uploaded_by) "
                                + "VALUES (?,?, 'IMPORT_JOB', ?, ?, 'text/csv', ?, ?, ?, 'CLEAN', ?)",
                        errorFileId,
                        orgId,
                        importId,
                        "import-errors-" + importId + ".csv",
                        errorBytes.length,
                        errorKey,
                        sha256Hex(errorBytes),
                        userId);
            }
            int errorCount = errorRows.size();
            int imported = job.importedRows() == null ? 0 : job.importedRows();
            jdbc.update(
                    "UPDATE import_job SET status = 'COMPLETED', error_rows = ?, error_file_attachment_id = ?, "
                            + "finished_at = now(), updated_at = now(), version = version + 1 "
                            + "WHERE organization_id = ? AND id = ?",
                    errorCount,
                    errorFileId,
                    orgId,
                    importId);
            jdbc.update(
                    "INSERT INTO notification (id, organization_id, user_id, type, title, body, entity_type, entity_id, "
                            + "dedupe_key) VALUES (?,?,?, 'IMPORT_COMPLETED', 'Import completed', ?, 'IMPORT_JOB', ?, ?) "
                            + "ON CONFLICT DO NOTHING",
                    Uuids.v7(),
                    orgId,
                    userId,
                    "Imported " + imported + " rows. Rows with errors: " + errorCount + ".",
                    importId,
                    "import:" + importId);
            Map<String, Object> details = new LinkedHashMap<>();
            details.put("importJobId", importId.toString());
            details.put("importedRows", imported);
            details.put("errorRows", errorCount);
            auditEventWriter.write(new AuditEvent(
                    orgId,
                    userId,
                    ActorType.USER,
                    "IMPORT_COMPLETED",
                    "import_job",
                    importId,
                    null,
                    null,
                    traceId(),
                    details));
        });
    }

    /** Removes the uploaded source CSV after the job is finished, so the file is not kept longer than needed. */
    private void removeSourceFile(UUID orgId, UUID importId) {
        try {
            String key = inTx(orgId, () -> {
                List<String> keys = jdbc.query(
                        "SELECT storage_key FROM import_job WHERE organization_id = ? AND id = ?"
                                + " AND status IN ('COMPLETED', 'FAILED', 'CANCELLED') AND source_deleted_at IS NULL",
                        (rs, rowNum) -> rs.getString(1),
                        orgId,
                        importId);
                return keys.isEmpty() ? null : keys.get(0);
            });
            if (key == null) {
                return;
            }
            storage.delete(key);
            inTx(
                    orgId,
                    () -> jdbc.update(
                            "UPDATE import_job SET source_deleted_at = now() WHERE organization_id = ? AND id = ?",
                            orgId,
                            importId));
        } catch (RuntimeException e) {
            log.warn("Could not remove the source file of import job {}: {}", importId, e.getMessage());
        }
    }

    private void failImport(UUID orgId, UUID importId, UUID userId, RuntimeException error) {
        try {
            inTx(orgId, () -> {
                String reason = error.getMessage() == null ? error.getClass().getSimpleName() : error.getMessage();
                if (reason.length() > 500) {
                    reason = reason.substring(0, 500);
                }
                jdbc.update(
                        "UPDATE import_job SET status = 'FAILED', failure_reason = ?, finished_at = now(), "
                                + "updated_at = now(), version = version + 1 WHERE organization_id = ? AND id = ?",
                        reason,
                        orgId,
                        importId);
                auditEventWriter.write(new AuditEvent(
                        orgId,
                        userId,
                        ActorType.USER,
                        "IMPORT_FAILED",
                        "import_job",
                        importId,
                        null,
                        null,
                        traceId(),
                        Map.of("importJobId", importId.toString())));
            });
        } catch (RuntimeException ignored) {
            log.warn("Could not mark import job {} as failed.", importId);
        }
    }

    // ------------------------------------------------------------ row parsing

    private Map<String, String> mappedValues(
            List<String> row, Map<String, String> mapping, Map<String, Integer> headerIndex) {
        Map<String, String> values = new LinkedHashMap<>();
        for (Map.Entry<String, String> entry : mapping.entrySet()) {
            if (entry.getValue() == null) {
                continue;
            }
            Integer index = headerIndex.get(entry.getKey());
            String raw = index != null && index < row.size() ? row.get(index) : null;
            values.put(entry.getValue(), raw == null ? "" : raw.strip());
        }
        return values;
    }

    private Map<String, Object> parseRow(
            Map<String, String> v, Set<UUID> sourceIds, int rowNumber, List<RowError> errors) {
        Map<String, Object> out = new LinkedHashMap<>();
        String name = v.getOrDefault("name", "");
        if (name.isEmpty()) {
            errors.add(new RowError(rowNumber, "name", "VALIDATION_FAILED", "name is required."));
        } else if (name.length() > 200) {
            errors.add(new RowError(rowNumber, "name", "VALIDATION_FAILED", "name is too long."));
        } else {
            out.put("name", name);
        }

        String phoneRaw = v.getOrDefault("phone", "");
        if (phoneRaw.isEmpty()) {
            errors.add(new RowError(rowNumber, "phone", "VALIDATION_FAILED", "phone is required."));
        } else {
            try {
                out.put("phone", normalizePhone(phoneRaw));
                out.put("phoneRaw", phoneRaw);
            } catch (RuntimeException e) {
                errors.add(new RowError(rowNumber, "phone", "VALIDATION_FAILED", "phone is invalid."));
            }
        }

        String alternate = v.getOrDefault("alternatePhone", "");
        if (!alternate.isEmpty()) {
            try {
                out.put("alternatePhoneRaw", normalizePhone(alternate));
            } catch (RuntimeException e) {
                errors.add(
                        new RowError(rowNumber, "alternatePhone", "VALIDATION_FAILED", "alternatePhone is invalid."));
            }
        }

        String email = v.getOrDefault("email", "");
        if (!email.isEmpty()) {
            String lower = email.toLowerCase(Locale.ROOT);
            if (lower.length() < 3 || lower.length() > 254 || !lower.contains("@")) {
                errors.add(new RowError(rowNumber, "email", "VALIDATION_FAILED", "email is invalid."));
            } else {
                out.put("email", lower);
            }
        }

        String location = v.getOrDefault("location", "");
        if (location.length() > 300) {
            errors.add(new RowError(rowNumber, "location", "VALIDATION_FAILED", "location is too long."));
        } else if (!location.isEmpty()) {
            out.put("location", location);
        }

        String priority = v.getOrDefault("priority", "");
        if (!priority.isEmpty()) {
            String upper = priority.toUpperCase(Locale.ROOT);
            if (!PRIORITIES.contains(upper)) {
                errors.add(new RowError(rowNumber, "priority", "VALIDATION_FAILED", "priority is invalid."));
            } else {
                out.put("priority", upper);
            }
        }

        String notes = v.getOrDefault("notes", "");
        if (notes.length() > 20000) {
            errors.add(new RowError(rowNumber, "notes", "VALIDATION_FAILED", "notes is too long."));
        } else if (!notes.isEmpty()) {
            out.put("notes", notes);
        }

        String bhk = v.getOrDefault("requirementBhk", "");
        if (bhk.length() > 50) {
            errors.add(new RowError(rowNumber, "requirementBhk", "VALIDATION_FAILED", "requirementBhk is too long."));
        } else if (!bhk.isEmpty()) {
            out.put("requirementBhk", bhk);
        }

        String area = v.getOrDefault("requirementArea", "");
        if (!area.isEmpty()) {
            try {
                BigDecimal value = new BigDecimal(area);
                if (value.signum() < 0) {
                    errors.add(new RowError(
                            rowNumber, "requirementArea", "VALIDATION_FAILED", "requirementArea is invalid."));
                } else {
                    out.put("requirementArea", value);
                }
            } catch (NumberFormatException e) {
                errors.add(
                        new RowError(rowNumber, "requirementArea", "VALIDATION_FAILED", "requirementArea is invalid."));
            }
        }

        String purpose = v.getOrDefault("purpose", "");
        if (!purpose.isEmpty()) {
            String upper = purpose.toUpperCase(Locale.ROOT);
            if (!PURPOSES.contains(upper)) {
                errors.add(new RowError(rowNumber, "purpose", "VALIDATION_FAILED", "purpose is invalid."));
            } else {
                out.put("purpose", upper);
            }
        }

        String possession = v.getOrDefault("possessionTimeline", "");
        if (possession.length() > 100) {
            errors.add(new RowError(
                    rowNumber, "possessionTimeline", "VALIDATION_FAILED", "possessionTimeline is too long."));
        } else if (!possession.isEmpty()) {
            out.put("possessionTimeline", possession);
        }

        String dnc = v.getOrDefault("doNotContact", "");
        if (!dnc.isEmpty()) {
            String lower = dnc.toLowerCase(Locale.ROOT);
            if (List.of("true", "yes", "1").contains(lower)) {
                out.put("doNotContact", true);
            } else if (List.of("false", "no", "0").contains(lower)) {
                out.put("doNotContact", false);
            } else {
                errors.add(new RowError(rowNumber, "doNotContact", "VALIDATION_FAILED", "doNotContact is invalid."));
            }
        }

        BigDecimal budgetMin = null;
        BigDecimal budgetMax = null;
        try {
            String raw = v.getOrDefault("budgetMin", "");
            if (!raw.isEmpty()) {
                budgetMin = new BigDecimal(raw);
                if (budgetMin.signum() < 0) {
                    errors.add(new RowError(rowNumber, "budgetMin", "VALIDATION_FAILED", "budgetMin is invalid."));
                } else {
                    out.put("budgetMin", budgetMin);
                }
            }
        } catch (NumberFormatException e) {
            errors.add(new RowError(rowNumber, "budgetMin", "VALIDATION_FAILED", "budgetMin is invalid."));
        }
        try {
            String raw = v.getOrDefault("budgetMax", "");
            if (!raw.isEmpty()) {
                budgetMax = new BigDecimal(raw);
                if (budgetMax.signum() < 0) {
                    errors.add(new RowError(rowNumber, "budgetMax", "VALIDATION_FAILED", "budgetMax is invalid."));
                } else {
                    out.put("budgetMax", budgetMax);
                }
            }
        } catch (NumberFormatException e) {
            errors.add(new RowError(rowNumber, "budgetMax", "VALIDATION_FAILED", "budgetMax is invalid."));
        }
        if (budgetMin != null && budgetMax != null && budgetMin.compareTo(budgetMax) > 0) {
            errors.add(new RowError(rowNumber, "budgetMax", "VALIDATION_FAILED", "budgetMin must be <= budgetMax."));
        }

        String source = v.getOrDefault("sourceId", "");
        if (!source.isEmpty()) {
            try {
                UUID sourceId = UUID.fromString(source);
                if (!sourceIds.contains(sourceId)) {
                    errors.add(new RowError(rowNumber, "sourceId", "INVALID_SOURCE", "sourceId is invalid."));
                } else {
                    out.put("sourceId", sourceId);
                }
            } catch (IllegalArgumentException e) {
                errors.add(new RowError(rowNumber, "sourceId", "INVALID_SOURCE", "sourceId is invalid."));
            }
        }
        return out;
    }

    private static String normalizePhone(String raw) {
        if (!raw.matches("^[0-9+\\s\\-().]+$")) {
            throw new IllegalArgumentException("phone is invalid");
        }
        String digits = raw.replaceAll("[^0-9+]", "");
        if (digits.startsWith("+")) {
            if (!digits.matches("^\\+[1-9][0-9]{6,14}$")) {
                throw new IllegalArgumentException("phone is invalid");
            }
            return digits;
        }
        String onlyDigits = digits.replaceAll("[^0-9]", "");
        if (onlyDigits.length() == 10) {
            return "+91" + onlyDigits;
        }
        if (onlyDigits.length() == 12 && onlyDigits.startsWith("91")) {
            return "+" + onlyDigits;
        }
        if (onlyDigits.length() >= 7 && onlyDigits.length() <= 15) {
            return "+" + onlyDigits;
        }
        throw new IllegalArgumentException("phone is invalid");
    }

    // --------------------------------------------------------------- helpers

    private Table parseTable(byte[] bytes) {
        List<List<String>> all = CsvFiles.parse(bytes);
        while (!all.isEmpty() && isBlankRow(all.get(all.size() - 1))) {
            all.remove(all.size() - 1);
        }
        if (all.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The CSV file is empty.");
        }
        List<String> headers = new ArrayList<>();
        Set<String> seen = new HashSet<>();
        for (String header : all.get(0)) {
            String clean = header == null ? "" : header.strip();
            if (clean.isEmpty()) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "The CSV header has an empty column name.");
            }
            if (!seen.add(clean)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "The CSV header has a duplicate column: " + clean);
            }
            headers.add(clean);
        }
        List<List<String>> rows = new ArrayList<>(all.subList(1, all.size()));
        if (rows.size() > MAX_ROWS) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The CSV has more than 50,000 rows.");
        }
        return new Table(headers, rows);
    }

    private static boolean isBlankRow(List<String> row) {
        for (String cell : row) {
            if (cell != null && !cell.isBlank()) {
                return false;
            }
        }
        return true;
    }

    private void insertRowError(
            UUID orgId, UUID importId, int rowNumber, String columnName, String code, String message) {
        String safeMessage = message == null ? "Invalid value." : message;
        if (safeMessage.length() > 500) {
            safeMessage = safeMessage.substring(0, 500);
        }
        jdbc.update(
                "INSERT INTO import_row_error (id, organization_id, import_job_id, row_number, column_name, code, message) "
                        + "VALUES (?,?,?,?,?,?,?)",
                Uuids.v7(),
                orgId,
                importId,
                rowNumber,
                columnName,
                code,
                safeMessage);
    }

    private JobRow loadJob(UUID orgId, UUID importId) {
        List<JobRow> rows = jdbc.query(
                "SELECT id, organization_id, created_by, status, file_name, storage_key, "
                        + "column_mapping::text AS column_mapping, duplicate_strategy, default_source_id, "
                        + "default_assignee_id, total_rows, valid_rows, error_rows, duplicate_rows, imported_rows, "
                        + "last_processed_row, failure_reason, error_file_attachment_id, created_at, started_at, "
                        + "finished_at, version FROM import_job WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> mapJob(rs),
                orgId,
                importId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private static JobRow mapJob(ResultSet rs) throws SQLException {
        return new JobRow(
                rs.getObject("id", UUID.class),
                rs.getObject("organization_id", UUID.class),
                rs.getObject("created_by", UUID.class),
                rs.getString("status"),
                rs.getString("file_name"),
                rs.getString("storage_key"),
                rs.getString("column_mapping"),
                rs.getString("duplicate_strategy"),
                rs.getObject("default_source_id", UUID.class),
                rs.getObject("default_assignee_id", UUID.class),
                (Integer) rs.getObject("total_rows"),
                (Integer) rs.getObject("valid_rows"),
                (Integer) rs.getObject("error_rows"),
                (Integer) rs.getObject("duplicate_rows"),
                (Integer) rs.getObject("imported_rows"),
                rs.getInt("last_processed_row"),
                rs.getString("failure_reason"),
                rs.getObject("error_file_attachment_id", UUID.class),
                instant(rs.getTimestamp("created_at")),
                instant(rs.getTimestamp("started_at")),
                instant(rs.getTimestamp("finished_at")),
                rs.getInt("version"));
    }

    private ImportJobResponse loadJobResponse(UUID orgId, UUID importId) {
        JobRow job = loadJob(orgId, importId);
        if (job == null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Import job not found.");
        }
        Map<String, String> mapping = job.columnMappingJson() == null ? null : parseMapping(job.columnMappingJson());
        return new ImportJobResponse(
                job.id(),
                job.status(),
                mapping,
                job.totalRows(),
                job.validRows(),
                job.errorRows(),
                job.duplicateRows(),
                job.importedRows(),
                job.failureReason(),
                job.errorFileAttachmentId(),
                job.createdAt(),
                job.startedAt(),
                job.finishedAt(),
                job.version());
    }

    private Map<String, String> parseMapping(String json) {
        try {
            return objectMapper.readValue(json, new TypeReference<LinkedHashMap<String, String>>() {});
        } catch (JacksonException e) {
            throw new IllegalStateException("Cannot read the column mapping.", e);
        }
    }

    private String toJson(Object value) {
        try {
            return objectMapper.writeValueAsString(value);
        } catch (JacksonException e) {
            throw new IllegalStateException("Cannot serialise the column mapping.", e);
        }
    }

    private UUID loadIdempotent(UUID orgId, String scope, String key) {
        List<String> rows = jdbc.query(
                "SELECT response_body::text FROM idempotency_record "
                        + "WHERE organization_id = ? AND scope = ? AND idempotency_key = ?",
                (rs, rowNum) -> rs.getString(1),
                orgId,
                scope,
                key);
        if (rows.isEmpty()) {
            return null;
        }
        String json = rows.get(0);
        int idx = json.indexOf("\"jobId\"");
        if (idx < 0) return null;
        int colon = json.indexOf(':', idx);
        int start = json.indexOf('"', colon + 1);
        int end = json.indexOf('"', start + 1);
        try {
            return UUID.fromString(json.substring(start + 1, end));
        } catch (IllegalArgumentException | StringIndexOutOfBoundsException e) {
            return null;
        }
    }

    private void storeIdempotent(UUID orgId, String scope, String key, UUID jobId) {
        jdbc.update(
                "INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body) "
                        + "VALUES (?,?,?,CAST(? AS jsonb)) ON CONFLICT DO NOTHING",
                orgId,
                scope,
                key,
                "{\"jobId\":\"" + jobId + "\"}");
    }

    private void audit(UUID orgId, UUID userId, String action, UUID entityId, Map<String, Object> details) {
        auditEventWriter.write(new AuditEvent(
                orgId, userId, ActorType.USER, action, "import_job", entityId, null, null, traceId(), details));
    }

    private static UUID parseUuid(Object raw, String field) {
        if (raw instanceof String s) {
            try {
                return UUID.fromString(s.strip());
            } catch (IllegalArgumentException e) {
                // fall through
            }
        }
        throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", field + " must be a UUID.");
    }

    private static String cleanFileName(String raw) {
        String name = raw == null ? "" : raw.replace('\\', '/');
        int slash = name.lastIndexOf('/');
        if (slash >= 0) {
            name = name.substring(slash + 1);
        }
        name = name.strip();
        if (name.isEmpty()) {
            name = "import.csv";
        }
        if (name.length() > 255) {
            name = name.substring(0, 255);
        }
        if (!name.toLowerCase(Locale.ROOT).endsWith(".csv")) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "Only .csv files are accepted.");
        }
        return name;
    }

    private static String sha256Hex(byte[] bytes) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(bytes));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 is not available.", e);
        }
    }

    private static Instant instant(Timestamp ts) {
        return ts == null ? null : ts.toInstant();
    }

    private static String traceId() {
        String traceId = MDC.get("traceId");
        return traceId == null || traceId.isBlank() ? "no-trace" : traceId;
    }

    private static void runAfterCommit(Runnable task) {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    task.run();
                }
            });
        } else {
            task.run();
        }
    }

    private <T> T inTx(UUID orgId, Supplier<T> work) {
        return tx.execute(status -> {
            setTenant(orgId);
            return work.get();
        });
    }

    private void inTx(UUID orgId, Runnable work) {
        tx.executeWithoutResult(status -> {
            setTenant(orgId);
            work.run();
        });
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private Actor loadActor(UUID orgId, UUID userId) {
        List<Actor> rows = jdbc.query(
                "SELECT r.code AS role FROM user_account u "
                        + "JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id "
                        + "JOIN role r ON r.id = ur.role_id "
                        + "WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE' LIMIT 1",
                (rs, rowNum) -> new Actor(orgId, userId, rs.getString("role")),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
        return rows.get(0);
    }

    private static void requireAdmin(Actor actor) {
        if (!"ADMIN".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin can import leads.");
        }
    }
}
