import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import { LeadBoard } from './LeadBoard';
import {
  checkDuplicate,
  createLead,
  listLeads,
  listSources,
  listStages,
  newIdempotencyKey,
  type DuplicateCheckResult,
  type LeadListItem,
  type LeadPriority,
  type NamedItem,
  type StageView,
} from '../../api/leads';

const PRIORITIES: LeadPriority[] = ['LOW', 'MEDIUM', 'HIGH', 'URGENT'];

export function LeadsPage() {
  const [leads, setLeads] = useState<LeadListItem[]>([]);
  const [sources, setSources] = useState<NamedItem[]>([]);
  const [stages, setStages] = useState<StageView[]>([]);
  const [totalPages, setTotalPages] = useState(0);
  const [page, setPage] = useState(0);
  const [q, setQ] = useState('');
  const [priority, setPriority] = useState('');
  const [stageId, setStageId] = useState('');
  const [archived, setArchived] = useState(false);
  const [view, setView] = useState<'list' | 'board'>('list');
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  const [showForm, setShowForm] = useState(false);
  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [sourceId, setSourceId] = useState('');
  const [email, setEmail] = useState('');
  const [location, setLocation] = useState('');
  const [formPriority, setFormPriority] = useState<LeadPriority>('MEDIUM');
  const [notes, setNotes] = useState('');
  const [doNotContact, setDoNotContact] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [duplicate, setDuplicate] = useState<DuplicateCheckResult | null>(null);
  const [idempotencyKey, setIdempotencyKey] = useState('');
  const [createdId, setCreatedId] = useState<string | null>(null);

  const load = async (nextPage = page) => {
    setLoading(true);
    try {
      const result = await listLeads({
        page: nextPage,
        size: 20,
        q: q || undefined,
        priority: (priority || undefined) as LeadPriority | undefined,
        stageId: stageId || undefined,
        archived,
      });
      setLeads(result.items);
      setTotalPages(result.page.totalPages);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load leads.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    let active = true;
    Promise.all([listLeads({ page: 0, size: 20 }), listSources(), listStages()])
      .then(([result, sourceList, stageList]) => {
        if (!active) return;
        setLeads(result.items);
        setTotalPages(result.page.totalPages);
        setSources(sourceList);
        setStages(stageList);
        setSourceId((current) => current || (sourceList[0]?.id ?? ''));
        setError(null);
      })
      .catch((e: unknown) => {
        if (active) setError(e instanceof Error ? e.message : 'Could not load leads.');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    setPage(0);
    void load(0);
  };

  const resetForm = () => {
    setName('');
    setPhone('');
    setEmail('');
    setLocation('');
    setFormPriority('MEDIUM');
    setNotes('');
    setDoNotContact(false);
    setDuplicate(null);
    setIdempotencyKey('');
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setCreatedId(null);

    if (!duplicate) {
      try {
        const result = await checkDuplicate({
          phone: phone || undefined,
          email: email || undefined,
        });
        if (result.duplicateExists) {
          setDuplicate(result);
          setIdempotencyKey(newIdempotencyKey());
          return;
        }
      } catch {
        // The duplicate check is a warning only. Continue with the create.
      }
    }

    setSubmitting(true);
    try {
      const key = idempotencyKey || newIdempotencyKey();
      const created = await createLead(
        {
          name,
          phone,
          sourceId,
          email: email || undefined,
          location: location || undefined,
          priority: formPriority,
          notes: notes || undefined,
          doNotContact,
        },
        key,
      );
      setCreatedId(created.id);
      setShowForm(false);
      resetForm();
      await load(0);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not create the lead.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page leads-page">
      <h1>Leads</h1>
      <p className="action-row">
        <button
          type="button"
          onClick={() => {
            setShowForm((value) => !value);
            setError(null);
            setCreatedId(null);
          }}
        >
          {showForm ? 'Close form' : 'Add lead'}
        </button>
        <span role="group" aria-label="Leads view">
          View:{' '}
          <button type="button" aria-pressed={view === 'board'} onClick={() => setView('board')}>
            Board
          </button>
          <button type="button" aria-pressed={view === 'list'} onClick={() => setView('list')}>
            List
          </button>
        </span>
      </p>

      {showForm ? (
        <form className="form-stack" aria-label="Add lead" onSubmit={(e) => void handleSubmit(e)}>
          <label>
            Name
            <input name="name" value={name} onChange={(e) => setName(e.target.value)} required />
          </label>
          <label>
            Phone
            <input
              name="phone"
              value={phone}
              onChange={(e) => {
                setPhone(e.target.value);
                setDuplicate(null);
              }}
              required
            />
          </label>
          <label>
            Source
            <select
              name="sourceId"
              value={sourceId}
              onChange={(e) => setSourceId(e.target.value)}
              required
            >
              <option value="">Choose a source</option>
              {sources
                .filter((source) => source.active)
                .map((source) => (
                  <option key={source.id} value={source.id}>
                    {source.name}
                  </option>
                ))}
            </select>
          </label>
          <label>
            Email
            <input
              name="email"
              type="email"
              value={email}
              onChange={(e) => {
                setEmail(e.target.value);
                setDuplicate(null);
              }}
            />
          </label>
          <label>
            Location
            <input name="location" value={location} onChange={(e) => setLocation(e.target.value)} />
          </label>
          <label>
            Priority
            <select
              name="priority"
              value={formPriority}
              onChange={(e) => setFormPriority(e.target.value as LeadPriority)}
            >
              {PRIORITIES.map((item) => (
                <option key={item} value={item}>
                  {item}
                </option>
              ))}
            </select>
          </label>
          <label>
            Notes
            <textarea name="notes" value={notes} onChange={(e) => setNotes(e.target.value)} />
          </label>
          <label>
            <input
              type="checkbox"
              name="doNotContact"
              checked={doNotContact}
              onChange={(e) => setDoNotContact(e.target.checked)}
            />
            Do not contact
          </label>
          {duplicate ? (
            <div role="alert" className="warning-message">
              <p>A possible duplicate exists. Save again to keep this lead anyway.</p>
              {duplicate.matches.length > 0 ? (
                <ul>
                  {duplicate.matches.map((match) => (
                    <li key={match.leadId}>
                      {match.leadNumber} {match.name} ({match.matchedOn ?? 'match'})
                    </li>
                  ))}
                </ul>
              ) : (
                <p>{duplicate.outOfScopeCount} other lead(s) matched outside your scope.</p>
              )}
            </div>
          ) : null}
          <button type="submit" disabled={submitting}>
            {submitting ? 'Saving…' : duplicate ? 'Save anyway' : 'Save lead'}
          </button>
        </form>
      ) : null}

      {createdId ? (
        <p role="status">
          Lead saved. <Link to={`/leads/${createdId}`}>Open the lead</Link>
        </p>
      ) : null}

      {view === 'board' ? <LeadBoard /> : null}

      {view === 'list' ? (
        <>
          <form className="filter-row" aria-label="Search leads" onSubmit={handleSearch}>
            <label>
              Search
              <input
                name="q"
                value={q}
                onChange={(e) => setQ(e.target.value)}
                placeholder="Name, phone, email or number"
              />
            </label>
            <label>
              Stage
              <select name="stageId" value={stageId} onChange={(e) => setStageId(e.target.value)}>
                <option value="">All stages</option>
                {stages.map((stage) => (
                  <option key={stage.id} value={stage.id}>
                    {stage.name}
                  </option>
                ))}
              </select>
            </label>
            <label>
              Priority
              <select
                name="priority"
                value={priority}
                onChange={(e) => setPriority(e.target.value)}
              >
                <option value="">All priorities</option>
                {PRIORITIES.map((item) => (
                  <option key={item} value={item}>
                    {item}
                  </option>
                ))}
              </select>
            </label>
            <label>
              <input
                type="checkbox"
                name="archived"
                checked={archived}
                onChange={(e) => setArchived(e.target.checked)}
              />
              Include archived
            </label>
            <button type="submit">Search</button>
          </form>

          {error ? <p className="error-message">{error}</p> : null}
          {loading ? <p role="status">Loading leads…</p> : null}
          {!loading && leads.length === 0 ? (
            <p>No leads found. Change the filters or add a lead.</p>
          ) : null}
          {leads.length > 0 ? (
            <table>
              <thead>
                <tr>
                  <th>Number</th>
                  <th>Name</th>
                  <th>Phone</th>
                  <th>Stage</th>
                  <th>Priority</th>
                  <th>Assigned</th>
                </tr>
              </thead>
              <tbody>
                {leads.map((lead) => (
                  <tr key={lead.id}>
                    <td>{lead.leadNumber}</td>
                    <td>
                      <Link to={`/leads/${lead.id}`}>{lead.name}</Link>
                    </td>
                    <td>
                      {lead.phone}
                      {lead.doNotContact ? ' (do not contact)' : ''}
                    </td>
                    <td>{lead.stage.name}</td>
                    <td>{lead.priority}</td>
                    <td>{lead.assignedUser?.name ?? 'Unassigned'}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : null}
          {totalPages > 1 ? (
            <p className="pagination">
              <button
                type="button"
                disabled={page === 0}
                onClick={() => {
                  const next = page - 1;
                  setPage(next);
                  void load(next);
                }}
              >
                Previous
              </button>
              <span>
                Page {page + 1} of {totalPages}
              </span>
              <button
                type="button"
                disabled={page + 1 >= totalPages}
                onClick={() => {
                  const next = page + 1;
                  setPage(next);
                  void load(next);
                }}
              >
                Next
              </button>
            </p>
          ) : null}
        </>
      ) : null}
    </section>
  );
}
