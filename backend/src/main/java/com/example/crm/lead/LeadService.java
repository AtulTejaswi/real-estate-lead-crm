package com.example.crm.lead;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEvent.ActorType;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.slf4j.MDC;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.core.JacksonException;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

@Service
public class LeadService {

    private static final List<String> PRIORITIES = List.of("LOW", "MEDIUM", "HIGH", "URGENT");
    private static final List<String> CONSENT_STATUSES = List.of("UNKNOWN", "CONSENTED", "REFUSED", "WITHDRAWN");
    private static final List<String> PURPOSES = List.of("BUY", "RENT", "INVEST");
    private static final List<String> STAGE_CATEGORIES = List.of("OPEN", "WON", "LOST");
    private static final List<String> CONTACT_CHANNELS = List.of("CALL", "WHATSAPP", "MEETING", "EMAIL");
    private static final String CREATE_LEAD_SCOPE = "CREATE_LEAD";
    private static final Map<String, String> SORT_FIELDS = Map.of(
            "createdAt", "l.created_at",
            "updatedAt", "l.updated_at",
            "nextFollowUpAt", "l.next_follow_up_at",
            "name", "l.name",
            "leadNumber", "l.lead_number",
            "priority", "l.priority",
            "stage", "s.name");

    private final JdbcTemplate jdbc;
    private final AuditEventWriter auditEventWriter;
    private final ObjectMapper objectMapper;

    public LeadService(JdbcTemplate jdbc, AuditEventWriter auditEventWriter, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.auditEventWriter = auditEventWriter;
        this.objectMapper = objectMapper;
    }

    public record StageRef(UUID id, String name, String category) {}

    private record ActorContext(UUID orgId, UUID userId, String role, UUID teamId) {}

    public record UserRef(UUID id, String name) {}

    public record SourceRef(UUID id, String name) {}

    public record TagRef(UUID id, String name) {}

    public record PageMeta(int page, int size, long totalElements, int totalPages) {}

    public record LeadResponse(
            UUID id,
            String leadNumber,
            String name,
            String phone,
            String phoneRaw,
            String alternatePhone,
            String email,
            String location,
            UUID propertyTypeId,
            BigDecimal budgetMin,
            BigDecimal budgetMax,
            String currency,
            SourceRef source,
            StageRef stage,
            UserRef assignedUser,
            String priority,
            String notes,
            String requirementBhk,
            BigDecimal requirementArea,
            String purpose,
            String possessionTimeline,
            String consentStatus,
            Instant consentRecordedAt,
            boolean doNotContact,
            UUID lostReasonId,
            String lostReasonNote,
            Instant convertedAt,
            Instant lostAt,
            Instant nextFollowUpAt,
            Instant archivedAt,
            List<TagRef> tags,
            List<UUID> interestedPropertyIds,
            Instant createdAt,
            Instant updatedAt,
            int version) {}

    public record LeadListItem(
            UUID id,
            String leadNumber,
            String name,
            String phone,
            String email,
            StageRef stage,
            SourceRef source,
            UserRef assignedUser,
            String priority,
            Instant nextFollowUpAt,
            boolean doNotContact,
            Instant archivedAt,
            Instant createdAt,
            Instant updatedAt,
            int version) {}

    public record LeadPage(List<LeadListItem> items, PageMeta page) {}

    public record DuplicateMatch(
            UUID leadId, String leadNumber, String name, String matchedOn, String assignedUserName) {}

    public record DuplicateCheckResponse(boolean duplicateExists, List<DuplicateMatch> matches, int outOfScopeCount) {}

    public record ActivityResponse(
            UUID id,
            String type,
            UserRef actor,
            Instant occurredAt,
            String summary,
            Map<String, Object> details,
            UUID priorActivityId) {}

    public record ActivityPage(List<ActivityResponse> items, String nextCursor) {}

