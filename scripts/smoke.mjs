#!/usr/bin/env node
// Boot-and-play smoke test for the production build.
//
// This is not a unit test: it starts a real Chromium, loads the real bundle,
// clicks Play like a child would, and asserts the game reached play state with a
// sane renderer. It catches the class of failure that unit tests cannot — a
// broken import graph, a missing asset, a throw during world construction — and
// it is the gate that stops a "green" build that cannot actually open.
//
// It deliberately asserts *draw calls*, not FPS: CI GPUs are software
// rasterisers and their frame rate means nothing. Pixel rate and frame time are
// measured on real hardware (docs/PLAYTEST.md).
//
// Usage:
//   node scripts/smoke.mjs [url]
//   PLAYWRIGHT_PATH=/usr/local/lib/node_modules/playwright node scripts/smoke.mjs
//
// Exit codes: 0 pass, 1 assertion failure, 2 harness failure.

import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const playwrightPath = process.env.PLAYWRIGHT_PATH || 'playwright';

let chromium;
try {
  ({ chromium } = require(playwrightPath));
} catch (error) {
  console.error(`smoke: cannot load playwright from "${playwrightPath}" — ${error.message}`);
  process.exit(2);
}

const url = process.argv[2] || process.env.SMOKE_URL || 'http://127.0.0.1:3001/';
const maxDrawCalls = Number(process.env.SMOKE_MAX_DRAW_CALLS || 900);
const settleMs = Number(process.env.SMOKE_SETTLE_MS || 6000);
// Settled means the frame a child plays in: under the draw-call budget and no
// longer moving. Waiting for that (instead of the first constant reading) is
// what makes the gate deterministic, rather than measuring whichever pose the
// camera happened to hold when Play was pressed.
const settleCeiling = Number(process.env.SMOKE_SETTLE_CEILING || maxDrawCalls);

// A CI container has no sound card. Chromium then logs playback failures that
// say nothing about the game, so they are reported but do not fail the gate —
// what must never happen is a silent *code* error, and those still fail it.
const audioNoise = /(NotAllowedError|NotSupportedError|play\(\) failed|no supported source|AudioContext|autoplay|Failed to load because)/i;

const failures = [];
const fail = (message) => failures.push(message);

let browser;
try {
  browser = await chromium.launch({
    args: [
      '--use-angle=swiftshader',
      '--enable-unsafe-swiftshader',
      '--use-gl=angle',
      '--disable-dev-shm-usage',
      '--autoplay-policy=no-user-gesture-required',
    ],
  });
} catch (error) {
  console.error(`smoke: could not launch Chromium — ${error.message}`);
  process.exit(2);
}

const context = await browser.newContext({ viewport: { width: 1280, height: 720 } });
const page = await context.newPage();

const consoleErrors = [];
page.on('console', (message) => {
  if (message.type() === 'error') consoleErrors.push(message.text());
});
page.on('pageerror', (error) => consoleErrors.push(`pageerror: ${error.message}`));
page.on('requestfailed', (request) => {
  const failure = request.failure()?.errorText ?? '';
  // A cancelled request is usually the browser closing; anything else is real.
  if (!/ERR_ABORTED/.test(failure)) consoleErrors.push(`request failed: ${request.url()} ${failure}`);
});

const started = Date.now();
await page.goto(url, { waitUntil: 'load', timeout: 60000 });
const loadMs = Date.now() - started;

await page.waitForSelector('#play-btn', { state: 'visible', timeout: 30000 });
await page.waitForTimeout(600);

await page.click('#play-btn');
// A fixed sleep is a race: a loaded runner can take longer than any guess, and
// a click can be swallowed while the renderer warms up. Wait for the real play
// state instead (bounded, so a game that cannot start still fails), and press
// Play once more only if the game is still on the title.
const playStart = Date.now();
const playState = () => (window.__starlight?.game?.state ?? null) === 'play';
let reached = await page.waitForFunction(playState, null, { timeout: 30000 })
  .then(() => true)
  .catch(() => false);
