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
    if (n >= 60) resolve({ calls, tris });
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

