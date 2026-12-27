import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router';
import {
  getProperty,
  updateProperty,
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

export function PropertyDetailPage() {
  const { id = '' } = useParams();
  const [property, setProperty] = useState<PropertyResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);

  const [name, setName] = useState('');
  const [location, setLocation] = useState('');
  const [statusValue, setStatusValue] = useState<PropertyStatus>('PLANNED');
  const [priceMin, setPriceMin] = useState('');
  const [priceMax, setPriceMax] = useState('');
  const [currency, setCurrency] = useState('INR');
  const [notes, setNotes] = useState('');

  const applyProperty = (value: PropertyResponse) => {
    setProperty(value);
    setName(value.name);
    setLocation(value.location ?? '');
    setStatusValue(value.status);
    setPriceMin(value.priceMin === null ? '' : String(value.priceMin));
    setPriceMax(value.priceMax === null ? '' : String(value.priceMax));
    setCurrency(value.currency);
    setNotes(value.notes ?? '');
  };

  useEffect(() => {
    if (!id) return;
    let active = true;
    getProperty(id)
      .then((value) => {
        if (active) {
          applyProperty(value);
          setError(null);
        }
      })
      .catch((e: unknown) => {
        if (active) setError(e instanceof Error ? e.message : 'Could not load the property.');
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [id]);

  const handleUpdate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!property) return;
    setSaving(true);
    setError(null);
    setStatus(null);
    try {
      const updated = await updateProperty(
        property.id,
        {
          name,
          location: location || null,
          status: statusValue,
          priceMin: priceMin ? Number(priceMin) : null,
          priceMax: priceMax ? Number(priceMax) : null,
          currency,
          notes: notes || null,
        },
        property.version,
      );
      applyProperty(updated);
      setStatus('Property updated.');
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not update the property.');
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <section className="page">
        <p role="status">Loading property…</p>
      </section>
    );
  }
  if (!property) {
    return (
      <section className="page">
        <h1>Property</h1>
        <p className="error-message">{error ?? 'Property not found.'}</p>
        <Link to="/properties">Back to properties</Link>
      </section>
    );
  }

  return (
    <section className="page property-detail-page">
      <p>
        <Link to="/properties">Back to properties</Link>
      </p>
      <h1>{property.name}</h1>
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {status ? <p role="status">{status}</p> : null}
      <p>
        {property.status} · {property.location ?? 'No location'} · {property.priceMin ?? ''}{' '}
        {property.priceMax ? `– ${property.priceMax}` : ''} {property.currency}
      </p>
      {property.notes ? <p>{property.notes}</p> : null}

      <h2>Edit property</h2>
      <form
        className="form-stack"
        aria-label="Edit property"
        onSubmit={(e) => void handleUpdate(e)}
      >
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
        <button type="submit" disabled={saving}>
          Save property
        </button>
      </form>

      <h2>Linked leads</h2>
      {property.linkedLeads.length === 0 ? (
        <p>No linked leads.</p>
      ) : (
        <ul>
          {property.linkedLeads.map((lead) => (
            <li key={lead.id}>
              <Link to={`/leads/${lead.id}`}>
                {lead.leadNumber} {lead.name}
              </Link>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