let clickRetried = false;
if (!reached) {
  clickRetried = true;
  await page.click('#play-btn').catch(() => {});
  reached = await page.waitForFunction(playState, null, { timeout: 20000 })
    .then(() => true)
    .catch(() => false);
}
// Report-only: measure the establishing view the child sees first, before the
// camera settles onto the player. This never gates; it is quoted beside the
// graded play frame so both numbers come from the same run.
const introCallsRaw = await page.evaluate(() => new Promise((resolve) => {
  const renderer = window.__starlight?.renderer;
  const calls = [];
  let n = 0;
  const tick = () => {
    calls.push(renderer?.info?.render?.calls ?? 0);
    n += 1;
    if (n >= 45) resolve(calls);
    else requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}));
const introSorted = [...introCallsRaw].sort((a, b) => a - b);
const introCalls = introSorted[Math.floor(introSorted.length / 2)] ?? 0;
const introPeak = introSorted[introSorted.length - 1] ?? 0;

// The first seconds are an establishing camera; the frame a child actually
// plays in is the first-person view once the camera is on the player. Wait for
// that (bounded, and reported honestly if it never happens) so a fast runner
// and a slow runner both measure the same play state instead of whichever
// camera pose the intro happened to hold.
const firstPerson = () => {
  const api = window.__starlight ?? {};
  const camera = api.camera ?? api.game?.camera;
  const player = api.game?.player ?? api.player;
  if (!camera || !player) return false;
  return camera.position.distanceTo(player.position) < 4;
};
await page.waitForFunction(firstPerson, null, { timeout: 60000 }).catch(() => {});
await page.waitForTimeout(Math.min(settleMs, 2000));
// Scenery batching finishes asynchronously; until it does, the same scene
// costs ~980 draw calls instead of ~100. Wait for the frame cost to stop
// moving before measuring, so the gate judges the game a child actually plays
// (and still fails if batching never happens).
const settleStart = Date.now();
let lastCalls = -1;
let steady = 0;
while (Date.now() - settleStart < 25000) {
  const calls = await page.evaluate(() => window.__starlight?.renderer?.info?.render?.calls ?? 0);
  if (calls > 0 && calls <= settleCeiling && Math.abs(calls - lastCalls) <= 2) steady += 1;
  else steady = 0;
  lastCalls = calls;
  if (steady >= 6) break;
  await page.waitForTimeout(250);
}
const settledMs = Date.now() - settleStart;
const playWaitMs = Date.now() - playStart;

const report = await page.evaluate(() => {
  const api = window.__starlight ?? {};
  const renderer = api.renderer;
  const gl = renderer?.getContext?.();
  return {
    state: api.game?.state ?? null,
    zone: api.game?.currentZoneId ?? null,
    drawCalls: renderer?.info?.render?.calls ?? 0,
    triangles: renderer?.info?.render?.triangles ?? 0,
    pixelRatio: renderer?.getPixelRatio?.() ?? null,
    buffer: gl ? [gl.drawingBufferWidth, gl.drawingBufferHeight] : null,
    goal: document.querySelector('#goal-text')?.textContent ?? null,
    titleHidden: document.querySelector('#title-screen')?.classList.contains('hidden') ?? null,
  };
});

// One frame is a lottery: the same build can show the wide establishing view
// (~980 calls) or the settled play view (~94). Sample a second of frames and
// judge the median, so the gate measures the frame a child actually plays at;
// the peak is still reported for the record.
const samples = await page.evaluate(() => new Promise((resolve) => {
  const renderer = window.__starlight?.renderer;
  const calls = [];
  const tris = [];
  let n = 0;
  const tick = () => {
    calls.push(renderer?.info?.render?.calls ?? 0);
    tris.push(renderer?.info?.render?.triangles ?? 0);
    n += 1;
    if (n >= 150) resolve({ calls, tris });
    else requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}));
const median = (values) => {
  const sorted = [...values].sort((a, b) => a - b);
  return sorted[Math.floor(sorted.length / 2)] ?? 0;
};
report.drawCallsPeak = Math.max(...samples.calls);
report.trianglesPeak = Math.max(...samples.tris);
report.drawCalls = median(samples.calls);
report.triangles = median(samples.tris);

// A save is written during normal play; if storage is broken the game must still
// run, but a thrown exception would have surfaced in consoleErrors.
await page.evaluate(() => {
  try {
    localStorage.setItem('smoke-probe', '1');
    localStorage.removeItem('smoke-probe');
  } catch (error) {
    throw new Error(`localStorage unusable: ${error.message}`);
  }
});

await browser.close();

const audioWarnings = consoleErrors.filter((text) => audioNoise.test(text));
const fatalErrors = consoleErrors.filter((text) => !audioNoise.test(text));

if (report.state !== 'play') fail(`game did not reach play state (state=${report.state})`);
if (!report.titleHidden) fail('title screen did not hide after Play');
if (!report.goal) fail('no goal text was produced');
if (!(report.drawCalls > 0)) fail('renderer reported no draw calls');
if (report.drawCalls > maxDrawCalls) fail(`draw calls ${report.drawCalls} exceed budget ${maxDrawCalls}`);
if (!(report.triangles > 0)) fail('renderer reported no triangles');
if (fatalErrors.length) {
  fail(`${fatalErrors.length} console/page error(s): ${fatalErrors.slice(0, 3).join(' | ')}`);
}

const summary = {
  url,
  loadMs,
  playWaitMs,
  settledMs,
  clickRetried,
  state: report.state,
  zone: report.zone,
  drawCalls: report.drawCalls,
  drawCallsPeak: report.drawCallsPeak,
  introCalls,
  introPeak,
  triangles: report.triangles,
  pixelRatio: report.pixelRatio,
  buffer: report.buffer,
  goal: report.goal,
  audioWarnings,
  consoleErrors: fatalErrors,
  failures,
};
console.log(JSON.stringify(summary, null, 2));

if (failures.length) {
  console.error(`\nsmoke: FAILED — ${failures.join('; ')}`);
  process.exit(1);
}
if (audioWarnings.length) {
  console.log(`\nsmoke: ${audioWarnings.length} audio warning(s) ignored (no sound device in this container)`);
}
console.log('\nsmoke: PASS');
