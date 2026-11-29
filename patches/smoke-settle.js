// Scenery batching finishes asynchronously; until it does, the same scene
// costs ~980 draw calls instead of ~100. Wait for the frame cost to stop
// moving before measuring, so the gate judges the game a child actually plays
// (and still fails if batching never happens).
const settleStart = Date.now();
let lastCalls = -1;
let steady = 0;
while (Date.now() - settleStart < 20000) {
  const calls = await page.evaluate(() => window.__starlight?.renderer?.info?.render?.calls ?? 0);
  if (calls > 0 && Math.abs(calls - lastCalls) <= 2) steady += 1;
  else steady = 0;
  lastCalls = calls;
  if (steady >= 6) break;
  await page.waitForTimeout(250);
}
const settledMs = Date.now() - settleStart;
