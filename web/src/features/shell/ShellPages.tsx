import { ShellPlaceholder } from '../../components/ShellPlaceholder';

export function HomePage() {
  return (
    <ShellPlaceholder
      title="Home"
      phase="Phase 5"
      description="Overdue and today's follow-ups, visits and key counts will appear here."
    />
  );
}

export function LeadsPage() {
  return (
    <ShellPlaceholder
      title="Leads"
      phase="Phase 3"
      description="Search, filters, saved views and the lead list will appear here."
    />
  );
}

export function FollowUpsPage() {
  return (
    <ShellPlaceholder
      title="Follow-ups"
      phase="Phase 5"
      description="Overdue, today and upcoming follow-ups will appear here."
    />
  );
}

export function VisitsPage() {
  return (
    <ShellPlaceholder
      title="Visits"
      phase="Phase 5"
      description="Scheduled visits and outcomes will appear here."
    />
  );
}

export function PropertiesPage() {
  return (
    <ShellPlaceholder
      title="Properties"
      phase="Phase 6"
      description="Properties and their linked leads will appear here."
    />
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
      <p className="description">Charts with table alternatives and drill-down lists will appear here.</p>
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
          {dummyData.map(item => (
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
