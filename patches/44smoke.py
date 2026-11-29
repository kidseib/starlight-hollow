import io

p = 'scripts/smoke.mjs'
s = io.open(p, encoding='utf-8').read()

old = "// The first seconds are an establishing camera; the frame a child actually"
new = """// Report-only: measure the establishing view the child sees first, before the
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

// The first seconds are an establishing camera; the frame a child actually"""
assert s.count(old) == 1
s = s.replace(old, new, 1)

old2 = "  drawCalls: report.drawCalls,\n  drawCallsPeak: report.drawCallsPeak,"
new2 = "  drawCalls: report.drawCalls,\n  drawCallsPeak: report.drawCallsPeak,\n  introCalls,\n  introPeak,"
assert s.count(old2) == 1
s = s.replace(old2, new2, 1)
io.open(p, 'w', encoding='utf-8').write(s)
print('smoke reports the establishing frame')
