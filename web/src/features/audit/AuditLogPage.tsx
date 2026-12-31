import { useEffect, useState } from 'react';
import { listAuditEvents, type AuditEventView } from '../../api/audit';

export function AuditLogPage() {
  const [items, setItems] = useState<AuditEventView[]>([]);
  const [nextCursor, setNextCursor] = useState<string | null>(null);
  const [action, setAction] = useState('');
  const [entityType, setEntityType] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const load = async (cursor?: string) => {
    setLoading(true);
    setError(null);
    try {
      const page = await listAuditEvents({
        cursor,
        limit: 50,
        action: action.trim() || undefined,
        entityType: entityType.trim() || undefined,
      });
      setItems((current) => (cursor ? [...current, ...page.items] : page.items));
      setNextCursor(page.nextCursor);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load the audit log.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    let active = true;
    listAuditEvents({ limit: 50 })
      .then((page) => {
        if (active) {
          setItems(page.items);
          setNextCursor(page.nextCursor);
          setError(null);
        }
      })
      .catch((e: unknown) => {
        if (active) {
          setError(e instanceof Error ? e.message : 'Could not load the audit log.');
        }
      });
    return () => {
      active = false;
    };
  }, []);

  return (
    <section className="page audit-page">
      <h1>Audit log</h1>
      <form
        className="form-stack audit-filters"
        aria-label="Audit filters"
        onSubmit={(e) => {
          e.preventDefault();
          void load();
        }}
      >
        <label>
          Action
          <input
            name="action"
            type="text"
            placeholder="e.g. USER_DEACTIVATED"
            value={action}
            onChange={(e) => setAction(e.target.value)}
          />
        </label>
        <label>
          Entity type
          <input
            name="entityType"
            type="text"
            placeholder="e.g. user_account"
            value={entityType}
            onChange={(e) => setEntityType(e.target.value)}
          />
        </label>
        <button type="submit" disabled={loading}>
          Apply filters
        </button>
      </form>

      {error ? <p className="error-message">{error}</p> : null}

      <div className="table-scroll">
        <table>
          <thead>
            <tr>
              <th>When</th>
              <th>Actor</th>
              <th>Action</th>
              <th>Entity</th>
              <th>Details</th>
            </tr>
          </thead>
          <tbody>
            {items.map((event) => (
              <tr key={event.id}>
                <td>{event.occurredAt}</td>
                <td>
                  {event.actor.name} ({event.actor.type})
                </td>
                <td>{event.action}</td>
                <td>
                  {event.entityType ?? '—'}
                  {event.entityId ? ` ${event.entityId}` : ''}
                </td>
                <td>{JSON.stringify(event.details)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {nextCursor ? (
        <button
          type="button"
          disabled={loading}
          onClick={() => {
            void load(nextCursor);
          }}
        >
          Load more
        </button>
      ) : null}
    </section>
  );
}
