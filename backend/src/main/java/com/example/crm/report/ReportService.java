package com.example.crm.report;

import com.example.crm.shared.web.ApiException;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Phase 8: dashboard and report figures (REP-01..REP-10). Every figure uses the viewer's scope
 * (Admin all, Manager team and unassigned, Agent own) and the organisation timezone. Archived and
 * merged leads are excluded. Report dates are local dates in the organisation timezone.
 */
@Service
public class ReportService {

    private final JdbcTemplate jdbc;

    public ReportService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    private record Actor(UUID orgId, UUID userId, String role, UUID teamId) {}

    private record ResolvedPeriod(LocalDate from, LocalDate to, Instant start, Instant endExclusive, ZoneId zone) {}

    private record Scope(String sql, List<Object> args) {}

    public record Period(String from, String to) {}

    public record NewLeads(int total, int imported) {}

    public record SiteVisits(int total, int completed, int noShow, int cancelled, int rescheduled, int scheduled) {}

    public record DashboardResponse(
            Period period,
            String timezone,
            int activeLeads,
            NewLeads newLeads,
            int dueToday,
            int overdue,
            SiteVisits siteVisits,
            int conversions,
            int lost,
            Double conversionRate,
            Double firstResponseMinutesMedian,
            Double followUpDisciplineRate) {}

    public record SourceReportRow(
            UUID sourceId, String sourceName, int newLeads, int conversions, int lost, Double conversionRate) {}

    public record SourceReportResponse(Period period, String timezone, List<SourceReportRow> items) {}

    public record StageReportRow(UUID stageId, String stageName, String category, int leadCount) {}

    public record StageReportResponse(String timezone, List<StageReportRow> items) {}

    public record TrendPoint(String month, int newLeads, int conversions, int lost, Double conversionRate) {}

    public record TrendResponse(Period period, String timezone, List<TrendPoint> points) {}

    public record ConversionCohort(String month, int created, int won, Double conversionRate) {}

    public record ConversionResponse(Period period, String timezone, List<ConversionCohort> cohorts) {}

    public record AgentReportRow(
            UUID userId,
            String name,
            int activeLeads,
            int newLeads,
            int followUpsCompleted,
            Double followUpDisciplineRate,
            int visitsCompleted,
            int conversions,
            Double firstResponseMinutesMedian) {}

    public record AgentReportResponse(Period period, String timezone, List<AgentReportRow> items) {}

    // ------------------------------------------------------------------ dashboard

    @Transactional(readOnly = true)
    public DashboardResponse dashboard(UUID orgId, UUID userId, String fromRaw, String toRaw) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        ResolvedPeriod period = resolvePeriod(orgId, fromRaw, toRaw);
        Scope leadScope = leadScope(actor);
        Scope taskScope = taskScope(actor);
        Scope visitScope = visitScope(actor);
        Instant start = period.start();
        Instant end = period.endExclusive();

        int activeLeads = countLeads(orgId, leadScope, "AND s.category = 'OPEN'", List.of());
        int newTotal = countLeads(orgId, leadScope, "AND l.created_at >= ? AND l.created_at < ?", timeArgs(start, end));
        int imported =
                countLeads(orgId, leadScope, "AND l.imported_at >= ? AND l.imported_at < ?", timeArgs(start, end));

        LocalDate today = LocalDate.now(period.zone());
        Instant todayStart = today.atStartOfDay(period.zone()).toInstant();
        Instant tomorrowStart = today.plusDays(1).atStartOfDay(period.zone()).toInstant();
        int dueToday = countOpenTasks(
                orgId, taskScope, "AND t.due_at >= ? AND t.due_at < ?", timeArgs(todayStart, tomorrowStart));
        int overdue = countOpenTasks(orgId, taskScope, "AND t.due_at < ?", List.of(Timestamp.from(Instant.now())));

