import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import {
  getLeadJourney,
  type JourneyHistoryItem,
  type JourneyNextAction,
  type JourneyStatus,
  type JourneyStep,
  type LeadJourney,
} from '../../api/journey';

const STATUS_WORD: Record<JourneyStatus, string> = {
  DONE: 'Completed',
  CURRENT: 'Due today',
  UPCOMING: 'Upcoming',
  OVERDUE: 'Overdue',
  RESCHEDULED: 'Rescheduled',
  MISSED: 'Missed',
  CANCELLED: 'Cancelled',
};

function zonedDateKey(date: Date, timeZone: string): string {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).formatToParts(date);
  const get = (type: string) => parts.find((p) => p.type === type)?.value ?? '';
  return `${get('year')}-${get('month')}-${get('day')}`;
}

function formatDateTime(iso: string | null | undefined, timeZone: string): string {
  if (!iso) return '';
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return '';
  return new Intl.DateTimeFormat('en-GB', {
    timeZone,
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
  }).format(date);
}

/** Plain relative label in the organisation timezone, recomputed with the passed clock. */
export function relativeScheduleLabel(
  iso: string,
  timeZone: string,
  nowMs: number,
): { text: string; overdue: boolean; today: boolean } {
  const at = new Date(iso);
  const now = new Date(nowMs);
  const atKey = zonedDateKey(at, timeZone);
  const nowKey = zonedDateKey(now, timeZone);
  const dayMs = 24 * 60 * 60 * 1000;
  const diffDays = Math.round(
    (Date.parse(`${atKey}T00:00:00Z`) - Date.parse(`${nowKey}T00:00:00Z`)) / dayMs,
  );
  const time = new Intl.DateTimeFormat('en-GB', {
    timeZone,
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
  }).format(at);
  if (diffDays < 0) {
    const days = Math.abs(diffDays);
    return {
      text: `Overdue by ${days} ${days === 1 ? 'day' : 'days'}`,
      overdue: true,
      today: false,
    };
  }
  if (diffDays === 0) {
    return { text: `Due today, ${time}`, overdue: false, today: true };
  }
  if (diffDays === 1) {
    return { text: `Tomorrow, ${time}`, overdue: false, today: false };
  }
  return {
    text:
      new Intl.DateTimeFormat('en-GB', {
        timeZone,
        weekday: 'short',
        day: 'numeric',
        month: 'short',
      }).format(at) + `, ${time}`,
    overdue: false,
    today: false,
  };
}

function stepAriaLabel(step: JourneyStep, timeZone: string): string {
  const word = STATUS_WORD[step.status];
  const when = step.at ? `, ${formatDateTime(step.at, timeZone)}` : '';
  const who = step.actor ? ` by ${step.actor.name}` : '';
  return `${word}: ${step.label}${when}${who}`;
}

function NextActionLine({
  action,
  timeZone,
  nowMs,
}: {
  action: JourneyNextAction;
  timeZone: string;
  nowMs: number;
}) {
  const rel = relativeScheduleLabel(action.scheduledAt, timeZone, nowMs);
  return (
    <p className={`journey-next-line${rel.overdue ? ' journey-next-line--overdue' : ''}`}>
      <span className="journey-next-kicker">Next:</span> {action.title} -{' '}
      <strong>{rel.text}</strong>
      {action.assignee ? (
        <span className="journey-next-owner"> · {action.assignee.name}</span>
      ) : null}
    </p>
  );
}

