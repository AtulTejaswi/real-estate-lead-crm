import { getAccessToken } from './auth';

const API_BASE = '/api/v1';

export interface ReportPeriod {
  from: string;
  to: string;
}

export interface DashboardReport {
  period: ReportPeriod;
  timezone: string;
  activeLeads: number;
  newLeads: { total: number; imported: number };
  dueToday: number;
  overdue: number;
  siteVisits: {
    total: number;
    completed: number;
    noShow: number;
    cancelled: number;
    rescheduled: number;
    scheduled: number;
  };
  conversions: number;
  lost: number;
  conversionRate: number | null;
  firstResponseMinutesMedian: number | null;
  followUpDisciplineRate: number | null;
}

export interface SourceReportRow {
  sourceId: string | null;
  sourceName: string;
  newLeads: number;
  conversions: number;
  lost: number;
  conversionRate: number | null;
}

export interface SourceReport {
  period: ReportPeriod;
  timezone: string;
  items: SourceReportRow[];
}

export interface StageReportRow {
  stageId: string;
  stageName: string;
  category: 'OPEN' | 'WON' | 'LOST';
  leadCount: number;
}

export interface StageReport {
  timezone: string;
  items: StageReportRow[];
}

export interface TrendPoint {
  month: string;
  newLeads: number;
  conversions: number;
  lost: number;
  conversionRate: number | null;
}

export interface TrendReport {
  period: ReportPeriod;
  timezone: string;
  points: TrendPoint[];
}

export interface ConversionCohort {
  month: string;
  created: number;
  won: number;
  conversionRate: number | null;
}

export interface ConversionReport {
  period: ReportPeriod;
  timezone: string;
  cohorts: ConversionCohort[];
}

export interface AgentReportRow {
  userId: string;
  name: string;
  activeLeads: number;
  newLeads: number;
  followUpsCompleted: number;
  followUpDisciplineRate: number | null;
  visitsCompleted: number;
  conversions: number;
  firstResponseMinutesMedian: number | null;
}

export interface AgentReport {
  period: ReportPeriod;
  timezone: string;
  items: AgentReportRow[];
}

async function apiGet<T>(path: string, period?: { from: string; to: string }): Promise<T> {
  const query = new URLSearchParams();
  if (period?.from) query.set('from', period.from);
  if (period?.to) query.set('to', period.to);
  const suffix = query.toString() ? `?${query.toString()}` : '';
  const token = getAccessToken();
  const response = await fetch(`${API_BASE}${path}${suffix}`, {
    headers: {
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    credentials: 'include',
  });
  if (!response.ok) {
    let detail = 'Request failed';
    try {
      const data = (await response.json()) as { detail?: string; title?: string };
      detail = data.detail ?? data.title ?? detail;
    } catch {
      // keep default
    }
    throw new Error(detail);
  }
  return (await response.json()) as T;
}

export function getDashboard(period?: { from: string; to: string }): Promise<DashboardReport> {
  return apiGet<DashboardReport>('/reports/dashboard', period);
}

export function getBySource(period?: { from: string; to: string }): Promise<SourceReport> {
  return apiGet<SourceReport>('/reports/by-source', period);
}

export function getByStage(): Promise<StageReport> {
  return apiGet<StageReport>('/reports/by-stage');
}

export function getTrend(period?: { from: string; to: string }): Promise<TrendReport> {
  return apiGet<TrendReport>('/reports/trend', period);
}

export function getConversion(period?: { from: string; to: string }): Promise<ConversionReport> {
  return apiGet<ConversionReport>('/reports/conversion', period);
}

export function getAgents(period?: { from: string; to: string }): Promise<AgentReport> {
  return apiGet<AgentReport>('/reports/agents', period);
}
