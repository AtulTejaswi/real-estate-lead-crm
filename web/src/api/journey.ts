import { getAccessToken } from './auth';

const API_BASE = '/api/v1';

export type JourneyStatus =
  'DONE' | 'CURRENT' | 'UPCOMING' | 'OVERDUE' | 'RESCHEDULED' | 'MISSED' | 'CANCELLED';

export interface JourneyActor {
  id: string;
  name: string;
}

export interface JourneyStep {
  key: string;
  label: string;
  status: JourneyStatus;
  at?: string | null;
  actor?: JourneyActor | null;
  detail?: string | null;
}

export interface JourneyNextAction {
  kind: 'FOLLOW_UP' | 'SITE_VISIT';
  id: string;
  title: string;
  scheduledAt: string;
  status: JourneyStatus;
  overdueByDays?: number | null;
  assignee?: JourneyActor | null;
}

export interface JourneyTracker {
  kind: 'FOLLOW_UP' | 'SITE_VISIT';
  id: string;
  title: string;
  status: JourneyStatus;
  steps: JourneyStep[];
}

export interface JourneyHistoryItem {
  id: string;
  kind: 'FOLLOW_UP' | 'SITE_VISIT';
  event: 'SCHEDULED' | 'RESCHEDULED' | 'COMPLETED' | 'MISSED' | 'CANCELLED';
  title: string;
  at: string;
  previousAt?: string | null;
  actor?: JourneyActor | null;
  detail?: string | null;
}

export interface LeadJourney {
  leadId: string;
  leadName: string;
  leadNumber?: string;
  stage: { id: string; name: string; category: string };
  timezone: string;
  generatedAt: string;
  nextAction?: JourneyNextAction | null;
  tracker?: JourneyTracker | null;
  upcoming: JourneyNextAction[];
  history: JourneyHistoryItem[];
}

export async function getLeadJourney(leadId: string): Promise<LeadJourney> {
  const token = getAccessToken();
  let response: Response;
  try {
    response = await fetch(`${API_BASE}/leads/${leadId}/journey`, {
      headers: token ? { Authorization: `Bearer ${token}` } : {},
      credentials: 'include',
    });
  } catch {
    throw new Error('No network connection. Check your internet and try again.');
  }
  if (!response.ok) {
    throw new Error('Could not load the schedule for this lead. Try again.');
  }
  return (await response.json()) as LeadJourney;
}
