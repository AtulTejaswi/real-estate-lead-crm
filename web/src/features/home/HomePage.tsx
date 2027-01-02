import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import { readCache, writeCache } from '../../api/auth';
import { listLeads } from '../../api/leads';
import {
  listFollowUps,
  listNotifications,
  listSiteVisits,
  markNotificationRead,
  type FollowUp,
  type NotificationView,
  type SiteVisit,
} from '../../api/scheduling';
import { Icon } from '../../app/icons';

function initialsOf(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  const first = parts[0] ?? '';
  const second = parts[1] ?? '';
  if (!first) return '?';
  if (!second) return first.slice(0, 2).toUpperCase();
  return ((first[0] ?? '') + (second[0] ?? '')).toUpperCase();
}

interface HomeCache {
  overdue: FollowUp[];
  today: FollowUp[];
  visits: SiteVisit[];
  notifications: NotificationView[];
  withoutNextAction: number;
}

export function HomePage() {
  // Show the last saved Home data at once, then refresh in the background.
  const cached = readCache<HomeCache>('home');
  const [overdue, setOverdue] = useState<FollowUp[]>(cached?.overdue ?? []);
  const [today, setToday] = useState<FollowUp[]>(cached?.today ?? []);
  const [visits, setVisits] = useState<SiteVisit[]>(cached?.visits ?? []);
  const [notifications, setNotifications] = useState<NotificationView[]>(
    cached?.notifications ?? [],
  );
  const [withoutNextAction, setWithoutNextAction] = useState(cached?.withoutNextAction ?? 0);
  const [loading, setLoading] = useState(cached === null);
  const [error, setError] = useState<string | null>(null);

  const load = async () => {
    setLoading(true);
    const [overdueResult, todayResult, visitResult, notificationResult, leadResult] =
      await Promise.allSettled([
        listFollowUps({ view: 'overdue', size: 5 }),
        listFollowUps({ view: 'today', size: 5 }),
        listSiteVisits({ from: new Date().toISOString(), size: 5 }),
        listNotifications({ unreadOnly: true, size: 5 }),
        listLeads({ hasNextFollowUp: false, stageCategory: 'OPEN', size: 1 }),
      ]);
    setOverdue(overdueResult.status === 'fulfilled' ? overdueResult.value.items : []);
    setToday(todayResult.status === 'fulfilled' ? todayResult.value.items : []);
    setVisits(visitResult.status === 'fulfilled' ? visitResult.value.items : []);
    setNotifications(
      notificationResult.status === 'fulfilled' ? notificationResult.value.items : [],
    );
    setWithoutNextAction(
      leadResult.status === 'fulfilled' ? leadResult.value.page.totalElements : 0,
    );
    setError(overdueResult.status === 'rejected' ? 'Some Home data could not be loaded.' : null);
    setLoading(false);
  };

  useEffect(() => {
    let active = true;
    void Promise.allSettled([
      listFollowUps({ view: 'overdue', size: 5 }),
      listFollowUps({ view: 'today', size: 5 }),
      listSiteVisits({ from: new Date().toISOString(), size: 5 }),
      listNotifications({ unreadOnly: true, size: 5 }),
      listLeads({ hasNextFollowUp: false, stageCategory: 'OPEN', size: 1 }),
    ])
      .then(([overdueResult, todayResult, visitResult, notificationResult, leadResult]) => {
        if (!active) return;
        setOverdue(overdueResult.status === 'fulfilled' ? overdueResult.value.items : []);
        setToday(todayResult.status === 'fulfilled' ? todayResult.value.items : []);
        setVisits(visitResult.status === 'fulfilled' ? visitResult.value.items : []);
        setNotifications(
          notificationResult.status === 'fulfilled' ? notificationResult.value.items : [],
        );
        setWithoutNextAction(
          leadResult.status === 'fulfilled' ? (leadResult.value.page?.totalElements ?? 0) : 0,
        );
        const nextError =
          overdueResult.status === 'rejected'
            ? 'Some Home data could not be loaded. Check your connection and try again.'
            : null;
        setError(nextError);
        if (overdueResult.status === 'fulfilled') {
          writeCache<HomeCache>('home', {
            overdue: overdueResult.value.items,
            today: todayResult.status === 'fulfilled' ? todayResult.value.items : [],
            visits: visitResult.status === 'fulfilled' ? visitResult.value.items : [],
            notifications:
              notificationResult.status === 'fulfilled' ? notificationResult.value.items : [],
            withoutNextAction:
              leadResult.status === 'fulfilled' ? (leadResult.value.page?.totalElements ?? 0) : 0,
          });
        }
        setLoading(false);
      })
      .catch(() => {
        if (!active) return;
        setError('Some Home data could not be loaded. Check your connection and try again.');
        setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const markRead = async (id: string) => {
    try {
      await markNotificationRead(id);
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not mark the notification as read.');
    }
  };

  return (
    <section className="page home-page">
      <div className="page-head">
        <div>
          <p className="eyebrow">Dashboard</p>
          <h1>Home</h1>
          <p className="page-subtitle">Here is what needs your attention today.</p>
        </div>
        <div className="page-actions">
          <Link className="btn btn-secondary" to="/reports">
            <Icon name="reports" size={16} />
            View reports
          </Link>
          <Link className="btn btn-primary" to="/follow-ups">
            <Icon name="followups" size={16} />
            Review follow-ups
          </Link>
        </div>
      </div>

      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {loading ? (
        <p role="status" className="loading-state">
          Loading Home…
        </p>
      ) : null}

      <div className="stats-grid">
        <Link to="/follow-ups" className="stat-card stat-card--rose">
          <span className="stat-icon">
            <Icon name="alert" size={20} />
          </span>
          <span className="stat-body">
            <span className="stat-label">Overdue follow-ups</span>
            <strong className="stat-value">{overdue.length}</strong>
            <span className="stat-hint">Reach out to these first</span>
          </span>
        </Link>
        <Link to="/follow-ups" className="stat-card stat-card--amber">
          <span className="stat-icon">
            <Icon name="clock" size={20} />
          </span>
          <span className="stat-body">
            <span className="stat-label">Due today</span>
            <strong className="stat-value">{today.length}</strong>
            <span className="stat-hint">Tasks planned for today</span>
          </span>
        </Link>
        <Link to="/visits" className="stat-card stat-card--green">
          <span className="stat-icon">
            <Icon name="visits" size={20} />
          </span>
          <span className="stat-body">
            <span className="stat-label">Upcoming visits</span>
            <strong className="stat-value">{visits.length}</strong>
            <span className="stat-hint">Site visits on the calendar</span>
          </span>
        </Link>
        <Link to="/leads" className="stat-card stat-card--slate">
          <span className="stat-icon">
            <Icon name="leads" size={20} />
          </span>
          <span className="stat-body">
            <span className="stat-label">Open leads without a next action</span>
            <strong className="stat-value">{withoutNextAction}</strong>
            <span className="stat-hint">Give every lead a next step</span>
          </span>
        </Link>
      </div>

      <div className="dash-grid">
        <div className="dash-main">
          <section className="panel panel--urgent">
            <div className="panel-head">
              <h2>
                Overdue
                <span className="panel-count panel-count--urgent">{overdue.length}</span>
              </h2>
              <Link className="panel-link" to="/follow-ups">
                View all <Icon name="chevron-right" size={14} />
              </Link>
            </div>
            {overdue.length === 0 ? (
              <div className="empty-state">
                <span className="empty-icon">
                  <Icon name="check" size={16} />
                </span>
                <p>No overdue follow-ups.</p>
                <span>You are all caught up here.</span>
              </div>
            ) : (
              <ul className="task-list" aria-label="Overdue follow-ups">
                {overdue.map((task) => (
                  <li className="task-item" key={task.id}>
                    <span className="task-avatar" aria-hidden="true">
                      {initialsOf(task.lead.name)}
                    </span>
                    <span className="task-info">
                      <Link className="task-name" to={`/leads/${task.lead.id}`}>
                        {task.lead.leadNumber} {task.lead.name}
                      </Link>
                      <span className="task-meta">
                        <span className="pill pill--danger">{task.type}</span>
                        <span>due {new Date(task.dueAt).toLocaleString()}</span>
                      </span>
                    </span>
                    <Link
                      className="row-arrow"
                      to={`/leads/${task.lead.id}`}
                      aria-label={`Open ${task.lead.name}`}
                    >
                      <Icon name="chevron-right" size={17} />
                    </Link>
                  </li>
                ))}
              </ul>
            )}
          </section>

          <section className="panel">
            <div className="panel-head">
              <h2>
                Today
                <span className="panel-count">{today.length}</span>
              </h2>
              <Link className="panel-link" to="/follow-ups">
                View all <Icon name="chevron-right" size={14} />
              </Link>
            </div>
            {today.length === 0 ? (
              <div className="empty-state">
                <span className="empty-icon">
                  <Icon name="check" size={16} />
                </span>
                <p>No follow-ups due today.</p>
                <span>Your day is clear for now.</span>
              </div>
            ) : (
              <ul className="task-list" aria-label="Today's follow-ups">
                {today.map((task) => (
                  <li className="task-item" key={task.id}>
                    <span className="task-avatar" aria-hidden="true">
                      {initialsOf(task.lead.name)}
                    </span>
                    <span className="task-info">
                      <Link className="task-name" to={`/leads/${task.lead.id}`}>
                        {task.lead.leadNumber} {task.lead.name}
                      </Link>
                      <span className="task-meta">
                        <span className="pill pill--amber">{task.type}</span>
                        <span>due {new Date(task.dueAt).toLocaleString()}</span>
                      </span>
                    </span>
                    <Link
                      className="row-arrow"
                      to={`/leads/${task.lead.id}`}
                      aria-label={`Open ${task.lead.name}`}
                    >
                      <Icon name="chevron-right" size={17} />
                    </Link>
                  </li>
                ))}
              </ul>
            )}
          </section>
        </div>

        <div className="dash-side">
          <section className="panel">
            <div className="panel-head">
              <h2>
                Upcoming visits
                <span className="panel-count">{visits.length}</span>
              </h2>
              <Link className="panel-link" to="/visits">
                View all <Icon name="chevron-right" size={14} />
              </Link>
            </div>
            {visits.length === 0 ? (
              <div className="empty-state">
                <span className="empty-icon">
                  <Icon name="check" size={16} />
                </span>
                <p>No upcoming site visits.</p>
                <span>Schedule a visit from any lead.</span>
              </div>
            ) : (
              <ul className="task-list" aria-label="Upcoming visits">
                {visits.map((visit) => {
                  const date = new Date(visit.scheduledAt);
                  return (
                    <li className="visit-item" key={visit.id}>
                      <span className="visit-date" aria-hidden="true">
                        <strong>{date.getDate()}</strong>
                        <span>{date.toLocaleString(undefined, { month: 'short' })}</span>
                      </span>
                      <span className="task-info">
                        <Link className="task-name" to={`/leads/${visit.lead.id}`}>
                          {visit.lead.name}
                        </Link>
                        <span className="task-meta">
                          {visit.location} at {date.toLocaleString()} ({visit.agent.name})
                        </span>
                      </span>
                      <Link
                        className="row-arrow"
                        to={`/leads/${visit.lead.id}`}
                        aria-label={`Open visit for ${visit.lead.name}`}
                      >
                        <Icon name="chevron-right" size={17} />
                      </Link>
                    </li>
                  );
                })}
              </ul>
            )}
          </section>

          <section className="panel">
            <div className="panel-head">
              <h2>
                Notifications
                <span className="panel-count">{notifications.length}</span>
              </h2>
            </div>
            {notifications.length === 0 ? (
              <div className="empty-state">
                <span className="empty-icon">
                  <Icon name="check" size={16} />
                </span>
                <p>No unread notifications.</p>
                <span>You are up to date.</span>
              </div>
            ) : (
              <ul className="notification-list" aria-label="Unread notifications">
                {notifications.map((notification) => (
                  <li className="notification-item" key={notification.id}>
                    <span className="notification-dot" aria-hidden="true" />
                    <span className="notification-body">
                      <strong>{notification.title}</strong>
                      <p>{notification.body}</p>
                    </span>
                    <button
                      type="button"
                      className="btn btn-secondary btn-sm notification-action"
                      onClick={() => void markRead(notification.id)}
                    >
                      Mark read
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </section>

          <section className="panel panel--quick">
            <div className="panel-head">
              <h2>Quick actions</h2>
            </div>
            <div className="quick-list">
              <Link className="quick-link" to="/leads">
                <span className="quick-icon">
                  <Icon name="plus" size={16} />
                </span>
                Add a new lead
                <Icon name="chevron-right" size={15} />
              </Link>
              <Link className="quick-link" to="/imports">
                <span className="quick-icon">
                  <Icon name="imports" size={16} />
                </span>
                Import leads from a file
                <Icon name="chevron-right" size={15} />
              </Link>
              <Link className="quick-link" to="/visits">
                <span className="quick-icon">
                  <Icon name="visits" size={16} />
                </span>
                Plan a site visit
                <Icon name="chevron-right" size={15} />
              </Link>
              <Link className="quick-link" to="/reports">
                <span className="quick-icon">
                  <Icon name="reports" size={16} />
                </span>
                See team reports
                <Icon name="chevron-right" size={15} />
              </Link>
            </div>
          </section>
        </div>
      </div>
    </section>
  );
}
