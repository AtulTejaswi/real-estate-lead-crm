import { useEffect, useState } from 'react';
import { listSources, type NamedItem } from '../../api/leads';
import { getAttachmentDownloadUrl } from '../../api/properties';
import {
  commitImport,
  getImport,
  newIdempotencyKey,
  setImportMapping,
  uploadImportFile,
  validateImport,
  type ImportJob,
  type ImportValidateResult,
} from '../../api/phase7';

const TARGETS = [
  'name',
  'phone',
  'alternatePhone',
  'email',
  'location',
  'priority',
  'notes',
  'requirementBhk',
  'requirementArea',
  'purpose',
  'possessionTimeline',
  'doNotContact',
  'sourceId',
  'budgetMin',
  'budgetMax',
] as const;

const HEADER_HINTS: Record<string, string> = {
  name: 'name',
  fullname: 'name',
  'full name': 'name',
  phone: 'phone',
  'phone number': 'phone',
  phonenumber: 'phone',
  mobile: 'phone',
  email: 'email',
  'email address': 'email',
  location: 'location',
  city: 'location',
  priority: 'priority',
  notes: 'notes',
  note: 'notes',
  source: 'sourceId',
  sourceid: 'sourceId',
  budgetmin: 'budgetMin',
  budgetmax: 'budgetMax',
  'budget min': 'budgetMin',
  'budget max': 'budgetMax',
  bhk: 'requirementBhk',
  area: 'requirementArea',
  purpose: 'purpose',
};

function parseHeaderLine(text: string): string[] {
  const firstLine = text.replace(/^\uFEFF/, '').split(/\r?\n/, 1)[0] ?? '';
  const headers: string[] = [];
  let current = '';
  let quoted = false;
  for (let i = 0; i < firstLine.length; i += 1) {
    const ch = firstLine[i];
    if (quoted) {
      if (ch === '"') {
        if (firstLine[i + 1] === '"') {
          current += '"';
          i += 1;
        } else {
          quoted = false;
        }
      } else {
        current += ch;
      }
    } else if (ch === '"') {
      quoted = true;
    } else if (ch === ',') {
      headers.push(current.trim());
      current = '';
    } else {
      current += ch;
    }
  }
  headers.push(current.trim());
  return headers.filter((header) => header.length > 0);
}

function guessMapping(columns: string[]): Record<string, string> {
  const mapping: Record<string, string> = {};
  const used = new Set<string>();
  for (const column of columns) {
    const key = column.trim().toLowerCase();
    const known =
      HEADER_HINTS[key] ?? ((TARGETS as readonly string[]).includes(column) ? column : '');
    if (known && (TARGETS as readonly string[]).includes(known) && !used.has(known)) {
      const target = known;
      mapping[column] = target;
      used.add(target);
    } else {
      mapping[column] = '';
    }
  }
  return mapping;
}

