import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import { listLeads, newIdempotencyKey } from '../../api/leads';
import {
  cancelFollowUp,
  completeFollowUp,
  createFollowUp,
  listFollowUps,
  rescheduleFollowUp,
  type FollowUp,
  type FollowUpView,
  type TaskType,
} from '../../api/scheduling';

const TASK_TYPES: TaskType[] = ['CALL', 'WHATSAPP', 'MEETING', 'SITE_VISIT', 'EMAIL', 'OTHER'];
const VIEWS: { value: FollowUpView; label: string }[] = [
  { value: 'overdue', label: 'Overdue' },
  { value: 'today', label: 'Today' },
  { value: 'upcoming', label: 'Upcoming' },
  { value: 'all', label: 'All' },
];

type ActionKind = 'complete' | 'reschedule' | 'cancel';

function toIso(localDateTime: string): string {
  return new Date(localDateTime).toISOString();
}

export function FollowUpsPage() {
  const [view, setView] = useState<FollowUpView>('today');
  const [tasks, setTasks] = useState<FollowUp[]>([]);
  const [leads, setLeads] = useState<{ id: string; name: string; leadNumber: string }[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  const [leadId, setLeadId] = useState('');
  const [type, setType] = useState<TaskType>('CALL');
  const [dueAt, setDueAt] = useState('');
  const [notes, setNotes] = useState('');
  const [confirmPastDue, setConfirmPastDue] = useState(false);

  const [action, setAction] = useState<{ task: FollowUp; kind: ActionKind } | null>(null);
  const [outcome, setOutcome] = useState('');
  const [outcomeNote, setOutcomeNote] = useState('');
  const [scheduleNext, setScheduleNext] = useState(false);
  const [nextType, setNextType] = useState<TaskType>('CALL');
  const [nextDueAt, setNextDueAt] = useState('');
  const [actionDueAt, setActionDueAt] = useState('');
  const [reason, setReason] = useState('');

  const load = async (nextView: FollowUpView = view) => {
    setLoading(true);
    try {
      const page = await listFollowUps({ view: nextView, size: 50 });
      setTasks(page.items);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load follow-ups.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    let active = true;
    Promise.all([listFollowUps({ view: 'today', size: 50 }), listLeads({ size: 100 })])
      .then(([page, leadPage]) => {
        if (!active) return;
        setTasks(page.items);
        setLeads(
          leadPage.items.map((lead) => ({
            id: lead.id,
            name: lead.name,
            leadNumber: lead.leadNumber,
          })),
        );
        setLeadId((current) => current || (leadPage.items[0]?.id ?? ''));
        setError(null);
      })
      .catch((e: unknown) => {
        if (active) setError(e instanceof Error ? e.message : 'Could not load follow-ups.');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    setError(null);
    setStatus(null);
    try {
      await createFollowUp(
        {
          leadId,
          type,
          dueAt: toIso(dueAt),
          notes: notes || undefined,
          confirmPastDue,
        },
        newIdempotencyKey(),
      );
      setNotes('');
      setDueAt('');
      setConfirmPastDue(false);
      setStatus('Follow-up scheduled.');
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not create the follow-up.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleAction = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!action) return;
    setSubmitting(true);
    setError(null);
    setStatus(null);
    try {
      if (action.kind === 'complete') {
        const result = await completeFollowUp(
          action.task.id,
          {
            outcome,
            note: outcomeNote || undefined,
            scheduleNext: scheduleNext ? { type: nextType, dueAt: toIso(nextDueAt) } : undefined,
          },
          action.task.version,
        );
        setStatus(
          result.nextTask
            ? 'Follow-up completed. The next follow-up is scheduled.'
            : 'Follow-up completed. Schedule the next action for this lead.',
        );
      } else if (action.kind === 'reschedule') {
        await rescheduleFollowUp(
          action.task.id,
          { dueAt: toIso(actionDueAt), reason: reason || undefined },
          action.task.version,
        );
        setStatus('Follow-up rescheduled.');
      } else {
        await cancelFollowUp(action.task.id, reason, action.task.version);
        setStatus('Follow-up cancelled.');
      }
      setAction(null);
      setOutcome('');
      setOutcomeNote('');
      setScheduleNext(false);
      setNextDueAt('');
      setActionDueAt('');
      setReason('');
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'The action failed.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page follow-ups-page">
      <h1>Follow-ups</h1>
      <p role="group" aria-label="Follow-up view" className="action-row">
        {VIEWS.map((item) => (
          <button
            key={item.value}
            type="button"
            aria-pressed={view === item.value}
            onClick={() => {
              setView(item.value);
              void load(item.value);
            }}
          >
            {item.label}
          </button>
        ))}
      </p>

      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {status ? <p role="status">{status}</p> : null}

      <h2>Schedule a follow-up</h2>
      {leads.length === 0 ? (
        <p>
          No leads yet. <Link to="/leads">Add a lead first</Link>.
        </p>
      ) : (
        <form
          className="form-stack"
          aria-label="Schedule follow-up"
          onSubmit={(e) => void handleCreate(e)}
        >
          <label>
            Lead
            <select
              name="leadId"
              value={leadId}
              onChange={(e) => setLeadId(e.target.value)}
              required
            >
              {leads.map((lead) => (
                <option key={lead.id} value={lead.id}>
                  {lead.leadNumber} {lead.name}
                </option>
              ))}
            </select>
          </label>
          <label>
            Type
            <select name="type" value={type} onChange={(e) => setType(e.target.value as TaskType)}>
              {TASK_TYPES.map((item) => (
                <option key={item} value={item}>
                  {item}
                </option>
              ))}
            </select>
          </label>
          <label>
            Due time
            <input
              name="dueAt"
              type="datetime-local"
              value={dueAt}
              onChange={(e) => setDueAt(e.target.value)}
              required
            />
          </label>
          <label>
            Notes
            <textarea name="notes" value={notes} onChange={(e) => setNotes(e.target.value)} />
          </label>
          <label>
            <input
              type="checkbox"
              name="confirmPastDue"
              checked={confirmPastDue}
              onChange={(e) => setConfirmPastDue(e.target.checked)}
            />
            Confirm a past due time
          </label>
          <button type="submit" disabled={submitting}>
            Schedule follow-up
          </button>
        </form>
      )}

      <h2>Follow-up list</h2>
      {loading ? <p role="status">Loading follow-ups…</p> : null}
      {!loading && tasks.length === 0 ? (
        <p>No follow-ups in this view. Schedule one above or change the view.</p>
      ) : null}
      {tasks.length > 0 ? (
        <div className="table-scroll">
          <table>
            <thead>
              <tr>
                <th>Lead</th>
                <th>Type</th>
                <th>Due</th>
                <th>Status</th>
                <th>Assignee</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {tasks.map((task) => (
                <tr key={task.id}>
                  <td>
                    <Link to={`/leads/${task.lead.id}`}>
                      {task.lead.leadNumber} {task.lead.name}
                    </Link>
                  </td>
                  <td>{task.type}</td>
                  <td>{new Date(task.dueAt).toLocaleString()}</td>
                  <td>
                    {task.status}
                    {task.outcome ? `: ${task.outcome}` : ''}
                    {task.cancelledReason ? `: ${task.cancelledReason}` : ''}
                  </td>
                  <td>{task.assignee.name}</td>
                  <td className="action-row">
                    {task.status === 'OPEN' ? (
                      <>
                        <button
                          type="button"
                          onClick={() => {
                            setAction({ task, kind: 'complete' });
                            setError(null);
                            setStatus(null);
                          }}
                        >
                          Complete
                        </button>
                        <button
                          type="button"
                          onClick={() => {
                            setAction({ task, kind: 'reschedule' });
                            setError(null);
                            setStatus(null);
                          }}
                        >
                          Reschedule
                        </button>
                        <button
                          type="button"
                          onClick={() => {
                            setAction({ task, kind: 'cancel' });
                            setError(null);
                            setStatus(null);
                          }}
                        >
                          Cancel
                        </button>
                      </>
                    ) : null}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : null}

      {action?.kind === 'complete' ? (
        <form
          className="form-stack"
          aria-label="Complete follow-up"
          onSubmit={(e) => void handleAction(e)}
        >
          <h2>
            Complete follow-up for {action.task.lead.name} ({action.task.type})
          </h2>
          <label>
            Outcome
            <input
              name="outcome"
              value={outcome}
              onChange={(e) => setOutcome(e.target.value)}
              required
            />
          </label>
          <label>
            Note
            <textarea
              name="outcomeNote"
              value={outcomeNote}
              onChange={(e) => setOutcomeNote(e.target.value)}
            />
          </label>
          <label>
            <input
              type="checkbox"
              name="scheduleNext"
              checked={scheduleNext}
              onChange={(e) => setScheduleNext(e.target.checked)}
            />
            Schedule the next follow-up
          </label>
          {scheduleNext ? (
            <>
              <label>
                Next type
                <select
                  name="nextType"
                  value={nextType}
                  onChange={(e) => setNextType(e.target.value as TaskType)}
                >
                  {TASK_TYPES.map((item) => (
                    <option key={item} value={item}>
                      {item}
                    </option>
                  ))}
                </select>
              </label>
              <label>
                Next due time
                <input
                  name="nextDueAt"
                  type="datetime-local"
                  value={nextDueAt}
                  onChange={(e) => setNextDueAt(e.target.value)}
                  required
                />
              </label>
            </>
          ) : null}
          <p className="action-row">
            <button type="submit" disabled={submitting}>
              Complete task
            </button>
            <button type="button" onClick={() => setAction(null)}>
              Close
            </button>
          </p>
        </form>
      ) : null}

      {action?.kind === 'reschedule' ? (
        <form
          className="form-stack"
          aria-label="Reschedule follow-up"
          onSubmit={(e) => void handleAction(e)}
        >
          <h2>Reschedule follow-up for {action.task.lead.name}</h2>
          <label>
            New due time
            <input
              name="actionDueAt"
              type="datetime-local"
              value={actionDueAt}
              onChange={(e) => setActionDueAt(e.target.value)}
              required
            />
          </label>
          <label>
            Reason
            <input name="reason" value={reason} onChange={(e) => setReason(e.target.value)} />
          </label>
          <p className="action-row">
            <button type="submit" disabled={submitting}>
              Save new time
            </button>
            <button type="button" onClick={() => setAction(null)}>
              Close
            </button>
          </p>
        </form>
      ) : null}

      {action?.kind === 'cancel' ? (
        <form
          className="form-stack"
          aria-label="Cancel follow-up"
          onSubmit={(e) => void handleAction(e)}
        >
          <h2>Cancel follow-up for {action.task.lead.name}</h2>
          <label>
            Reason
            <input
              name="reason"
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              required
            />
          </label>
          <p className="action-row">
            <button type="submit" disabled={submitting}>
              Cancel task
            </button>
            <button type="button" onClick={() => setAction(null)}>
              Close
            </button>
          </p>
        </form>
      ) : null}
    </section>
  );
}
