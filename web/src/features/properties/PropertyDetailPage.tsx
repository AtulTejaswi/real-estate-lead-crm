import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router';
import { getProperty, type PropertyResponse } from '../../api/properties';

export function PropertyDetailPage() {
  const { id = '' } = useParams();
  const [property, setProperty] = useState<PropertyResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!id) return;
    let active = true;
    getProperty(id)
      .then((value) => {
        if (active) {
          setProperty(value);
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
      <p>
        {property.status} · {property.location ?? 'No location'} · {property.priceMin ?? ''}{' '}
        {property.priceMax ? `– ${property.priceMax}` : ''} {property.currency}
      </p>
      {property.notes ? <p>{property.notes}</p> : null}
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
