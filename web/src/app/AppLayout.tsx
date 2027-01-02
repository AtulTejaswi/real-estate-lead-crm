import { Suspense, useEffect, useState } from 'react';
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router';
import {
  clearLocalCrmData,
  getAccessToken,
  getMe,
  logout,
  refreshSession,
  setAccessToken,
  shouldSignOutForIdle,
  validateSession,
  type MeResponse,
} from '../api/auth';
import { BrandMark } from './BrandMark';
import { Icon, type IconName } from './icons';
import { RouteBoundary } from './RouteBoundary';

function RouteFallback() {
  return (
    <div className="loading-state route-loading" role="status">
      Loading…
    </div>
  );
}

const NAV_GROUPS: ReadonlyArray<{
  label: string;
  items: ReadonlyArray<{ to: string; label: string; icon: IconName }>;
}> = [
  {
    label: 'Workspace',
    items: [
      { to: '/home', label: 'Home', icon: 'home' },
      { to: '/leads', label: 'Leads', icon: 'leads' },
      { to: '/follow-ups', label: 'Follow-ups', icon: 'followups' },
      { to: '/visits', label: 'Visits', icon: 'visits' },
      { to: '/properties', label: 'Properties', icon: 'properties' },
    ],
  },
  {
    label: 'Tools',
    items: [
      { to: '/imports', label: 'Import', icon: 'imports' },
      { to: '/reports', label: 'Reports', icon: 'reports' },
    ],
  },
  {
    label: 'Organisation',
    items: [
      { to: '/users', label: 'Users', icon: 'users' },
      { to: '/teams', label: 'Teams', icon: 'teams' },
      { to: '/audit', label: 'Audit log', icon: 'audit' },
      { to: '/security', label: 'Security', icon: 'lock' },
      { to: '/settings', label: 'Settings', icon: 'settings' },
      { to: '/help', label: 'Help', icon: 'help' },
    ],
  },
];

const NAV_ITEMS = NAV_GROUPS.flatMap((group) => group.items);

const PUBLIC_PATHS = new Set([
  '/sign-in',
  '/forgot-password',
  '/reset-password',
  '/accept-invitation',
  '/mfa',
  '/mfa-enrol',
  '/account-deletion',
  '/privacy-policy',
]);

const ROLE_LABELS: Record<string, string> = {
  ADMIN: 'Admin',
  MANAGER: 'Manager',
  AGENT: 'Agent',
  VIEWER: 'Viewer',
  SUPER_ADMIN: 'Super admin',
};

function initialsOf(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  const first = parts[0] ?? '';
  const last = parts[parts.length - 1] ?? '';
  if (!first) return 'U';
  if (parts.length === 1) return first.slice(0, 2).toUpperCase();
  return ((first[0] ?? '') + (last[0] ?? '')).toUpperCase();
}

function Brand({ subtitle }: { subtitle?: string }) {
  return (
    <Link className="brand" to="/home">
      <BrandMark />
      <span className="brand-text">
        <span className="brand-name">Real Estate CRM</span>
        {subtitle ? <span className="brand-sub">{subtitle}</span> : null}
      </span>
    </Link>
  );
}