    @Transactional(readOnly = true)
    public LeadPage listLeads(
            UUID orgId,
            UUID userId,
            int page,
            int size,
            String sort,
            String q,
            UUID stageId,
            String stageCategory,
            UUID sourceId,
            String location,
            UUID assignedUserId,
            Boolean unassigned,
            String priority,
            UUID tagId,
            Instant createdFrom,
            Instant createdTo,
            Boolean hasNextFollowUp,
            Integer untouchedDays,
            Boolean archived) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        if (page < 0 || size < 1 || size > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid page or size.");
        }
        if (priority != null && !PRIORITIES.contains(priority.toUpperCase(Locale.ROOT))) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid priority.");
        }
        if (stageCategory != null && !STAGE_CATEGORIES.contains(stageCategory.toUpperCase(Locale.ROOT))) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid stage category.");
        }

        String sortClause = sortClause(sort);

        StringBuilder where = new StringBuilder(" WHERE l.organization_id = ? AND l.merged_into_lead_id IS NULL");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());

        if ("AGENT".equals(actor.role())) {
            where.append(" AND l.assigned_user_id = ?");
            args.add(actor.userId());
        } else if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                where.append(" AND 1 = 0");
            } else {
                where.append(" AND (l.assigned_user_id IS NULL OR l.assigned_user_id IN ("
                        + "SELECT u.id FROM user_account u WHERE u.organization_id = ? AND u.team_id = ?))");
                args.add(actor.orgId());
                args.add(actor.teamId());
            }
        }

        if (q != null && !q.isBlank()) {
            String like = "%" + escapeLike(q.strip()) + "%";
            where.append(" AND (l.name ILIKE ? ESCAPE '\\' OR l.phone_e164 ILIKE ? ESCAPE '\\' "
                    + "OR COALESCE(l.email,'') ILIKE ? ESCAPE '\\' OR l.lead_number ILIKE ? ESCAPE '\\')");
            args.add(like);
            args.add(like);
            args.add(like);
            args.add(like);
        }
        if (stageId != null) {
            where.append(" AND l.stage_id = ?");
            args.add(stageId);
        }
        if (stageCategory != null) {
            where.append(" AND s.category = ?");
            args.add(stageCategory.toUpperCase(Locale.ROOT));
        }
        if (sourceId != null) {
            where.append(" AND l.source_id = ?");
            args.add(sourceId);
        }
        if (location != null && !location.isBlank()) {
            String like = "%" + escapeLike(location.strip()) + "%";
            where.append(" AND COALESCE(l.location,'') ILIKE ? ESCAPE '\\'");
            args.add(like);
        }
        if (assignedUserId != null) {
            where.append(" AND l.assigned_user_id = ?");
            args.add(assignedUserId);
        }
        if (Boolean.TRUE.equals(unassigned)) {
            where.append(" AND l.assigned_user_id IS NULL");
        }
        if (priority != null && !priority.isBlank()) {
            where.append(" AND l.priority = ?");
            args.add(priority.toUpperCase(Locale.ROOT));
        }
        if (tagId != null) {
            where.append(" AND ? = ANY(l.tag_ids)");
            args.add(tagId);
        }
        if (createdFrom != null) {
            where.append(" AND l.created_at >= ?");
            args.add(Timestamp.from(createdFrom));
        }
        if (createdTo != null) {
            where.append(" AND l.created_at <= ?");
            args.add(Timestamp.from(createdTo));
        }
        if (Boolean.FALSE.equals(hasNextFollowUp)) {
            where.append(" AND l.next_follow_up_at IS NULL");
        }
        if (Boolean.TRUE.equals(hasNextFollowUp)) {
            where.append(" AND l.next_follow_up_at IS NOT NULL");
        }
        if (untouchedDays != null) {
            if (untouchedDays < 1 || untouchedDays > 3650) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "untouchedDays is invalid.");
            }
            where.append(" AND COALESCE((SELECT max(a.occurred_at) FROM lead_activity a "
                    + "WHERE a.organization_id = l.organization_id AND a.lead_id = l.id), l.created_at) "
                    + "< now() - (? * interval '1 day')");
            args.add(untouchedDays);
        }
        if (archived == null || !archived) {
            where.append(" AND l.archived_at IS NULL");
        }

        String fromJoins = " FROM lead l"
                + " LEFT JOIN pipeline_stage s ON s.organization_id = l.organization_id AND s.id = l.stage_id"
                + " LEFT JOIN lead_source src ON src.organization_id = l.organization_id AND src.id = l.source_id"
                + " LEFT JOIN user_account u ON u.organization_id = l.organization_id AND u.id = l.assigned_user_id";

        Long total = jdbc.queryForObject("SELECT count(*)" + fromJoins + where, Long.class, args.toArray());
        long totalElements = total == null ? 0 : total;

        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(size);
        pageArgs.add(page * size);

        List<LeadListItem> items = jdbc.query(
                "SELECT l.id, l.lead_number, l.name, l.phone_e164, l.email, l.priority, l.next_follow_up_at, "
                        + "l.do_not_contact, l.archived_at, l.created_at, l.updated_at, l.version, "
                        + "l.stage_id, s.name AS stage_name, s.category AS stage_category, "
                        + "l.source_id, src.name AS source_name, "
                        + "l.assigned_user_id, u.name AS assigned_name"
                        + fromJoins + where + " ORDER BY " + sortClause + " LIMIT ? OFFSET ?",
                (rs, rowNum) -> new LeadListItem(
                        rs.getObject("id", UUID.class),
                        rs.getString("lead_number"),
                        rs.getString("name"),
                        rs.getString("phone_e164"),
                        rs.getString("email"),
                        rs.getObject("stage_id", UUID.class) == null
                                ? null
                                : new StageRef(
                                        rs.getObject("stage_id", UUID.class),
                                        rs.getString("stage_name"),
                                        rs.getString("stage_category")),
                        rs.getObject("source_id", UUID.class) == null
                                ? null
                                : new SourceRef(rs.getObject("source_id", UUID.class), rs.getString("source_name")),
                        rs.getObject("assigned_user_id", UUID.class) == null
                                ? null
                                : new UserRef(
                                        rs.getObject("assigned_user_id", UUID.class), rs.getString("assigned_name")),
                        rs.getString("priority"),
                        toInstant(rs.getTimestamp("next_follow_up_at")),
                        rs.getBoolean("do_not_contact"),
                        toInstant(rs.getTimestamp("archived_at")),
                        rs.getTimestamp("created_at").toInstant(),
                        rs.getTimestamp("updated_at").toInstant(),
                        rs.getInt("version")),
                pageArgs.toArray());

        int totalPages = totalElements == 0 ? 0 : (int) ((totalElements + size - 1) / size);
        return new LeadPage(items, new PageMeta(page, size, totalElements, totalPages));
    }

    @Transactional
    public LeadResponse createLead(UUID orgId, UUID userId, Map<String, Object> body, String idempotencyKey) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            LeadResponse cached = loadIdempotent(actor.orgId(), CREATE_LEAD_SCOPE, idempotencyKey);
            if (cached != null) {
                return cached;
            }
        }

        String name = requiredString(body, "name", 1, 200);
        String rawPhone = requiredString(body, "phone", 6, 32);
        String phone = normalizePhone(rawPhone);
        String alternateRaw = optionalString(body, "alternatePhone", 32);
        String alternatePhone = alternateRaw == null ? null : normalizePhone(alternateRaw);
        String email = optionalEmail(body, "email");
        String location = optionalString(body, "location", 300);
        UUID propertyTypeId = optionalUuid(body, "propertyTypeId");
        BigDecimal budgetMin = optionalDecimal(body, "budgetMin", true);
        BigDecimal budgetMax = optionalDecimal(body, "budgetMax", true);
        if (budgetMin != null && budgetMax != null && budgetMin.compareTo(budgetMax) > 0) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "budgetMin must be <= budgetMax.");
        }
        String priority = optionalEnum(body, "priority", PRIORITIES, "MEDIUM");
        String currency = optionalString(body, "currency", 3);
        if (currency == null) currency = "INR";
        currency = currency.toUpperCase(Locale.ROOT);
        String notes = optionalString(body, "notes", 20000);
        String requirementBhk = optionalString(body, "requirementBhk", 50);
        BigDecimal requirementArea = optionalDecimal(body, "requirementArea", false);
        String purpose = optionalEnumNullable(body, "purpose", PURPOSES);
        String possessionTimeline = optionalString(body, "possessionTimeline", 100);
        String consentStatus = optionalEnum(body, "consentStatus", CONSENT_STATUSES, "UNKNOWN");
        boolean doNotContact = optionalBoolean(body, "doNotContact", false);
        UUID sourceId = requiredUuid(body, "sourceId");
        UUID stageId = optionalUuid(body, "stageId");
        UUID assignedUserId = optionalUuid(body, "assignedUserId");
        List<UUID> tagIds = optionalUuidList(body, "tagIds", 20);
        Instant consentRecordedAt = "UNKNOWN".equals(consentStatus) ? null : Instant.now();

        validateSourceId(actor.orgId(), sourceId);

        if (stageId == null) {
            stageId = defaultStageId(actor.orgId());
        } else {
            validateStage(actor.orgId(), stageId, true);
        }

        UUID finalAssigned = resolveAssignee(actor, assignedUserId, sourceId);

        UUID id = Uuids.v7();
        Long seq = jdbc.queryForObject("SELECT nextval('lead_number_seq')", Long.class);
        String number = String.format(Locale.ROOT, "L-%06d", seq == null ? 1 : seq);

        jdbc.update(
                "INSERT INTO lead (id, organization_id, lead_number, name, phone_e164, phone_raw, alternate_phone_e164, "
                        + "email, location, property_type_id, budget_min, budget_max, currency, source_id, stage_id, status, "
                        + "assigned_user_id, priority, notes, requirement_bhk, requirement_area, purpose, possession_timeline, "
                        + "consent_status, consent_recorded_at, do_not_contact, tag_ids, interested_property_ids, "
                        + "created_by, updated_by) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?::uuid[],?,?,?)",
                id,
                actor.orgId(),
                number,
                name,
                phone,
                rawPhone,
                alternatePhone,
                email,
                location,
                propertyTypeId,
                budgetMin,
                budgetMax,
                currency,
                sourceId,
                stageId,
                "NEW",
                finalAssigned,
                priority,
                notes,
                requirementBhk,
                requirementArea,
                purpose,
                possessionTimeline,
                consentStatus,
                consentRecordedAt == null ? null : Timestamp.from(consentRecordedAt),
                doNotContact,
                toPgArray(tagIds),
                null,
                actor.userId(),
                actor.userId());

        Instant now = Instant.now();
        writeActivity(actor.orgId(), id, "CREATED", actor.userId(), now, "Lead created", null, null);
        if (finalAssigned != null) {
            insertAssignmentHistory(actor.orgId(), id, null, finalAssigned, null, actor.userId());
            writeActivity(
                    actor.orgId(),
                    id,
                    "ASSIGNED",
                    actor.userId(),
                    now,
                    "Lead assigned",
                    Map.of("toUserId", finalAssigned.toString()),
                    null);
        }
        LeadResponse response = loadLead(actor.orgId(), id);
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            storeIdempotent(actor.orgId(), CREATE_LEAD_SCOPE, idempotencyKey, id);
        }
        return response;
    }

    @Transactional(readOnly = true)
    public LeadResponse getLead(UUID orgId, UUID userId, UUID leadId) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse lead = loadLead(actor.orgId(), leadId);
        if (lead == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        return lead;
    }

    @Transactional
    public LeadResponse updateLead(UUID orgId, UUID userId, UUID leadId, String ifMatch, Map<String, Object> body) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        if (body == null || body.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        requireIfMatch(ifMatch, current.version());

        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();

        if (body.containsKey("name")) {
            String v = requiredString(body, "name", 1, 200);
            sets.add("name = ?");
            args.add(v);
        }
        if (body.containsKey("phone")) {
            String raw = requiredString(body, "phone", 6, 32);
            String norm = normalizePhone(raw);
            sets.add("phone_e164 = ?, phone_raw = ?");
            args.add(norm);
            args.add(raw);
        }
        if (body.containsKey("alternatePhone")) {
            Object v = body.get("alternatePhone");
            String norm = null;
            if (v != null) {
                String raw = ((String) v).strip();
                if (raw.length() > 32)
                    throw new ApiException(
                            HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "alternatePhone too long.");
                if (!raw.isEmpty()) norm = normalizePhone(raw);
            }
            sets.add("alternate_phone_e164 = ?");
            args.add(norm);
        }
        if (body.containsKey("email")) {
            Object v = body.get("email");
            String email = null;
            if (v != null) {
                email = ((String) v).strip().toLowerCase(Locale.ROOT);
                if (email.length() < 3 || email.length() > 254 || !email.contains("@")) {
                    throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "email is invalid.");
                }
            }
            sets.add("email = ?");
            args.add(email);
        }
        if (body.containsKey("location")) {
            Object v = body.get("location");
            String loc = v == null ? null : ((String) v).strip();
            if (loc != null && loc.length() > 300)
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "location too long.");
            sets.add("location = ?");
            args.add(loc);
        }
        if (body.containsKey("propertyTypeId")) {
            sets.add("property_type_id = ?");
            args.add(optionalUuid(body, "propertyTypeId"));
        }
        if (body.containsKey("budgetMin")) {
            sets.add("budget_min = ?");
            args.add(optionalDecimal(body, "budgetMin", true));
        }
        if (body.containsKey("budgetMax")) {
            sets.add("budget_max = ?");
            args.add(optionalDecimal(body, "budgetMax", true));
        }
        if (body.containsKey("currency")) {
            String c = optionalString(body, "currency", 3);
            sets.add("currency = ?");
            args.add(c == null ? "INR" : c.toUpperCase(Locale.ROOT));
        }
        if (body.containsKey("priority")) {
            String p = optionalEnum(body, "priority", PRIORITIES, null);
            if (p == null)
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "priority is invalid.");
            sets.add("priority = ?");
            args.add(p);
        }
        if (body.containsKey("notes")) {
            Object v = body.get("notes");
            String n = v == null ? null : (String) v;
            if (n != null && n.length() > 20000)
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "notes too long.");
            sets.add("notes = ?");
            args.add(n);
        }
        if (body.containsKey("requirementBhk")) {
            Object v = body.get("requirementBhk");
            String s = v == null ? null : ((String) v).strip();
            if (s != null && s.length() > 50)
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "requirementBhk too long.");
            sets.add("requirement_bhk = ?");
            args.add(s);
        }
        if (body.containsKey("requirementArea")) {
            sets.add("requirement_area = ?");
            args.add(optionalDecimal(body, "requirementArea", false));
        }
        if (body.containsKey("purpose")) {
            Object v = body.get("purpose");
            String p = v == null ? null : v.toString().toUpperCase(Locale.ROOT);
            if (p != null && !PURPOSES.contains(p)) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "purpose is invalid.");
            }
            sets.add("purpose = ?");
            args.add(p);
        }
        if (body.containsKey("possessionTimeline")) {
            Object v = body.get("possessionTimeline");
            String s = v == null ? null : ((String) v).strip();
            if (s != null && s.length() > 100)
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "possessionTimeline too long.");
            sets.add("possession_timeline = ?");
            args.add(s);
        }
        if (body.containsKey("consentStatus")) {
            String c = optionalEnum(body, "consentStatus", CONSENT_STATUSES, null);
            if (c == null)
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "consentStatus is invalid.");
            sets.add("consent_status = ?, consent_recorded_at = COALESCE(consent_recorded_at, now())");
            args.add(c);
        }
        if (body.containsKey("doNotContact")) {
            sets.add("do_not_contact = ?");
            args.add(optionalBoolean(body, "doNotContact", false));
        }
        if (body.containsKey("sourceId")) {
            UUID sid = requiredUuid(body, "sourceId");
            validateSourceId(actor.orgId(), sid);
            sets.add("source_id = ?");
            args.add(sid);
        }
        if (body.containsKey("tagIds")) {
            List<UUID> tids = optionalUuidList(body, "tagIds", 20);
            sets.add("tag_ids = ?::uuid[]");
            args.add(toPgArray(tids));
        }

        if (sets.isEmpty()) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }
        BigDecimal effectiveMin =
                body.containsKey("budgetMin") ? optionalDecimal(body, "budgetMin", true) : current.budgetMin();
        BigDecimal effectiveMax =
                body.containsKey("budgetMax") ? optionalDecimal(body, "budgetMax", true) : current.budgetMax();
        if (effectiveMin != null && effectiveMax != null && effectiveMin.compareTo(effectiveMax) > 0) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "budgetMin must be <= budgetMax.");
        }

        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(leadId);
        args.add(current.version());

        String sql =
                "UPDATE lead SET " + String.join(", ", sets) + " WHERE organization_id = ? AND id = ? AND version = ?";
        int updated = jdbc.update(sql, args.toArray());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }

        return loadLead(actor.orgId(), leadId);
    }

    /**     * Checks for duplicate leads by phone or email.     * Only returns matches where the lead's assigned user is in the caller's scope.     * ADMIN sees all; MANAGER sees team plus unassigned; AGENT sees only assigned.     */
    @Transactional(readOnly = true)
    public DuplicateCheckResponse duplicateCheck(
            UUID orgId, UUID userId, String phone, String email, UUID excludeLeadId) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        if ((phone == null || phone.isBlank()) && (email == null || email.isBlank())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "phone or email is required.");
        }
        String normPhone = (phone == null || phone.isBlank()) ? null : normalizePhone(phone.strip());
        String normEmail =
                (email == null || email.isBlank()) ? null : email.strip().toLowerCase(Locale.ROOT);

        StringBuilder where = new StringBuilder(" WHERE l.organization_id = ? AND l.merged_into_lead_id IS NULL");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());
        List<String> conds = new ArrayList<>();
        if (normPhone != null) {
            conds.add("l.phone_e164 = ?");
            args.add(normPhone);
        }
        if (normEmail != null) {
            conds.add("lower(l.email) = ?");
            args.add(normEmail);
        }
        where.append(" AND (").append(String.join(" OR ", conds)).append(")");
        if (excludeLeadId != null) {
            where.append(" AND l.id <> ?");
            args.add(excludeLeadId);
        }

        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT l.id, l.lead_number, l.name, l.phone_e164, l.assigned_user_id, u.name AS assigned_name "
                        + "FROM lead l LEFT JOIN user_account u ON u.organization_id = l.organization_id "
                        + "AND u.id = l.assigned_user_id"
                        + where,
                args.toArray());
        List<DuplicateMatch> matches = new ArrayList<>();
        int outOfScope = 0;
        for (Map<String, Object> r : rows) {
            UUID leadId = (UUID) r.get("id");
            UUID assigned = (UUID) r.get("assigned_user_id");
            if (assigneeInScope(actor, assigned)) {
                String matchedOn = normPhone != null && normPhone.equals(r.get("phone_e164")) ? "PHONE" : "EMAIL";
                matches.add(new DuplicateMatch(
                        leadId, (String) r.get("lead_number"), (String) r.get("name"), matchedOn, (String)
                                r.get("assigned_name")));
            } else {
                outOfScope++;
            }
        }
        return new DuplicateCheckResponse(!matches.isEmpty() || outOfScope > 0, matches, outOfScope);
    }

    @Transactional
    public LeadResponse archiveLead(UUID orgId, UUID userId, UUID leadId, String ifMatch) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        requireAdminOrManager(actor, "archive");
        requireIfMatch(ifMatch, current.version());
        if (current.archivedAt() != null) {
            return current;
        }
        int updated = jdbc.update(
                "UPDATE lead SET archived_at = now(), version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND id = ? AND version = ?",
                actor.userId(),
                actor.orgId(),
                leadId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        writeActivity(actor.orgId(), leadId, "ARCHIVED", actor.userId(), Instant.now(), "Lead archived", null, null);
        return loadLead(actor.orgId(), leadId);
    }

    private static void requireAdminOrManager(ActorContext actor, String action) {
        if (!"ADMIN".equals(actor.role()) && !"MANAGER".equals(actor.role())) {
            throw new ApiException(
                    HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin or Manager can " + action + " a lead.");
        }
    }

    @Transactional
    public LeadResponse restoreLead(UUID orgId, UUID userId, UUID leadId, String ifMatch) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        requireAdminOrManager(actor, "restore");
        requireIfMatch(ifMatch, current.version());
        if (current.archivedAt() == null) {
            return current;
        }
        int updated = jdbc.update(
                "UPDATE lead SET archived_at = null, version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND id = ? AND version = ?",
                actor.userId(),
                actor.orgId(),
                leadId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        writeActivity(actor.orgId(), leadId, "RESTORED", actor.userId(), Instant.now(), "Lead restored", null, null);
        return loadLead(actor.orgId(), leadId);
    }

    @Transactional
    public void deleteLead(UUID orgId, UUID userId, UUID leadId, String ifMatch) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if (!"ADMIN".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin can delete.");
        }
        requireIfMatch(ifMatch, current.version());
        int deleted = jdbc.update(
                "DELETE FROM lead WHERE organization_id = ? AND id = ? AND version = ?",
                actor.orgId(),
                leadId,
                current.version());
        if (deleted == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                ActorType.USER,
                "LEAD_DELETED",
                "lead",
                leadId,
                null,
                null,
                traceId(),
                Map.of("leadNumber", current.leadNumber())));
    }

    @Transactional
    public LeadResponse assignLead(
            UUID orgId, UUID userId, UUID leadId, String ifMatch, UUID assigneeId, String reason) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if ("AGENT".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Agents cannot assign leads.");
        }
        requireIfMatch(ifMatch, current.version());
        if (reason != null && reason.length() > 500) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "reason is too long.");
        }
        if (assigneeId != null) {
            List<Map<String, Object>> rows = jdbc.queryForList(
                    "SELECT team_id FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                    actor.orgId(),
                    assigneeId);
            if (rows.isEmpty()) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assigneeId is invalid.");
            }
            if ("MANAGER".equals(actor.role())) {
                Object teamObj = rows.get(0).get("team_id");
                UUID targetTeam = teamObj instanceof UUID u ? u : null;
                if (actor.teamId() == null || !actor.teamId().equals(targetTeam)) {
                    throw new ApiException(
                            HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assigneeId is out of scope.");
                }
            }
        }
        UUID previousAssignee =
                current.assignedUser() == null ? null : current.assignedUser().id();
        int updated = jdbc.update(
                "UPDATE lead SET assigned_user_id = ?, version = version + 1, updated_at = now(), updated_by = ? "
                        + "WHERE organization_id = ? AND id = ? AND version = ?",
                assigneeId,
                actor.userId(),
                actor.orgId(),
                leadId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        insertAssignmentHistory(actor.orgId(), leadId, previousAssignee, assigneeId, reason, actor.userId());
        Map<String, Object> details = new LinkedHashMap<>();
        details.put("fromUserId", previousAssignee == null ? null : previousAssignee.toString());
        details.put("toUserId", assigneeId == null ? null : assigneeId.toString());
        if (reason != null) {
            details.put("reason", reason);
        }
        writeActivity(
                actor.orgId(),
                leadId,
                "ASSIGNED",
                actor.userId(),
                Instant.now(),
                assigneeId == null ? "Lead unassigned" : "Lead assigned",
                details,
                null);
        Map<String, Object> auditDetails = new LinkedHashMap<>();
        if (previousAssignee != null) {
            auditDetails.put("fromUserId", previousAssignee.toString());
        }
        if (assigneeId != null) {
            auditDetails.put("toUserId", assigneeId.toString());
        }
        auditEventWriter.write(new AuditEvent(
                actor.orgId(),
                actor.userId(),
                ActorType.USER,
                "LEAD_ASSIGNED",
                "lead",
                leadId,
                null,
                null,
                traceId(),
                auditDetails));
        return loadLead(actor.orgId(), leadId);
    }

    @Transactional
    public LeadResponse changeStage(UUID orgId, UUID userId, UUID leadId, String ifMatch, Map<String, Object> body) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        requireIfMatch(ifMatch, current.version());
        UUID stageId = requiredUuid(body, "stageId");
        List<Map<String, Object>> stageRows = jdbc.queryForList(
                "SELECT name, category, requires_lost_reason FROM pipeline_stage "
                        + "WHERE organization_id = ? AND id = ? AND active = true",
                actor.orgId(),
                stageId);
        if (stageRows.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "stageId is invalid.");
        }
        String targetName = (String) stageRows.get(0).get("name");
        String targetCategory = (String) stageRows.get(0).get("category");
        boolean requiresLostReason = Boolean.TRUE.equals(stageRows.get(0).get("requires_lost_reason"))
                || Boolean.TRUE.equals(jdbc.queryForObject(
                        "SELECT lost_requires_reason FROM organization WHERE id = ?", Boolean.class, actor.orgId()));
        String currentCategory =
                current.stage() == null ? "OPEN" : current.stage().category();
        String reason = textField(body, "reason", 500);
        boolean closedMove = ("WON".equals(currentCategory) || "LOST".equals(currentCategory))
                && !targetCategory.equals(currentCategory);
        if (closedMove) {
            requireAdminOrManager(actor, "reopen");
            if (reason == null || reason.isBlank()) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "reason is required to move a closed lead.");
            }
        }
        UUID lostReasonId = optionalUuid(body, "lostReasonId");
        String lostReasonNote = textField(body, "lostReasonNote", 500);
        if ("LOST".equals(targetCategory)) {
            if (lostReasonId != null) {
                Long cnt = jdbc.queryForObject(
                        "SELECT count(*) FROM lost_reason WHERE organization_id = ? AND id = ?",
                        Long.class,
                        actor.orgId(),
                        lostReasonId);
                if (cnt == null || cnt == 0) {
                    throw new ApiException(
                            HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "lostReasonId is invalid.");
                }
            }
            if (requiresLostReason && lostReasonId == null) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "lostReasonId is required.");
            }
        } else {
            lostReasonId = null;
            lostReasonNote = null;
        }

        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        sets.add("stage_id = ?");
        args.add(stageId);
        sets.add("lost_reason_id = ?");
        args.add(lostReasonId);
        sets.add("lost_reason_note = ?");
        args.add(lostReasonNote);
        if ("WON".equals(targetCategory)) {
            sets.add("converted_at = COALESCE(converted_at, now())");
            sets.add("lost_at = null");
        } else if ("LOST".equals(targetCategory)) {
            sets.add("lost_at = now()");
            sets.add("converted_at = null");
        } else if (closedMove) {
            sets.add("converted_at = null");
            sets.add("lost_at = null");
        }
        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(leadId);
        args.add(current.version());
        int updated = jdbc.update(
                "UPDATE lead SET " + String.join(", ", sets) + " WHERE organization_id = ? AND id = ? AND version = ?",
                args.toArray());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        jdbc.update(
                "INSERT INTO lead_stage_history (id, organization_id, lead_id, from_stage_id, to_stage_id, reason, "
                        + "lost_reason_id, changed_by) VALUES (?,?,?,?,?,?,?,?)",
                Uuids.v7(),
                actor.orgId(),
                leadId,
                current.stage() == null ? null : current.stage().id(),
                stageId,
                reason,
                lostReasonId,
                actor.userId());
        Map<String, Object> details = new LinkedHashMap<>();
        details.put(
                "fromStageId",
                current.stage() == null ? null : current.stage().id().toString());
        details.put("toStageId", stageId.toString());
        if (reason != null) {
            details.put("reason", reason);
        }
        String type = closedMove && "OPEN".equals(targetCategory) ? "REOPENED" : "STAGE_CHANGED";
        writeActivity(
                actor.orgId(),
                leadId,
                type,
                actor.userId(),
                Instant.now(),
                "Stage changed to " + targetName,
                details,
                null);
        if (closedMove) {
            Map<String, Object> auditDetails = new LinkedHashMap<>();
            auditDetails.put(
                    "fromStageId",
                    current.stage() == null ? null : current.stage().id().toString());
            auditDetails.put("toStageId", stageId.toString());
            auditDetails.put("reason", reason);
            auditEventWriter.write(new AuditEvent(
                    actor.orgId(),
                    actor.userId(),
                    ActorType.USER,
                    "LEAD_REOPENED",
                    "lead",
                    leadId,
                    null,
                    null,
                    traceId(),
                    auditDetails));
        }
        return loadLead(actor.orgId(), leadId);
    }

    @Transactional
    public ActivityResponse addNote(UUID orgId, UUID userId, UUID leadId, Map<String, Object> body) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse lead = loadLead(actor.orgId(), leadId);
        if (lead == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if (body == null || !(body.get("text") instanceof String raw)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "text is required.");
        }
        String noteText = raw.strip();
        if (noteText.isEmpty() || noteText.length() > 20000) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "text length is invalid.");
        }
        UUID corrects = optionalUuid(body, "correctsActivityId");
        if (corrects != null) {
            Long cnt = jdbc.queryForObject(
                    "SELECT count(*) FROM lead_activity WHERE organization_id = ? AND lead_id = ? AND id = ?",
                    Long.class,
                    actor.orgId(),
                    leadId,
                    corrects);
            if (cnt == null || cnt == 0) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "correctsActivityId is invalid.");
            }
        }
        UUID activityId = Uuids.v7();
        String summary = noteText.length() > 500 ? noteText.substring(0, 500) : noteText;
        writeActivityWithId(
                activityId,
                actor.orgId(),
                leadId,
                corrects == null ? "NOTE" : "NOTE_CORRECTED",
                actor.userId(),
                Instant.now(),
                summary,
                Map.of("text", noteText),
                corrects);
        return loadActivity(actor.orgId(), activityId);
    }

    @Transactional
    public ActivityResponse logContact(UUID orgId, UUID userId, UUID leadId, Map<String, Object> body) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse lead = loadLead(actor.orgId(), leadId);
        if (lead == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if (body == null) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "The request body is missing.");
        }
        String channel = body.get("channel") instanceof String c ? c.strip().toUpperCase(Locale.ROOT) : "";
        if (!CONTACT_CHANNELS.contains(channel)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "channel is invalid.");
        }
        String outcome = body.get("outcome") instanceof String o ? o.strip() : "";
        if (outcome.isEmpty() || outcome.length() > 100) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "outcome must be 1 to 100 characters.");
        }
        String note = textField(body, "note", 5000);
        Instant occurredAt = Instant.now();
        if (body.get("occurredAt") instanceof String at && !at.isBlank()) {
            try {
                occurredAt = Instant.parse(at.strip());
            } catch (DateTimeParseException e) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "occurredAt is invalid.");
            }
            if (occurredAt.isAfter(Instant.now())) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "occurredAt cannot be in the future.");
            }
        }
        Map<String, Object> details = new LinkedHashMap<>();
        details.put("channel", channel);
        details.put("outcome", outcome);
        if (note != null) {
            details.put("note", note);
        }
        UUID activityId = Uuids.v7();
        writeActivityWithId(
                activityId,
                actor.orgId(),
                leadId,
                "CONTACT_LOGGED",
                actor.userId(),
                occurredAt,
                channel + ": " + outcome,
                details,
                null);
        return loadActivity(actor.orgId(), activityId);
    }

    @Transactional(readOnly = true)
    public ActivityPage listActivities(UUID orgId, UUID userId, UUID leadId, String cursor, Integer limit) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse lead = loadLead(actor.orgId(), leadId);
        if (lead == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        int lim = limit == null ? 50 : limit;
        if (lim < 1 || lim > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid limit.");
        }
        StringBuilder sql = new StringBuilder("SELECT a.id, a.type, a.occurred_at, a.summary, a.details, "
                + "a.prior_activity_id, a.actor_user_id, u.name AS actor_name FROM lead_activity a "
                + "LEFT JOIN user_account u ON u.organization_id = a.organization_id AND u.id = a.actor_user_id "
                + "WHERE a.organization_id = ? AND a.lead_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());
        args.add(leadId);
        if (cursor != null && !cursor.isBlank()) {
            String[] decoded = decodeCursor(cursor);
            sql.append(" AND (a.occurred_at, a.id) < (?::timestamptz, ?::uuid)");
            args.add(decoded[0]);
            args.add(decoded[1]);
        }
        sql.append(" ORDER BY a.occurred_at DESC, a.id DESC LIMIT ?");
        args.add(lim + 1);
        List<ActivityResponse> rows = jdbc.query(sql.toString(), (rs, rowNum) -> mapActivity(rs), args.toArray());
        boolean hasMore = rows.size() > lim;
        List<ActivityResponse> items = hasMore ? new ArrayList<>(rows.subList(0, lim)) : rows;
        String nextCursor = null;
        if (hasMore && !items.isEmpty()) {
            ActivityResponse last = items.get(items.size() - 1);
            nextCursor = encodeCursor(last.occurredAt(), last.id());
        }
        return new ActivityPage(items, nextCursor);
    }

    private List<TagRef> loadTags(UUID orgId, java.sql.Array tagArray) throws SQLException {
        if (tagArray == null) {
            return List.of();
        }
        UUID[] ids = (UUID[]) tagArray.getArray();
        if (ids == null || ids.length == 0) {
            return List.of();
        }
        return jdbc.query(
                "SELECT id, name FROM tag WHERE organization_id = ? AND id = ANY(?::uuid[]) ORDER BY name",
                (r, n) -> new TagRef(r.getObject("id", UUID.class), r.getString("name")),
                orgId,
                toPgArray(Arrays.asList(ids)));
    }

    private void insertAssignmentHistory(
            UUID orgId, UUID leadId, UUID fromUserId, UUID toUserId, String reason, UUID assignedBy) {
        jdbc.update(
                "INSERT INTO lead_assignment_history (id, organization_id, lead_id, from_user_id, to_user_id, "
                        + "reason, assigned_by) VALUES (?,?,?,?,?,?,?)",
                Uuids.v7(),
                orgId,
                leadId,
                fromUserId,
                toUserId,
                reason,
                assignedBy);
    }

    private void writeActivity(
            UUID orgId,
            UUID leadId,
            String type,
            UUID actorId,
            Instant occurredAt,
            String summary,
            Map<String, Object> details,
            UUID priorId) {
        writeActivityWithId(Uuids.v7(), orgId, leadId, type, actorId, occurredAt, summary, details, priorId);
    }

    private void writeActivityWithId(
            UUID id,
            UUID orgId,
            UUID leadId,
            String type,
            UUID actorId,
            Instant occurredAt,
            String summary,
            Map<String, Object> details,
            UUID priorId) {
        String detailsJson = details == null || details.isEmpty() ? "{}" : toJson(details);
        jdbc.update(
                "INSERT INTO lead_activity (id, organization_id, lead_id, type, actor_user_id, occurred_at, "
                        + "summary, details, prior_activity_id) VALUES (?,?,?,?,?,?,?,CAST(? AS jsonb),?)",
                id,
                orgId,
                leadId,
                type,
                actorId,
                Timestamp.from(occurredAt),
                summary,
                detailsJson,
                priorId);
    }

    private String toJson(Map<String, Object> details) {
        try {
            return objectMapper.writeValueAsString(details);
        } catch (JacksonException e) {
            throw new IllegalStateException("Cannot serialise activity details.", e);
        }
    }

    private ActivityResponse loadActivity(UUID orgId, UUID activityId) {
        List<ActivityResponse> rows = jdbc.query(
                "SELECT a.id, a.type, a.occurred_at, a.summary, a.details, a.prior_activity_id, a.actor_user_id, "
                        + "u.name AS actor_name FROM lead_activity a "
                        + "LEFT JOIN user_account u ON u.organization_id = a.organization_id "
                        + "AND u.id = a.actor_user_id WHERE a.organization_id = ? AND a.id = ?",
                (rs, rowNum) -> mapActivity(rs),
                orgId,
                activityId);
        if (rows.isEmpty()) {
            throw new IllegalStateException("Activity not found after write.");
        }
        return rows.get(0);
    }

    private ActivityResponse mapActivity(ResultSet rs) throws SQLException {
        UUID actorId = rs.getObject("actor_user_id", UUID.class);
        UserRef actorRef = actorId == null ? null : new UserRef(actorId, rs.getString("actor_name"));
        return new ActivityResponse(
                rs.getObject("id", UUID.class),
                rs.getString("type"),
                actorRef,
                rs.getTimestamp("occurred_at").toInstant(),
                rs.getString("summary"),
                parseDetails(rs.getString("details")),
                rs.getObject("prior_activity_id", UUID.class));
    }

    private Map<String, Object> parseDetails(String json) {
        if (json == null || json.isBlank()) {
            return Map.of();
        }
        try {
            return objectMapper.readValue(json, new TypeReference<Map<String, Object>>() {});
        } catch (JacksonException e) {
            return Map.of();
        }
    }

    private LeadResponse loadIdempotent(UUID orgId, String scope, String key) {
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
        int keyIdx = json.indexOf("\"leadId\"");
        if (keyIdx < 0) {
            return null;
        }
        int colon = json.indexOf(':', keyIdx);
        if (colon < 0) {
            return null;
        }
        int start = json.indexOf('"', colon + 1);
        if (start < 0) {
            return null;
        }
        int end = json.indexOf('"', start + 1);
        if (end < 0) {
            return null;
        }
        try {
            return loadLead(orgId, UUID.fromString(json.substring(start + 1, end)));
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    private void storeIdempotent(UUID orgId, String scope, String key, UUID leadId) {
        jdbc.update(
                "INSERT INTO idempotency_record (organization_id, scope, idempotency_key, response_body) "
                        + "VALUES (?,?,?,CAST(? AS jsonb)) ON CONFLICT DO NOTHING",
                orgId,
                scope,
                key,
                "{\"leadId\":\"" + leadId + "\"}");
    }

    private static String textField(Map<String, Object> body, String key, int max) {
        if (!body.containsKey(key) || body.get(key) == null) {
            return null;
        }
        if (!(body.get(key) instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a string.");
        }
        String value = text.strip();
        if (value.length() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is too long.");
        }
        return value.isEmpty() ? null : value;
    }

    private static String encodeCursor(Instant occurredAt, UUID id) {
        String raw = occurredAt.toString() + "|" + id;
        return Base64.getUrlEncoder().withoutPadding().encodeToString(raw.getBytes(StandardCharsets.UTF_8));
    }

    private static String[] decodeCursor(String cursor) {
        try {
            String raw = new String(Base64.getUrlDecoder().decode(cursor), StandardCharsets.UTF_8);
            String[] parts = raw.split("\\|", 2);
            if (parts.length != 2) {
                throw new IllegalArgumentException("bad cursor");
            }
            Instant.parse(parts[0]);
            UUID.fromString(parts[1]);
            return parts;
        } catch (IllegalArgumentException e) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "cursor is invalid.");
        }
    }

    private static String traceId() {
        String traceId = MDC.get("traceId");
        return traceId == null || traceId.isBlank() ? "no-trace" : traceId;
    }

    private boolean inScope(ActorContext actor, UUID leadId) {
        List<UUID> assigned = jdbc.query(
                "SELECT assigned_user_id FROM lead WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> rs.getObject("assigned_user_id", UUID.class),
                actor.orgId(),
                leadId);
        if (assigned.isEmpty()) return false;
        return assigneeInScope(actor, assigned.get(0));
    }

    private boolean assigneeInScope(ActorContext actor, UUID assignedUserId) {
        if ("ADMIN".equals(actor.role())) return true;
        if ("AGENT".equals(actor.role())) return actor.userId().equals(assignedUserId);
        if ("MANAGER".equals(actor.role())) {
            if (assignedUserId == null) return true;
            if (actor.teamId() == null) return false;
            Long cnt = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND team_id = ?",
                    Long.class,
                    actor.orgId(),
                    assignedUserId,
                    actor.teamId());
            return cnt != null && cnt > 0;
        }
        return false;
    }

    /** PROP-02: replace the lead's interested properties (Admin or Manager, lead in scope). */
    @Transactional
    public LeadResponse setInterestedProperties(UUID orgId, UUID userId, UUID leadId, Map<String, Object> body) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        requireAdminOrManager(actor, "link properties to");
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if (body == null || !(body.get("propertyIds") instanceof List<?> raw)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "propertyIds is required.");
        }
        if (raw.size() > 50) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "propertyIds must have at most 50 items.");
        }
        java.util.LinkedHashSet<UUID> ids = new java.util.LinkedHashSet<>();
        for (Object item : raw) {
            if (!(item instanceof String text)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "propertyIds must contain UUIDs.");
            }
            try {
                if (!ids.add(UUID.fromString(text))) {
                    throw new ApiException(
                            HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "propertyIds must be unique.");
                }
            } catch (IllegalArgumentException e) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "propertyIds must contain UUIDs.");
            }
        }
        for (UUID propertyId : ids) {
            Long count = jdbc.queryForObject(
                    "SELECT count(*) FROM property WHERE organization_id = ? AND id = ? AND archived_at IS NULL",
                    Long.class,
                    actor.orgId(),
                    propertyId);
            if (count == null || count == 0) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY,
                        "VALIDATION_FAILED",
                        "propertyIds contains an invalid property.");
            }
        }
        String array = ids.stream().map(UUID::toString).collect(java.util.stream.Collectors.joining(",", "{", "}"));
        int updated = jdbc.update(
                "UPDATE lead SET interested_property_ids = CAST(? AS uuid[]), version = version + 1,"
                        + " updated_at = now(), updated_by = ? WHERE organization_id = ? AND id = ? AND version = ?",
                array,
                actor.userId(),
                actor.orgId(),
                leadId,
                current.version());
        if (updated == 0) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        return loadLead(actor.orgId(), leadId);
    }

    private LeadResponse loadLead(UUID orgId, UUID leadId) {
        List<LeadResponse> rows = jdbc.query(
                "SELECT l.id, l.lead_number, l.name, l.phone_e164, l.phone_raw, l.alternate_phone_e164, l.email, "
                        + "l.location, l.property_type_id, l.budget_min, l.budget_max, l.currency, l.source_id, l.stage_id, "
                        + "l.assigned_user_id, l.priority, l.notes, l.requirement_bhk, l.requirement_area, l.purpose, "
                        + "l.possession_timeline, l.consent_status, l.consent_recorded_at, l.do_not_contact, l.lost_reason_id, "
                        + "l.lost_reason_note, l.converted_at, l.lost_at, l.next_follow_up_at, l.archived_at, l.tag_ids, "
                        + "l.interested_property_ids, l.created_at, l.updated_at, l.version, "
                        + "src.name AS source_name, s.name AS stage_name, s.category AS stage_category, u.name AS assigned_name "
                        + "FROM lead l "
                        + "LEFT JOIN lead_source src ON src.organization_id = l.organization_id AND src.id = l.source_id "
                        + "LEFT JOIN pipeline_stage s ON s.organization_id = l.organization_id AND s.id = l.stage_id "
                        + "LEFT JOIN user_account u ON u.organization_id = l.organization_id AND u.id = l.assigned_user_id "
                        + "WHERE l.organization_id = ? AND l.id = ? AND l.merged_into_lead_id IS NULL",
                (rs, rowNum) -> mapLead(rs, orgId),
                orgId,
                leadId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private LeadResponse mapLead(ResultSet rs, UUID orgId) throws SQLException {
        UUID stageId = rs.getObject("stage_id", UUID.class);
        StageRef stage;
        if (stageId != null) {
            stage = new StageRef(stageId, rs.getString("stage_name"), rs.getString("stage_category"));
        } else {
            stageId = defaultStageId(orgId);
            List<StageRef> st = jdbc.query(
                    "SELECT id, name, category FROM pipeline_stage WHERE organization_id = ? AND id = ?",
                    (r, n) -> new StageRef(r.getObject("id", UUID.class), r.getString("name"), r.getString("category")),
                    orgId,
                    stageId);
            stage = st.isEmpty() ? new StageRef(stageId, "New", "OPEN") : st.get(0);
        }

        UUID sourceId = rs.getObject("source_id", UUID.class);
        SourceRef source = sourceId == null ? null : new SourceRef(sourceId, rs.getString("source_name"));

        UUID assignedId = rs.getObject("assigned_user_id", UUID.class);
        UserRef assigned = assignedId == null ? null : new UserRef(assignedId, rs.getString("assigned_name"));

        UUID[] propIds = (UUID[])
                (rs.getArray("interested_property_ids") == null
                        ? null
                        : rs.getArray("interested_property_ids").getArray());
        List<UUID> interested = propIds == null ? List.of() : Arrays.asList(propIds);

        return new LeadResponse(
                rs.getObject("id", UUID.class),
                rs.getString("lead_number"),
                rs.getString("name"),
                rs.getString("phone_e164"),
                rs.getString("phone_raw"),
                rs.getString("alternate_phone_e164"),
                rs.getString("email"),
                rs.getString("location"),
                rs.getObject("property_type_id", UUID.class),
                rs.getBigDecimal("budget_min"),
                rs.getBigDecimal("budget_max"),
                rs.getString("currency"),
                source,
                stage,
                assigned,
                rs.getString("priority"),
                rs.getString("notes"),
                rs.getString("requirement_bhk"),
                rs.getBigDecimal("requirement_area"),
                rs.getString("purpose"),
                rs.getString("possession_timeline"),
                rs.getString("consent_status"),
                toInstant(rs.getTimestamp("consent_recorded_at")),
                rs.getBoolean("do_not_contact"),
                rs.getObject("lost_reason_id", UUID.class),
                rs.getString("lost_reason_note"),
                toInstant(rs.getTimestamp("converted_at")),
                toInstant(rs.getTimestamp("lost_at")),
                toInstant(rs.getTimestamp("next_follow_up_at")),
                toInstant(rs.getTimestamp("archived_at")),
                loadTags(orgId, rs.getArray("tag_ids")),
                interested,
                rs.getTimestamp("created_at").toInstant(),
                rs.getTimestamp("updated_at").toInstant(),
                rs.getInt("version"));
    }

    private UUID defaultStageId(UUID orgId) {
        setTenant(orgId);
        List<UUID> rows = jdbc.query(
                "SELECT id FROM pipeline_stage WHERE organization_id = ? AND category = 'OPEN' AND active = true ORDER BY position, created_at LIMIT 1",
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

    private void validateSourceId(UUID orgId, UUID sourceId) {
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM lead_source WHERE organization_id = ? AND id = ? AND active = true",
                Long.class,
                orgId,
                sourceId);
        if (count == null || count == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "sourceId is invalid.");
        }
    }

    private void validateStage(UUID orgId, UUID stageId, boolean createOnly) {
        List<String> rows = jdbc.query(
                "SELECT category FROM pipeline_stage WHERE organization_id = ? AND id = ? AND active = true",
                (rs, rowNum) -> rs.getString("category"),
                orgId,
                stageId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "stageId is invalid.");
        }
        if (createOnly && !"OPEN".equals(rows.get(0))) {
            throw new ApiException(
                    HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "WON/LOST stages are not allowed on create.");
        }
    }

    private UUID resolveAssignee(ActorContext actor, UUID requested, UUID sourceId) {
        if ("AGENT".equals(actor.role())) {
            return actor.userId();
        }
        if (requested == null) {
            return nextRoundRobinAssignee(actor, sourceId);
        }
        Long cnt = jdbc.queryForObject(
                "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                Long.class,
                actor.orgId(),
                requested);
        if (cnt == null || cnt == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assignedUserId is invalid.");
        }
        if ("MANAGER".equals(actor.role())) {
            Long teamCnt = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND (team_id = ? OR team_id IS NULL)",
                    Long.class,
                    actor.orgId(),
                    requested,
                    actor.teamId());
            if (teamCnt == null || teamCnt == 0) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assignedUserId is out of scope.");
            }
        }
        return requested;
    }

    /**
     * LEAD-09, P0-A5: when the organisation enables round-robin, a new lead without a manual
     * assignee goes to the next active user after the last one chosen for the same scope
     * (organisation-wide or per source). A Manager's candidates are limited to their own team.
     */
    private UUID nextRoundRobinAssignee(ActorContext actor, UUID sourceId) {
        List<String> scopes = jdbc.query(
                "SELECT round_robin_scope FROM organization WHERE id = ?",
                (rs, rowNum) -> rs.getString("round_robin_scope"),
                actor.orgId());
        if (scopes.isEmpty() || scopes.get(0) == null || "OFF".equals(scopes.get(0))) {
            return null;
        }
        String scope = scopes.get(0);
        String scopeKey = "BY_SOURCE".equals(scope) ? "SOURCE:" + sourceId : "ORGANIZATION";
        jdbc.update(
                "INSERT INTO round_robin_state (organization_id, scope_key) VALUES (?, ?) "
                        + "ON CONFLICT (organization_id, scope_key) DO NOTHING",
                actor.orgId(),
                scopeKey);
        List<UUID> lastRows = jdbc.query(
                "SELECT last_user_id FROM round_robin_state WHERE organization_id = ? AND scope_key = ? FOR UPDATE",
                (rs, rowNum) -> rs.getObject("last_user_id", UUID.class),
                actor.orgId(),
                scopeKey);
        UUID last = lastRows.isEmpty() ? null : lastRows.get(0);
        List<UUID> candidates;
        if ("MANAGER".equals(actor.role())) {
            if (actor.teamId() == null) {
                return null;
            }
            candidates = jdbc.query(
                    "SELECT u.id FROM user_account u WHERE u.organization_id = ? AND u.status = 'ACTIVE' "
                            + "AND u.team_id = ? ORDER BY u.id",
                    (rs, rowNum) -> rs.getObject("id", UUID.class),
                    actor.orgId(),
                    actor.teamId());
        } else {
            candidates = jdbc.query(
                    "SELECT u.id FROM user_account u WHERE u.organization_id = ? AND u.status = 'ACTIVE' "
                            + "ORDER BY u.id",
                    (rs, rowNum) -> rs.getObject("id", UUID.class),
                    actor.orgId());
        }
        if (candidates.isEmpty()) {
            return null;
        }
        UUID chosen = candidates.get(0);
        if (last != null) {
            String lastKey = last.toString();
            for (UUID candidate : candidates) {
                if (candidate.toString().compareTo(lastKey) > 0) {
                    chosen = candidate;
                    break;
                }
            }
        }
        jdbc.update(
                "UPDATE round_robin_state SET last_user_id = ?, updated_at = now() "
                        + "WHERE organization_id = ? AND scope_key = ?",
                chosen,
                actor.orgId(),
                scopeKey);
        return chosen;
    }

    private static void requireIfMatch(String ifMatch, int version) {
        if (ifMatch == null || ifMatch.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "If-Match is required.");
        }
        String trimmed = ifMatch.strip();
        if (!trimmed.matches("^\"[0-9]+\"$")) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_IF_MATCH", "If-Match must be a quoted version.");
        }
        int expected = Integer.parseInt(trimmed.substring(1, trimmed.length() - 1));
        if (expected != version) {
            throw new ApiException(
                    HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
    }

    private static String sortClause(String sort) {
        if (sort == null || sort.isBlank()) {
            return "l.created_at DESC";
        }
        String[] parts = sort.split(",", 2);
        String field = SORT_FIELDS.get(parts[0].trim());
        if (field == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Unknown sort field.");
        }
        String dir = "desc";
        if (parts.length == 2) {
            String d = parts[1].trim().toLowerCase(Locale.ROOT);
            if (d.equals("asc") || d.equals("desc")) {
                dir = d;
            } else {
                throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid sort direction.");
            }
        }
        return field + " " + dir;
    }

    private static String requiredString(Map<String, Object> body, String key, int min, int max) {
        Object v = body.get(key);
        if (!(v instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        String s = text.strip();
        if (s.length() < min || s.length() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " length is invalid.");
        }
        return s;
    }

    private static String optionalString(Map<String, Object> body, String key, int max) {
        if (!body.containsKey(key)) return null;
        Object v = body.get(key);
        if (v == null) return null;
        if (!(v instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a string.");
        }
        String s = text.strip();
        if (s.length() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is too long.");
        }
        return s.isEmpty() ? null : s;
    }

    private static UUID optionalUuid(Map<String, Object> body, String key) {
        if (!body.containsKey(key)) return null;
        Object v = body.get(key);
        if (v == null) return null;
        if (!(v instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
        }
        try {
            return UUID.fromString(text);
        } catch (IllegalArgumentException e) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a UUID.");
        }
    }

    private static UUID requiredUuid(Map<String, Object> body, String key) {
        UUID v = optionalUuid(body, key);
        if (v == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is required.");
        }
        return v;
    }

    private static BigDecimal optionalDecimal(Map<String, Object> body, String key, boolean allowZero) {
        if (!body.containsKey(key)) return null;
        Object v = body.get(key);
        if (v == null) return null;
        BigDecimal d;
        if (v instanceof Number n) {
            d = new BigDecimal(n.toString());
        } else if (v instanceof String s) {
            try {
                d = new BigDecimal(s);
            } catch (NumberFormatException e) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a number.");
            }
        } else {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a number.");
        }
        if (d.compareTo(BigDecimal.ZERO) < 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be >= 0.");
        }
        if (!allowZero && d.compareTo(BigDecimal.ZERO) <= 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be > 0.");
        }
        return d;
    }

    private static String optionalEnum(
            Map<String, Object> body, String key, List<String> allowed, String defaultValue) {
        if (!body.containsKey(key)) return defaultValue;
        Object v = body.get(key);
        if (v == null) return defaultValue;
        String s = v.toString().toUpperCase(Locale.ROOT);
        if (!allowed.contains(s)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is invalid.");
        }
        return s;
    }

    private static String optionalEnumNullable(Map<String, Object> body, String key, List<String> allowed) {
        if (!body.containsKey(key)) return null;
        Object v = body.get(key);
        if (v == null) return null;
        String s = v.toString().toUpperCase(Locale.ROOT);
        if (!allowed.contains(s)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is invalid.");
        }
        return s;
    }

    private static String optionalEmail(Map<String, Object> body, String key) {
        if (!body.containsKey(key)) return null;
        Object v = body.get(key);
        if (v == null) return null;
        if (!(v instanceof String text)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a string.");
        }
        String s = text.strip().toLowerCase(Locale.ROOT);
        if (s.length() < 3 || s.length() > 254 || !s.contains("@")) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " is invalid.");
        }
        return s;
    }

    private static boolean optionalBoolean(Map<String, Object> body, String key, boolean defaultValue) {
        if (!body.containsKey(key)) return defaultValue;
        Object v = body.get(key);
        if (v == null) return defaultValue;
        if (v instanceof Boolean b) return b;
        if (v instanceof String s) return Boolean.parseBoolean(s);
        throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a boolean.");
    }

    private static List<UUID> optionalUuidList(Map<String, Object> body, String key, int max) {
        if (!body.containsKey(key)) return List.of();
        Object v = body.get(key);
        if (v == null) return List.of();
        if (!(v instanceof List<?> list)) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be an array.");
        }
        if (list.size() > max) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " too many items.");
        }
        List<UUID> out = new ArrayList<>();
        for (Object o : list) {
            if (!(o instanceof String text)) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " items must be UUIDs.");
            }
            try {
                out.add(UUID.fromString(text));
            } catch (IllegalArgumentException e) {
                throw new ApiException(
                        HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " items must be UUIDs.");
            }
        }
        return List.copyOf(out);
    }

    private static String normalizePhone(String raw) {
        if (!raw.matches("^[0-9+\\s\\-().]+$")) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "phone is invalid.");
        }
        String digits = raw.replaceAll("[^0-9+]", "");
        if (digits.startsWith("+")) {
            if (!digits.matches("^\\+[1-9][0-9]{6,14}$")) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "phone is invalid.");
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
        throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "phone is invalid.");
    }

    private static String escapeLike(String value) {
        return value.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    private static String toPgArray(List<UUID> ids) {
        if (ids == null || ids.isEmpty()) return null;
        StringBuilder sb = new StringBuilder("{");
        for (int i = 0; i < ids.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(ids.get(i));
        }
        sb.append("}");
        return sb.toString();
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private ActorContext loadActor(UUID orgId, UUID userId) {
        List<ActorContext> rows = jdbc.query(
                "SELECT r.code AS role, u.team_id FROM user_account u "
                        + "JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id "
                        + "JOIN role r ON r.id = ur.role_id "
                        + "WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE' LIMIT 1",
                (rs, rowNum) ->
                        new ActorContext(orgId, userId, rs.getString("role"), rs.getObject("team_id", UUID.class)),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        return rows.get(0);
    }

    private static Instant toInstant(Timestamp ts) {
        return ts == null ? null : ts.toInstant();
    }
}
