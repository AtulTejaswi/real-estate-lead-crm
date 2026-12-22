import { NavLink, Outlet } from 'react-router';

const NAV_ITEMS = [
  { to: '/home', label: 'Home' },
  { to: '/leads', label: 'Leads' },
  { to: '/follow-ups', label: 'Follow-ups' },
  { to: '/visits', label: 'Visits' },
  { to: '/properties', label: 'Properties' },
  { to: '/reports', label: 'Reports' },
  { to: '/settings', label: 'Settings' },
] as const;

export function AppLayout() {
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
            <Outlet />
          </main>
        </div>
      </div>
    </>
  );
}
