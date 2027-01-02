package com.example.crm.lead;

import com.example.crm.shared.web.ApiException;
import java.sql.Timestamp;
import java.time.DateTimeException;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Lead journey: a read-only presentation model built from the lead's real follow-ups and site
 * visits. Statuses are computed here, in the organisation timezone, so web and mobile always agree.
 * It never invents events and never claims a reminder was sent.
 */
@Service
public class LeadJourneyService {

    /** Notification time before a scheduled action; shown as "Reminder time", never as a delivery. */
    private static final Duration REMINDER_LEAD = Duration.ofMinutes(15);

    private static final String STATUS_DONE = "DONE";
    private static final String STATUS_CURRENT = "CURRENT";
    private static final String STATUS_UPCOMING = "UPCOMING";
    private static final String STATUS_OVERDUE = "OVERDUE";
    private static final String STATUS_RESCHEDULED = "RESCHEDULED";
    private static final String STATUS_MISSED = "MISSED";
    private static final String STATUS_CANCELLED = "CANCELLED";

    private final JdbcTemplate jdbc;

    public LeadJourneyService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public record ActorRef(UUID id, String name) {}

    public record StageInfo(UUID id, String name, String category) {}

    public record Step(String key, String label, String status, Instant at, ActorRef actor, String detail) {}

    public record NextAction(
            String kind,
            UUID id,
            String title,
            Instant scheduledAt,
            String status,
            Integer overdueByDays,
            ActorRef assignee) {}

    public record Tracker(String kind, UUID id, String title, String status, List<Step> steps) {}

    public record HistoryItem(
            UUID id,
            String kind,
            String event,
            String title,
            Instant at,
            Instant previousAt,
            ActorRef actor,
            String detail) {}

    public record Journey(
            UUID leadId,
            String leadName,
            String leadNumber,
            StageInfo stage,
            String timezone,
            Instant generatedAt,
            NextAction nextAction,
            Tracker tracker,
            List<NextAction> upcoming,
            List<HistoryItem> history) {}

    private record ActorContext(UUID orgId, UUID userId, String role, UUID teamId) {}

    private static final class TaskRow {
        UUID id;
        String type;
        Instant dueAt;
        String status;
        String outcome;
        Instant completedAt;
        UUID completedBy;
        String cancelledReason;
        Instant createdAt;
        UUID createdBy;
        Instant updatedAt;
        UUID updatedBy;
        UUID assigneeId;
        String assigneeName;
    }

    private static final class VisitRow {
        UUID id;
        Instant scheduledAt;
        String status;
        String feedback;
        Instant outcomeAt;
        String location;
        String propertyName;
        Instant createdAt;
        UUID createdBy;
        Instant updatedAt;
        UUID updatedBy;
        UUID agentId;
        String agentName;
    }

    private static final class RescheduleRow {
        UUID id;
        String type;
        Instant occurredAt;
        UUID actorId;
        String fromAt;
        String toAt;
        String reason;
    }

    @Transactional(readOnly = true)
    public Journey journey(UUID orgId, UUID userId, UUID leadId) {
        setTenant(orgId);
        ActorContext actor = loadActor(orgId, userId);
        List<Map<String, Object>> leadRows = jdbc.queryForList(
                "SELECT l.id, l.lead_number, l.name, l.stage_id, l.assigned_user_id,"
                        + " s.name AS stage_name, s.category AS stage_category"
                        + " FROM lead l"
                        + " LEFT JOIN pipeline_stage s ON s.organization_id = l.organization_id AND s.id = l.stage_id"
                        + " WHERE l.organization_id = ? AND l.id = ?",
                orgId,
                leadId);
        if (leadRows.isEmpty() || !assigneeInScope(actor, (UUID) leadRows.get(0).get("assigned_user_id"))) {
            throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "Lead not found.");
        }
        Map<String, Object> lead = leadRows.get(0);
        String timezone = orgTimezone(orgId);
        ZoneId zone = toZone(timezone);
        Instant now = Instant.now();

        Map<UUID, String> names = new HashMap<>();
        for (Map<String, Object> row :
                jdbc.queryForList("SELECT id, name FROM user_account WHERE organization_id = ?", orgId)) {
            names.put((UUID) row.get("id"), (String) row.get("name"));
        }

