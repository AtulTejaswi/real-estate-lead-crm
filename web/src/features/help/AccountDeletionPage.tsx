import { Link } from 'react-router';

export function AccountDeletionPage() {
  return (
    <section className="page account-deletion-page">
      <h1>Delete your account</h1>
      <p>This page explains how to ask for the deletion of your CRM account and personal data.</p>
      <h2>On the mobile app</h2>
      <ol>
        <li>Open Profile.</li>
        <li>Tap "Request account deletion".</li>
        <li>Add a reason if you want, then send the request.</li>
      </ol>
      <h2>By email</h2>
      <p>
        Ask your organisation Admin to create an erasure privacy request for your account, or use
        the support contact shown in the app. The Admin handles the request and removes your account
        data.
      </p>
      <h2>What happens next</h2>
      <p>
        The request is saved as a privacy request and handled by an Admin. When it is completed, the
        leads that match your phone or email, their files and their history are erased. The audit
        log keeps a record without contact details.
      </p>
      <p>
        <Link to="/privacy-policy">Privacy policy</Link> ·{' '}
        <Link to="/sign-in">Back to sign in</Link>
      </p>
    </section>
  );
}
