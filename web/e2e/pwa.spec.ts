import { expect, test } from '@playwright/test';

// Runs against the built web image; the production service worker registers there.
test('precaches route chunks and opens the shell offline', async ({ page, context }) => {
  await page.goto('/sign-in');
  await expect(page.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();

  await page.waitForFunction('Boolean(navigator.serviceWorker.controller)', undefined, {
    timeout: 30_000,
  });
  const cachedEntries = await page.evaluate(async () => {
    const storage = (
      globalThis as unknown as {
        caches: {
          keys(): Promise<string[]>;
          open(name: string): Promise<{ keys(): Promise<unknown[]> }>;
        };
      }
    ).caches;
    const keys = await storage.keys();
    let count = 0;
    for (const key of keys) {
      const cache = await storage.open(key);
      count += (await cache.keys()).length;
    }
    return count;
  });
  expect(cachedEntries).toBeGreaterThan(4);

  await context.setOffline(true);
  try {
    // A route never opened in this session still resolves because its chunk is precached.
    await page.goto('/reports');
    await expect(page.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible({
      timeout: 30_000,
    });
  } finally {
    await context.setOffline(false);
  }
});
