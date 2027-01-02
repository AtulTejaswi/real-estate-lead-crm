import { useState } from 'react';
import { useNavigate } from 'react-router';
import { enrolMfa, refresh } from '../../api/auth';

export function MfaEnrolPage() {
  const [step, setStep] = useState<'password' | 'confirm' | 'done'>('password');
  const [currentPassword, setCurrentPassword] = useState('');
  const [code, setCode] = useState('');
  const [secret, setSecret] = useState('');
  const [otpAuthUri, setOtpAuthUri] = useState('');
  const [recoveryCodes, setRecoveryCodes] = useState<string[]>([]);
  const [error, setError] = useState<string | null>(null);
  const navigate = useNavigate();

  const errorMessage = (code: string): string => {
    if (code === 'INVALID_CURRENT_PASSWORD') return 'Current password is incorrect.';
    if (code === 'MFA_ALREADY_ENABLED') return 'MFA is already enabled.';
    if (code === 'INVALID_CODE') return 'That code is not valid. Try again.';
    return 'Could not complete MFA setup.';
  };

  const handleBegin = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const result = await enrolMfa('begin', currentPassword);
    if (!result.ok) {
      setError(errorMessage(result.code));
      return;
    }
    setSecret(result.data.secret ?? '');
    setOtpAuthUri(result.data.otpAuthUri ?? '');
    setStep('confirm');
  };

  const handleConfirm = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const result = await enrolMfa('confirm', currentPassword, code);
    if (!result.ok) {
      setError(errorMessage(result.code));
      return;
    }
    setRecoveryCodes(result.data.recoveryCodes ?? []);
    setStep('done');
  };

  const handleContinue = async () => {
    setError(null);
    const refreshed = await refresh();
    if (!refreshed) {
      setError('Could not refresh your session. Sign in again.');
      return;
    }
    void navigate('/home');
  };

  return (
    <section className="page mfa-enrol-page">
      <h1>Set up two-factor authentication</h1>
      <p>
        Two-factor authentication is optional. Add an authenticator app to ask for a code at each
        sign-in.
      </p>

      {step === 'password' && (
        <form
          className="form-stack"
          onSubmit={(e) => {
            void handleBegin(e);
          }}
        >
          <label>
            Current password
            <input
              name="currentPassword"
              type="password"
              autoComplete="current-password"
              value={currentPassword}
              onChange={(e) => setCurrentPassword(e.target.value)}
              required
            />
          </label>
          <button type="submit">Start setup</button>
        </form>
      )}

      {step === 'confirm' && (
        <>
          <div className="mfa-secret">
            <p>Add this secret to your authenticator app, or open the setup link.</p>
            <label>
              Authenticator secret
              <input name="secret" type="text" readOnly value={secret} />
            </label>
            {otpAuthUri && (
              <p>
                <a href={otpAuthUri}>Open authenticator setup link</a>
              </p>
            )}
          </div>
          <form
            className="form-stack"
            onSubmit={(e) => {
              void handleConfirm(e);
            }}
          >
            <label>
              Verification code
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
            <button type="submit">Confirm</button>
          </form>
        </>
      )}

      {step === 'done' && (
        <div className="mfa-recovery">
          <p>Save these recovery codes now. They are shown only once.</p>
          <ul aria-label="Recovery codes">
            {recoveryCodes.map((recoveryCode) => (
              <li key={recoveryCode}>{recoveryCode}</li>
            ))}
          </ul>
          <button
            type="button"
            onClick={() => {
              void handleContinue();
            }}
          >
            Continue to CRM
          </button>
        </div>
      )}

      {error && <p className="error-message">{error}</p>}
    </section>
  );
}
