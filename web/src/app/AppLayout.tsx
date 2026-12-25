import { useEffect, useState } from 'react';
import { NavLink, Outlet, useLocation, useNavigate } from 'react-router';
import { getAccessToken, refresh, setAccessToken, validateSession } from '../api/auth';

const NAV_ITEMS = [
  { to: '/home', label: 'Home' },
  { to: '/leads', label: 'Leads' },
  { to: '/follow-ups', label: 'Follow-ups' },
  { to: '/visits', label: 'Visits' },
  { to: '/properties', label: 'Properties' },
  { to: '/export-jobs', label: 'Import/Export' },
  { to: '/report-defs', label: 'Report definitions' },
  { to: '/privacy-requests', label: 'Privacy requests' },
  { to: '/retention-jobs', label: 'Retention jobs' },
  { to: '/reports', label: 'Reports' },
  { to: '/users', label: 'Users' },
  { to: '/teams', label: 'Teams' },
  { to: '/audit', label: 'Audit log' },
  { to: '/settings', label: 'Settings' },
] as const;

const PUBLIC_PATHS = new Set([
  '/sign-in',
  '/forgot-password',
  '/reset-password',
  '/accept-invitation',
  '/mfa',
  '/mfa-enrol',
]);

export function AppLayout() {
  const location = useLocation();
  const navigate = useNavigate();
  const [readyPath, setReadyPath] = useState<string | null>(null);

  useEffect(() => {
    if (PUBLIC_PATHS.has(location.pathname)) {
      return;
    }
    let cancelled = false;
    const ensureSession = async () => {
      let valid: boolean;
      if (getAccessToken()) {
        valid = await validateSession();
        if (!valid) {
          setAccessToken(null);
        }
      } else {
        valid = (await refresh()) !== null;
      }
      if (cancelled) {
        return;
      }
      if (valid) {
        setReadyPath(location.pathname);
      } else {
        void navigate('/sign-in', { replace: true });
      }
    };
    void ensureSession();
    return () => {
      cancelled = true;
    };
  }, [location.pathname, navigate]);

  const isReady = PUBLIC_PATHS.has(location.pathname) || readyPath === location.pathname;

  return (
    <>
      <a className="skip-link" href="#main">
        Skip to main content
      </a>
      <div className="app-shell">
        <header className="app-header">
          <div className="brand">
            <span className="brand-name">Real Estate CRM</span>
            {import.meta.env.DEV ? (
              <span className="dev-banner" data-testid="dev-banner">
                DEV
              </span>
            ) : null}
          </div>
          <NavLink className="sign-in-link" to="/sign-in">
            Sign in
          </NavLink>
        </header>
        <div className="app-body">
          <nav className="app-nav" aria-label="Main">
            <ul>
              {NAV_ITEMS.map((item) => (
                <li key={item.to}>
                  <NavLink
                    to={item.to}
                    className={({ isActive }) => (isActive ? 'nav-link active' : 'nav-link')}
                  >
                    {item.label}
                  </NavLink>
                </li>
              ))}
            </ul>
          </nav>
          <main id="main" className="app-main" tabIndex={-1}>
            {isReady ? <Outlet /> : null}
          </main>
        </div>
      </div>
    </>
  );
}
