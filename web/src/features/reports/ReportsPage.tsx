import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import {
  getAgents,
  getBySource,
  getByStage,
  getConversion,
  getDashboard,
  getTrend,
  type AgentReport,
  type ConversionReport,
  type DashboardReport,
  type SourceReport,
  type StageReport,
  type TrendReport,
} from '../../api/reports';

function formatRate(value: number | null): string {
  if (value === null) {
    return '—';
  }
  return `${Math.round(value * 1000) / 10}%`;
}

function formatMinutes(value: number | null): string {
  if (value === null) {
    return '—';
  }
  return `${value.toFixed(1)} min`;
}

export function ReportsPage() {
  const [from, setFrom] = useState('');
  const [to, setTo] = useState('');
  const [applied, setApplied] = useState<{ from: string; to: string }>({ from: '', to: '' });
  const [dashboard, setDashboard] = useState<DashboardReport | null>(null);
  const [bySource, setBySource] = useState<SourceReport | null>(null);
  const [byStage, setByStage] = useState<StageReport | null>(null);
  const [trend, setTrend] = useState<TrendReport | null>(null);
  const [conversion, setConversion] = useState<ConversionReport | null>(null);
  const [agents, setAgents] = useState<AgentReport | null>(null);
  const [agentsForbidden, setAgentsForbidden] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    const period = applied.from || applied.to ? applied : undefined;
    void (async () => {
      setLoading(true);
      const results = await Promise.allSettled([
        getDashboard(period),
        getBySource(period),
        getByStage(),
        getTrend(period),
        getConversion(period),
        getAgents(period),
      ]);
      if (!active) return;
      const [
        dashboardResult,
        sourceResult,
        stageResult,
        trendResult,
        conversionResult,
        agentResult,
      ] = results;
      if (dashboardResult.status === 'fulfilled') setDashboard(dashboardResult.value);
      if (sourceResult.status === 'fulfilled') setBySource(sourceResult.value);
      if (stageResult.status === 'fulfilled') setByStage(stageResult.value);
      if (trendResult.status === 'fulfilled') setTrend(trendResult.value);
      if (conversionResult.status === 'fulfilled') setConversion(conversionResult.value);
      if (agentResult.status === 'fulfilled') {
        setAgents(agentResult.value);
        setAgentsForbidden(false);
      } else {
        setAgents(null);
        setAgentsForbidden(true);
      }
      setError(
        dashboardResult.status === 'rejected'
          ? dashboardResult.reason instanceof Error
            ? dashboardResult.reason.message
            : 'Could not load the report figures.'
          : null,
      );
      setLoading(false);
    })();
    return () => {
      active = false;
    };
  }, [applied]);

  const handleApply = (e: React.FormEvent) => {
    e.preventDefault();
    setApplied({ from, to });
  };

  return (
    <section className="page reports-page">
      <h1>Reports</h1>
      <p>All figures use your scope and the organisation timezone. Archived leads are excluded.</p>
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}

      <form className="filter-row" aria-label="Report period" onSubmit={handleApply}>
        <label>
          From
          <input name="from" type="date" value={from} onChange={(e) => setFrom(e.target.value)} />
        </label>
        <label>
          To
          <input name="to" type="date" value={to} onChange={(e) => setTo(e.target.value)} />
        </label>
        <button type="submit">Apply period</button>
      </form>

      {loading ? <p role="status">Loading reports…</p> : null}

      {dashboard ? (
        <>
          <h2>Dashboard</h2>
          <p>
            Period {dashboard.period.from} to {dashboard.period.to} ({dashboard.timezone})
          </p>
          <div className="summary-row" aria-label="Dashboard figures">
            <p>
              <Link to="/leads">Active leads</Link>: <strong>{dashboard.activeLeads}</strong>
            </p>
            <p>
              <Link to="/leads">New leads</Link>: <strong>{dashboard.newLeads.total}</strong>{' '}
              (imported {dashboard.newLeads.imported})
            </p>
            <p>
              <Link to="/follow-ups">Due today</Link>: <strong>{dashboard.dueToday}</strong>
            </p>
            <p>
              <Link to="/follow-ups">Overdue</Link>: <strong>{dashboard.overdue}</strong>
            </p>
            <p>
              <Link to="/visits">Site visits</Link>: <strong>{dashboard.siteVisits.total}</strong>{' '}
              (completed {dashboard.siteVisits.completed}, no-show {dashboard.siteVisits.noShow},
              cancelled {dashboard.siteVisits.cancelled}, rescheduled{' '}
              {dashboard.siteVisits.rescheduled}, scheduled {dashboard.siteVisits.scheduled})
            </p>
            <p>
              Conversions: <strong>{dashboard.conversions}</strong>
            </p>
            <p>
              Lost: <strong>{dashboard.lost}</strong>
            </p>
            <p>
              Conversion rate: <strong>{formatRate(dashboard.conversionRate)}</strong>
            </p>
            <p>
              First response time (median):{' '}
              <strong>{formatMinutes(dashboard.firstResponseMinutesMedian)}</strong>
            </p>
            <p>
              Follow-up discipline: <strong>{formatRate(dashboard.followUpDisciplineRate)}</strong>
            </p>
          </div>
        </>
      ) : null}

      {byStage ? (
        <>
          <h2>Leads by stage</h2>
          <div className="table-scroll">
          <table aria-label="Leads by stage">
            <thead>
              <tr>
                <th>Stage</th>
                <th>Category</th>
                <th>Leads</th>
              </tr>
            </thead>
            <tbody>
              {byStage.items.map((row) => (
                <tr key={row.stageId}>
                  <td>{row.stageName}</td>
                  <td>{row.category}</td>
                  <td>{row.leadCount}</td>
                </tr>
              ))}
            </tbody>
          </table>
          </div>
        </>
      ) : null}

      {bySource ? (
        <>
          <h2>Leads by source</h2>
          <div className="table-scroll">
          <table aria-label="Leads by source">
            <thead>
              <tr>
                <th>Source</th>
                <th>New leads</th>
                <th>Conversions</th>
                <th>Lost</th>
                <th>Conversion rate</th>
              </tr>
            </thead>
            <tbody>
              {bySource.items.map((row) => (
                <tr key={row.sourceId ?? 'none'}>
                  <td>{row.sourceName}</td>
                  <td>{row.newLeads}</td>
                  <td>{row.conversions}</td>
                  <td>{row.lost}</td>
                  <td>{formatRate(row.conversionRate)}</td>
                </tr>
              ))}
            </tbody>
          </table>
          </div>
        </>
      ) : null}

      {trend ? (
        <>
          <h2>Monthly trend</h2>
          <div className="table-scroll">
          <table aria-label="Monthly trend">
            <thead>
              <tr>
                <th>Month</th>
                <th>New leads</th>
                <th>Conversions</th>
                <th>Lost</th>
                <th>Conversion rate</th>
              </tr>
            </thead>
            <tbody>
              {trend.points.map((point) => (
                <tr key={point.month}>
                  <td>{point.month}</td>
                  <td>{point.newLeads}</td>
                  <td>{point.conversions}</td>
                  <td>{point.lost}</td>
                  <td>{formatRate(point.conversionRate)}</td>
                </tr>
              ))}
            </tbody>
          </table>
          </div>
        </>
      ) : null}

      {conversion ? (
        <>
          <h2>Conversion cohorts</h2>
          <div className="table-scroll">
          <table aria-label="Conversion cohorts">
            <thead>
              <tr>
                <th>Month created</th>
                <th>Created</th>
                <th>Won</th>
                <th>Conversion rate</th>
              </tr>
            </thead>
            <tbody>
              {conversion.cohorts.map((cohort) => (
                <tr key={cohort.month}>
                  <td>{cohort.month}</td>
                  <td>{cohort.created}</td>
                  <td>{cohort.won}</td>
                  <td>{formatRate(cohort.conversionRate)}</td>
                </tr>
              ))}
            </tbody>
          </table>
          </div>
        </>
      ) : null}

      <h2>Agent performance</h2>
      {agentsForbidden ? <p>Agent performance is available to Admins and Managers.</p> : null}
      {agents ? (
        <div className="table-scroll">
        <table aria-label="Agent performance">
          <thead>
            <tr>
              <th>Agent</th>
              <th>Active leads</th>
              <th>New leads</th>
              <th>Follow-ups completed</th>
              <th>Follow-up discipline</th>
              <th>Visits completed</th>
              <th>Conversions</th>
              <th>First response (median)</th>
            </tr>
          </thead>
          <tbody>
            {agents.items.map((row) => (
              <tr key={row.userId}>
                <td>{row.name}</td>
                <td>{row.activeLeads}</td>
                <td>{row.newLeads}</td>
                <td>{row.followUpsCompleted}</td>
                <td>{formatRate(row.followUpDisciplineRate)}</td>
                <td>{row.visitsCompleted}</td>
                <td>{row.conversions}</td>
                <td>{formatMinutes(row.firstResponseMinutesMedian)}</td>
              </tr>
            ))}
          </tbody>
        </table>
        </div>
      ) : null}
    </section>
  );
}
