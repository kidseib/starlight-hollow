// Piece 376 Far gate look pass paired perf analyzer.
// Usage: node analyze_pairs.cjs old <old-log>... new <new-log>...
// Logs are paired by index (old-1 with new-1, ...). Each log holds one accepted
// sample per stand (approach, through).
const fs = require('fs');
const args = process.argv.slice(2);
const split = args.indexOf('new');
if (split < 1) { console.error('usage: analyze_pairs.cjs old <logs...> new <logs...>'); process.exit(2); }
const oldFiles = args.slice(1, split);
const newFiles = args.slice(split + 1);
if (oldFiles.length !== newFiles.length || oldFiles.length < 2) {
  console.error('need equal counts of old and new logs, at least 2'); process.exit(2);
}
const T975_5 = 2.570582, T80_5 = 0.919544;
const STANDS = ['approach', 'through'];

function parse(file) {
  const text = fs.readFileSync(file, 'utf8').split(/\r?\n/);
  const out = { samples: {}, cache: '', retries: 0, file };
  for (const line of text) {
    if (/^AUD376_CYCLE_CACHE/.test(line)) out.cache = line.trim();
    if (/^AUD376_CYCLE_RETRY/.test(line)) out.retries++;
    const m = line.match(/^AUD376_CYCLE_SAMPLE tag=(\S+) stand=(\S+) valid=(\w+) capped=(\w+) vsync=(\d+) max_fps=(\d+) focused=(\w+) refresh=([\d.]+) fps=([\d.]+) ms=([\d.]+) p95=([\d.]+) max=([\d.]+) over22=(\d+) draws=(\d+) prims=(\d+) before=\[(.*?)\] after=\[(.*?)\]/);
    if (m && m[3] === 'true') {
      out.samples[m[2]] = { fps: +m[9], ms: +m[10], p95: +m[11], max: +m[12], over: +m[13], draws: +m[14], prims: +m[15], before: m[16], after: m[17] };
    }
  }
  return out;
}
const olds = oldFiles.map(parse), news = newFiles.map(parse);
function mean(a) { return a.reduce((x, y) => x + y, 0) / a.length; }
function sd(a) { const m = mean(a); return Math.sqrt(a.reduce((s, x) => s + (x - m) ** 2, 0) / (a.length - 1)); }
const n = olds.length;
console.log(`pairs=${n}`);
for (let i = 0; i < n; i++) {
  for (const st of STANDS) {
    const o = olds[i].samples[st], q = news[i].samples[st];
    console.log(`RUN pair=${i + 1} stand=${st} old=${o ? `${o.fps.toFixed(1)}fps/${o.ms.toFixed(3)}ms p95=${o.p95.toFixed(2)} max=${o.max.toFixed(2)} over22=${o.over} draws=${o.draws} prims=${o.prims}` : 'missing'} new=${q ? `${q.fps.toFixed(1)}fps/${q.ms.toFixed(3)}ms p95=${q.p95.toFixed(2)} max=${q.max.toFixed(2)} over22=${q.over} draws=${q.draws} prims=${q.prims}` : 'missing'} diff=${o && q ? (q.ms - o.ms).toFixed(3) : '?'}`);
  }
}
for (const [label, set] of [['old', olds], ['new', news]]) {
  const caches = [...new Set(set.map(x => x.cache))];
  console.log(`CACHE ${label} retries=${set.reduce((s, x) => s + x.retries, 0)} ${caches.join(' | ')}`);
  for (const st of STANDS) {
    const s = set.map(x => x.samples[st]).filter(Boolean);
    const fps = s.map(x => x.fps), ms = s.map(x => x.ms);
    console.log(`TREE ${label} stand=${st} n=${s.length} fps_mean=${mean(fps).toFixed(2)} fps_range=${Math.min(...fps).toFixed(1)}-${Math.max(...fps).toFixed(1)} ms_mean=${mean(ms).toFixed(3)} ms_range=${Math.min(...ms).toFixed(2)}-${Math.max(...ms).toFixed(2)} p95_range=${Math.min(...s.map(x => x.p95)).toFixed(2)}-${Math.max(...s.map(x => x.p95)).toFixed(2)} max_max=${Math.max(...s.map(x => x.max)).toFixed(2)} draws=[${[...new Set(s.map(x => x.draws))]}] prims=[${[...new Set(s.map(x => x.prims))]}] over22_total=${s.reduce((a, x) => a + x.over, 0)}`);
  }
}
for (const st of STANDS) {
  const diffs = [];
  for (let i = 0; i < n; i++) {
    const o = olds[i].samples[st], q = news[i].samples[st];
    if (o && q) diffs.push(q.ms - o.ms);
  }
  const m = mean(diffs), s = sd(diffs), half = T975_5 * s / Math.sqrt(diffs.length), floor = (T975_5 + T80_5) / Math.sqrt(diffs.length) * s;
  const slower = diffs.filter(d => d > 0).length;
  console.log(`PAIR stand=${st} n=${diffs.length} blocks=[${diffs.map(d => d.toFixed(3)).join(',')}] new_minus_old_ms=${m.toFixed(3)} sd=${s.toFixed(3)} ci95=[${(m - half).toFixed(3)},${(m + half).toFixed(3)}] floor80=${floor.toFixed(3)} new_slower=${slower}/${diffs.length}`);
  for (const [label, set] of [['old', olds], ['new', news]]) {
    const fps = set.map(x => x.samples[st]).filter(Boolean).map(x => x.fps);
    console.log(`FLOOR ${label} stand=${st} min_fps=${Math.min(...fps).toFixed(1)} under45=${fps.filter(f => f < 45).length} aim75=${fps.filter(f => f >= 75).length}/${fps.length}`);
  }
}
