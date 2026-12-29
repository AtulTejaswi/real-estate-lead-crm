import { useCallback, useEffect, useState } from 'react';
import { useNavigate } from 'react-router';
import {
  IDLE_TIMEOUT_MINUTES,
  listSessions,
  logoutAll,
  revokeSession,
  type SessionInfo,
} from '../../api/auth';

function deviceLabel(session: SessionInfo): string {
  const name = session.deviceName?.trim();
  if (name) return name;
  const agent = session.userAgent?.trim();
  if (agent) return agent;
  return 'Unknown device';
}

function formatWhen(value: string | null): string {
  if (!value) return 'Unknown';
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return value;
  return date.toLocaleString();
}

export function SecurityPage() {
  const navigate = useNavigate();
  const [sessions, setSessions] = useState<SessionInfo[]>([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');
  const [revokingId, setRevokingId] = useState<string | null>(null);
  const [signingOutAll, setSigningOutAll] = useState(false);

  const loadSessions = useCallback(async (showSpinner: boolean) => {
    if (showSpinner) {
      setLoading(true);
    } else {
      setRefreshing(true);
    }
    setError('');
    try {
      const loaded = await listSessions();
      setSessions(loaded);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load your sessions.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    let active = true;
    void (async () => {
      try {
        const loaded = await listSessions();
        if (active) setSessions(loaded);
      } catch (e) {
        if (active) setError(e instanceof Error ? e.message : 'Could not load your sessions.');
      } finally {
        if (active) setLoading(false);
      }
    })();
    return () => {
      active = false;
    };
  }, []);

  const handleRevoke = async (session: SessionInfo) => {
    const label = deviceLabel(session);
    setError('');
    setMessage('');
    setRevokingId(session.id);
    try {
      await revokeSession(session.id);
      setSessions((current) => current.filter((item) => item.id !== session.id));
      setMessage(`Signed out ${label}.`);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not sign out that session.');
    } finally {
      setRevokingId(null);
    }
  };

  const handleSignOutAll = async () => {
    setError('');
    setMessage('');
    setSigningOutAll(true);
    try {
      await logoutAll();
      void navigate('/sign-in', { replace: true });
    } catch {
      setSigningOutAll(false);
      setError('Could not sign out all devices. Try again.');
    }
  };

  return (
    <section className="page security-page">
      <div className="page-head">
        <div>
          <h1>Security</h1>
          <p className="page-subtitle">
            Review the devices signed in to your account. Sessions end after {IDLE_TIMEOUT_MINUTES}{' '}
            minutes without activity.
          </p>
        </div>
        <div className="page-actions">
          <button
            type="button"
            className="btn btn-secondary"
            disabled={loading || refreshing}
            onClick={() => void loadSessions(false)}
          >
            {refreshing ? 'Refreshing…' : 'Refresh'}
          </button>
          <button
            type="button"
            className="btn btn-secondary"
            disabled={signingOutAll}
            onClick={() => void handleSignOutAll()}
          >
            {signingOutAll ? 'Signing out…' : 'Sign out all devices'}
          </button>
        </div>
      </div>

      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {message ? <p role="status">{message}</p> : null}

      {loading ? (
        <p role="status">Loading sessions…</p>
      ) : sessions.length === 0 ? (
        <p>No active sessions.</p>
      ) : (
        <>
          <p className="page-subtitle">
            {sessions.length} active {sessions.length === 1 ? 'session' : 'sessions'}.
          </p>
          <div className="table-scroll">
            <table aria-label="Active sessions">
              <thead>
                <tr>
                  <th>Device</th>
                  <th>IP address</th>
                  <th>Last used</th>
                  <th>Signed in</th>
                  <th>Expires</th>
                  <th>Action</th>
                </tr>
              </thead>
              <tbody>
                {sessions.map((session) => {
                  const label = deviceLabel(session);
                  return (
                    <tr key={session.id}>
                      <td>
                        <strong>{label}</strong>
                        {session.current ? (
                          <>
                            {' '}
                            <span className="pill">This device</span>
                          </>
                        ) : null}
                        {session.userAgent ? (
                          <div className="page-subtitle security-agent">{session.userAgent}</div>
                        ) : null}
                      </td>
                      <td>{session.ip ?? 'Unknown'}</td>
                      <td>{formatWhen(session.lastUsedAt)}</td>
                      <td>{formatWhen(session.createdAt)}</td>
                      <td>{formatWhen(session.expiresAt)}</td>
                      <td>
                        {session.current ? (
                          <span>Current session</span>
                        ) : (
                          <button
                            type="button"
                            className="btn btn-secondary btn-sm"
                            aria-label={`Sign out ${label}`}
                            disabled={revokingId === session.id}
                            onClick={() => void handleRevoke(session)}
                          >
                            {revokingId === session.id ? 'Signing out…' : 'Sign out'}
                          </button>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        </>
      )}
    </section>
  );
}
