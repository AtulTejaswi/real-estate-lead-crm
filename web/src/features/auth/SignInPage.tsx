import { useState } from 'react';
import { Link, useNavigate } from 'react-router';
import {
  chooseWorkspace,
  forgetRememberedWorkspace,
  login,
  rememberedEmail,
  rememberedWorkspace,
  type WorkspaceOption,
} from '../../api/auth';
import { BrandMark } from '../../app/BrandMark';
import { Icon } from '../../app/icons';

interface WorkspaceChoice {
  token: string;
  workspaces: WorkspaceOption[];
}

export function SignInPage() {
  const [email, setEmail] = useState(() => rememberedEmail());
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [rememberedSlug, setRememberedSlug] = useState(() => rememberedWorkspace());
  const [choice, setChoice] = useState<WorkspaceChoice | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const navigate = useNavigate();

  const finishSignIn = (result: Awaited<ReturnType<typeof login>>) => {
    if (result.mfaRequired && result.mfaToken) {
      sessionStorage.setItem('mfaToken', result.mfaToken);
      void navigate('/mfa');
      return;
    }
    void navigate('/home');
  };

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    if (submitting) return;
    setError(null);
    setSubmitting(true);
    try {
      // Use the remembered workspace first. If it no longer matches, try without it so a moved
      // account still signs in and the server can resolve the workspace from email and password.
      let result;
      try {
        result = await login(rememberedSlug || null, email, password);
      } catch (firstError) {
        if (
          rememberedSlug &&
          firstError instanceof Error &&
          /not correct/i.test(firstError.message)
        ) {
          forgetRememberedWorkspace();
          setRememberedSlug('');
          result = await login(null, email, password);
        } else {
          throw firstError;
        }
      }
      if (result.workspaceSelectionRequired && result.workspaceToken) {
        setChoice({ token: result.workspaceToken, workspaces: result.workspaces ?? [] });
        setPassword('');
        setSubmitting(false);
        return;
      }
      finishSignIn(result);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Sign in could not be completed. Try again.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleChooseWorkspace = async (slug: string) => {
    if (!choice || submitting) return;
    setError(null);
    setSubmitting(true);
    try {
      const result = await chooseWorkspace(choice.token, slug, email);
      finishSignIn(result);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Sign in could not be completed. Try again.');
      setChoice(null);
    } finally {
      setSubmitting(false);
    }
  };

  const handleAnotherWorkspace = () => {
    forgetRememberedWorkspace();
    setRememberedSlug('');
    setChoice(null);
    setError(null);
  };

  if (choice) {
    return (
      <section className="signin-page" aria-labelledby="signin-title">
        <div className="signin-panel">
          <div className="signin-card">
            <p className="eyebrow">Choose a workspace</p>
            <h1 id="signin-title">Which workspace?</h1>
            <p className="signin-lead">
              Your email and password match more than one workspace. Choose the one to open.
            </p>
            <ul className="workspace-choice-list">
              {choice.workspaces.map((workspace) => (
                <li key={workspace.slug}>
                  <button
                    type="button"
                    className="btn btn-secondary btn-block workspace-choice"
                    disabled={submitting}
                    onClick={() => void handleChooseWorkspace(workspace.slug)}
                  >
                    <span className="workspace-choice-name">
                      {workspace.name || workspace.slug}
                    </span>
                    <span className="workspace-choice-slug">{workspace.slug}</span>
                  </button>
                </li>
              ))}
            </ul>
            {error ? (
              <p className="error-message" role="alert" id="signin-error">
                {error}
              </p>
            ) : null}
            <div className="signin-row">
              <button type="button" className="link-button" onClick={handleAnotherWorkspace}>
                Sign in to another workspace
              </button>
            </div>
          </div>
        </div>
      </section>
    );
  }

  return (
    <section className="signin-page" aria-labelledby="signin-title">
      <div className="signin-showcase">
        <div className="showcase-top">
          <span className="showcase-brand">
            <BrandMark size={34} />
            <span>Real Estate CRM</span>
          </span>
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
      </div>

      <div className="signin-panel">
        <div className="signin-card">
          <span className="signin-brand-mobile">
            <BrandMark size={28} />
            <span>Real Estate CRM</span>
          </span>
          <p className="eyebrow">Welcome back</p>
          <h1 id="signin-title">Sign in</h1>
          <p className="signin-lead">Use your work email and password.</p>

          <form
            className="form-stack signin-form"
            noValidate
            onSubmit={(e) => {
              void handleLogin(e);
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
                autoCorrect="off"
                spellCheck={false}
                placeholder="you@company.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                aria-invalid={error ? true : undefined}
                aria-describedby={error ? 'signin-error' : undefined}
                required
              />
            </label>
            <label>
              Password
              <span className="password-field">
                <input
                  name="password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  autoCapitalize="none"
                  placeholder="Enter your password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  aria-invalid={error ? true : undefined}
                  aria-describedby={error ? 'signin-error' : undefined}
                  required
                />
                <button
                  type="button"
                  className="password-toggle"
                  aria-label={showPassword ? 'Hide password' : 'Show password'}
                  aria-pressed={showPassword}
                  onClick={() => setShowPassword((v) => !v)}
                >
                  {showPassword ? 'Hide' : 'Show'}
                </button>
              </span>
            </label>
            {error ? (
              <p className="error-message" role="alert" id="signin-error">
                {error}
              </p>
            ) : null}
            <button
              type="submit"
              className="btn btn-primary btn-lg btn-block"
              disabled={submitting || !email.trim() || !password}
            >
              {submitting ? 'Signing in…' : 'Sign in'}
              {submitting ? null : <Icon name="arrow-right" size={17} />}
            </button>
          </form>

          <div className="signin-row">
            <Link to="/forgot-password">Forgot password?</Link>
            {rememberedSlug ? (
              <button type="button" className="link-button" onClick={handleAnotherWorkspace}>
                Sign in to another workspace
              </button>
            ) : null}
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
