// Piece 359 audit cycling analyzer. Usage: node analyze_cycle.cjs <logfile>
const fs = require('fs');
const file = process.argv[2];
if (!file) { console.error('usage: node analyze_cycle.cjs <logfile>'); process.exit(2); }
const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/);
const T975_5 = 2.570582, T80_5 = 0.919544, FACTOR5 = (T975_5 + T80_5) / Math.sqrt(6);
const samples = [];
const accepts = [], rejects = [], invalidSamples = [];
for (const line of lines) {
  let m = line.match(/^AUD359_CYCLE_SAMPLE tag=(\S+) mode=(\S+) valid=(\w+) capped=(\w+) outlier=(\w+) vsync=(\d+) max_fps=(\d+) focused=(\w+) refresh=([\d.]+) fps=([\d.]+) ms=([\d.]+) p95=([\d.]+) max=([\d.]+) over22=(\d+) draws=(\d+) prims=(\d+) before=\[(.*?)\] after=\[(.*?)\]/);
  if (m) {
    const s = { tag: m[1], mode: m[2], valid: m[3] === 'true', capped: m[4] === 'true', outlier: m[5] === 'true', vsync: +m[6], maxfps: +m[7], focused: m[8], refresh: +m[9], fps: +m[10], ms: +m[11], p95: +m[12], max: +m[13], over: +m[14], draws: +m[15], prims: +m[16], before: m[17], after: m[18] };
    samples.push(s);
    if (!s.valid) invalidSamples.push(s);
  }
  if (/^AUD359_CYCLE_ACCEPT/.test(line)) accepts.push(line);
  if (/^AUD359_CYCLE_REJECT|^AUD359_CYCLE_SLOT_FAILED/.test(line)) rejects.push(line);
}
console.log(`accepts=${accepts.length} rejects=${rejects.length} invalid_samples=${invalidSamples.length} total_samples=${samples.length}`);
for (const l of rejects) console.log(l);
for (const s of invalidSamples) console.log(`INVALID ${s.tag} mode=${s.mode} capped=${s.capped} outlier=${s.outlier} vsync=${s.vsync} max_fps=${s.maxfps} fps=${s.fps} ms=${s.ms} max=${s.max} before=[${s.before}] after=[${s.after}]`);
const acceptedPrefixes = accepts.map(l => { const m = l.match(/tag=(\S+)$/); return m ? m[1] : ''; }).filter(Boolean);
const isAccepted = tag => acceptedPrefixes.some(p => tag.startsWith(p + '-'));
const modeStats = {};
for (const mode of ['N', 'C', 'H']) {
  const ar = samples.filter(s => s.mode === mode && isAccepted(s.tag));
  const good = ar.filter(s => s.valid);
  const mean = a => a.reduce((x, y) => x + y, 0) / Math.max(a.length, 1);
  if (good.length) console.log(`MODE ${mode} n=${good.length} fps_mean=${mean(good.map(s => s.fps)).toFixed(2)} ms_mean=${mean(good.map(s => s.ms)).toFixed(3)} ms_range=${Math.min(...good.map(s => s.ms)).toFixed(2)}-${Math.max(...good.map(s => s.ms)).toFixed(2)} fps_range=${Math.min(...good.map(s => s.fps)).toFixed(1)}-${Math.max(...good.map(s => s.fps)).toFixed(1)} draws=[${[...new Set(good.map(s => s.draws))]}] prims=[${[...new Set(good.map(s => s.prims))]}]`);
}
// Reconstruct the 6 accepted rounds from accept lines and samples with tag prefix.
function mean(a) { return a.reduce((x, y) => x + y, 0) / a.length; }
function sd(a) { const m = mean(a); return Math.sqrt(a.reduce((s, x) => s + (x - m) ** 2, 0) / (a.length - 1)); }
const rounds = [];
for (const line of accepts) {
  const m = line.match(/tag=(\S+)$/);
  if (!m) continue;
  const prefix = m[1];
  const r = {};
  for (let i = 1; i <= 3; i++) {
    const s = samples.find(x => x.tag === `${prefix}-${i}`);
    if (!s) break;
    r[s.mode] = s;
  }
  if (r.N && r.C && r.H) rounds.push(r);
}
console.log(`paired_rounds=${rounds.length}`);
for (const [a, b] of [['N', 'C'], ['C', 'H'], ['N', 'H']]) {
  const diffs = rounds.map(r => r[a].ms - r[b].ms);
  const ds = diffs.map(d => d);
  const m = mean(diffs), s = sd(diffs), half = T975_5 * s / Math.sqrt(Math.max(diffs.length, 1)), floor = FACTOR5 * s;
  const firstSlower = diffs.filter(d => d > 0).length;
  console.log(`PAIR ${a}-${b} n=${diffs.length} blocks=[${diffs.map(d => d.toFixed(3)).join(',')}] ms_mean=${m.toFixed(3)} sd=${s.toFixed(3)} ci95=[${(m - half).toFixed(3)},${(m + half).toFixed(3)}] floor80=${floor.toFixed(3)} first_slower=${firstSlower}/${diffs.length}`);
}