export function ImportPage() {
  const [file, setFile] = useState<File | null>(null);
  const [columns, setColumns] = useState<string[]>([]);
  const [mapping, setMapping] = useState<Record<string, string>>({});
  const [job, setJob] = useState<ImportJob | null>(null);
  const [validation, setValidation] = useState<ImportValidateResult | null>(null);
  const [sources, setSources] = useState<NamedItem[]>([]);
  const [duplicateStrategy, setDuplicateStrategy] = useState<'SKIP' | 'IMPORT_ANYWAY'>('SKIP');
  const [defaultSourceId, setDefaultSourceId] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    let active = true;
    listSources()
      .then((list) => {
        if (active) setSources(list);
      })
      .catch(() => {
        if (active) setSources([]);
      });
    return () => {
      active = false;
    };
  }, []);

  const jobId = job?.id;
  const jobStatus = job?.status;
  useEffect(() => {
    if (!jobId || jobStatus !== 'COMMITTING') return;
    let active = true;
    const timer = window.setInterval(() => {
      void getImport(jobId)
        .then((latest) => {
          if (!active) return;
          setJob(latest);
          if (latest.status === 'COMPLETED') {
            setStatus(`Import completed. Imported ${latest.importedRows ?? 0} leads.`);
          }
          if (latest.status === 'FAILED') {
            setError(latest.failureReason ?? 'The import failed.');
          }
        })
        .catch(() => {
          // Next poll tries again.
        });
    }, 1000);
    return () => {
      active = false;
      window.clearInterval(timer);
    };
  }, [jobId, jobStatus]);

  const reset = () => {
    setFile(null);
    setColumns([]);
    setMapping({});
    setJob(null);
    setValidation(null);
    setDuplicateStrategy('SKIP');
    setDefaultSourceId('');
    setError(null);
    setStatus(null);
  };

  const handleUpload = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!file) return;
    setBusy(true);
    setError(null);
    setStatus(null);
    try {
      const text = await file.text();
      const headers = parseHeaderLine(text);
      const created = await uploadImportFile(file, newIdempotencyKey());
      setColumns(headers);
      setMapping(guessMapping(headers));
      setJob(created);
      setValidation(null);
      setStatus('CSV uploaded. Check the column mapping.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not upload the CSV file.');
    } finally {
      setBusy(false);
    }
  };

  const handleMapping = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!job) return;
    setBusy(true);
    setError(null);
    setStatus(null);
    try {
      const columnMapping: Record<string, string | null> = {};
      for (const column of columns) {
        columnMapping[column] = mapping[column] ? mapping[column] : null;
      }
      const updated = await setImportMapping(job.id, columnMapping);
      setJob(updated);
      setStatus('Column mapping saved.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not save the column mapping.');
    } finally {
      setBusy(false);
    }
  };

  const handleValidate = async () => {
    if (!job) return;
    setBusy(true);
    setError(null);
    setStatus(null);
    try {
      const result = await validateImport(job.id);
      setValidation(result);
      setJob(result.job);
      setStatus('Rows validated.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not validate the rows.');
    } finally {
      setBusy(false);
    }
  };

  const handleCommit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!job) return;
    setBusy(true);
    setError(null);
    setStatus(null);
    try {
      const started = await commitImport(
        job.id,
        {
          duplicateStrategy,
          ...(defaultSourceId ? { defaultSourceId } : {}),
        },
        newIdempotencyKey(),
      );
      setJob(started);
      setStatus('Import started. This page updates as rows are saved.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not start the import.');
    } finally {
      setBusy(false);
    }
  };

  const handleDownloadErrorFile = async () => {
    if (!job?.errorFileAttachmentId) return;
    try {
      const result = await getAttachmentDownloadUrl(job.errorFileAttachmentId);
      window.open(result.url, '_blank', 'noopener');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not get the error file link.');
    }
  };

  const mappedTargets = Object.values(mapping).filter((value) => value.length > 0);
  const mappingReady = mappedTargets.includes('name') && mappedTargets.includes('phone');

  return (
    <section className="page import-page">
      <h1>Import leads</h1>
      <p>
        Upload a CSV file, match the columns to lead fields, check the rows, then start the import.
      </p>
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {status ? <p role="status">{status}</p> : null}

      <h2>1. Upload CSV</h2>
      <form className="form-stack" aria-label="Upload CSV" onSubmit={(e) => void handleUpload(e)}>
        <label>
          CSV file
          <input
            type="file"
            name="file"
            accept=".csv,text/csv"
            onChange={(e) => {
              setFile(e.target.files?.[0] ?? null);
              setJob(null);
              setColumns([]);
              setMapping({});
              setValidation(null);
              setStatus(null);
              setError(null);
            }}
          />
        </label>
        <button type="submit" disabled={busy || !file}>
          {busy ? 'Uploading…' : 'Upload CSV'}
        </button>
      </form>

      {job && columns.length > 0 ? (
        <>
          <h2>2. Match columns</h2>
          <form
            className="form-stack"
            aria-label="Map columns"
            onSubmit={(e) => void handleMapping(e)}
          >
            {columns.map((column) => (
              <label key={column}>
                Column {column}
                <select
                  name={`map-${column}`}
                  value={mapping[column] ?? ''}
                  onChange={(e) =>
                    setMapping((current) => ({ ...current, [column]: e.target.value }))
                  }
                >
                  <option value="">Skip this column</option>
                  {TARGETS.map((target) => (
                    <option key={target} value={target}>
                      {target}
                    </option>
                  ))}
                </select>
              </label>
            ))}
            {!mappingReady ? <p>Map the name and phone columns to continue.</p> : null}
            <button type="submit" disabled={busy || !mappingReady}>
              Save mapping
            </button>
          </form>
        </>
      ) : null}

      {job && (job.status === 'MAPPED' || job.status === 'VALIDATED') ? (
        <>
          <h2>3. Check rows</h2>
          <button type="button" disabled={busy} onClick={() => void handleValidate()}>
            Validate rows
          </button>
        </>
      ) : null}

      {validation ? (
        <div aria-label="Validation result">
          <p>
            Valid rows: <strong>{validation.job.validRows ?? 0}</strong>, error rows:{' '}
            <strong>{validation.job.errorRows ?? 0}</strong>, duplicate rows:{' '}
            <strong>{validation.job.duplicateRows ?? 0}</strong>.
          </p>
          {validation.sampleErrors.length > 0 ? (
            <>
              <h3>Row errors</h3>
              <ul aria-label="Row errors">
                {validation.sampleErrors.map((rowError, index) => (
                  <li key={`${rowError.rowNumber}-${rowError.code}-${index}`}>
                    Row {rowError.rowNumber}
                    {rowError.columnName ? ` (${rowError.columnName})` : ''}: {rowError.message}
                  </li>
                ))}
              </ul>
            </>
          ) : null}
          {validation.duplicateSample.length > 0 ? (
            <>
              <h3>Duplicate rows</h3>
              <ul aria-label="Duplicate rows">
                {validation.duplicateSample.map((duplicate, index) => (
                  <li key={`${duplicate.rowNumber}-${duplicate.matchedOn}-${index}`}>
                    Row {duplicate.rowNumber} matches {duplicate.existingLeadNumber} (
                    {duplicate.matchedOn})
                  </li>
                ))}
              </ul>
            </>
          ) : null}
        </div>
      ) : null}

      {job && job.status === 'VALIDATED' ? (
        <>
          <h2>4. Start import</h2>
          <form
            className="form-stack"
            aria-label="Start import"
            onSubmit={(e) => void handleCommit(e)}
          >
            <label>
              Duplicates
              <select
                name="duplicateStrategy"
                value={duplicateStrategy}
                onChange={(e) => setDuplicateStrategy(e.target.value as 'SKIP' | 'IMPORT_ANYWAY')}
              >
                <option value="SKIP">Skip duplicate rows</option>
                <option value="IMPORT_ANYWAY">Import duplicates anyway</option>
              </select>
            </label>
            <label>
              Default source
              <select
                name="defaultSourceId"
                value={defaultSourceId}
                onChange={(e) => setDefaultSourceId(e.target.value)}
              >
                <option value="">No default source</option>
                {sources
                  .filter((source) => source.active)
                  .map((source) => (
                    <option key={source.id} value={source.id}>
                      {source.name}
                    </option>
                  ))}
              </select>
            </label>
            <button type="submit" disabled={busy}>
              {busy ? 'Starting…' : 'Start import'}
            </button>
          </form>
        </>
      ) : null}

      {job ? (
        <div aria-label="Import progress">
          <h2>Import progress</h2>
          <p>
            Status: <strong>{job.status}</strong>
            {job.totalRows !== null ? ` · Total rows: ${job.totalRows}` : ''}
            {job.importedRows !== null ? ` · Imported: ${job.importedRows}` : ''}
          </p>
          {job.status === 'FAILED' && job.failureReason ? (
            <p className="error-message">{job.failureReason}</p>
          ) : null}
          {job.status === 'COMPLETED' && job.errorFileAttachmentId ? (
            <button type="button" onClick={() => void handleDownloadErrorFile()}>
              Download error file
            </button>
          ) : null}
          {job.status === 'COMPLETED' || job.status === 'FAILED' ? (
            <p>
              <button type="button" onClick={reset}>
                Start another import
              </button>
            </p>
          ) : null}
        </div>
      ) : null}
    </section>
  );
}
