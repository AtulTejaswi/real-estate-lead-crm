import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import { getAppConfig, type AppConfig } from '../../api/phase9';

export const WEB_APP_VERSION = '0.1.0';

const QUICK_START = [
  'Open Home to see overdue items, tasks due today and upcoming visits.',
  'Add a lead by hand on Leads, or import a CSV from the Import page.',
  'Move each lead through the stages so no enquiry is left without a next step.',
  'Schedule a follow-up or a site visit from the lead so it stays active.',
  'Use Reports to check new leads, conversions and follow-up discipline.',
];

export function HelpPage() {
  const [config, setConfig] = useState<AppConfig | null>(null);
  const [error, setError] = useState('');

  useEffect(() => {
    let active = true;
    void (async () => {
      try {
        const loaded = await getAppConfig('WEB', WEB_APP_VERSION);
        if (active) setConfig(loaded);
      } catch (e) {
        if (active) setError(e instanceof Error ? e.message : 'Could not load help details.');
      }
    })();
    return () => {
      active = false;
    };
  }, []);

  return (
    <section className="page help-page">
      <h1>Help</h1>
      {error ? (
        <p className="error-message" role="alert">
          {error}
        </p>
      ) : null}
      {config?.updateRequired ? (
        <p role="alert">{config.updateMessage ?? 'A newer version of the app is required.'}</p>
      ) : null}

      <h2>Getting started</h2>
      <ol>
        {QUICK_START.map((step) => (
          <li key={step}>{step}</li>
        ))}
      </ol>

      <h2>Support</h2>
      {config ? (
        <>
          <p>
            Support contact:{' '}
            <strong>{config.supportContact ?? 'Ask your admin for the support contact.'}</strong>
          </p>
          {config.helpUrl ? (
            <p>
              <a href={config.helpUrl} rel="noreferrer" target="_blank">
                Open the help site
              </a>
            </p>
          ) : null}
          <p>
            App version {WEB_APP_VERSION} (minimum supported {config.minimumSupportedVersion},
            latest {config.latestVersion}).
          </p>
        </>
      ) : !error ? (
        <p role="status">Loading help details…</p>
      ) : null}

      <h2>Security</h2>
      <p>
        Two-factor authentication is optional. You can turn it on for your account with an
        authenticator app. <Link to="/mfa-enrol">Set up two-factor authentication</Link>
      </p>

      <h2>Your data</h2>
      <p>
        You can ask for your account to be deleted. Read{' '}
        <Link to="/account-deletion">account deletion</Link> for the steps. Read the{' '}
        <Link to="/privacy-policy">privacy policy</Link> to see what data is stored and how it is
        protected.
      </p>
    </section>
  );
}
