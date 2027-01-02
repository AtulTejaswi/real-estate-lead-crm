import { useState } from 'react';
import { Link } from 'react-router';
import { forgotPassword } from '../../api/auth';

export function ForgotPasswordPage() {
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
      const accepted = await forgotPassword(null, email);
      if (accepted) {
        setMessage(
          'Check your email. If an account exists for this address, we sent a reset link.',
        );
      } else {
        setError('Could not send the request. Check your connection and try again.');
      }
    } catch {
      setError('Could not send the request. Check your connection and try again.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page forgot-password-page" aria-labelledby="forgot-title">
      <h1 id="forgot-title">Forgot password</h1>
      <p>Enter your work email. We will send a link to reset your password.</p>
      <form
        className="form-stack"
        onSubmit={(e) => {
          void handleSubmit(e);
        }}
      >
        <label>
          Email
          <input
            name="email"
            type="email"
            inputMode="email"
            autoComplete="username"
            autoCapitalize="none"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
        </label>
        <button type="submit" disabled={submitting || !email.trim()}>
          {submitting ? 'Sending…' : 'Send reset link'}
        </button>
      </form>
      {message ? <p role="status">{message}</p> : null}
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      <p>
        <Link to="/sign-in">Back to sign in</Link>
      </p>
    </section>
  );
}
