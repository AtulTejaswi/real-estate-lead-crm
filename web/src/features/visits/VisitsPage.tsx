import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import { getMe, type MeResponse } from '../../api/auth';
import { listLeads, newIdempotencyKey } from '../../api/leads';
import { listProperties, type PropertyResponse } from '../../api/properties';
import { listUsers } from '../../api/users';
import {
  ApiError,
  createSiteVisit,
  listSiteVisits,
  recordVisitOutcome,
  type SiteVisit,
  type VisitOutcome,
} from '../../api/scheduling';

const OUTCOMES: { value: VisitOutcome; label: string }[] = [
  { value: 'COMPLETED', label: 'Completed' },
  { value: 'NO_SHOW', label: 'No-show' },
  { value: 'CANCELLED', label: 'Cancelled' },
  { value: 'RESCHEDULED', label: 'Rescheduled' },
];

function toIso(localDateTime: string): string {
  return new Date(localDateTime).toISOString();
}

export function VisitsPage() {
  const [visits, setVisits] = useState<SiteVisit[]>([]);
  const [leads, setLeads] = useState<{ id: string; name: string; leadNumber: string }[]>([]);
  const [properties, setProperties] = useState<PropertyResponse[]>([]);
  const [propertyId, setPropertyId] = useState('');
  const [agents, setAgents] = useState<{ id: string; name: string }[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  const [leadId, setLeadId] = useState('');
  const [agentId, setAgentId] = useState('');
  const [scheduledAt, setScheduledAt] = useState('');
  const [location, setLocation] = useState('');
  const [notes, setNotes] = useState('');
  const [overlapWarning, setOverlapWarning] = useState<string | null>(null);
  const [pendingOverlapKey, setPendingOverlapKey] = useState('');

  const [outcomeVisit, setOutcomeVisit] = useState<SiteVisit | null>(null);
  const [outcome, setOutcome] = useState<VisitOutcome>('COMPLETED');
  const [feedback, setFeedback] = useState('');
  const [rescheduledAt, setRescheduledAt] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const page = await listSiteVisits({ size: 50 });
      setVisits(page.items);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load site visits.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    let active = true;
    Promise.all([
      listSiteVisits({ size: 50 }),
      listLeads({ size: 100 }),
      listProperties({ size: 100 }),
    ])
      .then(([page, leadPage, propertyPage]) => {
        if (!active) return;
        setVisits(page.items);
        setLeads(
          leadPage.items.map((lead) => ({
            id: lead.id,
            name: lead.name,
            leadNumber: lead.leadNumber,
          })),
        );
        setProperties(propertyPage.items);
        setLeadId((current) => current || (leadPage.items[0]?.id ?? ''));
        setError(null);
      })
      .catch((e: unknown) => {
        if (active) setError(e instanceof Error ? e.message : 'Could not load site visits.');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    // Agents cannot list users, so they schedule visits for themselves.
    void (async () => {
      try {
        const me: MeResponse = await getMe();
        if (!active) return;
        if (me.role === 'AGENT') {
          setAgents([{ id: me.id, name: me.name }]);
          setAgentId(me.id);
          return;
        }
        const page = await listUsers({ size: 100 });
        if (!active) return;
        const activeUsers = page.items
          .filter((user) => user.status === 'ACTIVE')
          .map((user) => ({ id: user.id, name: user.name }));
        setAgents(activeUsers);
        setAgentId((current) => current || (activeUsers[0]?.id ?? ''));
      } catch {
        if (active) setAgents([]);
      }
    })();
    return () => {
      active = false;
    };
  }, []);

  const submitCreate = async (confirmOverlap: boolean, key: string) => {
    setSubmitting(true);
    setError(null);
    setStatus(null);
    try {
      await createSiteVisit(
        {
          leadId,
          propertyId: propertyId || undefined,
          agentId,
          scheduledAt: toIso(scheduledAt),
          location,
          notes: notes || undefined,
          confirmOverlap,
        },
        key,
      );
      setOverlapWarning(null);
      setPendingOverlapKey('');
      setScheduledAt('');
      setLocation('');
      setNotes('');
      setStatus('Site visit scheduled.');
      await load();
    } catch (err) {
      if (err instanceof ApiError && err.code === 'AGENT_TIME_OVERLAP') {
        setOverlapWarning(
          'The agent has another visit at this time. Check the time or schedule anyway.',
        );
        setPendingOverlapKey(key);
      } else {
        setError(err instanceof Error ? err.message : 'Could not schedule the visit.');
      }
    } finally {
      setSubmitting(false);
    }
  };

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    setOverlapWarning(null);
    await submitCreate(false, newIdempotencyKey());
  };

  const handleOutcome = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!outcomeVisit) return;
    setSubmitting(true);
    setError(null);
    setStatus(null);
    try {
      await recordVisitOutcome(
        outcomeVisit.id,
        {
          outcome,
          feedback: feedback || undefined,
          rescheduledAt: outcome === 'RESCHEDULED' ? toIso(rescheduledAt) : undefined,
        },
        outcomeVisit.version,
      );
      setOutcomeVisit(null);
      setFeedback('');
      setRescheduledAt('');
      setStatus('Visit outcome recorded.');
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not record the outcome.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page visits-page">
      <h1>Visits</h1>
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {status ? <p role="status">{status}</p> : null}

      <h2>Schedule a site visit</h2>
      {leads.length === 0 ? (
        <p>
          No leads yet. <Link to="/leads">Add a lead first</Link>.
        </p>
      ) : (
        <form
          className="form-stack"
          aria-label="Schedule site visit"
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
          {agents.length > 0 ? (
            <label>
              Agent
              <select
                name="agentId"
                value={agentId}
                onChange={(e) => setAgentId(e.target.value)}
                required
              >
                {agents.map((agent) => (
                  <option key={agent.id} value={agent.id}>
                    {agent.name}
                  </option>
                ))}
              </select>
            </label>
          ) : (
            <label>
              Agent ID
              <input
                name="agentId"
                value={agentId}
                onChange={(e) => setAgentId(e.target.value)}
                required
              />
            </label>
          )}
          <label>
            Property
            <select
              name="propertyId"
              value={propertyId}
              onChange={(e) => setPropertyId(e.target.value)}
            >
              <option value="">None</option>
              {properties.map((property) => (
                <option key={property.id} value={property.id}>
                  {property.name}
                </option>
              ))}
            </select>
          </label>
          <label>
            Time
            <input
              name="scheduledAt"
              type="datetime-local"
              value={scheduledAt}
              onChange={(e) => setScheduledAt(e.target.value)}
              required
            />
          </label>
          <label>
            Location
            <input
              name="location"
              value={location}
              onChange={(e) => setLocation(e.target.value)}
              required
            />
          </label>
          <label>
            Notes
            <textarea name="notes" value={notes} onChange={(e) => setNotes(e.target.value)} />
          </label>
          {overlapWarning ? (
            <div role="alert" className="warning-message">
              <p>{overlapWarning}</p>
              <button
                type="button"
                disabled={submitting}
                onClick={() => void submitCreate(true, pendingOverlapKey)}
              >
                Schedule anyway
              </button>
            </div>
          ) : null}
          <button type="submit" disabled={submitting}>
            Schedule visit
          </button>
        </form>
      )}

      <h2>Visit list</h2>
      {loading ? <p role="status">Loading visits…</p> : null}
      {!loading && visits.length === 0 ? <p>No site visits yet. Schedule one above.</p> : null}
      {visits.length > 0 ? (
        <div className="table-scroll">
          <table>
            <thead>
              <tr>
                <th>Lead</th>
                <th>Property</th>
                <th>Agent</th>
                <th>Time</th>
                <th>Location</th>
                <th>Status</th>
                <th>Feedback</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {visits.map((visit) => (
                <tr key={visit.id}>
                  <td>
                    <Link to={`/leads/${visit.lead.id}`}>
                      {visit.lead.leadNumber} {visit.lead.name}
                    </Link>
                  </td>
                  <td>{visit.property?.name ?? ''}</td>
                  <td>{visit.agent.name}</td>
                  <td>{new Date(visit.scheduledAt).toLocaleString()}</td>
                  <td>{visit.location}</td>
                  <td>{visit.status}</td>
                  <td>{visit.feedback ?? ''}</td>
                  <td>
                    {visit.status === 'SCHEDULED' || visit.status === 'RESCHEDULED' ? (
                      <button
                        type="button"
                        onClick={() => {
                          setOutcomeVisit(visit);
                          setOutcome('COMPLETED');
                          setFeedback('');
                          setRescheduledAt('');
                          setError(null);
                          setStatus(null);
                        }}
                      >
                        Record outcome
                      </button>
                    ) : null}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : null}

      {outcomeVisit ? (
        <form
          className="form-stack"
          aria-label="Record visit outcome"
          onSubmit={(e) => void handleOutcome(e)}
        >
          <h2>
            Record outcome for {outcomeVisit.lead.name} at {outcomeVisit.location}
          </h2>
          <label>
            Outcome
            <select
              name="outcome"
              value={outcome}
              onChange={(e) => setOutcome(e.target.value as VisitOutcome)}
            >
              {OUTCOMES.map((item) => (
                <option key={item.value} value={item.value}>
                  {item.label}
                </option>
              ))}
            </select>
          </label>
          {outcome === 'RESCHEDULED' ? (
            <label>
              New time
              <input
                name="rescheduledAt"
                type="datetime-local"
                value={rescheduledAt}
                onChange={(e) => setRescheduledAt(e.target.value)}
                required
              />
            </label>
          ) : null}
          <label>
            Feedback
            <textarea
              name="feedback"
              value={feedback}
              onChange={(e) => setFeedback(e.target.value)}
            />
          </label>
          <p className="action-row">
            <button type="submit" disabled={submitting}>
              Save outcome
            </button>
            <button type="button" onClick={() => setOutcomeVisit(null)}>
              Close
            </button>
          </p>
        </form>
      ) : null}
    </section>
  );
}
