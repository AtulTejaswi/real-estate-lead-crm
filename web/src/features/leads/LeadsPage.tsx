import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import { LeadBoard } from './LeadBoard';
import { getMe } from '../../api/auth';
import { listUsers } from '../../api/users';
import {
  checkDuplicate,
  createLead,
  listLeads,
  listSources,
  listStages,
  listTags,
  newIdempotencyKey,
  type DuplicateCheckResult,
  type LeadListItem,
  type LeadPriority,
  type NamedItem,
  type StageView,
} from '../../api/leads';
import {
  bulkLeads,
  createExport,
  createSavedView,
  deleteSavedView,
  getExport,
  listSavedViews,
  mergeLead,
  type BulkAction,
  type BulkRequest,
  type ExportJob,
  type SavedView,
} from '../../api/phase7';

const PRIORITIES: LeadPriority[] = ['LOW', 'MEDIUM', 'HIGH', 'URGENT'];

function currentFilters(
  q: string,
  priority: string,
  stageId: string,
  archived: boolean,
): Record<string, unknown> {
  return {
    ...(q ? { q } : {}),
    ...(priority ? { priority } : {}),
    ...(stageId ? { stageId } : {}),
    ...(archived ? { archived: true } : {}),
  };
}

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
  const [notice, setNotice] = useState<string | null>(null);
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

  const [role, setRole] = useState<string | null>(null);
  const [users, setUsers] = useState<{ id: string; name: string; status: string }[]>([]);
  const [tags, setTags] = useState<NamedItem[]>([]);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [bulkAction, setBulkAction] = useState<BulkAction>('ASSIGN');
  const [bulkAssignee, setBulkAssignee] = useState('');
  const [bulkStage, setBulkStage] = useState('');
  const [bulkTag, setBulkTag] = useState('');
  const [bulkReason, setBulkReason] = useState('');
  const [mergeKeepId, setMergeKeepId] = useState('');
  const [bulkBusy, setBulkBusy] = useState(false);
  const [savedViews, setSavedViews] = useState<SavedView[]>([]);
  const [viewName, setViewName] = useState('');
  const [exportJob, setExportJob] = useState<ExportJob | null>(null);
  const [exporting, setExporting] = useState(false);

  const canManage = role === 'ADMIN' || role === 'MANAGER';

  const load = async (
    nextPage = page,
    overrides?: { q?: string; priority?: string; stageId?: string; archived?: boolean },
  ) => {
    setLoading(true);
    try {
      const nextQ = overrides?.q ?? q;
      const nextPriority = overrides?.priority ?? priority;
      const nextStageId = overrides?.stageId ?? stageId;
      const nextArchived = overrides?.archived ?? archived;
      const result = await listLeads({
        page: nextPage,
        size: 20,
        q: nextQ || undefined,
        priority: (nextPriority || undefined) as LeadPriority | undefined,
        stageId: nextStageId || undefined,
        archived: nextArchived,
      });
      setLeads(result.items);
      setTotalPages(result.page.totalPages);
      setSelectedIds([]);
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

  useEffect(() => {
    let active = true;
    getMe()
      .then((me) => {
        if (!active) return;
        setRole(me.role);
        if (me.role === 'ADMIN' || me.role === 'MANAGER') {
          void Promise.allSettled([listUsers({ size: 100 }), listTags()]).then(
            ([userResult, tagResult]) => {
              if (!active) return;
              if (userResult.status === 'fulfilled') setUsers(userResult.value.items);
              if (tagResult.status === 'fulfilled') setTags(tagResult.value);
            },
          );
        }
      })
      .catch(() => {
        // Role is optional for list browsing.
      });
    listSavedViews('LEADS')
      .then((list) => {
        if (active) setSavedViews(Array.isArray(list) ? list : []);
      })
      .catch(() => {
        if (active) setSavedViews([]);
      });
    return () => {
      active = false;
    };
  }, []);

  const exportJobId = exportJob?.id;
  const exportStatus = exportJob?.status;
  useEffect(() => {
    if (!exportJobId || (exportStatus !== 'QUEUED' && exportStatus !== 'RUNNING')) return;
    let active = true;
    const timer = window.setTimeout(() => {
      void getExport(exportJobId)
        .then((job) => {
          if (!active) return;
          setExportJob(job);
          if (job.status === 'COMPLETED') setNotice('Export ready.');
          if (job.status === 'FAILED') setError(job.failureReason ?? 'The export failed.');
        })
        .catch(() => {
          // Next poll tries again.
        });
    }, 1000);
    return () => {
      active = false;
      window.clearTimeout(timer);
    };
  }, [exportJobId, exportStatus]);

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

  const handleSaveView = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setNotice(null);
    try {
      const created = await createSavedView({
        name: viewName,
        resource: 'LEADS',
        filters: currentFilters(q, priority, stageId, archived),
      });
      setSavedViews((current) => [...current, created]);
      setViewName('');
      setNotice('Saved view created.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not save the view.');
    }
  };

  const handleApplyView = (saved: SavedView) => {
    const filters = saved.filters as {
      q?: unknown;
      priority?: unknown;
      stageId?: unknown;
      archived?: unknown;
    };
    const nextQ = typeof filters.q === 'string' ? filters.q : '';
    const nextPriority = typeof filters.priority === 'string' ? filters.priority : '';
    const nextStageId = typeof filters.stageId === 'string' ? filters.stageId : '';
    const nextArchived = filters.archived === true;
    setQ(nextQ);
    setPriority(nextPriority);
    setStageId(nextStageId);
    setArchived(nextArchived);
    setPage(0);
    void load(0, {
      q: nextQ,
      priority: nextPriority,
      stageId: nextStageId,
      archived: nextArchived,
    });
  };

  const handleDeleteView = async (saved: SavedView) => {
    setError(null);
    try {
      await deleteSavedView(saved.id);
      setSavedViews((current) => current.filter((item) => item.id !== saved.id));
      setNotice('Saved view deleted.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not delete the view.');
    }
  };

  const handleExport = async () => {
    setExporting(true);
    setError(null);
    setNotice(null);
    try {
      const created = await createExport(
        { resource: 'LEADS', filters: currentFilters(q, priority, stageId, archived) },
        newIdempotencyKey(),
      );
      setExportJob(created);
      setNotice(created.status === 'COMPLETED' ? 'Export ready.' : 'Export queued.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not start the export.');
    } finally {
      setExporting(false);
    }
  };

  const toggleSelected = (id: string, checked: boolean) => {
    setSelectedIds((current) =>
      checked ? [...current, id] : current.filter((item) => item !== id),
    );
  };

  const handleBulk = async (e: React.FormEvent) => {
    e.preventDefault();
    if (selectedIds.length === 0) return;
    setBulkBusy(true);
    setError(null);
    setNotice(null);
    try {
      const body: BulkRequest = { action: bulkAction, leadIds: selectedIds };
      if (bulkAction === 'ASSIGN') body.assigneeId = bulkAssignee || null;
      if (bulkAction === 'CHANGE_STAGE') body.stageId = bulkStage;
      if (bulkAction === 'ADD_TAGS' || bulkAction === 'REMOVE_TAGS') {
        body.tagIds = bulkTag ? [bulkTag] : [];
      }
      if (bulkReason) body.reason = bulkReason;
      const result = await bulkLeads(body, newIdempotencyKey());
      setNotice(`Bulk action finished: ${result.succeeded} succeeded, ${result.failed} failed.`);
      await load(page);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not run the bulk action.');
    } finally {
      setBulkBusy(false);
    }
  };

  const handleMerge = async (e: React.FormEvent) => {
    e.preventDefault();
    if (selectedIds.length !== 2 || !mergeKeepId) return;
    const sourceId = selectedIds.find((id) => id !== mergeKeepId);
    if (!sourceId) return;
    setBulkBusy(true);
    setError(null);
    setNotice(null);
    try {
      await mergeLead(sourceId, mergeKeepId, newIdempotencyKey());
      setNotice('Duplicate lead merged.');
      setMergeKeepId('');
      await load(page);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not merge the leads.');
    } finally {
      setBulkBusy(false);
    }
  };

  const selectedLeads = leads.filter((lead) => selectedIds.includes(lead.id));
  const activeStages = stages.filter((stage) => stage.active);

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
        {canManage ? (
          <button type="button" disabled={exporting} onClick={() => void handleExport()}>
            {exporting ? 'Starting export…' : 'Export CSV'}
          </button>
        ) : null}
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

          <h2>Saved views</h2>
          <form
            className="filter-row"
            aria-label="Save current view"
            onSubmit={(e) => void handleSaveView(e)}
          >
            <label>
              View name
              <input
                name="viewName"
                value={viewName}
                onChange={(e) => setViewName(e.target.value)}
                required
              />
            </label>
            <button type="submit">Save view</button>
          </form>
          {savedViews.length === 0 ? (
            <p>No saved views yet.</p>
          ) : (
            <ul aria-label="Saved views">
              {savedViews.map((saved) => (
                <li key={saved.id}>
                  {saved.name}{' '}
                  <button type="button" onClick={() => handleApplyView(saved)}>
                    Apply
                  </button>
                  <button type="button" onClick={() => void handleDeleteView(saved)}>
                    Delete
                  </button>
                </li>
              ))}
            </ul>
          )}

          {error ? <p className="error-message">{error}</p> : null}
          {notice ? <p role="status">{notice}</p> : null}
          {exportJob && exportJob.status === 'COMPLETED' && exportJob.downloadUrl ? (
            <p>
              Export ready.{' '}
              <a
                href={exportJob.downloadUrl}
                className="button-link"
                target="_blank"
                rel="noreferrer"
              >
                Download export
              </a>
            </p>
          ) : null}
          {loading ? <p role="status">Loading leads…</p> : null}
          {!loading && leads.length === 0 ? (
            <p>No leads found. Change the filters or add a lead.</p>
          ) : null}
          {leads.length > 0 ? (
            <>
              {canManage ? (
                <p>
                  <label>
                    <input type="checkbox" name="selectAll" checked={false} readOnly />
                    Select leads below for bulk actions.
                  </label>
                </p>
              ) : null}
              <div className="table-scroll">
                <table>
                  <thead>
                    <tr>
                      {canManage ? <th>Select</th> : null}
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
                        {canManage ? (
                          <td>
                            <input
                              type="checkbox"
                              aria-label={`Select ${lead.name}`}
                              checked={selectedIds.includes(lead.id)}
                              onChange={(e) => toggleSelected(lead.id, e.target.checked)}
                            />
                          </td>
                        ) : null}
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
              </div>
            </>
          ) : null}

          {canManage && selectedIds.length > 0 ? (
            <>
              <h2>Bulk actions</h2>
              <form
                className="form-stack"
                aria-label="Bulk actions"
                onSubmit={(e) => void handleBulk(e)}
              >
                <p>{selectedIds.length} selected.</p>
                <label>
                  Action
                  <select
                    name="bulkAction"
                    value={bulkAction}
                    onChange={(e) => setBulkAction(e.target.value as BulkAction)}
                  >
                    <option value="ASSIGN">Assign</option>
                    <option value="CHANGE_STAGE">Change stage</option>
                    <option value="ADD_TAGS">Add tags</option>
                    <option value="REMOVE_TAGS">Remove tags</option>
                  </select>
                </label>
                {bulkAction === 'ASSIGN' ? (
                  <label>
                    Assignee
                    <select
                      name="bulkAssignee"
                      value={bulkAssignee}
                      onChange={(e) => setBulkAssignee(e.target.value)}
                    >
                      <option value="">Unassigned</option>
                      {users
                        .filter((user) => user.status === 'ACTIVE')
                        .map((user) => (
                          <option key={user.id} value={user.id}>
                            {user.name}
                          </option>
                        ))}
                    </select>
                  </label>
                ) : null}
                {bulkAction === 'CHANGE_STAGE' ? (
                  <label>
                    Stage
                    <select
                      name="bulkStage"
                      value={bulkStage}
                      onChange={(e) => setBulkStage(e.target.value)}
                      required
                    >
                      <option value="">Choose a stage</option>
                      {activeStages.map((stage) => (
                        <option key={stage.id} value={stage.id}>
                          {stage.name}
                        </option>
                      ))}
                    </select>
                  </label>
                ) : null}
                {bulkAction === 'ADD_TAGS' || bulkAction === 'REMOVE_TAGS' ? (
                  <label>
                    Tag
                    <select
                      name="bulkTag"
                      value={bulkTag}
                      onChange={(e) => setBulkTag(e.target.value)}
                      required
                    >
                      <option value="">Choose a tag</option>
                      {tags.map((tag) => (
                        <option key={tag.id} value={tag.id}>
                          {tag.name}
                        </option>
                      ))}
                    </select>
                  </label>
                ) : null}
                <label>
                  Reason
                  <input
                    name="bulkReason"
                    value={bulkReason}
                    onChange={(e) => setBulkReason(e.target.value)}
                    placeholder="Optional; required when reopening a closed lead"
                  />
                </label>
                <button type="submit" disabled={bulkBusy}>
                  {bulkBusy ? 'Working…' : 'Run bulk action'}
                </button>
              </form>

              {selectedIds.length === 2 ? (
                <form
                  className="form-stack"
                  aria-label="Merge duplicates"
                  onSubmit={(e) => void handleMerge(e)}
                >
                  <h3>Merge duplicates</h3>
                  <p>The other selected lead is merged into the lead you keep.</p>
                  <label>
                    Keep
                    <select
                      name="mergeKeepId"
                      value={mergeKeepId}
                      onChange={(e) => setMergeKeepId(e.target.value)}
                      required
                    >
                      <option value="">Choose the lead to keep</option>
                      {selectedLeads.map((lead) => (
                        <option key={lead.id} value={lead.id}>
                          {lead.name} ({lead.leadNumber})
                        </option>
                      ))}
                    </select>
                  </label>
                  <button type="submit" disabled={bulkBusy || !mergeKeepId}>
                    Merge duplicates
                  </button>
                </form>
              ) : null}
            </>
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
