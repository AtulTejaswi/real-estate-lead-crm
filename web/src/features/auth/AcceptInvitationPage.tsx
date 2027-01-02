import { useMemo, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router';
import { acceptInvitationWithSession } from '../../api/auth';

const MIN_LENGTH = 12;
const MAX_LENGTH = 128;

export function AcceptInvitationPage() {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const token = searchParams.get('token') ?? '';
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [result, setResult] = useState<'idle' | 'invalid' | 'weak' | 'error'>('idle');

  const length = useMemo(() => Array.from(newPassword).length, [newPassword]);
  const lengthOk = length >= MIN_LENGTH && length <= MAX_LENGTH;
  const confirmOk = confirmPassword.length > 0 && confirmPassword === newPassword;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!lengthOk || !confirmOk || !token || submitting) {
      return;
    }
    setSubmitting(true);
    setResult('idle');
    try {
      const outcome = await acceptInvitationWithSession(token, newPassword);
      if (outcome.status === 'OK') {
        void navigate('/home', { replace: true });
        return;
      }
      if (outcome.status === 'MFA') {
        sessionStorage.setItem('mfaToken', outcome.mfaToken);
        void navigate('/mfa', { replace: true });
        return;
      }
      if (outcome.status === 'WEAK_PASSWORD') {
        setResult('weak');
      } else if (outcome.status === 'INVALID_TOKEN') {
        setResult('invalid');
      } else {
        setResult('error');
      }
    } catch {
      setResult('error');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="page accept-invitation-page" aria-labelledby="accept-title">
      <h1 id="accept-title">Activate account</h1>
      <p>Set a password to open your workspace. You will sign in straight away.</p>
      {token ? (
        <p>
          <a
            className="button-link"
            href={`realestatecrm://app/accept-invitation?token=${encodeURIComponent(token)}`}
          >
            Open in app
          </a>{' '}
          If the app is installed, it opens this invitation. If not, set your password below.
        </p>
      ) : null}
      {!token ? (
        <p className="error-message" role="alert">
          This link is no longer valid. Ask your Admin for a new invitation.
        </p>
      ) : (
        <form
          className="form-stack"
          onSubmit={(e) => {
            void handleSubmit(e);
          }}
        >
          <label>
            New password
            <input
              name="newPassword"
              type="password"
              autoComplete="new-password"
              autoCapitalize="none"
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
              minLength={MIN_LENGTH}
              aria-describedby="password-rules"
              required
            />
          </label>
          <p id="password-rules" aria-live="polite">
            {MIN_LENGTH} to {MAX_LENGTH} characters.{' '}
            {lengthOk ? 'Length OK.' : `Currently ${length}.`}
          </p>
          <label>
            Confirm password
            <input
              name="confirmPassword"
              type="password"
              autoComplete="new-password"
              autoCapitalize="none"
              value={confirmPassword}
              onChange={(e) => setConfirmPassword(e.target.value)}
              required
            />
          </label>
          {confirmPassword.length > 0 && !confirmOk ? (
            <p className="error-message">Passwords do not match.</p>
          ) : null}
          <button type="submit" disabled={submitting || !lengthOk || !confirmOk}>
            {submitting ? 'Activating…' : 'Activate account'}
          </button>
        </form>
      )}
      {result === 'weak' ? (
        <p className="error-message" role="alert">
          This password is too weak or too common. Choose another.
        </p>
      ) : null}
      {result === 'invalid' ? (
        <p className="error-message" role="alert">
          This link is no longer valid. Ask your Admin for a new invitation.
        </p>
      ) : null}
      {result === 'error' ? (
        <p className="error-message" role="alert">
          Could not activate the account. Check your connection and try again.
        </p>
      ) : null}
      <p>
        <Link to="/sign-in">Go to sign in</Link>
      </p>
    </section>
  );
}
