import { useState } from 'react';
import { Link } from 'react-router';
import { forgotPassword } from '../../api/auth';

export function ForgotPasswordPage() {
  const [organisationSlug, setOrganisationSlug] = useState('');
  const [email, setEmail] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    setError(null);
    setMessage(null);
    try {
      const accepted = await forgotPassword(organisationSlug, email);
      if (accepted) {
        setMessage('If an account exists, we sent instructions.');
      } else {
        setError('Could not send the request. Please try again.');
      }
    } catch {
      setError('Could not send the request. Please try again.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page forgot-password-page">
      <h1>Forgot password</h1>
      <form
        className="form-stack"
        onSubmit={(e) => {
          void handleSubmit(e);
        }}
      >
        <label>
          Organisation
          <input
            name="organisation"
            type="text"
            autoComplete="organization"
            value={organisationSlug}
            onChange={(e) => setOrganisationSlug(e.target.value)}
            required
          />
        </label>
        <label>
          Email
          <input
            name="email"
            type="email"
            autoComplete="username"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
        </label>
        <button type="submit" disabled={submitting}>
          {submitting ? 'Sending…' : 'Send reset link'}
        </button>
      </form>
      {message ? <p role="status">{message}</p> : null}
      {error ? <p className="error-message">{error}</p> : null}
      <p>
        <Link to="/sign-in">Back to sign in</Link>
      </p>
    </section>
  );
}
