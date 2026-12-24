import { useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router';
import { verifyMfa } from '../../api/auth';

export function MfaPage() {
  const location = useLocation();
  const state = location.state as { mfaToken?: string } | null;
  const mfaToken = state?.mfaToken ?? sessionStorage.getItem('mfaToken') ?? '';
  const [mode, setMode] = useState<'totp' | 'recovery'>('totp');
  const [code, setCode] = useState('');
  const [recoveryCode, setRecoveryCode] = useState('');
  const [error, setError] = useState<string | null>(null);
  const navigate = useNavigate();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    if (!mfaToken) {
      setError('Your sign-in expired. Sign in again.');
      return;
    }
    const result =
      mode === 'totp'
        ? await verifyMfa(mfaToken, code)
        : await verifyMfa(mfaToken, undefined, recoveryCode);
    if (!result.ok) {
      if (result.code === 'INVALID_MFA_TOKEN') {
        sessionStorage.removeItem('mfaToken');
        setError('Your sign-in expired. Sign in again.');
      } else {
        setError('That code is not valid. Try again.');
      }
      return;
    }
    sessionStorage.removeItem('mfaToken');
    if (result.user?.mfaRequired && !result.user.mfaEnabled) {
      void navigate('/mfa-enrol');
      return;
    }
    void navigate('/home');
  };

  return (
    <section className="page mfa-page">
      <h1>Two-factor verification</h1>
      <p>Enter the 6-digit code from your authenticator app, or use a recovery code.</p>
      <form
        className="form-stack"
        onSubmit={(e) => {
          void handleSubmit(e);
        }}
      >
        {mode === 'totp' ? (
          <label>
            Authentication code
            <input
              name="code"
              type="text"
              inputMode="numeric"
              autoComplete="one-time-code"
              pattern="[0-9]{6}"
              maxLength={6}
              value={code}
              onChange={(e) => setCode(e.target.value)}
              required
            />
          </label>
        ) : (
          <label>
            Recovery code
            <input
              name="recoveryCode"
              type="text"
              autoComplete="off"
              value={recoveryCode}
              onChange={(e) => setRecoveryCode(e.target.value)}
              required
            />
          </label>
        )}
        <button type="submit">Verify</button>
      </form>
      <p>
        <button
          type="button"
          className="link-button"
          onClick={() => {
            setMode(mode === 'totp' ? 'recovery' : 'totp');
            setError(null);
          }}
        >
          {mode === 'totp' ? 'Use a recovery code' : 'Use an authenticator code'}
        </button>
      </p>
      <p>
        <Link to="/sign-in">Back to sign in</Link>
      </p>
      {error && <p className="error-message">{error}</p>}
    </section>
  );
}
