import { useEffect, useState } from 'react';
import { ShellPlaceholder } from '../../components/ShellPlaceholder';
import { Link } from 'react-router';
import {
  archiveProperty,
  createProperty,
  listProperties,
  type PropertyResponse,
  type PropertyStatus,
} from '../../api/properties';

const STATUSES: PropertyStatus[] = [
  'PLANNED',
  'UNDER_CONSTRUCTION',
  'READY',
  'SOLD_OUT',
  'INACTIVE',
];

export function PropertiesPage() {
  const [properties, setProperties] = useState<PropertyResponse[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  const [name, setName] = useState('');
  const [location, setLocation] = useState('');
  const [statusValue, setStatusValue] = useState<PropertyStatus>('PLANNED');
  const [priceMin, setPriceMin] = useState('');
  const [priceMax, setPriceMax] = useState('');
  const [currency, setCurrency] = useState('INR');
  const [notes, setNotes] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const page = await listProperties({ size: 100 });
      setProperties(page.items);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not load properties.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    let active = true;
    void (async () => {
      try {
        const page = await listProperties({ size: 100 });
        if (!active) return;
        setProperties(page.items);
        setError(null);
      } catch (e) {
        if (active) setError(e instanceof Error ? e.message : 'Could not load properties.');
      } finally {
        if (active) setLoading(false);
      }
    })();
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
      await createProperty({
        name,
        location: location || null,
        status: statusValue,
        priceMin: priceMin ? Number(priceMin) : null,
        priceMax: priceMax ? Number(priceMax) : null,
        currency,
        notes: notes || null,
      });
      setName('');
      setLocation('');
      setPriceMin('');
      setPriceMax('');
      setNotes('');
      setStatus('Property created.');
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not create the property.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleArchive = async (property: PropertyResponse) => {
    setSubmitting(true);
    setError(null);
    setStatus(null);
    try {
      await archiveProperty(property.id, property.version);
      setStatus('Property archived.');
      await load();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not archive the property.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page properties-page">
      <h1>Properties</h1>
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {status ? <p role="status">{status}</p> : null}

      <h2>Add property</h2>
      <form className="form-stack" aria-label="Add property" onSubmit={(e) => void handleCreate(e)}>
        <label>
          Name
          <input name="name" value={name} onChange={(e) => setName(e.target.value)} required />
        </label>
        <label>
          Location
          <input name="location" value={location} onChange={(e) => setLocation(e.target.value)} />
        </label>
        <label>
          Status
          <select
            name="status"
            value={statusValue}
            onChange={(e) => setStatusValue(e.target.value as PropertyStatus)}
          >
            {STATUSES.map((item) => (
              <option key={item} value={item}>
                {item}
              </option>
            ))}
          </select>
        </label>
        <label>
          Price min
          <input
            name="priceMin"
            type="number"
            value={priceMin}
            onChange={(e) => setPriceMin(e.target.value)}
          />
        </label>
        <label>
          Price max
          <input
            name="priceMax"
            type="number"
            value={priceMax}
            onChange={(e) => setPriceMax(e.target.value)}
          />
        </label>
        <label>
          Currency
          <input
            name="currency"
            value={currency}
            onChange={(e) => setCurrency(e.target.value)}
            maxLength={3}
          />
        </label>
        <label>
          Notes
          <textarea name="notes" value={notes} onChange={(e) => setNotes(e.target.value)} />
        </label>
        <button type="submit" disabled={submitting}>
          Add property
        </button>
      </form>

      <h2>Property list</h2>
      {loading ? <p role="status">Loading properties…</p> : null}
      {!loading && properties.length === 0 ? <p>No properties yet.</p> : null}
      {properties.length > 0 ? (
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Type</th>
              <th>Status</th>
              <th>Location</th>
              <th>Price range</th>
              <th>Linked leads</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {properties.map((property) => (
              <tr key={property.id}>
                <td>
                  <Link to={`/properties/${property.id}`}>{property.name}</Link>
                </td>
                <td>{property.propertyType?.name ?? '—'}</td>
                <td>{property.status}</td>
                <td>{property.location ?? ''}</td>
                <td>
                  {property.priceMin ?? ''} {property.priceMax ? `– ${property.priceMax}` : ''}{' '}
                  {property.currency}
                </td>
                <td>{property.linkedLeads?.length ?? 0}</td>
                <td>
                  {!property.archivedAt ? (
                    <button
                      type="button"
                      disabled={submitting}
                      onClick={() => void handleArchive(property)}
                    >
                      Archive
                    </button>
                  ) : (
                    'Archived'
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      ) : null}
    </section>
  );
}

export function ReportsPage() {
  // Dummy static data - replace with real API calls once Phase 8 services are wired up.
  const dummyData = [
    { id: '1', name: 'Sales Pipeline', type: 'Chart', status: 'Active' },
    { id: '2', name: 'Lead Conversion', type: 'Table', status: 'Pending' },
    { id: '3', name: 'Retention Rate', type: 'Chart', status: 'Complete' },
  ];

  return (
    <section className="page">
      <h1>Reports</h1>
      <p className="description">
        Charts with table alternatives and drill-down lists will appear here.
      </p>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Name</th>
            <th>Type</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          {dummyData.map((item) => (
            <tr key={item.id}>
              <td>{item.id}</td>
              <td>{item.name}</td>
              <td>{item.type}</td>
              <td>{item.status}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}

export function SettingsPage() {
  return (
    <ShellPlaceholder
      title="Settings"
      phase="Phase 9"
      description="Business profile, stages, sources, retention and privacy requests will appear here."
    />
  );
}
