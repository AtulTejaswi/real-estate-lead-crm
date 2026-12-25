import { useEffect, useState } from 'react';
import { Link } from 'react-router';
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

export function HomePage() {
  const [overdue, setOverdue] = useState<FollowUp[]>([]);
  const [today, setToday] = useState<FollowUp[]>([]);
  const [visits, setVisits] = useState<SiteVisit[]>([]);
  const [notifications, setNotifications] = useState<NotificationView[]>([]);
  const [withoutNextAction, setWithoutNextAction] = useState(0);
  const [loading, setLoading] = useState(true);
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
        setError(
          overdueResult.status === 'rejected' ? 'Some Home data could not be loaded.' : null,
        );
        setLoading(false);
      })
      .catch(() => {
        if (!active) return;
        setError('Some Home data could not be loaded.');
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
      <h1>Home</h1>
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {loading ? <p role="status">Loading Home…</p> : null}

      <div className="summary-row">
        <p>
          <Link to="/follow-ups">Overdue follow-ups</Link>: <strong>{overdue.length}</strong>
        </p>
        <p>
          <Link to="/follow-ups">Due today</Link>: <strong>{today.length}</strong>
        </p>
        <p>
          <Link to="/visits">Upcoming visits</Link>: <strong>{visits.length}</strong>
        </p>
        <p>
          <Link to="/leads">Open leads without a next action</Link>:{' '}
          <strong>{withoutNextAction}</strong>
        </p>
      </div>

      <h2>Overdue</h2>
      {overdue.length === 0 ? (
        <p>No overdue follow-ups.</p>
      ) : (
        <ul aria-label="Overdue follow-ups">
          {overdue.map((task) => (
            <li key={task.id}>
              <Link to={`/leads/${task.lead.id}`}>
                {task.lead.leadNumber} {task.lead.name}
              </Link>{' '}
              — {task.type} due {new Date(task.dueAt).toLocaleString()}
            </li>
          ))}
        </ul>
      )}

      <h2>Today</h2>
      {today.length === 0 ? (
        <p>No follow-ups due today.</p>
      ) : (
        <ul aria-label="Today's follow-ups">
          {today.map((task) => (
            <li key={task.id}>
              <Link to={`/leads/${task.lead.id}`}>
                {task.lead.leadNumber} {task.lead.name}
              </Link>{' '}
              — {task.type} due {new Date(task.dueAt).toLocaleString()}
            </li>
          ))}
        </ul>
      )}

      <h2>Upcoming visits</h2>
      {visits.length === 0 ? (
        <p>No upcoming site visits.</p>
      ) : (
        <ul aria-label="Upcoming visits">
          {visits.map((visit) => (
            <li key={visit.id}>
              <Link to={`/leads/${visit.lead.id}`}>{visit.lead.name}</Link> — {visit.location} at{' '}
              {new Date(visit.scheduledAt).toLocaleString()} ({visit.agent.name})
            </li>
          ))}
        </ul>
      )}

      <h2>Notifications</h2>
      {notifications.length === 0 ? (
        <p>No unread notifications.</p>
      ) : (
        <ul aria-label="Unread notifications">
          {notifications.map((notification) => (
            <li key={notification.id}>
              <strong>{notification.title}</strong> {notification.body}{' '}
              <button type="button" onClick={() => void markRead(notification.id)}>
                Mark read
              </button>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
