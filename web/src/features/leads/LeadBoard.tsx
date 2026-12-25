import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router';
import {
  changeLeadStage,
  listLeads,
  listLostReasons,
  listStages,
  type LeadListItem,
  type NamedItem,
  type StageView,
} from '../../api/leads';

interface MovePrompt {
  lead: LeadListItem;
  target: StageView;
  needsReason: boolean;
  needsLostReason: boolean;
}

function needsReasonFor(lead: LeadListItem, target: StageView): boolean {
  const currentCategory = lead.stage.category;
  const closedMove = currentCategory !== 'OPEN' && target.category !== currentCategory;
  return closedMove;
}

export function LeadBoard() {
  const [stages, setStages] = useState<StageView[]>([]);
  const [leads, setLeads] = useState<LeadListItem[]>([]);
  const [lostReasons, setLostReasons] = useState<NamedItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [conflictLeadId, setConflictLeadId] = useState<string | null>(null);
  const [prompt, setPrompt] = useState<MovePrompt | null>(null);
  const [reason, setReason] = useState('');
  const [lostReasonId, setLostReasonId] = useState('');
  const [lostReasonNote, setLostReasonNote] = useState('');
  const [saving, setSaving] = useState(false);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const [stageList, leadPage, reasonList] = await Promise.all([
        listStages(),
        listLeads({ size: 100 }),
        listLostReasons(),
      ]);
      setStages(
        stageList.filter((stage) => stage.active).sort((a, b) => a.sortOrder - b.sortOrder),
      );
      setLeads(leadPage.items);
      setLostReasons(reasonList.filter((item) => item.active));
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load the board.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    let active = true;
    Promise.all([listStages(), listLeads({ size: 100 }), listLostReasons()])
      .then(([stageList, leadPage, reasonList]) => {
        if (!active) return;
        setStages(
          stageList.filter((stage) => stage.active).sort((a, b) => a.sortOrder - b.sortOrder),
        );
        setLeads(leadPage.items);
        setLostReasons(reasonList.filter((item) => item.active));
        setError(null);
      })
      .catch((e: unknown) => {
        if (active) setError(e instanceof Error ? e.message : 'Could not load the board.');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const move = async (
    lead: LeadListItem,
    target: StageView,
    options: { reason?: string; lostReasonId?: string; lostReasonNote?: string } = {},
  ) => {
    setSaving(true);
    setError(null);
    setNotice(null);
    setConflictLeadId(null);
    try {
      await changeLeadStage(lead.id, target.id, lead.version, options);
      setNotice(`Moved ${lead.name} to ${target.name}.`);
      setPrompt(null);
      setReason('');
      setLostReasonId('');
      setLostReasonNote('');
      await load();
    } catch (e) {
      const message = e instanceof Error ? e.message : 'Could not move the lead.';
      if (/changed since you loaded/i.test(message)) {
        setConflictLeadId(lead.id);
      } else {
        setError(message);
      }
    } finally {
      setSaving(false);
    }
  };

  const requestMove = (lead: LeadListItem, targetId: string) => {
    const target = stages.find((stage) => stage.id === targetId);
    if (!target) return;
    const needsReason = needsReasonFor(lead, target);
    const needsLostReason = target.category === 'LOST' && target.requiresLostReason;
    if (needsReason || needsLostReason) {
      setPrompt({ lead, target, needsReason, needsLostReason });
      setReason('');
      setLostReasonId('');
      setLostReasonNote('');
      return;
    }
    void move(lead, target);
  };

  const submitPrompt = (e: React.FormEvent) => {
    e.preventDefault();
    if (!prompt) return;
    void move(prompt.lead, prompt.target, {
      reason: prompt.needsReason ? reason || undefined : undefined,
      lostReasonId: prompt.needsLostReason ? lostReasonId || undefined : undefined,
      lostReasonNote: lostReasonNote || undefined,
    });
  };

  if (loading && stages.length === 0) {
    return <p role="status">Loading board…</p>;
  }

  return (
    <div className="lead-board">
      {error ? <p className="error-message">{error}</p> : null}
      {notice ? <p role="status">{notice}</p> : null}
      {prompt ? (
        <form
          className="form-stack"
          aria-label={`Move lead to ${prompt.target.name}`}
          onSubmit={submitPrompt}
        >
          <h2>
            Move {prompt.lead.name} to {prompt.target.name}
          </h2>
          {prompt.needsReason ? (
            <label>
              Reason
              <input
                name="reason"
                value={reason}
                onChange={(e) => setReason(e.target.value)}
                required
              />
            </label>
          ) : null}
          {prompt.needsLostReason ? (
            <>
              <label>
                Lost reason
                <select
                  name="lostReasonId"
                  value={lostReasonId}
                  onChange={(e) => setLostReasonId(e.target.value)}
                  required
                >
                  <option value="">Choose a reason</option>
                  {lostReasons.map((item) => (
                    <option key={item.id} value={item.id}>
                      {item.name}
                    </option>
                  ))}
                </select>
              </label>
              <label>
                Lost reason note
                <input
                  name="lostReasonNote"
                  value={lostReasonNote}
                  onChange={(e) => setLostReasonNote(e.target.value)}
                />
              </label>
            </>
          ) : null}
          <div className="action-row">
            <button type="submit" disabled={saving}>
              Confirm move
            </button>
            <button type="button" onClick={() => setPrompt(null)} disabled={saving}>
              Cancel
            </button>
          </div>
        </form>
      ) : null}
      {stages.length === 0 ? (
        <p>No active stages yet.</p>
      ) : (
        <div className="board-columns">
          {stages.map((stage) => {
            const cards = leads.filter((lead) => lead.stage.id === stage.id);
            return (
              <section key={stage.id} className="board-column" aria-label={`${stage.name} column`}>
                <h2>
                  {stage.name} ({cards.length})
                </h2>
                {cards.length === 0 ? (
                  <p className="empty-column">No leads in this stage.</p>
                ) : null}
                <ul>
                  {cards.map((lead) => (
                    <li key={lead.id} className="board-card">
                      <strong>
                        <Link to={`/leads/${lead.id}`}>{lead.name}</Link>
                      </strong>
                      <span>{lead.assignedUser?.name ?? 'Unassigned'}</span>
                      <select
                        aria-label={`Move ${lead.name} to stage`}
                        value=""
                        disabled={saving}
                        onChange={(e) => requestMove(lead, e.target.value)}
                      >
                        <option value="">Move to…</option>
                        {stages
                          .filter((item) => item.id !== lead.stage.id)
                          .map((item) => (
                            <option key={item.id} value={item.id}>
                              {item.name}
                            </option>
                          ))}
                      </select>
                      {conflictLeadId === lead.id ? (
                        <p role="alert" className="warning-message">
                          This lead changed since you loaded it.{' '}
                          <button type="button" onClick={() => void load()}>
                            Reload board
                          </button>
                        </p>
                      ) : null}
                    </li>
                  ))}
                </ul>
              </section>
            );
          })}
        </div>
      )}
    </div>
  );
}
