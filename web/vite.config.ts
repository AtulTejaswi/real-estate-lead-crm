import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import react from '@vitejs/plugin-react';
import { defineConfig, type Plugin } from 'vitest/config';

/**
 * Injects every built /assets/* chunk into public/sw.js so route-level code splitting
 * does not break offline navigation to a page the user has not opened yet.
 */
function serviceWorkerPrecache(): Plugin {
  let outDir = 'dist';
  return {
    name: 'crm-service-worker-precache',
    apply: 'build',
    configResolved(config) {
      outDir = path.resolve(config.root, config.build.outDir);
    },
    closeBundle() {
      const swPath = path.join(outDir, 'sw.js');
      const assetsDir = path.join(outDir, 'assets');
      if (!fs.existsSync(swPath) || !fs.existsSync(assetsDir)) {
        throw new Error('Service worker build output is missing.');
      }
      const assets = fs
        .readdirSync(assetsDir)
        .filter((file) => /\.(?:js|css)$/.test(file))
        .sort()
        .map((file) => `/assets/${file}`);
      const source = fs.readFileSync(swPath, 'utf8');
      const marker = '/*__PRECACHE_ASSETS__*/';
      if (!source.includes(marker) || !source.includes('__CACHE_VERSION__')) {
        throw new Error('Service worker build markers are missing.');
      }
      const version = crypto
        .createHash('sha256')
        .update(assets.join('\n'))
        .digest('hex')
        .slice(0, 12);
      const injected = assets.map((file) => `  '${file}',`).join('\n');
      const output = source
        .replace(marker, `\n${injected}\n`)
        .replace('__CACHE_VERSION__', version);
      fs.writeFileSync(swPath, output, 'utf8');
    },
  };
}

export default defineConfig({
  plugins: [react(), serviceWorkerPrecache()],
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: process.env.VITE_API_PROXY_TARGET || 'http://localhost:8080',
        changeOrigin: true,
      },
    },
  },
  build: {
    sourcemap: false,
  },
  test: {
    environment: 'jsdom',
    include: ['src/**/*.test.{ts,tsx}'],
    setupFiles: './src/test/setup.ts',
    environmentOptions: {
      jsdom: {
        url: 'http://localhost:5173/',
      },
    },
    restoreMocks: true,
  },
});
