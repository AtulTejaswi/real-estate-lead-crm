import { useState } from 'react';

/** Phase 7: Import/Export jobs – simple demo table with local add. */
export function ImportExportPage() {
  const [jobs, setJobs] = useState([
    { id: '1', fileType: 'CSV', status: 'COMPLETED', createdAt: '2026-12-01T10:00:00Z' },
    { id: '2', fileType: 'XLSX', status: 'PENDING', createdAt: '2026-12-02T11:30:00Z' },
  ]);

  const addJob = () => {
    const nextId = String(jobs.length + 1);
    setJobs([
      ...jobs,
      { id: nextId, fileType: 'CSV', status: 'PENDING', createdAt: new Date().toISOString() },
    ]);
  };

  return (
    <section className="page">
      <h1>Import / Export</h1>
      <p>Manage export jobs and bulk imports.</p>
      <button onClick={addJob}>Create sample export job</button>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Type</th>
            <th>Status</th>
            <th>Created at</th>
          </tr>
        </thead>
        <tbody>
          {jobs.map((job) => (
            <tr key={job.id}>
              <td>{job.id}</td>
              <td>{job.fileType}</td>
              <td>{job.status}</td>
              <td>{job.createdAt}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}

/** Phase 7: Report definitions – static sample data with local add. */
export function ReportDefsPage() {
  const [reportDefs, setReportDefs] = useState([
    { id: '1', name: 'Sales Pipeline', type: 'CHART', isPublic: true },
    { id: '2', name: 'Lead Conversion', type: 'TABLE', isPublic: false },
  ]);

  const addReportDef = () => {
    const nextId = String(reportDefs.length + 1);
    setReportDefs([
      ...reportDefs,
      { id: nextId, name: `New Report ${nextId}`, type: 'CHART', isPublic: false },
    ]);
  };

  return (
    <section className="page">
      <h1>Report Definitions</h1>
      <p>Define reusable report templates for dashboards and exports.</p>
      <button onClick={addReportDef}>Create sample report definition</button>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Name</th>
            <th>Type</th>
            <th>Public</th>
          </tr>
        </thead>
        <tbody>
          {reportDefs.map((rd) => (
            <tr key={rd.id}>
              <td>{rd.id}</td>
              <td>{rd.name}</td>
              <td>{rd.type}</td>
              <td>{rd.isPublic ? 'Yes' : 'No'}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}

/** Phase 7: Privacy requests – sample data with local add. */
export function PrivacyRequestsPage() {
  const [requests, setRequests] = useState([
    { id: '1', requestType: 'ACCESS', subjectType: 'LEAD', status: 'PENDING' },
    { id: '2', requestType: 'DELETE', subjectType: 'CONTACT', status: 'COMPLETED' },
  ]);

  const addRequest = () => {
    const nextId = String(requests.length + 1);
    setRequests([...requests, { id: nextId, requestType: 'EXPORT', subjectType: 'LEAD', status: 'PENDING' }]);
  };

  return (
    <section className="page">
      <h1>Privacy Requests</h1>
      <p>Track GDPR / CCPA access, deletion and export requests.</p>
      <button onClick={addRequest}>Create sample privacy request</button>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Type</th>
            <th>Subject</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          {requests.map((req) => (
            <tr key={req.id}>
              <td>{req.id}</td>
              <td>{req.requestType}</td>
              <td>{req.subjectType}</td>
              <td>{req.status}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}

/** Phase 7: Retention jobs – sample data with local add. */
export function RetentionJobsPage() {
  const [jobs, setJobs] = useState([
    { id: '1', tableName: 'leads', status: 'COMPLETED', scheduledAt: '2026-12-01T10:00:00Z' },
    { id: '2', tableName: 'visits', status: 'PENDING', scheduledAt: '2026-12-10T10:00:00Z' },
  ]);

  const addJob = () => {
    const nextId = String(jobs.length + 1);
    setJobs([
      ...jobs,
      { id: nextId, tableName: 'properties', status: 'PENDING', scheduledAt: new Date().toISOString() },
    ]);
  };

  return (
    <section className="page">
      <h1>Retention Jobs</h1>
      <p>Schedule retention policies and purges.</p>
      <button onClick={addJob}>Create sample retention job</button>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Table</th>
            <th>Status</th>
            <th>Scheduled at</th>
          </tr>
        </thead>
        <tbody>
          {jobs.map((job) => (
            <tr key={job.id}>
              <td>{job.id}</td>
              <td>{job.tableName}</td>
              <td>{job.status}</td>
              <td>{job.scheduledAt}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </section>
  );
}
