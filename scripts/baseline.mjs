#!/usr/bin/env node
// Manual baseline harness.
//
// Boots the production build in a browser and prints the renderer numbers the
// project exposes on window.__starlight.perf, plus the first meaningful play
// state. Use it when you want a number for a machine that is not CI; the CI gate
// is scripts/smoke.mjs.
//
// Usage:
//   npm run build && npx vite preview --host 127.0.0.1 --port 3001
//   PLAYWRIGHT_PATH=/usr/local/lib/node_modules/playwright node scripts/baseline.mjs http://127.0.0.1:3001/

import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const playwrightPath = process.env.PLAYWRIGHT_PATH || 'playwright';
const { chromium } = require(playwrightPath);

const url = process.argv[2] || 'http://127.0.0.1:3001/';
const settleMs = Number(process.env.BASELINE_SETTLE_MS || 9000);

const browser = await chromium.launch({
  args: [
    '--use-angle=swiftshader',
    '--enable-unsafe-swiftshader',
    '--use-gl=angle',
    '--disable-dev-shm-usage',
  ],
});
const context = await browser.newContext({ viewport: { width: 1280, height: 720 } });
const page = await context.newPage();

const consoleErrors = [];
const failedRequests = [];
page.on('console', (message) => {
  if (message.type() === 'error') consoleErrors.push(message.text());
});
page.on('pageerror', (error) => consoleErrors.push(`pageerror: ${error.message}`));
page.on('requestfailed', (request) => {
  failedRequests.push(`${request.method()} ${request.url()} ${request.failure()?.errorText ?? ''}`);
});

const started = Date.now();
await page.goto(url, { waitUntil: 'load', timeout: 60000 });
const loadMs = Date.now() - started;

await page.waitForSelector('#play-btn', { state: 'visible', timeout: 30000 });
const titleVisibleMs = Date.now() - started;

// A real start: the title screen is the child's first interaction.
await page.click('#play-btn');
await page.waitForTimeout(settleMs);

const report = await page.evaluate(() => {
  const api = window.__starlight ?? {};
  const perf = api.perf;
  const renderer = api.renderer;
  const gl = renderer?.getContext?.();
  const debugInfo = gl?.getExtension?.('WEBGL_debug_renderer_info');
  return {
    hasApi: !!api.game,
    state: api.game?.state ?? null,
    zone: api.game?.currentZoneId ?? null,
    perf: perf
      ? (typeof perf === 'function' ? perf() : JSON.parse(JSON.stringify(perf)))
      : null,
    drawingBuffer: gl ? { width: gl.drawingBufferWidth, height: gl.drawingBufferHeight } : null,
    pixelRatio: renderer?.getPixelRatio?.() ?? null,
    devicePixelRatio: window.devicePixelRatio,
    gpu: debugInfo ? gl.getParameter(debugInfo.UNMASKED_RENDERER_WEBGL) : null,
    drawCalls: renderer?.info?.render?.calls ?? null,
    triangles: renderer?.info?.render?.triangles ?? null,
    sceneChildren: api.scene?.children?.length ?? null,
    voice: {
      supported: !!api.voice?.supported,
      webSupported: !!api.voice?.webSupported,
      native: !!api.voice?.native,
    },
    hudText: {
      goal: document.querySelector('#goal-text')?.textContent ?? null,
      zone: document.querySelector('#chip-zone')?.textContent ?? null,
    },
  };
});

await browser.close();

console.log(JSON.stringify({
  url,
  loadMs,
  titleVisibleMs,
  consoleErrors,
  failedRequests,
  report,
}, null, 2));
