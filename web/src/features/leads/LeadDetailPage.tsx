import { useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router';
import { listUsers } from '../../api/users';
import { JourneyTracker } from './JourneyTracker';
import {
  listProperties,
  putLeadProperties,
  uploadAttachment,
  getAttachmentDownloadUrl,
  deleteAttachment,
  newIdempotencyKey,
  type AttachmentResponse,
  type PropertyResponse,
} from '../../api/properties';
import {
  addLeadNote,
  archiveLead,
  assignLead,
  changeLeadStage,
  deleteLead,
  getLead,
  listLeadActivities,
  listLostReasons,
  listSources,
  listStages,
  logLeadContact,
  restoreLead,
  updateLead,
  type ActivityView,
  type LeadPriority,
  type LeadResponse,
  type NamedItem,
  type StageView,
} from '../../api/leads';

const PRIORITIES: LeadPriority[] = ['LOW', 'MEDIUM', 'HIGH', 'URGENT'];

export function LeadDetailPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const [lead, setLead] = useState<LeadResponse | null>(null);
  const [activities, setActivities] = useState<ActivityView[]>([]);
  const [sources, setSources] = useState<NamedItem[]>([]);
  const [stages, setStages] = useState<StageView[]>([]);
  const [lostReasons, setLostReasons] = useState<NamedItem[]>([]);
  const [users, setUsers] = useState<{ id: string; name: string; status: string }[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [email, setEmail] = useState('');
  const [location, setLocation] = useState('');
  const [priority, setPriority] = useState<LeadPriority>('MEDIUM');
  const [notes, setNotes] = useState('');
  const [sourceId, setSourceId] = useState('');
  const [doNotContact, setDoNotContact] = useState(false);

  const [stageId, setStageId] = useState('');
  const [stageReason, setStageReason] = useState('');
  const [lostReasonId, setLostReasonId] = useState('');
  const [assigneeId, setAssigneeId] = useState('');

  const [channel, setChannel] = useState<'CALL' | 'WHATSAPP' | 'MEETING' | 'EMAIL'>('CALL');
  const [outcome, setOutcome] = useState('');
  const [contactNote, setContactNote] = useState('');
  const [noteText, setNoteText] = useState('');
  const [correctingId, setCorrectingId] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [properties, setProperties] = useState<PropertyResponse[]>([]);
  const [selectedPropertyIds, setSelectedPropertyIds] = useState<string[]>([]);
  const [attachments, setAttachments] = useState<AttachmentResponse[]>([]);
  const [uploadFile, setUploadFile] = useState<File | null>(null);
  const [uploading, setUploading] = useState(false);

  const applyLead = (value: LeadResponse) => {
    setLead(value);
    setName(value.name);
    setPhone(value.phoneRaw ?? value.phone);
    setEmail(value.email ?? '');
    setLocation(value.location ?? '');
    setPriority(value.priority);
    setNotes(value.notes ?? '');
    setSourceId(value.source?.id ?? '');
    setDoNotContact(value.doNotContact);
    setStageId(value.stage.id);
    setAssigneeId(value.assignedUser?.id ?? '');
    setSelectedPropertyIds(value.interestedPropertyIds ?? []);
  };

  const loadActivities = async (leadId: string) => {
    try {
      const page = await listLeadActivities(leadId);
      setActivities(page.items);
    } catch {
      setActivities([]);
    }
  };

  useEffect(() => {
    if (!id) return;
    let active = true;
    Promise.all([
      getLead(id),
      listStages(),
      listSources(),
      listLostReasons(),
      listProperties({ size: 100 }),
    ])
      .then(([loaded, stageList, sourceList, reasonList, propertyPage]) => {
        if (!active) return;
        applyLead(loaded);
        setStages(stageList);
        setSources(sourceList);
        setLostReasons(reasonList);
        setProperties(propertyPage.items);
        setError(null);
        void loadActivities(id);
      })
      .catch((e: unknown) => {
        if (active) setError(e instanceof Error ? e.message : 'Could not load the lead.');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    listUsers({ size: 100 })
      .then((page) => {
        if (active) setUsers(page.items);
      })
      .catch(() => {
        if (active) setUsers([]);
      });
    return () => {
      active = false;
    };
  }, [id]);

  const handleSaveProperties = (e: React.FormEvent) => {
    e.preventDefault();
    if (!lead) return;
    void run(async () => {
      const updated = await putLeadProperties(lead.id, selectedPropertyIds);
      applyLead(updated);
      await loadActivities(lead.id);
    }, 'Interested properties saved.');
  };

  const handleUploadAttachment = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!lead || !uploadFile) return;
    setUploading(true);
    setError(null);
    setStatus(null);
    try {
      const created = await uploadAttachment(
        { parentType: 'LEAD', parentId: lead.id, file: uploadFile },
        newIdempotencyKey(),
      );
      setAttachments((current) => [created, ...current]);
      setUploadFile(null);
      setStatus('Attachment uploaded.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not upload the attachment.');
    } finally {
      setUploading(false);
    }
  };

  const handleDownloadAttachment = async (attachment: AttachmentResponse) => {
    try {
      const result = await getAttachmentDownloadUrl(attachment.id);
      window.location.assign(result.url);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not get the download link.');
    }
  };

  const handleDeleteAttachment = async (attachment: AttachmentResponse) => {
    try {
      await deleteAttachment(attachment.id);
      setAttachments((current) => current.filter((item) => item.id !== attachment.id));
      setStatus('Attachment deleted.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not delete the attachment.');
    }
  };

  const run = async (action: () => Promise<void>, success: string) => {
    setSubmitting(true);
    setError(null);
    setStatus(null);
    try {
      await action();
      setStatus(success);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'The action failed.');
    } finally {
      setSubmitting(false);
    }
  };

  if (loading) {
    return (
      <section className="page">
        <p role="status">Loading lead…</p>
      </section>
    );
  }
  if (!lead) {
    return (
      <section className="page">
        <h1>Lead</h1>
        <p className="error-message">{error ?? 'Lead not found.'}</p>
        <Link to="/leads">Back to leads</Link>
      </section>
    );
  }

  const handleEdit = (e: React.FormEvent) => {
    e.preventDefault();
    void run(async () => {
      const updated = await updateLead(
        lead.id,
        {
          name,
          phone,
          email: email || null,
          location: location || null,
          priority,
          notes: notes || null,
          sourceId: sourceId || undefined,
          doNotContact,
        },
        lead.version,
      );
      applyLead(updated);
    }, 'Lead saved.');
  };

  const handleStage = (e: React.FormEvent) => {
    e.preventDefault();
    void run(async () => {
      const updated = await changeLeadStage(lead.id, stageId, lead.version, {
        reason: stageReason || undefined,
        lostReasonId: lostReasonId || undefined,
      });
      applyLead(updated);
      setStageReason('');
      setLostReasonId('');
      await loadActivities(lead.id);
    }, 'Stage changed.');
  };

  const handleAssign = (e: React.FormEvent) => {
    e.preventDefault();
    void run(async () => {
      const updated = await assignLead(lead.id, assigneeId || null, lead.version);
      applyLead(updated);
      await loadActivities(lead.id);
    }, 'Lead assigned.');
  };

  const handleContact = (e: React.FormEvent) => {
    e.preventDefault();
    void run(async () => {
      await logLeadContact(lead.id, {
        channel,
        outcome,
        note: contactNote || undefined,
      });
      setOutcome('');
      setContactNote('');
      await loadActivities(lead.id);
    }, 'Contact logged.');
  };

  const handleNote = (e: React.FormEvent) => {
    e.preventDefault();
    void run(
      async () => {
        await addLeadNote(lead.id, noteText, correctingId ?? undefined);
        setNoteText('');
        setCorrectingId(null);
        await loadActivities(lead.id);
      },
      correctingId ? 'Note corrected.' : 'Note added.',
    );
  };

  return (
    <section className="page lead-detail-page">
      <p>
        <Link to="/leads">Back to leads</Link>
      </p>
      <h1>
        {lead.name} <small>{lead.leadNumber}</small>
      </h1>
      <p>
        {lead.phone} {lead.email ? `· ${lead.email}` : ''} · Stage: {lead.stage.name} · Assigned:{' '}
        {lead.assignedUser?.name ?? 'Unassigned'}
        {lead.archivedAt ? ' · Archived' : ''}
      </p>
      {lead.doNotContact ? (
        <p className="warning-message" role="alert">
          Do not contact. Call and message actions are disabled for this lead.
        </p>
      ) : null}
      {error ? <p className="error-message">{error}</p> : null}
      {status ? <p role="status">{status}</p> : null}

      <JourneyTracker leadId={lead.id} refreshKey={activities.length} />

      <div className="action-row">
        {lead.archivedAt ? (
          <button
            type="button"
            disabled={submitting}
            onClick={() =>
              void run(
                async () => applyLead(await restoreLead(lead.id, lead.version)),
                'Lead restored.',
              )
            }
          >
            Restore
          </button>
        ) : (
          <button
            type="button"
            disabled={submitting}
            onClick={() =>
              void run(
                async () => applyLead(await archiveLead(lead.id, lead.version)),
                'Lead archived.',
              )
            }
          >
            Archive
          </button>
        )}
        <button
          type="button"
          disabled={submitting}
          onClick={() =>
            void run(async () => {
              await deleteLead(lead.id, lead.version);
              void navigate('/leads');
            }, 'Lead deleted.')
          }
        >
          Delete permanently
        </button>
      </div>

      <h2>Contact actions</h2>
      {lead.doNotContact ? (
        <p>Call and WhatsApp are disabled because this lead is marked do not contact.</p>
      ) : (
        <p className="action-row">
          <a href={`tel:${lead.phone}`} className="button-link">
            Call {lead.phone}
          </a>
          <a
            href={`https://wa.me/${lead.phone.replace('+', '')}`}
            target="_blank"
            rel="noreferrer"
            className="button-link"
          >
            WhatsApp
          </a>
        </p>
      )}
      <form className="form-stack" aria-label="Log contact" onSubmit={handleContact}>
        <label>
          Channel
          <select
            name="channel"
            value={channel}
            onChange={(e) =>
              setChannel(e.target.value as 'CALL' | 'WHATSAPP' | 'MEETING' | 'EMAIL')
            }
          >
            <option value="CALL">Call</option>
            <option value="WHATSAPP">WhatsApp</option>
            <option value="MEETING">Meeting</option>
            <option value="EMAIL">Email</option>
          </select>
        </label>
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
          <input
            name="contactNote"
            value={contactNote}
            onChange={(e) => setContactNote(e.target.value)}
          />
        </label>
        <button type="submit" disabled={submitting}>
          Log contact
        </button>
      </form>

      <h2>Lead details</h2>
      <form className="form-stack" aria-label="Edit lead" onSubmit={handleEdit}>
        <label>
          Name
          <input name="name" value={name} onChange={(e) => setName(e.target.value)} required />
        </label>
        <label>
          Phone
          <input name="phone" value={phone} onChange={(e) => setPhone(e.target.value)} required />
        </label>
        <label>
          Email
          <input
            name="email"
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
          />
        </label>
        <label>
          Location
          <input name="location" value={location} onChange={(e) => setLocation(e.target.value)} />
        </label>
        <label>
          Source
          <select name="sourceId" value={sourceId} onChange={(e) => setSourceId(e.target.value)}>
            {sources.map((source) => (
              <option key={source.id} value={source.id}>
                {source.name}
              </option>
            ))}
          </select>
        </label>
        <label>
          Priority
          <select
            name="priority"
            value={priority}
            onChange={(e) => setPriority(e.target.value as LeadPriority)}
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
        <button type="submit" disabled={submitting}>
          Save changes
        </button>
      </form>

      <h2>Stage</h2>
      <form className="form-stack" aria-label="Change stage" onSubmit={handleStage}>
        <label>
          Stage
          <select name="stageId" value={stageId} onChange={(e) => setStageId(e.target.value)}>
            {stages.map((stage) => (
              <option key={stage.id} value={stage.id}>
                {stage.name}
              </option>
            ))}
          </select>
        </label>
        <label>
          Reason
          <input
            name="reason"
            value={stageReason}
            onChange={(e) => setStageReason(e.target.value)}
            placeholder="Required when reopening a closed lead"
          />
        </label>
        <label>
          Lost reason
          <select
            name="lostReasonId"
            value={lostReasonId}
            onChange={(e) => setLostReasonId(e.target.value)}
          >
            <option value="">None</option>
            {lostReasons.map((reason) => (
              <option key={reason.id} value={reason.id}>
                {reason.name}
              </option>
            ))}
          </select>
        </label>
        <button type="submit" disabled={submitting}>
          Change stage
        </button>
      </form>

      <h2>Assignment</h2>
      <form className="form-stack" aria-label="Assign lead" onSubmit={handleAssign}>
        <label>
          Assignee
          <select
            name="assigneeId"
            value={assigneeId}
            onChange={(e) => setAssigneeId(e.target.value)}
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
        <button type="submit" disabled={submitting}>
          Assign
        </button>
      </form>

      <h2>{correctingId ? 'Correct note' : 'Add note'}</h2>
      <form className="form-stack" aria-label="Add note" onSubmit={handleNote}>
        <label>
          Note
          <textarea
            name="noteText"
            value={noteText}
            onChange={(e) => setNoteText(e.target.value)}
            required
          />
        </label>
        {correctingId ? (
          <p>The earlier note stays in the timeline. This adds a correction.</p>
        ) : null}
        <button type="submit" disabled={submitting}>
          {correctingId ? 'Save correction' : 'Add note'}
        </button>
        {correctingId ? (
          <button
            type="button"
            disabled={submitting}
            onClick={() => {
              setCorrectingId(null);
              setNoteText('');
            }}
          >
            Cancel correction
          </button>
        ) : null}
      </form>

      <h2>Interested properties</h2>
      <form
        className="form-stack"
        aria-label="Interested properties"
        onSubmit={handleSaveProperties}
      >
        {properties.length === 0 ? (
          <p>No properties available.</p>
        ) : (
          properties.map((property) => (
            <label key={property.id}>
              <input
                type="checkbox"
                checked={selectedPropertyIds.includes(property.id)}
                onChange={(e) => {
                  if (e.target.checked) {
                    setSelectedPropertyIds((current) => [...current, property.id]);
                  } else {
                    setSelectedPropertyIds((current) => current.filter((id) => id !== property.id));
                  }
                }}
              />
              {property.name}
            </label>
          ))
        )}
        <button type="submit" disabled={submitting}>
          Save interested properties
        </button>
      </form>

      <h2>Attachments</h2>
      <form
        className="form-stack"
        aria-label="Upload attachment"
        onSubmit={(e) => void handleUploadAttachment(e)}
      >
        <label>
          File
          <input type="file" onChange={(e) => setUploadFile(e.target.files?.[0] ?? null)} />
        </label>
        <button type="submit" disabled={uploading || !uploadFile}>
          {uploading ? 'Uploading…' : 'Upload'}
        </button>
      </form>
      {attachments.length > 0 ? (
        <ul aria-label="Lead attachments">
          {attachments.map((attachment) => (
            <li key={attachment.id}>
              {attachment.fileName} ({attachment.contentType}, {attachment.sizeBytes} bytes,{' '}
              {attachment.scanStatus})
              <button type="button" onClick={() => void handleDownloadAttachment(attachment)}>
                Download
              </button>
              <button type="button" onClick={() => void handleDeleteAttachment(attachment)}>
                Delete
              </button>
            </li>
          ))}
        </ul>
      ) : (
        <p>No attachments uploaded in this session.</p>
      )}

      <h2>Timeline</h2>
      {activities.length === 0 ? (
        <p>No activity yet.</p>
      ) : (
        <ul aria-label="Lead timeline">
          {activities.map((activity) => (
            <li key={activity.id}>
              <strong>{activity.type}</strong> {activity.summary} —{' '}
              {new Date(activity.occurredAt).toLocaleString()}
              {activity.actor ? ` by ${activity.actor.name}` : ''}
              {activity.type === 'NOTE' || activity.type === 'NOTE_CORRECTED' ? (
                <button
                  type="button"
                  onClick={() => {
                    const original = activity.details.text;
                    setNoteText(typeof original === 'string' ? original : activity.summary);
                    setCorrectingId(activity.id);
                  }}
                >
                  Correct note
                </button>
              ) : null}
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
