/*
 * Service worker for the CRM web app: caches the static app shell (including every
 * hashed route chunk) so the installed home-screen app opens offline. API calls are
 * never cached; auth data stays in memory/cookies. A new version waits until the user
 * confirms "Refresh now" so an open session is not swapped mid-edit.
 */
// Vite replaces this token with a hash of the built assets, so each deploy gets fresh caches.
const CACHE_VERSION = '__CACHE_VERSION__';
const SHELL_CACHE = `crm-shell-${CACHE_VERSION}`;
const RUNTIME_CACHE = `crm-runtime-${CACHE_VERSION}`;
// Vite injects the built /assets/* chunks into PRECACHE_ASSETS at build time.
const PRECACHE_ASSETS = [/*__PRECACHE_ASSETS__*/];
const SHELL_URLS = [
  '/',
  '/index.html',
  '/manifest.json',
  '/icons/icon-192.png',
  '/icons/icon-512.png',
  '/icons/apple-touch-icon.png',
  '/fonts/manrope-latin.woff2',
  '/fonts/fraunces-latin.woff2',
  ...PRECACHE_ASSETS,
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches
      .open(SHELL_CACHE)
      .then((cache) => cache.addAll([...new Set(SHELL_URLS)]))
      .then(() => {
        // First install has no active worker; activate immediately. Updates wait for the
        // user's Refresh action via the SKIP_WAITING message below.
        if (!self.registration.active) {
          return self.skipWaiting();
        }
        return undefined;
      }),
  );
});

self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'SKIP_WAITING') {
    void self.skipWaiting();
  }
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) =>
        Promise.all(
          keys
            .filter((key) => key !== SHELL_CACHE && key !== RUNTIME_CACHE)
            .map((key) => caches.delete(key)),
        ),
      )
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') {
    return;
  }
  const url = new URL(request.url);
  if (url.origin !== self.location.origin || url.pathname.startsWith('/api/')) {
    return;
  }

  // Navigations: network first so deploys are picked up immediately, cached shell when offline.
  if (request.mode === 'navigate') {
    event.respondWith(
      fetch(request)
        .then((response) => {
          if (response.ok) {
            const copy = response.clone();
            caches.open(SHELL_CACHE).then((cache) => cache.put('/index.html', copy));
          }
          return response;
        })
        .catch(() =>
          caches
            .match('/index.html')
            .then((cached) => cached || caches.match('/'))
            .then(
              (cached) =>
                cached ||
                new Response('Offline', {
                  status: 503,
                  headers: { 'Content-Type': 'text/plain; charset=utf-8' },
                }),
            ),
        ),
    );
    return;
  }

  // Hashed assets, fonts and icons: cache first, fill the cache on first use.
  if (
    url.pathname.startsWith('/assets/') ||
    url.pathname.startsWith('/fonts/') ||
    url.pathname.startsWith('/icons/') ||
    url.pathname === '/manifest.json'
  ) {
    event.respondWith(
      caches.match(request).then((cached) => {
        if (cached) {
          return cached;
        }
        return fetch(request).then((response) => {
          if (response.ok) {
            const copy = response.clone();
            const target = url.pathname.startsWith('/assets/') ? RUNTIME_CACHE : SHELL_CACHE;
            caches.open(target).then((cache) => cache.put(request, copy));
          }
          return response;
        });
      }),
    );
  }
});
