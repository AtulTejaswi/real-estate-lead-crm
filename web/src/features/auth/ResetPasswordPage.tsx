import { useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router';
import { resetPassword } from '../../api/auth';

const MIN_LENGTH = 12;
const MAX_LENGTH = 128;

export function ResetPasswordPage() {
  const [searchParams] = useSearchParams();
  const token = searchParams.get('token') ?? '';
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [result, setResult] = useState<'idle' | 'ok' | 'invalid' | 'weak' | 'error'>('idle');

  const length = useMemo(() => Array.from(newPassword).length, [newPassword]);
  const lengthOk = length >= MIN_LENGTH && length <= MAX_LENGTH;
  const confirmOk = confirmPassword.length > 0 && confirmPassword === newPassword;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!lengthOk || !confirmOk || !token) {
      return;
    }
    setSubmitting(true);
    setResult('idle');
    try {
      const status = await resetPassword(token, newPassword);
      if (status === 'OK') {
        setResult('ok');
      } else if (status === 'WEAK_PASSWORD') {
        setResult('weak');
      } else if (status === 'INVALID_TOKEN') {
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

  if (result === 'ok') {
    return (
      <section className="page reset-password-page">
        <h1>Reset password</h1>
        <p role="status">Password updated. Sign in with your new password.</p>
        <p>
          <Link to="/sign-in">Go to sign in</Link>
        </p>
      </section>
    );
  }

  return (
    <section className="page reset-password-page">
      <h1>Reset password</h1>
      {!token ? (
        <p className="error-message">
          This link is no longer valid. <Link to="/forgot-password">Request a new one.</Link>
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
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
              required
            />
          </label>
          <p aria-live="polite">
            {MIN_LENGTH} to {MAX_LENGTH} characters.{' '}
            {lengthOk ? 'Length OK.' : `Currently ${length}.`}
          </p>
          <label>
            Confirm password
            <input
              name="confirmPassword"
              type="password"
              autoComplete="new-password"
              value={confirmPassword}
              onChange={(e) => setConfirmPassword(e.target.value)}
              required
            />
          </label>
          {confirmPassword.length > 0 && !confirmOk ? (
            <p className="error-message">Passwords do not match.</p>
          ) : null}
          <button type="submit" disabled={submitting || !lengthOk || !confirmOk}>
            {submitting ? 'Setting password…' : 'Set password'}
          </button>
        </form>
      )}
      {result === 'weak' ? (
        <p className="error-message">This password is too weak or too common. Choose another.</p>
      ) : null}
      {result === 'invalid' ? (
        <p className="error-message">
          This link is no longer valid. <Link to="/forgot-password">Request a new one.</Link>
        </p>
      ) : null}
      {result === 'error' ? (
        <p className="error-message">Could not reset the password. Please try again.</p>
      ) : null}
      <p>
        <Link to="/sign-in">Back to sign in</Link>
      </p>
    </section>
  );
}