export function AppLayout() {
  const location = useLocation();
  const navigate = useNavigate();
  const [readyPath, setReadyPath] = useState<string | null>(null);
  const [me, setMe] = useState<MeResponse | null>(null);
  const [offline, setOffline] = useState(false);
  const [retryKey, setRetryKey] = useState(0);

  useEffect(() => {
    if (PUBLIC_PATHS.has(location.pathname)) {
      return;
    }
    let cancelled = false;
    const ensureSession = async () => {
      if (getAccessToken()) {
        const valid = await validateSession();
        if (cancelled) return;
        if (valid) {
          // The session is still valid. A network loss never signs the user out.
          setReadyPath(location.pathname);
          return;
        }
        setAccessToken(null);
      }
      const outcome = await refreshSession();
      if (cancelled) {
        return;
      }
      if (outcome.status === 'ok') {
        setOffline(false);
        setReadyPath(location.pathname);
      } else if (outcome.status === 'network') {
        // Keep the session and any cached data; show an offline state instead of the login page.
        setOffline(true);
      } else {
        void navigate('/sign-in', { replace: true });
      }
    };
    void ensureSession();
    return () => {
      cancelled = true;
    };
  }, [location.pathname, navigate, retryKey]);

  useEffect(() => {
    const goOnline = () => {
      setOffline(false);
      setRetryKey((n) => n + 1);
    };
    const goOffline = () => setOffline(true);
    window.addEventListener('online', goOnline);
    window.addEventListener('offline', goOffline);
    return () => {
      window.removeEventListener('online', goOnline);
      window.removeEventListener('offline', goOffline);
    };
  }, []);

  useEffect(() => {
    if (PUBLIC_PATHS.has(location.pathname)) {
      return;
    }
    let cancelled = false;
    getMe()
      .then((result) => {
        if (!cancelled) setMe(result);
      })
      .catch(() => {
        /* Keep the shell usable if profile details cannot be loaded. */
      });
    return () => {
      cancelled = true;
    };
  }, [location.pathname]);

  useEffect(() => {
    if (PUBLIC_PATHS.has(location.pathname)) {
      return;
    }
    let lastActivity = Date.now();
    const markActive = () => {
      lastActivity = Date.now();
    };
    const events = ['mousedown', 'keydown', 'touchstart', 'scroll', 'pointermove'] as const;
    events.forEach((eventName) =>
      window.addEventListener(eventName, markActive, { passive: true }),
    );
    const timer = window.setInterval(() => {
      if (shouldSignOutForIdle(lastActivity, Date.now())) {
        window.clearInterval(timer);
        void logout().finally(() => {
          void navigate('/sign-in', { replace: true });
        });
      }
    }, 30_000);
    return () => {
      window.clearInterval(timer);
      events.forEach((eventName) => window.removeEventListener(eventName, markActive));
    };
  }, [location.pathname, navigate]);

  const isPublic = PUBLIC_PATHS.has(location.pathname);
  const isSignIn = location.pathname === '/sign-in';

  if (isPublic) {
    return (
      <div className={isSignIn ? 'public-shell public-shell--auth' : 'public-shell'}>
        <a className="skip-link" href="#main">
          Skip to main content
        </a>
        {!isSignIn ? (
          <header className="public-header">
            <Brand subtitle="Sales workspace" />
          </header>
        ) : null}
        <main
          id="main"
          className={isSignIn ? 'public-main public-main--flush' : 'public-main'}
          tabIndex={-1}
        >
          <RouteBoundary resetKey={location.pathname}>
            <Suspense fallback={<RouteFallback />}>
              <Outlet />
            </Suspense>
          </RouteBoundary>
        </main>
      </div>
    );
  }

  const isReady = readyPath === location.pathname;
  const currentItem =
    [...NAV_ITEMS]
      .sort((a, b) => b.to.length - a.to.length)
      .find(
        (item) => location.pathname === item.to || location.pathname.startsWith(`${item.to}/`),
      ) ?? null;
  const currentTitle = currentItem?.label ?? 'Workspace';
  const displayName = me?.name?.trim() || 'Your workspace';
  const roleLabel = me?.role ? (ROLE_LABELS[me.role] ?? me.role) : 'Member';
  const today = new Date().toLocaleDateString(undefined, {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
  });

  if (!isReady && offline) {
    return (
      <div className="public-shell">
        <main id="main" className="public-main" tabIndex={-1}>
          <section className="page offline-page" aria-labelledby="offline-title">
            <h1 id="offline-title">You are offline</h1>
            <p>
              Your session is still open. Check your internet connection. The page will open when
              you are back online.
            </p>
            <button
              type="button"
              className="btn btn-primary"
              onClick={() => setRetryKey((n) => n + 1)}
            >
              Try again
            </button>
          </section>
        </main>
      </div>
    );
  }

  const handleSignOut = async () => {
    try {
      await logout();
    } finally {
      clearLocalCrmData();
      void navigate('/sign-in', { replace: true });
    }
  };

  return (
    <>
      <a className="skip-link" href="#main">
        Skip to main content
      </a>
      <div className="app-shell">
        <aside className="sidebar">
          <div className="sidebar-head">
            <Brand subtitle="Sales workspace" />
            {import.meta.env.DEV ? (
              <span className="dev-banner" data-testid="dev-banner">
                DEV
              </span>
            ) : null}
          </div>

          <nav className="app-nav" aria-label="Main">
            {NAV_GROUPS.map((group) => (
              <div className="nav-group" key={group.label}>
                <p className="nav-group-label">{group.label}</p>
                <ul>
                  {group.items.map((item) => (
                    <li key={item.to}>
                      <NavLink
                        to={item.to}
                        className={({ isActive }) => (isActive ? 'nav-link active' : 'nav-link')}
                      >
                        <Icon name={item.icon} size={17} />
                        <span>{item.label}</span>
                      </NavLink>
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </nav>

          <div className="sidebar-foot">
            <div className="sidebar-card">
              <p className="sidebar-card-title">Keep every deal moving</p>
              <p className="sidebar-card-text">
                Log the next step after every call. Overdue tasks show first on Home.
              </p>
              <Link className="sidebar-card-link" to="/help">
                Open help centre <Icon name="arrow-right" size={14} />
              </Link>
            </div>
          </div>
        </aside>

        <div className="app-workspace">
          <header className="topbar">
            <div className="topbar-left">
              <span className="topbar-crumb">Workspace</span>
              <span className="topbar-sep" aria-hidden="true">
                /
              </span>
              <span className="topbar-title">{currentTitle}</span>
            </div>
            <div className="topbar-right">
              <span className="topbar-date">{today}</span>
              <div className="user-chip">
                <span className="avatar" aria-hidden="true">
                  {initialsOf(me?.name ?? '')}
                </span>
                <span className="user-meta">
                  <span className="user-name">{displayName}</span>
                  <span className="user-role">{roleLabel}</span>
                </span>
              </div>
              <button
                type="button"
                className="btn btn-secondary btn-sm signout-btn"
                aria-label="Sign out"
                onClick={() => void handleSignOut()}
              >
                <Icon name="logout" size={16} />
                <span className="signout-label">Sign out</span>
              </button>
            </div>
          </header>
          {offline ? (
            <p className="offline-banner" role="status">
              You are offline. Showing saved data. Actions will fail until you are back online.
            </p>
          ) : null}
          <main id="main" className="app-main" tabIndex={-1}>
            {isReady ? (
              <RouteBoundary resetKey={location.pathname}>
                <Suspense fallback={<RouteFallback />}>
                  <Outlet />
                </Suspense>
              </RouteBoundary>
            ) : null}
          </main>
        </div>
      </div>
    </>
  );
}