        List<TaskRow> tasks = loadTasks(orgId, leadId);
        List<VisitRow> visits = loadVisits(orgId, leadId);
        List<RescheduleRow> reschedules = loadReschedules(orgId, leadId);

        List<NextAction> open = new ArrayList<>();
        NextAction nextFromTask = null;
        NextAction nextFromVisit = null;
        TaskRow openTask = null;
        VisitRow openVisit = null;
        for (TaskRow t : tasks) {
            if (!"OPEN".equals(t.status)) {
                continue;
            }
            NextAction action = taskAction(t, now, zone);
            open.add(action);
            if (nextFromTask == null || action.scheduledAt().isBefore(nextFromTask.scheduledAt())) {
                nextFromTask = action;
                openTask = t;
            }
        }
        for (VisitRow v : visits) {
            if (!"SCHEDULED".equals(v.status) && !STATUS_RESCHEDULED.equals(v.status)) {
                continue;
            }
            NextAction action = visitAction(v, now, zone);
            open.add(action);
            if (nextFromVisit == null || action.scheduledAt().isBefore(nextFromVisit.scheduledAt())) {
                nextFromVisit = action;
                openVisit = v;
            }
        }
        open.sort(Comparator.comparing(NextAction::scheduledAt));
        NextAction nextAction = open.isEmpty() ? null : open.get(0);

        Tracker tracker;
        if (nextAction != null) {
            NextAction focus = nextAction;
            NextAction later = open.size() > 1 ? open.get(1) : null;
            tracker = "FOLLOW_UP".equals(focus.kind())
                    ? taskTracker(openTask, names, now, focus.status())
                    : visitTracker(openVisit, names, now, focus.status(), later);
        } else {
            TaskRow lastTask = latestClosedTask(tasks);
            VisitRow lastVisit = latestClosedVisit(visits);
            if (lastTask == null && lastVisit == null) {
                tracker = null;
            } else if (lastVisit != null
                    && (lastTask == null || closedTime(lastVisit).isAfter(closedTime(lastTask)))) {
                tracker = visitTracker(lastVisit, names, now, visitClosedState(lastVisit), null);
            } else {
                tracker = taskTracker(lastTask, names, now, taskClosedState(lastTask));
            }
        }

        List<HistoryItem> history = new ArrayList<>();
        for (TaskRow t : tasks) {
            history.add(new HistoryItem(
                    t.id,
                    "FOLLOW_UP",
                    "SCHEDULED",
                    "Follow-up scheduled: " + typeLabel(t.type),
                    t.createdAt,
                    null,
                    actorRef(t.createdBy, names),
                    t.assigneeName == null ? null : "Assigned to " + t.assigneeName));
            if ("COMPLETED".equals(t.status)) {
                history.add(new HistoryItem(
                        t.id,
                        "FOLLOW_UP",
                        "COMPLETED",
                        "Follow-up completed: " + typeLabel(t.type),
                        t.completedAt,
                        null,
                        actorRef(t.completedBy, names),
                        t.outcome));
            } else if (STATUS_CANCELLED.equals(t.status)) {
                history.add(new HistoryItem(
                        t.id,
                        "FOLLOW_UP",
                        "CANCELLED",
                        "Follow-up cancelled: " + typeLabel(t.type),
                        t.updatedAt,
                        null,
                        actorRef(t.updatedBy, names),
                        t.cancelledReason));
            }
        }
        for (VisitRow v : visits) {
            String title = v.propertyName == null ? "Site visit" : "Site visit: " + v.propertyName;
            history.add(new HistoryItem(
                    v.id,
                    "SITE_VISIT",
                    "SCHEDULED",
                    title,
                    v.createdAt,
                    null,
                    actorRef(v.createdBy, names),
                    v.location));
            if ("COMPLETED".equals(v.status)) {
                history.add(new HistoryItem(
                        v.id,
                        "SITE_VISIT",
                        "COMPLETED",
                        title + " completed",
                        v.outcomeAt,
                        null,
                        actorRef(v.updatedBy, names),
                        v.feedback));
            } else if ("NO_SHOW".equals(v.status)) {
                history.add(new HistoryItem(
                        v.id,
                        "SITE_VISIT",
                        "MISSED",
                        title + " - lead did not attend",
                        v.outcomeAt,
                        null,
                        actorRef(v.updatedBy, names),
                        v.feedback));
            } else if (STATUS_CANCELLED.equals(v.status)) {
                history.add(new HistoryItem(
                        v.id,
                        "SITE_VISIT",
                        "CANCELLED",
                        title + " cancelled",
                        v.outcomeAt,
                        null,
                        actorRef(v.updatedBy, names),
                        v.feedback));
            } else if (STATUS_RESCHEDULED.equals(v.status)) {
                history.add(new HistoryItem(
                        v.id,
                        "SITE_VISIT",
                        "RESCHEDULED",
                        title + " rescheduled",
                        v.scheduledAt,
                        null,
                        actorRef(v.updatedBy, names),
                        "Moved to a new time"));
            }
        }
        for (RescheduleRow r : reschedules) {
            Instant previous = parseInstant(r.fromAt);
            Instant moved = parseInstant(r.toAt);
            boolean visit = "VISIT_OUTCOME".equals(r.type);
            history.add(new HistoryItem(
                    r.id,
                    visit ? "SITE_VISIT" : "FOLLOW_UP",
                    "RESCHEDULED",
                    visit ? "Site visit rescheduled" : "Follow-up rescheduled",
                    visit && moved != null ? moved : r.occurredAt,
                    previous,
                    actorRef(r.actorId, names),
                    r.reason));
        }
        history.sort(Comparator.comparing(HistoryItem::at, Comparator.nullsLast(Comparator.reverseOrder())));
        if (history.size() > 12) {
            history = new ArrayList<>(history.subList(0, 12));
        }

