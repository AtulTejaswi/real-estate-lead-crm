import { useEffect, useRef, useState } from 'react';

/**
 * Registers the production service worker and prompts before activating a new version.
 * Waiting keeps an open tab consistent until the user chooses to refresh; without it a
 * deploy could swap cached assets under a running session.
 */
export function ServiceWorkerUpdates() {
  const [updateReady, setUpdateReady] = useState(false);
  const [applying, setApplying] = useState(false);
  const registrationRef = useRef<ServiceWorkerRegistration | null>(null);
  const reloadingRef = useRef(false);

  useEffect(() => {
    if (!import.meta.env.PROD || !('serviceWorker' in navigator)) {
      return;
    }

    let cancelled = false;
    const onControllerChange = () => {
      if (reloadingRef.current) {
        window.location.reload();
      }
    };
    navigator.serviceWorker.addEventListener('controllerchange', onControllerChange);

    const showUpdateIfWaiting = (registration: ServiceWorkerRegistration) => {
      if (!cancelled && registration.waiting && navigator.serviceWorker.controller) {
        registrationRef.current = registration;
        setUpdateReady(true);
      }
    };

    const register = async () => {
      try {
        const registration = await navigator.serviceWorker.register('/sw.js');
        if (cancelled) {
          return;
        }
        registrationRef.current = registration;
        showUpdateIfWaiting(registration);
        registration.addEventListener('updatefound', () => {
          const installing = registration.installing;
          if (!installing) {
            return;
          }
          installing.addEventListener('statechange', () => {
            if (installing.state === 'installed' && navigator.serviceWorker.controller) {
              showUpdateIfWaiting(registration);
            }
          });
        });
      } catch {
        // Offline shell is an enhancement; sign-in and API calls work without it.
      }
    };

    const checkForUpdate = () => {
      if (document.visibilityState !== 'visible') {
        return;
      }
      void navigator.serviceWorker
        .getRegistration()
        .then((registration) => registration?.update())
        .then((registration) => {
          if (registration) {
            showUpdateIfWaiting(registration);
          }
        })
        .catch(() => {
          // Update checks are best-effort and must not surface errors.
        });
    };

    void register();
    document.addEventListener('visibilitychange', checkForUpdate);
    return () => {
      cancelled = true;
      document.removeEventListener('visibilitychange', checkForUpdate);
      navigator.serviceWorker.removeEventListener('controllerchange', onControllerChange);
    };
  }, []);

  const applyUpdate = () => {
    const waiting = registrationRef.current?.waiting;
    if (!waiting) {
      window.location.reload();
      return;
    }
    setApplying(true);
    reloadingRef.current = true;
    waiting.postMessage({ type: 'SKIP_WAITING' });
    window.setTimeout(() => {
      if (reloadingRef.current) {
        window.location.reload();
      }
    }, 3000);
  };

  if (!updateReady) {
    return null;
  }

  return (
    <div className="sw-update-banner" role="status" aria-live="polite">
      <span>A new version of the CRM is ready.</span>
      <button
        type="button"
        className="btn btn-primary btn-sm"
        disabled={applying}
        onClick={applyUpdate}
      >
        {applying ? 'Updating…' : 'Refresh now'}
      </button>
    </div>
  );
}