        Map<String, Integer> visitByStatus = visitCountsByStatus(orgId, visitScope, start, end);
        int visitTotal =
                visitByStatus.values().stream().mapToInt(Integer::intValue).sum();
        SiteVisits siteVisits = new SiteVisits(
                visitTotal,
                visitByStatus.getOrDefault("COMPLETED", 0),
                visitByStatus.getOrDefault("NO_SHOW", 0),
                visitByStatus.getOrDefault("CANCELLED", 0),
                visitByStatus.getOrDefault("RESCHEDULED", 0),
                visitByStatus.getOrDefault("SCHEDULED", 0));

        int conversions = countLeads(
                orgId,
                leadScope,
                "AND s.category = 'WON' AND l.converted_at >= ? AND l.converted_at < ?",
                timeArgs(start, end));
        int lost = countLeads(
                orgId, leadScope, "AND s.category = 'LOST' AND l.lost_at >= ? AND l.lost_at < ?", timeArgs(start, end));
        int cohortWon = countLeads(
                orgId,
                leadScope,
                "AND l.created_at >= ? AND l.created_at < ? AND s.category = 'WON'",
                timeArgs(start, end));
        Double conversionRate = newTotal == 0 ? null : cohortWon / (double) newTotal;

        Double firstResponseMedian = firstResponseMedian(orgId, leadScope, start, end);
        Double disciplineRate = disciplineRate(orgId, taskScope, start, end);