        List<NextAction> upcoming = open.size() > 10 ? new ArrayList<>(open.subList(0, 10)) : open;

        StageInfo stage = new StageInfo(
                (UUID) lead.get("stage_id"), (String) lead.get("stage_name"), (String) lead.get("stage_category"));
        return new Journey(
                leadId,
                (String) lead.get("name"),
                (String) lead.get("lead_number"),
                stage,
                timezone,
                now,
                nextAction,
                tracker,
                upcoming,
                history);
    }

    private TaskRow latestClosedTask(List<TaskRow> tasks) {
        TaskRow best = null;
        for (TaskRow t : tasks) {
            if ("OPEN".equals(t.status)) {
                continue;
            }
            if (best == null || closedTime(t).isAfter(closedTime(best))) {
                best = t;
            }
        }
        return best;
    }

    private VisitRow latestClosedVisit(List<VisitRow> visits) {
        VisitRow best = null;
        for (VisitRow v : visits) {
            if ("SCHEDULED".equals(v.status) || STATUS_RESCHEDULED.equals(v.status)) {
                continue;
            }
            if (best == null || closedTime(v).isAfter(closedTime(best))) {
                best = v;
            }
        }
        return best;
    }

    private Instant closedTime(TaskRow t) {
        return t.completedAt != null ? t.completedAt : t.updatedAt;
    }

    private Instant closedTime(VisitRow v) {
        return v.outcomeAt != null ? v.outcomeAt : v.updatedAt;
    }

    private String taskClosedState(TaskRow t) {
        return "COMPLETED".equals(t.status) ? STATUS_DONE : STATUS_MISSED;
    }

    private String visitClosedState(VisitRow v) {
        if ("COMPLETED".equals(v.status)) {
            return STATUS_DONE;
        }
        if ("NO_SHOW".equals(v.status)) {
            return STATUS_MISSED;
        }
        return STATUS_CANCELLED;
    }

    private NextAction taskAction(TaskRow t, Instant now, ZoneId zone) {
        DueState due = dueState(t.dueAt, now, zone);
        return new NextAction(
                "FOLLOW_UP",
                t.id,
                "Follow-up: " + typeLabel(t.type),
                t.dueAt,
                due.status(),
                due.overdueDays(),
                actorRef(t.assigneeId, t.assigneeName));
    }

    private NextAction visitAction(VisitRow v, Instant now, ZoneId zone) {
        DueState due = dueState(v.scheduledAt, now, zone);
        String title = v.propertyName == null ? "Site visit" : "Site visit: " + v.propertyName;
        return new NextAction(
                "SITE_VISIT",
                v.id,
                title,
                v.scheduledAt,
                due.status(),
                due.overdueDays(),
                actorRef(v.agentId, v.agentName));
    }

    private ActorRef actorRef(UUID id, Map<UUID, String> names) {
        if (id == null) {
            return null;
        }
        String name = names.get(id);
        return new ActorRef(id, name == null ? "Team member" : name);
    }

    private ActorRef actorRef(UUID id, String name) {
        if (id == null) {
            return null;
        }
        return new ActorRef(id, name == null ? "Team member" : name);
    }

    private Tracker taskTracker(TaskRow t, Map<UUID, String> names, Instant now, String state) {
        List<Step> steps = new ArrayList<>();
        steps.add(new Step(
                "SCHEDULED",
                "Scheduled",
                STATUS_DONE,
                t.createdAt,
                actorRef(t.createdBy, names),
                t.assigneeName == null ? null : "Assigned to " + t.assigneeName));
        Instant reminderAt = t.dueAt.minus(REMINDER_LEAD);
        boolean reminderPassed = !now.isBefore(reminderAt);
        steps.add(new Step(
                "REMINDER",
                "Reminder time",
                reminderPassed ? STATUS_DONE : STATUS_UPCOMING,
                reminderAt,
                null,
                "15 minutes before the due time"));
        String dueStepState;
        if ("COMPLETED".equals(t.status)) {
            dueStepState = STATUS_DONE;
        } else if (STATUS_CANCELLED.equals(t.status)) {
            dueStepState = STATUS_MISSED;
        } else {
            dueStepState = state;
        }
        steps.add(new Step("DUE", "Due", dueStepState, t.dueAt, null, null));
        if ("COMPLETED".equals(t.status)) {
            steps.add(new Step(
                    "OUTCOME", "Outcome", STATUS_DONE, t.completedAt, actorRef(t.completedBy, names), t.outcome));
        } else if (STATUS_CANCELLED.equals(t.status)) {
            steps.add(new Step(
                    "OUTCOME", "Outcome", STATUS_MISSED, t.updatedAt, actorRef(t.updatedBy, names), t.cancelledReason));
        } else {
            steps.add(new Step("OUTCOME", "Outcome", STATUS_UPCOMING, null, null, null));
        }
        return new Tracker("FOLLOW_UP", t.id, "Follow-up: " + typeLabel(t.type), state, steps);
    }

    private Tracker visitTracker(VisitRow v, Map<UUID, String> names, Instant now, String state, NextAction nextAfter) {
        List<Step> steps = new ArrayList<>();
        String title = v.propertyName == null ? "Site visit" : "Site visit: " + v.propertyName;
        steps.add(
                new Step("SCHEDULED", "Scheduled", STATUS_DONE, v.createdAt, actorRef(v.createdBy, names), v.location));
        Instant reminderAt = v.scheduledAt.minus(REMINDER_LEAD);
        boolean reminderPassed = !now.isBefore(reminderAt);
        steps.add(new Step(
                "REMINDER",
                "Reminder time",
                reminderPassed ? STATUS_DONE : STATUS_UPCOMING,
                reminderAt,
                null,
                "15 minutes before the visit"));
        String visitStepState;
        if ("COMPLETED".equals(v.status)) {
            visitStepState = STATUS_DONE;
        } else if ("NO_SHOW".equals(v.status)) {
            visitStepState = STATUS_MISSED;
        } else if (STATUS_CANCELLED.equals(v.status)) {
            visitStepState = STATUS_CANCELLED;
        } else {
            visitStepState = state;
        }
        steps.add(new Step("VISIT", "Visit", visitStepState, v.scheduledAt, null, v.location));
        if ("COMPLETED".equals(v.status) || "NO_SHOW".equals(v.status) || STATUS_CANCELLED.equals(v.status)) {
            String outcomeLabel = "COMPLETED".equals(v.status)
                    ? "Completed"
                    : "NO_SHOW".equals(v.status) ? "Lead did not attend" : "Cancelled";
            steps.add(new Step(
                    "OUTCOME_RECORDED",
                    "Outcome recorded",
                    visitClosedState(v),
                    v.outcomeAt,
                    actorRef(v.updatedBy, names),
                    v.feedback == null || v.feedback.isBlank() ? outcomeLabel : outcomeLabel + ": " + v.feedback));
        } else if (STATUS_RESCHEDULED.equals(v.status)) {
            steps.add(new Step(
                    "OUTCOME_RECORDED",
                    "Outcome recorded",
                    STATUS_RESCHEDULED,
                    v.outcomeAt,
                    actorRef(v.updatedBy, names),
                    "Visit rescheduled"));
        } else {
            steps.add(new Step("OUTCOME_RECORDED", "Outcome recorded", STATUS_UPCOMING, null, null, null));
        }
        if (nextAfter != null) {
            steps.add(new Step(
                    "NEXT_ACTION",
                    "Next action",
                    nextAfter.status(),
                    nextAfter.scheduledAt(),
                    nextAfter.assignee(),
                    nextAfter.title()));
        } else {
            steps.add(new Step(
                    "NEXT_ACTION", "Next action", STATUS_UPCOMING, null, null, "No next action scheduled yet"));
        }
        return new Tracker("SITE_VISIT", v.id, title, state, steps);
    }

    record DueState(String status, Integer overdueDays) {}

    static DueState dueState(Instant at, Instant now, ZoneId zone) {
        LocalDate dueDate = at.atZone(zone).toLocalDate();
        LocalDate today = now.atZone(zone).toLocalDate();
        if (dueDate.isBefore(today)) {
            int days = (int) ChronoUnit.DAYS.between(dueDate, today);
            return new DueState(STATUS_OVERDUE, days);
        }
        return new DueState(dueDate.isEqual(today) ? STATUS_CURRENT : STATUS_UPCOMING, null);
    }

    private List<TaskRow> loadTasks(UUID orgId, UUID leadId) {
        return jdbc.query(
                "SELECT t.id, t.type, t.due_at, t.status, t.outcome, t.completed_at, t.completed_by,"
                        + " t.cancelled_reason, t.created_at, t.created_by, t.updated_at, t.updated_by,"
                        + " t.assignee_id, a.name AS assignee_name"
                        + " FROM follow_up_task t"
                        + " LEFT JOIN user_account a ON a.organization_id = t.organization_id AND a.id = t.assignee_id"
                        + " WHERE t.organization_id = ? AND t.lead_id = ?"
                        + " ORDER BY t.due_at DESC LIMIT 50",
                (rs, rowNum) -> {
                    TaskRow t = new TaskRow();
                    t.id = rs.getObject("id", UUID.class);
                    t.type = rs.getString("type");
                    t.dueAt = toInstant(rs.getTimestamp("due_at"));
                    t.status = rs.getString("status");
                    t.outcome = rs.getString("outcome");
                    t.completedAt = toInstant(rs.getTimestamp("completed_at"));
                    t.completedBy = rs.getObject("completed_by", UUID.class);
                    t.cancelledReason = rs.getString("cancelled_reason");
                    t.createdAt = toInstant(rs.getTimestamp("created_at"));
                    t.createdBy = rs.getObject("created_by", UUID.class);
                    t.updatedAt = toInstant(rs.getTimestamp("updated_at"));
                    t.updatedBy = rs.getObject("updated_by", UUID.class);
                    t.assigneeId = rs.getObject("assignee_id", UUID.class);
                    t.assigneeName = rs.getString("assignee_name");
                    return t;
                },
                orgId,
                leadId);
    }

    private List<VisitRow> loadVisits(UUID orgId, UUID leadId) {
        return jdbc.query(
                "SELECT v.id, v.scheduled_at, v.status, v.feedback, v.outcome_at, v.location,"
                        + " v.created_at, v.created_by, v.updated_at, v.updated_by, v.agent_id,"
                        + " a.name AS agent_name, p.name AS property_name"
                        + " FROM site_visit v"
                        + " LEFT JOIN user_account a ON a.organization_id = v.organization_id AND a.id = v.agent_id"
                        + " LEFT JOIN property p ON p.organization_id = v.organization_id AND p.id = v.property_id"
                        + " WHERE v.organization_id = ? AND v.lead_id = ?"
                        + " ORDER BY v.scheduled_at DESC LIMIT 50",
                (rs, rowNum) -> {
                    VisitRow v = new VisitRow();
                    v.id = rs.getObject("id", UUID.class);
                    v.scheduledAt = toInstant(rs.getTimestamp("scheduled_at"));
                    v.status = rs.getString("status");
                    v.feedback = rs.getString("feedback");
                    v.outcomeAt = toInstant(rs.getTimestamp("outcome_at"));
                    v.location = rs.getString("location");
                    v.propertyName = rs.getString("property_name");
                    v.createdAt = toInstant(rs.getTimestamp("created_at"));
                    v.createdBy = rs.getObject("created_by", UUID.class);
                    v.updatedAt = toInstant(rs.getTimestamp("updated_at"));
                    v.updatedBy = rs.getObject("updated_by", UUID.class);
                    v.agentId = rs.getObject("agent_id", UUID.class);
                    v.agentName = rs.getString("agent_name");
                    return v;
                },
                orgId,
                leadId);
    }

    private List<RescheduleRow> loadReschedules(UUID orgId, UUID leadId) {
        return jdbc.query(
                "SELECT id, type, occurred_at, actor_user_id,"
                        + " details->>'fromDueAt' AS from_due_at, details->>'toDueAt' AS to_due_at,"
                        + " details->>'scheduledAt' AS scheduled_at, details->>'rescheduledAt' AS rescheduled_at,"
                        + " details->>'reason' AS reason"
                        + " FROM lead_activity"
                        + " WHERE organization_id = ? AND lead_id = ?"
                        + " AND type IN ('FOLLOW_UP_RESCHEDULED', 'VISIT_OUTCOME')"
                        + " AND (type = 'FOLLOW_UP_RESCHEDULED' OR details->>'outcome' = 'RESCHEDULED')"
                        + " ORDER BY occurred_at DESC LIMIT 20",
                (rs, rowNum) -> {
                    RescheduleRow r = new RescheduleRow();
                    r.id = rs.getObject("id", UUID.class);
                    r.type = rs.getString("type");
                    r.occurredAt = toInstant(rs.getTimestamp("occurred_at"));
                    r.actorId = rs.getObject("actor_user_id", UUID.class);
                    r.fromAt = rs.getString("from_due_at") != null
                            ? rs.getString("from_due_at")
                            : rs.getString("scheduled_at");
                    r.toAt = rs.getString("to_due_at") != null
                            ? rs.getString("to_due_at")
                            : rs.getString("rescheduled_at");
                    r.reason = rs.getString("reason");
                    return r;
                },
                orgId,
                leadId);
    }

    private String orgTimezone(UUID orgId) {
        List<String> rows = jdbc.query(
                "SELECT timezone FROM organization WHERE id = ?", (rs, rowNum) -> rs.getString("timezone"), orgId);
        return rows.isEmpty() || rows.get(0) == null || rows.get(0).isBlank() ? "Asia/Kolkata" : rows.get(0);
    }

    private static ZoneId toZone(String timezone) {
        try {
            return ZoneId.of(timezone);
        } catch (DateTimeException e) {
            return ZoneId.of("Asia/Kolkata");
        }
    }

    private ActorContext loadActor(UUID orgId, UUID userId) {
        List<ActorContext> rows = jdbc.query(
                "SELECT r.code AS role, u.team_id FROM user_account u"
                        + " JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id"
                        + " JOIN role r ON r.id = ur.role_id"
                        + " WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE' LIMIT 1",
                (rs, rowNum) ->
                        new ActorContext(orgId, userId, rs.getString("role"), rs.getObject("team_id", UUID.class)),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        return rows.get(0);
    }

    private boolean assigneeInScope(ActorContext actor, UUID assignedUserId) {
        if ("ADMIN".equals(actor.role())) {
            return true;
        }
        if ("AGENT".equals(actor.role())) {
            return actor.userId().equals(assignedUserId);
        }
        if ("MANAGER".equals(actor.role())) {
            if (assignedUserId == null) {
                return true;
            }
            if (actor.teamId() == null) {
                return false;
            }
            Long count = jdbc.queryForObject(
                    "SELECT count(*) FROM user_account WHERE organization_id = ? AND id = ? AND team_id = ?",
                    Long.class,
                    actor.orgId(),
                    assignedUserId,
                    actor.teamId());
            return count != null && count > 0;
        }
        return false;
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private static Instant parseInstant(String text) {
        if (text == null || text.isBlank()) {
            return null;
        }
        try {
            return Instant.parse(text.strip());
        } catch (RuntimeException e) {
            return null;
        }
    }

    private static Instant toInstant(Timestamp ts) {
        return ts == null ? null : ts.toInstant();
    }

    private static String typeLabel(String type) {
        if (type == null) {
            return "Task";
        }
        return switch (type.toUpperCase(Locale.ROOT)) {
            case "CALL" -> "Call";
            case "WHATSAPP" -> "WhatsApp";
            case "MEETING" -> "Meeting";
            case "SITE_VISIT" -> "Site visit";
            case "EMAIL" -> "Email";
            default -> "Other";
        };
    }
}