export function JourneyTracker({
  leadId,
  refreshKey = 0,
}: {
  leadId: string;
  refreshKey?: number;
}) {
  const [journey, setJourney] = useState<LeadJourney | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [nowMs, setNowMs] = useState(() => Date.now());
  const [reloadKey, setReloadKey] = useState(0);

  useEffect(() => {
    let active = true;
    getLeadJourney(leadId)
      .then((raw) => {
        if (
          !raw ||
          typeof raw.leadId !== 'string' ||
          !raw.stage ||
          typeof raw.timezone !== 'string'
        ) {
          throw new Error('Could not load the schedule for this lead. Try again.');
        }
        const next: LeadJourney = {
          ...raw,
          upcoming: Array.isArray(raw.upcoming) ? raw.upcoming : [],
          history: Array.isArray(raw.history) ? raw.history : [],
          tracker: raw.tracker ?? null,
          nextAction: raw.nextAction ?? null,
        };
        if (!active) return;
        setJourney(next);
        setError(null);
      })
      .catch((e: unknown) => {
        if (!active) return;
        setError(e instanceof Error ? e.message : 'Could not load the schedule for this lead.');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [leadId, refreshKey, reloadKey]);

  // Recompute relative labels every minute and when the tab becomes visible again.
  useEffect(() => {
    const tick = () => setNowMs(Date.now());
    const timer = window.setInterval(tick, 60_000);
    const onVisible = () => {
      if (document.visibilityState === 'visible') tick();
    };
    window.addEventListener('focus', tick);
    document.addEventListener('visibilitychange', onVisible);
    return () => {
      window.clearInterval(timer);
      window.removeEventListener('focus', tick);
      document.removeEventListener('visibilitychange', onVisible);
    };
  }, []);

  if (loading && !journey) {
    return (
      <section className="journey-panel" aria-label="Schedule journey">
        <h2>Next action</h2>
        <p role="status" className="loading-state">
          Loading schedule…
        </p>
      </section>
    );
  }
  if (error && !journey) {
    return (
      <section className="journey-panel" aria-label="Schedule journey">
        <h2>Next action</h2>
        <p className="error-message" role="alert">
          {error}
        </p>
        <button
          type="button"
          className="btn btn-secondary btn-sm"
          onClick={() => setReloadKey((n) => n + 1)}
        >
          Try again
        </button>
      </section>
    );
  }
  if (!journey) return null;

  const timeZone = journey.timezone;
  const tracker = journey.tracker;
  const next = journey.nextAction;

  return (
    <section className="journey-panel" aria-labelledby="journey-title">
      <div className="journey-head">
        <div>
          <p className="eyebrow">Schedule</p>
          <h2 id="journey-title">Next action</h2>
        </div>
        <div className="journey-head-actions">
          <span className="journey-stage">Stage: {journey.stage.name}</span>
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => {
              setNowMs(Date.now());
              setReloadKey((n) => n + 1);
            }}
          >
            Refresh
          </button>
        </div>
      </div>

      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}

      {next ? (
        <NextActionLine action={next} timeZone={timeZone} nowMs={nowMs} />
      ) : (
        <div className="journey-empty">
          <p>
            <strong>No next action.</strong> This lead has nothing scheduled. Set the next step so
            it does not go cold.
          </p>
          <div className="action-row">
            <Link className="btn btn-primary btn-sm" to="/follow-ups">
              Schedule a follow-up
            </Link>
            <Link className="btn btn-secondary btn-sm" to="/visits">
              Schedule a site visit
            </Link>
          </div>
        </div>
      )}

      {tracker ? (
        <div className="journey-tracker" aria-label={`${tracker.title} tracker`}>
          <div className="journey-tracker-head">
            <p className="journey-tracker-title">{tracker.title}</p>
            <Link
              className="journey-tracker-link"
              to={tracker.kind === 'FOLLOW_UP' ? '/follow-ups' : '/visits'}
            >
              Open {tracker.kind === 'FOLLOW_UP' ? 'follow-ups' : 'visits'}
            </Link>
          </div>
          <ol className="journey-steps">
            {tracker.steps.map((step) => (
              <li
                key={step.key}
                className={`journey-step journey-step--${step.status.toLowerCase()}`}
                aria-label={stepAriaLabel(step, timeZone)}
                tabIndex={0}
              >
                <span className="journey-dot" aria-hidden="true">
                  {step.status === 'DONE'
                    ? '✓'
                    : step.status === 'OVERDUE' || step.status === 'MISSED'
                      ? '!'
                      : ''}
                </span>
                <span className="journey-step-body">
                  <span className="journey-step-label">{step.label}</span>
                  <span className="journey-step-status">{STATUS_WORD[step.status]}</span>
                  {step.at ? (
                    <span className="journey-step-time">{formatDateTime(step.at, timeZone)}</span>
                  ) : null}
                  {step.actor ? (
                    <span className="journey-step-actor">{step.actor.name}</span>
                  ) : null}
                  {step.detail ? <span className="journey-step-detail">{step.detail}</span> : null}
                </span>
              </li>
            ))}
          </ol>
        </div>
      ) : null}

      {journey.upcoming.length > 0 ? (
        <div className="journey-upcoming">
          <h3>Scheduled actions</h3>
          <ul>
            {journey.upcoming.map((action) => {
              const rel = relativeScheduleLabel(action.scheduledAt, timeZone, nowMs);
              return (
                <li key={`${action.kind}-${action.id}`}>
                  <span className="journey-upcoming-title">{action.title}</span>
                  <span
                    className={`journey-upcoming-when${rel.overdue ? ' journey-upcoming-when--overdue' : ''}`}
                  >
                    {formatDateTime(action.scheduledAt, timeZone)}
                  </span>
                  <span className={`journey-pill journey-pill--${action.status.toLowerCase()}`}>
                    {STATUS_WORD[action.status]}
                  </span>
                </li>
              );
            })}
          </ul>
        </div>
      ) : null}

      {journey.history.length > 0 ? (
        <details className="journey-history">
          <summary>Recent schedule history</summary>
          <ul>
            {journey.history.map((item: JourneyHistoryItem) => (
              <li key={`${item.kind}-${item.event}-${item.id}-${item.at}`}>
                <span className="journey-history-title">{item.title}</span>
                <span className="journey-history-meta">
                  {formatDateTime(item.at, timeZone)}
                  {item.actor ? ` · ${item.actor.name}` : ''}
                </span>
                {item.event === 'RESCHEDULED' && item.previousAt ? (
                  <span className="journey-history-meta">
                    Was {formatDateTime(item.previousAt, timeZone)}
                  </span>
                ) : null}
                {item.detail ? <span className="journey-history-detail">{item.detail}</span> : null}
              </li>
            ))}
          </ul>
        </details>
      ) : null}
    </section>
  );
}