        return new DashboardResponse(
                new Period(period.from().toString(), period.to().toString()),
                period.zone().getId(),
                activeLeads,
                new NewLeads(newTotal, imported),
                dueToday,
                overdue,
                siteVisits,
                conversions,
                lost,
                conversionRate,
                firstResponseMedian,
                disciplineRate);
    }

    // ------------------------------------------------------------------ by source

    @Transactional(readOnly = true)
    public SourceReportResponse bySource(UUID orgId, UUID userId, String fromRaw, String toRaw) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        ResolvedPeriod period = resolvePeriod(orgId, fromRaw, toRaw);
        Scope scope = leadScope(actor);
        List<Object> args = new ArrayList<>();
        args.add(Timestamp.from(period.start()));
        args.add(Timestamp.from(period.endExclusive()));
        args.add(Timestamp.from(period.start()));
        args.add(Timestamp.from(period.endExclusive()));
        args.add(Timestamp.from(period.start()));
        args.add(Timestamp.from(period.endExclusive()));
        args.add(orgId);
        args.addAll(scope.args());
        String sql = "SELECT l.source_id, COALESCE(src.name, 'No source') AS source_name, "
                + "count(*) FILTER (WHERE l.created_at >= ? AND l.created_at < ?) AS new_leads, "
                + "count(*) FILTER (WHERE s.category = 'WON' AND l.converted_at >= ? AND l.converted_at < ?) AS conversions, "
                + "count(*) FILTER (WHERE s.category = 'LOST' AND l.lost_at >= ? AND l.lost_at < ?) AS lost "
                + "FROM lead l JOIN pipeline_stage s ON s.organization_id = l.organization_id AND s.id = l.stage_id "
                + "LEFT JOIN lead_source src ON src.organization_id = l.organization_id AND src.id = l.source_id "
                + "WHERE l.organization_id = ? AND l.merged_into_lead_id IS NULL AND l.archived_at IS NULL AND "
                + scope.sql() + " GROUP BY l.source_id, src.name ORDER BY new_leads DESC, source_name";
        List<SourceReportRow> items = new ArrayList<>();
        jdbc.query(
                sql,
                rs -> {
                    int newLeads = rs.getInt("new_leads");
                    int conversions = rs.getInt("conversions");
                    int lost = rs.getInt("lost");
                    if (newLeads == 0 && conversions == 0 && lost == 0) {
                        return;
                    }
                    items.add(new SourceReportRow(
                            rs.getObject("source_id", UUID.class),
                            rs.getString("source_name"),
                            newLeads,
                            conversions,
                            lost,
                            rate(conversions, newLeads)));
                },
                args.toArray());
        return new SourceReportResponse(periodJson(period), period.zone().getId(), items);
    }

    // ------------------------------------------------------------------- by stage

    @Transactional(readOnly = true)
    public StageReportResponse byStage(UUID orgId, UUID userId) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        ZoneId zone = orgZone(orgId);
        Scope scope = leadScope(actor);
        List<Object> args = new ArrayList<>(scope.args());
        args.add(orgId);
        String sql = "SELECT ps.id, ps.name, ps.category, count(l.id) AS lead_count "
                + "FROM pipeline_stage ps LEFT JOIN lead l ON l.organization_id = ps.organization_id "
                + "AND l.stage_id = ps.id AND l.archived_at IS NULL AND l.merged_into_lead_id IS NULL AND ("
                + scope.sql() + ") "
                + "WHERE ps.organization_id = ? AND ps.active = true "
                + "GROUP BY ps.id, ps.name, ps.category, ps.position ORDER BY ps.position, lower(ps.name)";
        List<StageReportRow> items = new ArrayList<>();
        jdbc.query(
                sql,
                rs -> {
                    items.add(new StageReportRow(
                            rs.getObject("id", UUID.class),
                            rs.getString("name"),
                            rs.getString("category"),
                            rs.getInt("lead_count")));
                },
                args.toArray());
        return new StageReportResponse(zone.getId(), items);
    }

    // ---------------------------------------------------------------------- trend

    @Transactional(readOnly = true)
    public TrendResponse trend(UUID orgId, UUID userId, String fromRaw, String toRaw) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        ResolvedPeriod period = resolvePeriod(orgId, fromRaw, toRaw);
        Scope scope = leadScope(actor);
        List<TrendPoint> points = new ArrayList<>();
        YearMonth cursor = YearMonth.from(period.from());
        YearMonth last = YearMonth.from(period.to());
        while (!cursor.isAfter(last)) {
            Instant monthStart = cursor.atDay(1).atStartOfDay(period.zone()).toInstant();
            Instant monthEnd =
                    cursor.plusMonths(1).atDay(1).atStartOfDay(period.zone()).toInstant();
            int newLeads = countLeads(
                    orgId, scope, "AND l.created_at >= ? AND l.created_at < ?", timeArgs(monthStart, monthEnd));
            int conversions = countLeads(
                    orgId,
                    scope,
                    "AND s.category = 'WON' AND l.converted_at >= ? AND l.converted_at < ?",
                    timeArgs(monthStart, monthEnd));
            int lost = countLeads(
                    orgId,
                    scope,
                    "AND s.category = 'LOST' AND l.lost_at >= ? AND l.lost_at < ?",
                    timeArgs(monthStart, monthEnd));
            points.add(new TrendPoint(cursor.toString(), newLeads, conversions, lost, rate(conversions, newLeads)));
            cursor = cursor.plusMonths(1);
        }
        return new TrendResponse(periodJson(period), period.zone().getId(), points);
    }

    // ----------------------------------------------------------------- conversion

    @Transactional(readOnly = true)
    public ConversionResponse conversion(UUID orgId, UUID userId, String fromRaw, String toRaw) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        ResolvedPeriod period = resolvePeriod(orgId, fromRaw, toRaw);
        Scope scope = leadScope(actor);
        List<ConversionCohort> cohorts = new ArrayList<>();
        YearMonth cursor = YearMonth.from(period.from());
        YearMonth last = YearMonth.from(period.to());
        while (!cursor.isAfter(last)) {
            Instant monthStart = cursor.atDay(1).atStartOfDay(period.zone()).toInstant();
            Instant monthEnd =
                    cursor.plusMonths(1).atDay(1).atStartOfDay(period.zone()).toInstant();
            int created = countLeads(
                    orgId, scope, "AND l.created_at >= ? AND l.created_at < ?", timeArgs(monthStart, monthEnd));
            int won = countLeads(
                    orgId,
                    scope,
                    "AND l.created_at >= ? AND l.created_at < ? AND s.category = 'WON'",
                    timeArgs(monthStart, monthEnd));
            cohorts.add(new ConversionCohort(
                    cursor.toString(), created, won, created == 0 ? null : won / (double) created));
            cursor = cursor.plusMonths(1);
        }
        return new ConversionResponse(periodJson(period), period.zone().getId(), cohorts);
    }

    // --------------------------------------------------------------------- agents

    @Transactional(readOnly = true)
    public AgentReportResponse agents(UUID orgId, UUID userId, String fromRaw, String toRaw) {
        setTenant(orgId);
        Actor actor = loadActor(orgId, userId);
        if ("AGENT".equals(actor.role())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Agents cannot view agent reports.");
        }
        ResolvedPeriod period = resolvePeriod(orgId, fromRaw, toRaw);
        Instant start = period.start();
        Instant end = period.endExclusive();

        List<Map<String, Object>> userRows;
        if ("ADMIN".equals(actor.role())) {
            userRows = jdbc.queryForList(
                    "SELECT id, name FROM user_account WHERE organization_id = ? ORDER BY lower(name)", orgId);
        } else if (actor.teamId() == null) {
            userRows = jdbc.queryForList(
                    "SELECT id, name FROM user_account WHERE organization_id = ? AND id = ?", orgId, actor.userId());
        } else {
            userRows = jdbc.queryForList(
                    "SELECT id, name FROM user_account WHERE organization_id = ? AND (team_id = ? OR id = ?) "
                            + "ORDER BY lower(name)",
                    orgId,
                    actor.teamId(),
                    actor.userId());
        }

        List<AgentReportRow> items = new ArrayList<>();
        for (Map<String, Object> row : userRows) {
            UUID memberId = (UUID) row.get("id");
            String name = (String) row.get("name");
            int activeLeads = count(
                    "SELECT count(*) FROM lead l JOIN pipeline_stage s ON s.organization_id = l.organization_id "
                            + "AND s.id = l.stage_id WHERE l.organization_id = ? AND l.assigned_user_id = ? "
                            + "AND l.merged_into_lead_id IS NULL AND l.archived_at IS NULL AND s.category = 'OPEN'",
                    List.of(orgId, memberId));
            int newLeads = count(
                    "SELECT count(*) FROM lead l WHERE l.organization_id = ? AND l.assigned_user_id = ? "
                            + "AND l.merged_into_lead_id IS NULL AND l.archived_at IS NULL "
                            + "AND l.created_at >= ? AND l.created_at < ?",
                    List.of(orgId, memberId, Timestamp.from(start), Timestamp.from(end)));
            int followUpsCompleted = count(
                    "SELECT count(*) FROM follow_up_task t WHERE t.organization_id = ? AND t.assignee_id = ? "
                            + "AND t.status = 'COMPLETED' AND t.completed_at >= ? AND t.completed_at < ?",
                    List.of(orgId, memberId, Timestamp.from(start), Timestamp.from(end)));
            Double memberDiscipline = memberDisciplineRate(orgId, memberId, start, end);
            int visitsCompleted = count(
                    "SELECT count(*) FROM site_visit v WHERE v.organization_id = ? AND v.agent_id = ? "
                            + "AND v.status = 'COMPLETED' AND v.scheduled_at >= ? AND v.scheduled_at < ?",
                    List.of(orgId, memberId, Timestamp.from(start), Timestamp.from(end)));
            int conversions = count(
                    "SELECT count(*) FROM lead l JOIN pipeline_stage s ON s.organization_id = l.organization_id "
                            + "AND s.id = l.stage_id WHERE l.organization_id = ? AND l.assigned_user_id = ? "
                            + "AND l.merged_into_lead_id IS NULL AND l.archived_at IS NULL AND s.category = 'WON' "
                            + "AND l.converted_at >= ? AND l.converted_at < ?",
                    List.of(orgId, memberId, Timestamp.from(start), Timestamp.from(end)));
            Double memberMedian = memberFirstResponseMedian(orgId, memberId, start, end);
            items.add(new AgentReportRow(
                    memberId,
                    name,
                    activeLeads,
                    newLeads,
                    followUpsCompleted,
                    memberDiscipline,
                    visitsCompleted,
                    conversions,
                    memberMedian));
        }
        return new AgentReportResponse(periodJson(period), period.zone().getId(), items);
    }

    // -------------------------------------------------------------------- helpers

    private Scope leadScope(Actor actor) {
        List<Object> args = new ArrayList<>();
        if ("ADMIN".equals(actor.role())) {
            return new Scope("1=1", args);
        }
        if ("AGENT".equals(actor.role())) {
            args.add(actor.userId());
            return new Scope("l.assigned_user_id = ?", args);
        }
        if (actor.teamId() == null) {
            return new Scope("l.assigned_user_id IS NULL", args);
        }
        args.add(actor.orgId());
        args.add(actor.teamId());
        return new Scope(
                "(l.assigned_user_id IS NULL OR l.assigned_user_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?))",
                args);
    }

    private Scope taskScope(Actor actor) {
        List<Object> args = new ArrayList<>();
        if ("ADMIN".equals(actor.role())) {
            return new Scope("1=1", args);
        }
        if ("AGENT".equals(actor.role())) {
            args.add(actor.userId());
            args.add(actor.userId());
            return new Scope("(t.assignee_id = ? OR l.assigned_user_id = ?)", args);
        }
        if (actor.teamId() == null) {
            args.add(actor.userId());
            return new Scope("(l.assigned_user_id IS NULL OR t.assignee_id = ?)", args);
        }
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(actor.teamId());
        args.add(actor.orgId());
        args.add(actor.teamId());
        return new Scope(
                "(l.assigned_user_id IS NULL OR t.assignee_id = ? "
                        + "OR l.assigned_user_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?) "
                        + "OR t.assignee_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?))",
                args);
    }

    private Scope visitScope(Actor actor) {
        List<Object> args = new ArrayList<>();
        if ("ADMIN".equals(actor.role())) {
            return new Scope("1=1", args);
        }
        if ("AGENT".equals(actor.role())) {
            args.add(actor.userId());
            args.add(actor.userId());
            return new Scope("(v.agent_id = ? OR l.assigned_user_id = ?)", args);
        }
        if (actor.teamId() == null) {
            args.add(actor.userId());
            return new Scope("(l.assigned_user_id IS NULL OR v.agent_id = ?)", args);
        }
        args.add(actor.userId());
        args.add(actor.orgId());
        args.add(actor.teamId());
        args.add(actor.orgId());
        args.add(actor.teamId());
        return new Scope(
                "(l.assigned_user_id IS NULL OR v.agent_id = ? "
                        + "OR l.assigned_user_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?) "
                        + "OR v.agent_id IN (SELECT u.id FROM user_account u "
                        + "WHERE u.organization_id = ? AND u.team_id = ?))",
                args);
    }

    private int countLeads(UUID orgId, Scope scope, String extraSql, List<Object> extraArgs) {
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.addAll(extraArgs);
        args.addAll(scope.args());
        String sql = "SELECT count(*) FROM lead l JOIN pipeline_stage s ON s.organization_id = l.organization_id "
                + "AND s.id = l.stage_id WHERE l.organization_id = ? AND l.merged_into_lead_id IS NULL "
                + "AND l.archived_at IS NULL " + extraSql + " AND " + scope.sql();
        return count(sql, args);
    }

    private int countOpenTasks(UUID orgId, Scope scope, String extraSql, List<Object> extraArgs) {
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.addAll(extraArgs);
        args.addAll(scope.args());
        String sql = "SELECT count(*) FROM follow_up_task t JOIN lead l ON l.organization_id = t.organization_id "
                + "AND l.id = t.lead_id WHERE t.organization_id = ? AND l.archived_at IS NULL "
                + "AND l.merged_into_lead_id IS NULL AND t.status = 'OPEN' " + extraSql + " AND " + scope.sql();
        return count(sql, args);
    }

    private Map<String, Integer> visitCountsByStatus(UUID orgId, Scope scope, Instant start, Instant end) {
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.add(Timestamp.from(start));
        args.add(Timestamp.from(end));
        args.addAll(scope.args());
        String sql = "SELECT v.status, count(*) FROM site_visit v JOIN lead l ON l.organization_id = v.organization_id "
                + "AND l.id = v.lead_id WHERE v.organization_id = ? AND l.archived_at IS NULL "
                + "AND l.merged_into_lead_id IS NULL AND v.scheduled_at >= ? AND v.scheduled_at < ? AND "
                + scope.sql() + " GROUP BY v.status";
        Map<String, Integer> counts = new HashMap<>();
        jdbc.query(
                sql,
                rs -> {
                    counts.put(rs.getString(1), rs.getInt(2));
                },
                args.toArray());
        return counts;
    }

    private Double firstResponseMedian(UUID orgId, Scope scope, Instant start, Instant end) {
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.add(Timestamp.from(start));
        args.add(Timestamp.from(end));
        args.addAll(scope.args());
        String sql = "SELECT l.created_at, MIN(a.occurred_at) AS first_contact "
                + "FROM lead l JOIN lead_activity a ON a.organization_id = l.organization_id "
                + "AND a.lead_id = l.id AND a.type = 'CONTACT_LOGGED' "
                + "WHERE l.organization_id = ? AND l.merged_into_lead_id IS NULL AND l.archived_at IS NULL "
                + "AND l.created_at >= ? AND l.created_at < ? AND " + scope.sql() + " GROUP BY l.id, l.created_at";
        List<Double> minutes = new ArrayList<>();
        collectResponseMinutes(sql, args, minutes);
        return median(minutes);
    }

    private Double memberFirstResponseMedian(UUID orgId, UUID memberId, Instant start, Instant end) {
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.add(memberId);
        args.add(Timestamp.from(start));
        args.add(Timestamp.from(end));
        String sql = "SELECT l.created_at, MIN(a.occurred_at) AS first_contact "
                + "FROM lead l JOIN lead_activity a ON a.organization_id = l.organization_id "
                + "AND a.lead_id = l.id AND a.type = 'CONTACT_LOGGED' "
                + "WHERE l.organization_id = ? AND l.assigned_user_id = ? AND l.merged_into_lead_id IS NULL "
                + "AND l.archived_at IS NULL AND l.created_at >= ? AND l.created_at < ? "
                + "GROUP BY l.id, l.created_at";
        List<Double> minutes = new ArrayList<>();
        collectResponseMinutes(sql, args, minutes);
        return median(minutes);
    }

    private void collectResponseMinutes(String sql, List<Object> args, List<Double> minutes) {
        jdbc.query(
                sql,
                rs -> {
                    Instant created = rs.getTimestamp("created_at").toInstant();
                    Instant first = rs.getTimestamp("first_contact").toInstant();
                    double value = Duration.between(created, first).toMillis() / 60000.0;
                    minutes.add(Math.max(0.0, value));
                },
                args.toArray());
    }

    private Double disciplineRate(UUID orgId, Scope scope, Instant start, Instant end) {
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.add(Timestamp.from(start));
        args.add(Timestamp.from(end));
        args.addAll(scope.args());
        String sql = "SELECT count(*) AS due, count(*) FILTER (WHERE t.status = 'COMPLETED' "
                + "AND t.completed_at IS NOT NULL AND t.completed_at <= t.due_at) AS on_time "
                + "FROM follow_up_task t JOIN lead l ON l.organization_id = t.organization_id AND l.id = t.lead_id "
                + "WHERE t.organization_id = ? AND l.archived_at IS NULL AND l.merged_into_lead_id IS NULL "
                + "AND t.status IN ('COMPLETED', 'OPEN') AND t.due_at >= ? AND t.due_at < ? AND " + scope.sql();
        Double value = jdbc.query(
                sql,
                rs -> {
                    if (!rs.next()) {
                        return null;
                    }
                    int due = rs.getInt("due");
                    return due == 0 ? null : rs.getInt("on_time") / (double) due;
                },
                args.toArray());
        return value;
    }

    private Double memberDisciplineRate(UUID orgId, UUID memberId, Instant start, Instant end) {
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.add(memberId);
        args.add(Timestamp.from(start));
        args.add(Timestamp.from(end));
        String sql = "SELECT count(*) AS due, count(*) FILTER (WHERE t.status = 'COMPLETED' "
                + "AND t.completed_at IS NOT NULL AND t.completed_at <= t.due_at) AS on_time "
                + "FROM follow_up_task t WHERE t.organization_id = ? AND t.assignee_id = ? "
                + "AND t.status IN ('COMPLETED', 'OPEN') AND t.due_at >= ? AND t.due_at < ?";
        Double value = jdbc.query(
                sql,
                rs -> {
                    if (!rs.next()) {
                        return null;
                    }
                    int due = rs.getInt("due");
                    return due == 0 ? null : rs.getInt("on_time") / (double) due;
                },
                args.toArray());
        return value;
    }

    private static Double median(List<Double> values) {
        if (values.isEmpty()) {
            return null;
        }
        List<Double> sorted = new ArrayList<>(values);
        Collections.sort(sorted);
        int size = sorted.size();
        if (size % 2 == 1) {
            return sorted.get(size / 2);
        }
        return (sorted.get(size / 2 - 1) + sorted.get(size / 2)) / 2.0;
    }

    private static Double rate(int numerator, int denominator) {
        if (denominator <= 0) {
            return null;
        }
        return Math.min(1.0, numerator / (double) denominator);
    }

    private static List<Object> timeArgs(Instant start, Instant end) {
        return List.of(Timestamp.from(start), Timestamp.from(end));
    }

    private int count(String sql, List<Object> args) {
        Long value = jdbc.queryForObject(sql, Long.class, args.toArray());
        return value == null ? 0 : value.intValue();
    }

    private ResolvedPeriod resolvePeriod(UUID orgId, String fromRaw, String toRaw) {
        ZoneId zone = orgZone(orgId);
        LocalDate today = LocalDate.now(zone);
        LocalDate from = parseDate(fromRaw, "from", today.withDayOfMonth(1));
        LocalDate to = parseDate(toRaw, "to", today);
        if (from.isAfter(to)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "from must not be after to.");
        }
        Instant start = from.atStartOfDay(zone).toInstant();
        Instant endExclusive = to.plusDays(1).atStartOfDay(zone).toInstant();
        return new ResolvedPeriod(from, to, start, endExclusive, zone);
    }

    private static LocalDate parseDate(String raw, String field, LocalDate fallback) {
        if (raw == null || raw.isBlank()) {
            return fallback;
        }
        try {
            return LocalDate.parse(raw.strip());
        } catch (DateTimeParseException e) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", field + " must be a date (YYYY-MM-DD).");
        }
    }

    private static Period periodJson(ResolvedPeriod period) {
        return new Period(period.from().toString(), period.to().toString());
    }

    private ZoneId orgZone(UUID orgId) {
        List<String> rows = jdbc.query(
                "SELECT timezone FROM organization WHERE id = ?", (rs, rowNum) -> rs.getString("timezone"), orgId);
        try {
            return rows.isEmpty() ? ZoneId.of("UTC") : ZoneId.of(rows.get(0));
        } catch (RuntimeException e) {
            return ZoneId.of("UTC");
        }
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }

    private Actor loadActor(UUID orgId, UUID userId) {
        List<Actor> rows = jdbc.query(
                "SELECT r.code AS role, u.team_id FROM user_account u "
                        + "JOIN user_role ur ON ur.organization_id = u.organization_id AND ur.user_id = u.id "
                        + "JOIN role r ON r.id = ur.role_id "
                        + "WHERE u.organization_id = ? AND u.id = ? AND u.status = 'ACTIVE' LIMIT 1",
                (rs, rowNum) -> new Actor(orgId, userId, rs.getString("role"), rs.getObject("team_id", UUID.class)),
                orgId,
                userId);
        if (rows.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
        return rows.get(0);
    }
}
