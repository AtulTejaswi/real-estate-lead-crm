package com.example.crm.notification;

import com.example.crm.shared.id.Uuids;
import com.example.crm.shared.web.ApiException;
import java.sql.Timestamp;
import java.time.DateTimeException;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * In-app notifications and reminders (TASK-05). Reminders are generated from open follow-ups and
 * scheduled visits when the user reads notifications, so no external provider is needed. Text never
 * includes phone numbers: only the lead name and task type are used, and any phone-like sequence is
 * masked before insert.
 */
@Service
public class NotificationService {

    private static final String PHONE_PATTERN = "\\+?\\d[\\d\\s\\-().]{6,}\\d";
    private static final String MASK = "[number hidden]";

    private final JdbcTemplate jdbc;

    public NotificationService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public record UserRef(UUID id, String name) {}

    public record PageMeta(int page, int size, long totalElements, int totalPages) {}

    public record NotificationView(
            UUID id,
            String type,
            String title,
            String body,
            String entityType,
            UUID entityId,
            Instant readAt,
            Instant createdAt) {}

    public record NotificationPage(List<NotificationView> items, PageMeta page) {}

    @Transactional
    public NotificationPage list(UUID orgId, UUID userId, int page, int size, boolean unreadOnly) {
        setTenant(orgId);
        requireActiveUser(orgId, userId);
        if (page < 0 || size < 1 || size > 100) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "Invalid page or size.");
        }
        generateReminders(orgId, userId, Instant.now());

        String where = " WHERE organization_id = ? AND user_id = ?" + (unreadOnly ? " AND read_at IS NULL" : "");
        Long total = jdbc.queryForObject("SELECT count(*) FROM notification" + where, Long.class, orgId, userId);
        long totalElements = total == null ? 0 : total;
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.add(userId);
        args.add(size);
        args.add(page * size);
        List<NotificationView> items = jdbc.query(
                "SELECT id, type, title, body, entity_type, entity_id, read_at, created_at FROM notification"
                        + where
                        + " ORDER BY created_at DESC, id DESC LIMIT ? OFFSET ?",
                (rs, rowNum) -> new NotificationView(
                        rs.getObject("id", UUID.class),
                        rs.getString("type"),
                        rs.getString("title"),
                        rs.getString("body"),
                        rs.getString("entity_type"),
                        rs.getObject("entity_id", UUID.class),
                        toInstant(rs.getTimestamp("read_at")),
                        rs.getTimestamp("created_at").toInstant()),
                args.toArray());
        int totalPages = totalElements == 0 ? 0 : (int) ((totalElements + size - 1) / size);
        return new NotificationPage(items, new PageMeta(page, size, totalElements, totalPages));
    }

    @Transactional
    public void markRead(UUID orgId, UUID userId, UUID notificationId) {
        setTenant(orgId);
        requireActiveUser(orgId, userId);
        int updated = jdbc.update(
                "UPDATE notification SET read_at = COALESCE(read_at, now()) "
                        + "WHERE organization_id = ? AND user_id = ? AND id = ?",
                orgId,
                userId,
                notificationId);
        if (updated == 0) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Notification not found.");
        }
    }

    /** Creates reminder rows for the user's due/overdue tasks and upcoming visits. Idempotent per day. */
    public void generateReminders(UUID orgId, UUID userId, Instant now) {
        ZoneId zone = orgZone(orgId);
        LocalDate today = ZonedDateTime.ofInstant(now, zone).toLocalDate();
        Instant startOfToday = today.atStartOfDay(zone).toInstant();
        Instant startOfTomorrow = today.plusDays(1).atStartOfDay(zone).toInstant();
        String dayKey = today.toString();

        List<Map<String, Object>> tasks = jdbc.queryForList(
                "SELECT t.id, t.type, t.due_at, l.name AS lead_name FROM follow_up_task t "
                        + "JOIN lead l ON l.organization_id = t.organization_id AND l.id = t.lead_id "
                        + "WHERE t.organization_id = ? AND t.assignee_id = ? AND t.status = 'OPEN' "
                        + "AND t.due_at < ? AND l.archived_at IS NULL",
                orgId,
                userId,
                Timestamp.from(startOfTomorrow));
        for (var row : tasks) {
            UUID taskId = (UUID) row.get("id");
            Instant dueAt = ((Timestamp) row.get("due_at")).toInstant();
            String type = dueAt.isBefore(startOfToday) ? "FOLLOW_UP_OVERDUE" : "FOLLOW_UP_DUE";
            String title = "FOLLOW_UP_OVERDUE".equals(type) ? "Follow-up overdue" : "Follow-up due today";
            String body = mask(
                    "FOLLOW_UP_OVERDUE".equals(type)
                            ? "Follow-up overdue for " + row.get("lead_name") + " (" + row.get("type") + ")"
                            : "Follow-up due today for " + row.get("lead_name") + " (" + row.get("type") + ")");
            insertReminder(
                    orgId, userId, type, mask(title), body, "FOLLOW_UP", taskId, type + ":" + taskId + ":" + dayKey);
        }

        List<Map<String, Object>> visits = jdbc.queryForList(
                "SELECT v.id, v.scheduled_at, l.name AS lead_name FROM site_visit v "
                        + "JOIN lead l ON l.organization_id = v.organization_id AND l.id = v.lead_id "
                        + "WHERE v.organization_id = ? AND v.agent_id = ? "
                        + "AND v.status IN ('SCHEDULED','RESCHEDULED') "
                        + "AND v.scheduled_at >= ? AND v.scheduled_at <= ?",
                orgId,
                userId,
                Timestamp.from(now),
                Timestamp.from(now.plus(Duration.ofHours(24))));
        for (var row : visits) {
            UUID visitId = (UUID) row.get("id");
            String body = mask("Site visit with " + row.get("lead_name") + " is coming up");
            insertReminder(
                    orgId,
                    userId,
                    "VISIT_REMINDER",
                    "Site visit soon",
                    body,
                    "SITE_VISIT",
                    visitId,
                    "VISIT_REMINDER:" + visitId + ":" + dayKey);
        }
    }

    static String mask(String text) {
        if (text == null) return "";
        String masked = text.replaceAll(PHONE_PATTERN, MASK);
        return masked.length() > 500 ? masked.substring(0, 500) : masked;
    }

    private void insertReminder(
            UUID orgId,
            UUID userId,
            String type,
            String title,
            String body,
            String entityType,
            UUID entityId,
            String dedupeKey) {
        jdbc.update(
                "INSERT INTO notification (id, organization_id, user_id, type, title, body, entity_type, "
                        + "entity_id, dedupe_key) VALUES (?,?,?,?,?,?,?,?,?) "
                        + "ON CONFLICT (organization_id, user_id, dedupe_key) WHERE dedupe_key IS NOT NULL "
                        + "DO NOTHING",
                Uuids.v7(),
                orgId,
                userId,
                type,
                title.length() > 200 ? title.substring(0, 200) : title,
                body.length() > 500 ? body.substring(0, 500) : body,
                entityType,
                entityId,
                dedupeKey);
    }

    private void requireActiveUser(UUID orgId, UUID userId) {
        Long count = jdbc.queryForObject(
                "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND status = 'ACTIVE'",
                Long.class,
                orgId,
                userId);
        if (count == null || count == 0) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
    }

    private ZoneId orgZone(UUID orgId) {
        List<String> rows = jdbc.query(
                "SELECT timezone FROM organization WHERE id = ?", (rs, rowNum) -> rs.getString("timezone"), orgId);
        String tz = rows.isEmpty() || rows.get(0) == null ? "Asia/Kolkata" : rows.get(0);
        try {
            return ZoneId.of(tz);
        } catch (DateTimeException e) {
            return ZoneId.of("Asia/Kolkata");
        }
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private static Instant toInstant(Timestamp ts) {
        return ts == null ? null : ts.toInstant();
    }
}
