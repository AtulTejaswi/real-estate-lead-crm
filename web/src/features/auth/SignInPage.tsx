import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import { login } from '../../api/auth';

export function SignInPage() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [organisation, setOrganisation] = useState('');
  const [error, setError] = useState<string | null>(null);
  const navigate = useNavigate();

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    try {
      const result = await login(organisation, email, password);
      if (result.mfaRequired && result.mfaToken) {
        sessionStorage.setItem('mfaToken', result.mfaToken);
        void navigate('/mfa');
        return;
      }
      if (result.user?.mfaRequired && !result.user.mfaEnabled) {
        void navigate('/mfa-enrol');
        return;
      }
      void navigate('/home');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Login failed. Please try again.');
    }
  };

  return (
    <section className="page sign-in-page">
      <h1>Sign in</h1>
      <form
        className="form-stack"
        onSubmit={(e) => {
          void handleLogin(e);
        }}
      >
        <label>
          Organisation
          <input
            name="organisation"
            type="text"
            autoComplete="organization"
            value={organisation}
            onChange={(e) => setOrganisation(e.target.value)}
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
          />
        </label>
        <label>
          Password
          <input
            name="password"
            type="password"
            autoComplete="current-password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
          />
        </label>
        <button type="submit">Sign in</button>
      </form>
      <p>
        <Link to="/forgot-password">Forgot password?</Link>
      </p>
      {error && <p className="error-message">{error}</p>}
    </section>
  );
}
