import { useCallback, useEffect, useState } from 'react';
import {
  ApiError,
  createPrivacyRequest,
  getSettings,
  listPrivacyRequests,
  updatePrivacyRequest,
  updateSettings,
  type PrivacyRequest,
  type PrivacyRequestStatus,
  type PrivacyRequestType,
  type RoundRobinScope,
  type Settings,
} from '../../api/phase9';

const REQUEST_TYPES: PrivacyRequestType[] = [
  'ACCESS',
  'EXPORT',
  'CORRECTION',
  'ERASURE',
  'DO_NOT_CONTACT',
  'GRIEVANCE',
  'NOMINATION',
];

const REQUEST_STATUSES: PrivacyRequestStatus[] = [
  'RECEIVED',
  'IN_PROGRESS',
  'COMPLETED',
  'REJECTED',
];

const ROUND_ROBIN_SCOPES: RoundRobinScope[] = ['OFF', 'ORGANIZATION', 'BY_SOURCE'];

function PrivacyRequestRow({
  request,
  onUpdated,
  onError,
}: {
  request: PrivacyRequest;
  onUpdated: (updated: PrivacyRequest) => void;
  onError: (message: string) => void;
}) {
  const [status, setStatus] = useState<PrivacyRequestStatus>(request.status);
  const [outcome, setOutcome] = useState(request.outcome ?? '');
  const [saving, setSaving] = useState(false);

  const handleSave = async () => {
    setSaving(true);
    onError('');
    try {
      const updated = await updatePrivacyRequest(
        request.id,
        { status, outcome: outcome.trim() === '' ? null : outcome.trim() },
        request.version,
      );
      onUpdated(updated);
    } catch (e) {
      onError(e instanceof Error ? e.message : 'Could not update the privacy request.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <tr>
      <td>{request.subjectName}</td>
      <td>{request.type}</td>
      <td>{request.status}</td>
      <td>
        <select
          aria-label={`Status for ${request.subjectName}`}
          value={status}
          onChange={(e) => setStatus(e.target.value as PrivacyRequestStatus)}
        >
          {REQUEST_STATUSES.map((item) => (
            <option key={item} value={item}>
              {item}
            </option>
          ))}
        </select>
      </td>
      <td>
        <input
          aria-label={`Outcome for ${request.subjectName}`}
          value={outcome}
          onChange={(e) => setOutcome(e.target.value)}
        />
      </td>
      <td>
        <button type="button" disabled={saving} onClick={() => void handleSave()}>
          Update
        </button>
      </td>
    </tr>
  );
}

export function SettingsPage() {
  const [restricted, setRestricted] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');
  const [settings, setSettings] = useState<Settings | null>(null);
  const [requests, setRequests] = useState<PrivacyRequest[]>([]);
  const [requestTotal, setRequestTotal] = useState(0);

  const [businessName, setBusinessName] = useState('');
  const [timezone, setTimezone] = useState('');
  const [currency, setCurrency] = useState('');
  const [retentionMonths, setRetentionMonths] = useState('36');
  const [roundRobinScope, setRoundRobinScope] = useState<RoundRobinScope>('OFF');
  const [lostRequiresReason, setLostRequiresReason] = useState(false);
  const [supportContact, setSupportContact] = useState('');
  const [helpText, setHelpText] = useState('');

  const [newType, setNewType] = useState<PrivacyRequestType>('ACCESS');
  const [subjectName, setSubjectName] = useState('');
  const [subjectPhone, setSubjectPhone] = useState('');
  const [subjectEmail, setSubjectEmail] = useState('');
  const [details, setDetails] = useState('');

  const applySettings = (loaded: Settings) => {
    setSettings(loaded);
    setBusinessName(loaded.businessName);
    setTimezone(loaded.timezone);
    setCurrency(loaded.currency);
    setRetentionMonths(String(loaded.retentionMonths));
    setRoundRobinScope(loaded.roundRobinScope);
    setLostRequiresReason(loaded.lostRequiresReason);
    setSupportContact(loaded.supportContact ?? '');
    setHelpText(loaded.helpText ?? '');
  };

  const loadRequests = useCallback(async () => {
    const page = await listPrivacyRequests({ size: 50 });
    setRequests(page.items);
    setRequestTotal(page.page.totalElements);
  }, []);

  useEffect(() => {
    let active = true;
    void (async () => {
      try {
        const { settings: loaded } = await getSettings();
        if (!active) return;
        applySettings(loaded);
        try {
          const page = await listPrivacyRequests({ size: 50 });
          if (active) {
            setRequests(page.items);
            setRequestTotal(page.page.totalElements);
          }
        } catch {
          // The settings still load when the privacy list fails.
        }
      } catch (e) {
        if (!active) return;
        if (e instanceof ApiError && e.status === 403) {
          setRestricted(true);
        } else {
          setError(e instanceof Error ? e.message : 'Could not load settings.');
        }
      } finally {
        if (active) setLoading(false);
      }
    })();
    return () => {
      active = false;
    };
  }, []);

  const handleSaveSettings = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!settings) return;
    setError('');
    setMessage('');
    try {
      const updated = await updateSettings(
        {
          businessName,
          timezone,
          currency: currency.toUpperCase(),
          retentionMonths: Number(retentionMonths),
          roundRobinScope,
          lostRequiresReason,
          supportContact: supportContact.trim() === '' ? null : supportContact.trim(),
          helpText: helpText.trim() === '' ? null : helpText.trim(),
        },
        settings.version,
      );
      applySettings(updated);
      setMessage('Settings saved.');
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not save settings.');
    }
  };

  const handleCreateRequest = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setMessage('');
    try {
      await createPrivacyRequest({
        type: newType,
        subjectName,
        subjectPhone: subjectPhone.trim() === '' ? null : subjectPhone.trim(),
        subjectEmail: subjectEmail.trim() === '' ? null : subjectEmail.trim(),
        details: details.trim() === '' ? null : details.trim(),
      });
      setSubjectName('');
      setSubjectPhone('');
      setSubjectEmail('');
      setDetails('');
      setMessage('Privacy request created.');
      await loadRequests();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not create the privacy request.');
    }
  };

  const handleRequestUpdated = (updated: PrivacyRequest) => {
    setRequests((current) => current.map((item) => (item.id === updated.id ? updated : item)));
    setMessage('Privacy request updated.');
  };

  if (loading) {
    return (
      <section className="page settings-page">
        <h1>Settings</h1>
        <p role="status">Loading settings…</p>
      </section>
    );
  }

  if (restricted) {
    return (
      <section className="page settings-page">
        <h1>Settings</h1>
        <p>Settings are available to Admins.</p>
      </section>
    );
  }

  return (
    <section className="page settings-page">
      <h1>Settings</h1>
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {message ? <p role="status">{message}</p> : null}

      <h2>Organisation settings</h2>
      <form
        className="form-stack"
        aria-label="Organisation settings"
        onSubmit={(e) => void handleSaveSettings(e)}
      >
        <label>
          Business name
          <input
            name="businessName"
            value={businessName}
            onChange={(e) => setBusinessName(e.target.value)}
            required
          />
        </label>
        <label>
          Timezone
          <input
            name="timezone"
            value={timezone}
            onChange={(e) => setTimezone(e.target.value)}
            required
          />
        </label>
        <label>
          Currency
          <input
            name="currency"
            value={currency}
            onChange={(e) => setCurrency(e.target.value.toUpperCase())}
            maxLength={3}
            required
          />
        </label>
        <label>
          Retention months
          <input
            name="retentionMonths"
            type="number"
            min={1}
            max={120}
            value={retentionMonths}
            onChange={(e) => setRetentionMonths(e.target.value)}
            required
          />
        </label>
        <label>
          Round-robin scope
          <select
            name="roundRobinScope"
            value={roundRobinScope}
            onChange={(e) => setRoundRobinScope(e.target.value as RoundRobinScope)}
          >
            {ROUND_ROBIN_SCOPES.map((scope) => (
              <option key={scope} value={scope}>
                {scope}
              </option>
            ))}
          </select>
        </label>
        <label>
          <input
            name="lostRequiresReason"
            type="checkbox"
            checked={lostRequiresReason}
            onChange={(e) => setLostRequiresReason(e.target.checked)}
          />
          Require a lost reason on every LOST move
        </label>
        <label>
          Support contact
          <input
            name="supportContact"
            value={supportContact}
            onChange={(e) => setSupportContact(e.target.value)}
          />
        </label>
        <label>
          Help text
          <textarea
            name="helpText"
            value={helpText}
            onChange={(e) => setHelpText(e.target.value)}
          />
        </label>
        <button type="submit">Save settings</button>
      </form>

      <h2>Privacy requests</h2>
      <p>
        Handle access, export, correction, erasure and do-not-contact requests. Completing an
        erasure request deletes the matching leads, files and history.
      </p>
      <form
        className="form-stack"
        aria-label="New privacy request"
        onSubmit={(e) => void handleCreateRequest(e)}
      >
        <label>
          Type
          <select
            name="type"
            value={newType}
            onChange={(e) => setNewType(e.target.value as PrivacyRequestType)}
          >
            {REQUEST_TYPES.map((item) => (
              <option key={item} value={item}>
                {item}
              </option>
            ))}
          </select>
        </label>
        <label>
          Subject name
          <input
            name="subjectName"
            value={subjectName}
            onChange={(e) => setSubjectName(e.target.value)}
            required
          />
        </label>
        <label>
          Subject phone
          <input
            name="subjectPhone"
            value={subjectPhone}
            onChange={(e) => setSubjectPhone(e.target.value)}
          />
        </label>
        <label>
          Subject email
          <input
            name="subjectEmail"
            type="email"
            value={subjectEmail}
            onChange={(e) => setSubjectEmail(e.target.value)}
          />
        </label>
        <label>
          Details
          <textarea name="details" value={details} onChange={(e) => setDetails(e.target.value)} />
        </label>
        <button type="submit">Create privacy request</button>
      </form>

      {requests.length === 0 ? <p>No privacy requests yet.</p> : null}
      {requests.length > 0 ? (
        <>
          <p>
            Showing {requests.length} of {requestTotal} requests.
          </p>
          <div className="table-scroll">
            <table aria-label="Privacy requests">
              <thead>
                <tr>
                  <th>Subject</th>
                  <th>Type</th>
                  <th>Status</th>
                  <th>New status</th>
                  <th>Outcome</th>
                  <th>Action</th>
                </tr>
              </thead>
              <tbody>
                {requests.map((request) => (
                  <PrivacyRequestRow
                    key={request.id}
                    request={request}
                    onUpdated={handleRequestUpdated}
                    onError={setError}
                  />
                ))}
              </tbody>
            </table>
          </div>
        </>
      ) : null}
    </section>
  );
}
