package com.example.crm.lead;

import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class LeadService {

    private static final List<String> PRIORITIES = List.of("LOW", "MEDIUM", "HIGH", "URGENT");
    private static final List<String> CONSENT_STATUSES = List.of("UNKNOWN", "CONSENTED", "REFUSED", "WITHDRAWN");
    private static final List<String> PURPOSES = List.of("BUY", "RENT", "INVEST");
    private static final List<String> STAGE_CATEGORIES = List.of("OPEN", "WON", "LOST");
    private static final Map<String, String> SORT_FIELDS = Map.of(
            "createdAt", "l.created_at",
            "updatedAt", "l.updated_at",
            "nextFollowUpAt", "l.next_follow_up_at",
            "name", "l.name",
            "leadNumber", "l.lead_number",
            "priority", "l.priority",
            "stage", "s.name");

    private final JdbcTemplate jdbc;
    private final Map<String, LeadResponse> idempotencyCache = new ConcurrentHashMap<>();

    public LeadService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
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

    public record DuplicateMatch(UUID leadId, String leadNumber, String name) {}

    public record DuplicateCheckResponse(boolean duplicateExists, List<DuplicateMatch> matches) {}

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

        StringBuilder where = new StringBuilder(" WHERE l.organization_id = ?");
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
                                : new UserRef(rs.getObject("assigned_user_id", UUID.class), rs.getString("assigned_name")),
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
            String cacheKey = actor.orgId() + ":" + idempotencyKey;
            LeadResponse cached = idempotencyCache.get(cacheKey);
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
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "budgetMin must be <= budgetMax.");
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

        UUID finalAssigned = resolveAssignee(actor, assignedUserId);

        if (email != null) {
            Long dup = jdbc.queryForObject(
                    "SELECT count(*) FROM lead WHERE organization_id = ? AND lower(email) = lower(?)",
                    Long.class, actor.orgId(), email);
            if (dup != null && dup > 0) {
                throw new ApiException(HttpStatus.CONFLICT, "DUPLICATE_LEAD", "A lead with this email already exists.");
            }
        }

        UUID id = Uuids.v7();
        String number = "L-" + Math.floorMod(id.hashCode(), 100000);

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

        LeadResponse response = loadLead(actor.orgId(), id);
        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            idempotencyCache.put(actor.orgId() + ":" + idempotencyKey, response);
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
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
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
                if (raw.length() > 32) throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "alternatePhone too long.");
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
            if (loc != null && loc.length() > 300) throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "location too long.");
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
            if (p == null) throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "priority is invalid.");
            sets.add("priority = ?");
            args.add(p);
        }
        if (body.containsKey("notes")) {
            Object v = body.get("notes");
            String n = v == null ? null : (String) v;
            if (n != null && n.length() > 20000) throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "notes too long.");
            sets.add("notes = ?");
            args.add(n);
        }
        if (body.containsKey("requirementBhk")) {
            Object v = body.get("requirementBhk");
            String s = v == null ? null : ((String) v).strip();
            if (s != null && s.length() > 50) throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "requirementBhk too long.");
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
            if (s != null && s.length() > 100) throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "possessionTimeline too long.");
            sets.add("possession_timeline = ?");
            args.add(s);
        }
        if (body.containsKey("consentStatus")) {
            String c = optionalEnum(body, "consentStatus", CONSENT_STATUSES, null);
            if (c == null) throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "consentStatus is invalid.");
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
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "At least one field is required.");
        }

        sets.add("version = version + 1");
        sets.add("updated_at = now()");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(leadId);
        args.add(current.version());

        String sql = "UPDATE lead SET " + String.join(", ", sets)
                + " WHERE organization_id = ? AND id = ? AND version = ?";
        int updated = jdbc.update(sql, args.toArray());
        if (updated == 0) {
            throw new ApiException(HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }

        return loadLead(actor.orgId(), leadId);
    }

    /**     * Checks for duplicate leads by phone or email.     * Only returns matches where the lead's assigned user is in the caller's scope.     * ADMIN sees all; MANAGER sees team plus unassigned; AGENT sees only assigned.     */
    @Transactional(readOnly = true)
    public DuplicateCheckResponse duplicateCheck(UUID orgId, UUID userId, String phone, String email, UUID excludeLeadId) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        if ((phone == null || phone.isBlank()) && (email == null || email.isBlank())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "phone or email is required.");
        }
        String normPhone = (phone == null || phone.isBlank()) ? null : normalizePhone(phone.strip());
        String normEmail = (email == null || email.isBlank()) ? null : email.strip().toLowerCase(Locale.ROOT);

        StringBuilder where = new StringBuilder(" WHERE organization_id = ?");
        List<Object> args = new ArrayList<>();
        args.add(actor.orgId());
        List<String> conds = new ArrayList<>();
        if (normPhone != null) {
            conds.add("phone_e164 = ?");
            args.add(normPhone);
        }
        if (normEmail != null) {
            conds.add("lower(email) = ?");
            args.add(normEmail);
        }
        where.append(" AND (").append(String.join(" OR ", conds)).append(")");
        if (excludeLeadId != null) {
            where.append(" AND id <> ?");
            args.add(excludeLeadId);
        }

        List<Map<String, Object>> rows = jdbc.queryForList("SELECT id, lead_number, name, assigned_user_id FROM lead" + where, args.toArray());
        List<DuplicateMatch> matches = new ArrayList<>();
        for (Map<String, Object> r : rows) {
            UUID leadId = (UUID) r.get("id");
            UUID assigned = (UUID) r.get("assigned_user_id");
            if (assigneeInScope(actor, assigned)) {
                matches.add(new DuplicateMatch(leadId, (String) r.get("lead_number"), (String) r.get("name")));
            }
        }
        return new DuplicateCheckResponse(!matches.isEmpty(), matches);
    }

    @Transactional
    public LeadResponse archiveLead(UUID orgId, UUID userId, UUID leadId) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if (!"ADMIN".equals(actor.role()) && !actor.userId().equals(current.assignedUser() == null ? null : current.assignedUser().id())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin or assignee can archive.");
        }
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        sets.add("archived_at = now()");
        sets.add("version = version + 1");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(leadId);
        args.add(current.version());
        String sql = "UPDATE lead SET " + String.join(", ", sets)
                + " WHERE organization_id = ? AND id = ? AND version = ?";
        int updated = jdbc.update(sql, args.toArray());
        if (updated == 0) {
            throw new ApiException(HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        return loadLead(actor.orgId(), leadId);
    }

    @Transactional
    public LeadResponse restoreLead(UUID orgId, UUID userId, UUID leadId) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if (!"ADMIN".equals(actor.role()) && !actor.userId().equals(current.assignedUser() == null ? null : current.assignedUser().id())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin or assignee can restore.");
        }
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        sets.add("archived_at = null");
        sets.add("version = version + 1");
        sets.add("updated_by = ?");
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(leadId);
        args.add(current.version());
        String sql = "UPDATE lead SET " + String.join(", ", sets)
                + " WHERE organization_id = ? AND id = ? AND version = ?";
        int updated = jdbc.update(sql, args.toArray());
        if (updated == 0) {
            throw new ApiException(HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        return loadLead(actor.orgId(), leadId);
    }

    @Transactional
    public void deleteLead(UUID orgId, UUID userId, UUID leadId) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        if (!"ADMIN".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Only Admin can delete.");
        }
        jdbc.update(
                "DELETE FROM lead WHERE organization_id = ? AND id = ?",
                actor.orgId(), leadId);
    }

    @Transactional
    public LeadResponse assignLead(UUID orgId, UUID userId, UUID leadId, UUID targetUserId) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        LeadResponse current = loadLead(actor.orgId(), leadId);
        if (current == null || !inScope(actor, leadId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        Long cnt = jdbc.queryForObject(
                "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                Long.class, actor.orgId(), targetUserId);
        if (cnt == null || cnt == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "targetUserId is invalid.");
        }
        if ("MANAGER".equals(actor.role())) {
            Long teamCnt = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND (team_id = ? OR team_id IS NULL)",
                    Long.class, actor.orgId(), targetUserId, actor.teamId());
            if (teamCnt == null || teamCnt == 0) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "targetUserId is out of scope.");
            }
        }
        List<String> sets = new ArrayList<>();
        List<Object> args = new ArrayList<>();
        sets.add("assigned_user_id = ?");
        sets.add("version = version + 1");
        sets.add("updated_by = ?");
        args.add(targetUserId);
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(leadId);
        args.add(current.version());
        String sql = "UPDATE lead SET " + String.join(", ", sets)
                + " WHERE organization_id = ? AND id = ? AND version = ?";
        int updated = jdbc.update(sql, args.toArray());
        if (updated == 0) {
            throw new ApiException(HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
        }
        return loadLead(actor.orgId(), leadId);
    }

    private boolean inScope(ActorContext actor, UUID leadId) {
        List<UUID> assigned = jdbc.query(
                "SELECT assigned_user_id FROM lead WHERE organization_id = ? AND id = ?",
                (rs, rowNum) -> rs.getObject("assigned_user_id", UUID.class),
                actor.orgId(), leadId);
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
                    Long.class, actor.orgId(), assignedUserId, actor.teamId());
            return cnt != null && cnt > 0;
        }
        return false;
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
                        + "WHERE l.organization_id = ? AND l.id = ?",
                (rs, rowNum) -> mapLead(rs, orgId),
                orgId, leadId);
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
                    orgId, stageId);
            stage = st.isEmpty() ? new StageRef(stageId, "New", "OPEN") : st.get(0);
        }

        UUID sourceId = rs.getObject("source_id", UUID.class);
        SourceRef source = sourceId == null ? null : new SourceRef(sourceId, rs.getString("source_name"));

        UUID assignedId = rs.getObject("assigned_user_id", UUID.class);
        UserRef assigned = assignedId == null ? null : new UserRef(assignedId, rs.getString("assigned_name"));

        UUID[] propIds = (UUID[]) (rs.getArray("interested_property_ids") == null ? null : rs.getArray("interested_property_ids").getArray());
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
                List.of(),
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
                id, orgId, "New", "OPEN", null, null);
        return id;
    }

    private void validateSourceId(UUID orgId, UUID sourceId) {
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM lead_source WHERE organization_id = ? AND id = ? AND active = true",
                Long.class, orgId, sourceId);
        if (count == null || count == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "sourceId is invalid.");
        }
    }

    private void validateStage(UUID orgId, UUID stageId, boolean createOnly) {
        List<String> rows = jdbc.query(
                "SELECT category FROM pipeline_stage WHERE organization_id = ? AND id = ? AND active = true",
                (rs, rowNum) -> rs.getString("category"),
                orgId, stageId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "stageId is invalid.");
        }
        if (createOnly && !"OPEN".equals(rows.get(0))) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "WON/LOST stages are not allowed on create.");
        }
    }

    private UUID resolveAssignee(ActorContext actor, UUID requested) {
        if ("AGENT".equals(actor.role())) {
            return actor.userId();
        }
        if (requested == null) {
            return null;
        }
        Long cnt = jdbc.queryForObject(
                "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                Long.class, actor.orgId(), requested);
        if (cnt == null || cnt == 0) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assignedUserId is invalid.");
        }
        if ("MANAGER".equals(actor.role())) {
            Long teamCnt = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND (team_id = ? OR team_id IS NULL)",
                    Long.class, actor.orgId(), requested, actor.teamId());
            if (teamCnt == null || teamCnt == 0) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "assignedUserId is out of scope.");
            }
        }
        return requested;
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
            throw new ApiException(HttpStatus.PRECONDITION_FAILED, "RECORD_CHANGED", "The record changed. Reload and try again.");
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
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " must be a number.");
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

    private static String optionalEnum(Map<String, Object> body, String key, List<String> allowed, String defaultValue) {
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
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " items must be UUIDs.");
            }
            try {
                out.add(UUID.fromString(text));
            } catch (IllegalArgumentException e) {
                throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", key + " items must be UUIDs.");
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
                (rs, rowNum) -> new ActorContext(orgId, userId, rs.getString("role"), rs.getObject("team_id", UUID.class)),
                orgId, userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        return rows.get(0);
    }

    private static Instant toInstant(Timestamp ts) {
        return ts == null ? null : ts.toInstant();
    }
}
