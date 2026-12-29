import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import { login } from '../../api/auth';
import { BrandMark } from '../../app/BrandMark';
import { Icon } from '../../app/icons';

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
    <section className="signin-page" aria-labelledby="signin-title">
      <div className="signin-showcase">
        <div className="showcase-top">
          <span className="showcase-brand">
            <BrandMark size={34} />
            <span>Real Estate CRM</span>
          </span>
          <span className="showcase-chip">Sales workspace</span>
        </div>

        <div className="showcase-copy">
          <p className="eyebrow eyebrow--light">Built for property teams</p>
          <h2>
            Every enquiry,
            <br />
            <span>followed through.</span>
          </h2>
          <p className="showcase-lead">
            From the first call to the closed deal. Leads, follow-ups and site visits live in one
            calm workspace your whole team can trust.
          </p>
        </div>

        <ul className="showcase-points">
          <li>
            <span className="point-check">
              <Icon name="check" size={14} />
            </span>
            Overdue follow-ups surface first, so nothing slips away.
          </li>
          <li>
            <span className="point-check">
              <Icon name="check" size={14} />
            </span>
            Plan site visits and keep every property detail close.
          </li>
          <li>
            <span className="point-check">
              <Icon name="check" size={14} />
            </span>
            Reports and audit trails that stay clear for the whole office.
          </li>
        </ul>

        <svg
          className="showcase-art"
          viewBox="0 0 420 260"
          fill="none"
          aria-hidden="true"
          focusable="false"
        >
          <path
            d="M40 232h340M72 232V150l78-58 78 58v82"
            stroke="rgba(242,195,158,0.45)"
            strokeWidth="1.6"
            strokeLinejoin="round"
          />
          <path
            d="M150 232v-46h34v46M108 170h18M102 190h18M194 170h22M194 190h22"
            stroke="rgba(242,195,158,0.35)"
            strokeWidth="1.6"
            strokeLinejoin="round"
          />
          <path
            d="M262 232V118l44-28 44 28v114"
            stroke="rgba(242,195,158,0.3)"
            strokeWidth="1.6"
            strokeLinejoin="round"
          />
          <path
            d="M290 232v-34h30v34M282 142h14M282 158h14M318 142h14M318 158h14"
            stroke="rgba(242,195,158,0.25)"
            strokeWidth="1.6"
            strokeLinejoin="round"
          />
          <circle cx="330" cy="56" r="22" stroke="rgba(242,195,158,0.3)" strokeWidth="1.6" />
          <path
            d="M30 62c26-18 54-18 78 0M44 80c16-10 32-10 48 0"
            stroke="rgba(242,195,158,0.22)"
            strokeWidth="1.6"
            strokeLinecap="round"
          />
        </svg>

        <p className="showcase-foot">Role-based access · Audit trail · Built for growing teams</p>
      </div>

      <div className="signin-panel">
        <div className="signin-card">
          <p className="eyebrow">Welcome back</p>
          <h1 id="signin-title">Sign in</h1>
          <p className="signin-lead">Enter your workspace details to open your desk.</p>

          <form
            className="form-stack signin-form"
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
                placeholder="your-agency"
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
                placeholder="you@company.com"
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
                placeholder="Enter your password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
              />
            </label>
            {error ? (
              <p className="error-message" role="alert">
                {error}
              </p>
            ) : null}
            <button type="submit" className="btn btn-primary btn-lg btn-block">
              Sign in
              <Icon name="arrow-right" size={17} />
            </button>
          </form>

          <div className="signin-row">
            <Link to="/forgot-password">Forgot password?</Link>
          </div>

          <p className="signin-note">
            New to your team? Ask your Admin to send an invitation to your work email. Access is
            limited to your role and organisation.
            <br />
            <Link to="/privacy-policy">Privacy policy</Link> ·{' '}
            <Link to="/account-deletion">Delete your account</Link>
          </p>
        </div>
      </div>
    </section>
  );
}
