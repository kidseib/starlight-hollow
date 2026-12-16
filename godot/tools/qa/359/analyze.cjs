// Piece 359 audit paired perf analyzer. Usage:
//   node analyze.js <pairDir> <A label> <B label>
// Reads blocks.txt and the valid run logs, prints all runs and paired stats.
const fs = require('fs');
const path = require('path');
const dir = process.argv[2];
const labelA = process.argv[3] || 'A';
const labelB = process.argv[4] || 'B';
if (!dir) { console.error('usage: node analyze.js <pairDir> <A> <B>'); process.exit(2); }
const T975_5 = 2.570582, T80_5 = 0.919544, FACTOR5 = (T975_5 + T80_5) / Math.sqrt(6);
const lines = fs.readFileSync(path.join(dir, 'blocks.txt'), 'utf8').split(/\r?\n/).filter(Boolean);
const slots = [];
const invalid = [];
for (const line of lines) {
  let m = line.match(/^SLOT (\d+) attempt (\d+) order (.+?) VALID (\S+) (\S+) cache_ok=(\d+)$/);
  if (m) {
    slots.push({ slot: +m[1], attempt: +m[2], order: m[3], t1: m[4], t2: m[5], b1: /A$/.test(m[4]) ? 'A' : 'B', b2: /A$/.test(m[5]) ? 'A' : 'B' });
  } else if (/INVALID|CAPPED|FAILED|BAD_|SCRIPT_|VSYNC_|MAX_FPS|MISSING/.test(line)) {
    invalid.push(line);
  }
}
function parseLog(tag, build, slot) {
  const text = fs.readFileSync(path.join(dir, tag + '.log'), 'utf8');
  const r = { tag, build, slot, raw: text, arrival: null, shore: null, host: {}, vsync: {}, cache: '', start: '', checks: '', scriptErrors: (text.match(/^SCRIPT ERROR/gm) || []).length };
  let m = text.match(/QA356_CACHE cold=(\w+) imported_files=(\d+) user_shader_cache_files=(\d+) user_dir=(\S+)/);
  if (m) r.cache = `cold=${m[1]} imported=${m[2]} shader=${m[3]} dir=${m[4]}`;
  m = text.match(/QA356_HOST run=start host_cpu=([^\s]+) static_mem_mb=(\d+)/);
  if (m) r.start = `${m[1]}/${m[2]}MB`;
  for (const stand of ['arrival', 'shore']) {
    m = text.match(new RegExp(`QA356_PERF ${stand} frames=(\\d+) fps_mean=([\\d.]+) ms_mean=([\\d.]+) ms_p95=([\\d.]+) ms_max=([\\d.]+) over22=(\\d+) draws=(\\d+) prims=(\\d+)`));
    if (m) r[stand] = { frames: +m[1], fps: +m[2], ms: +m[3], p95: +m[4], max: +m[5], over: +m[6], draws: +m[7], prims: +m[8] };
    m = text.match(new RegExp(`QA356_HOST stand=${stand} before=\\[host_cpu=([^\\s]+) static_mem_mb=(\\d+)\\] after=\\[host_cpu=([^\\s]+) static_mem_mb=(\\d+)\\]`));
    if (m) r.host[stand] = `${m[1]}>${m[3]}% mem ${m[2]}->${m[4]}`;
    m = text.match(new RegExp(`QA356_VSYNC stand=${stand} vsync=(\\d+) max_fps=(\\d+) focused=(\\w+) screen_refresh=(\\d+)`));
    if (m) r.vsync[stand] = `vsync=${m[1]} max_fps=${m[2]} focused=${m[3]} refresh=${m[4]}`;
  }
  m = text.match(/QA qa_356_cove_perf: ([^\r\n]+)/);
  if (m) r.checks = m[1].trim();
  return r;
}
function mean(a) { return a.reduce((x, y) => x + y, 0) / a.length; }
function sd(a) { const m = mean(a); return Math.sqrt(a.reduce((s, x) => s + (x - m) ** 2, 0) / (a.length - 1)); }
const runs = [];
const pairs = [];
for (const s of slots) {
  const r1 = parseLog(s.t1, s.b1, s.slot), r2 = parseLog(s.t2, s.b2, s.slot);
  const a = s.b1 === 'A' ? r1 : r2, b = s.b1 === 'B' ? r1 : r2;
  pairs.push({ slot: s.slot, attempt: s.attempt, order: s.order, a, b });
  runs.push(r1, r2);
}
console.log(`=== INVALID ATTEMPTS (${invalid.length}) ===`);
for (const l of invalid) console.log(l);
console.log(`=== VALID RUNS (A=${labelA}, B=${labelB}) ===`);
const caches = new Set();
for (const p of pairs) {
  for (const r of [p.a, p.b]) {
    caches.add(r.cache);
    console.log(`slot=${p.slot} att=${p.attempt} order='${p.order}' ${r.tag} ${r.build} checks='${r.checks}' scriptErrors=${r.scriptErrors} cache=[${r.cache}] start=${r.start} | ARR host=[${r.host.arrival}] v=${r.vsync.arrival} fps=${r.arrival.fps.toFixed(1)} ms=${r.arrival.ms.toFixed(2)} p95=${r.arrival.p95.toFixed(2)} max=${r.arrival.max.toFixed(2)} over=${r.arrival.over} draws=${r.arrival.draws} prims=${r.arrival.prims} | SHORE host=[${r.host.shore}] v=${r.vsync.shore} fps=${r.shore.fps.toFixed(1)} ms=${r.shore.ms.toFixed(2)} p95=${r.shore.p95.toFixed(2)} max=${r.shore.max.toFixed(2)} over=${r.shore.over} draws=${r.shore.draws} prims=${r.shore.prims}`);
  }
}
console.log(`cache variants across runs: ${caches.size}`);
for (const c of caches) console.log('  ' + c);
for (const stand of ['arrival', 'shore']) {
  console.log(`=== ${stand.toUpperCase()} ===`);
  for (const b of ['B', 'A']) {
    const vals = runs.filter(r => r.build === b).map(r => r[stand]);
    const fps = vals.map(v => v.fps), ms = vals.map(v => v.ms), p95 = vals.map(v => v.p95), mx = vals.map(v => v.max);
    const draws = [...new Set(vals.map(v => v.draws))].join(',');
    const prims = [...new Set(vals.map(v => v.prims))].join(',');
    console.log(`build=${b} (${b === 'A' ? labelA : labelB}) n=${vals.length} fps_mean=${mean(fps).toFixed(2)} fps_range=${Math.min(...fps).toFixed(1)}-${Math.max(...fps).toFixed(1)} ms_mean=${mean(ms).toFixed(3)} ms_range=${Math.min(...ms).toFixed(2)}-${Math.max(...ms).toFixed(2)} p95_range=${Math.min(...p95).toFixed(2)}-${Math.max(...p95).toFixed(2)} max_range=${Math.min(...mx).toFixed(2)}-${Math.max(...mx).toFixed(2)} over22_sum=${vals.reduce((s, v) => s + v.over, 0)} draws=[${draws}] prims=[${prims}]`);
  }
  const diffs = pairs.map(p => {
    if (!p.a[stand] || !p.b[stand]) throw new Error('missing stand in ' + p.slot);
    return p.a[stand].ms - p.b[stand].ms;
  });
  const fdiffs = pairs.map(p => p.a[stand].fps - p.b[stand].fps);
  const m = mean(diffs), s = sd(diffs), half = T975_5 * s / Math.sqrt(6), floor = FACTOR5 * s;
  const fm = mean(fdiffs), fs = sd(fdiffs), fhalf = T975_5 * fs / Math.sqrt(6), ffloor = FACTOR5 * fs;
  const slower = diffs.filter(d => d > 0).length;
  const aFps = mean(runs.filter(r => r.build === 'A').map(r => r[stand].fps));
  const bFps = mean(runs.filter(r => r.build === 'B').map(r => r[stand].fps));
  console.log(`PAIRED ${stand} A-B n=6 blocks=[${diffs.map(d => d.toFixed(3)).join(',')}] ms_mean=${m.toFixed(3)} sd=${s.toFixed(3)} ci95=[${(m - half).toFixed(3)},${(m + half).toFixed(3)}] floor80=${floor.toFixed(3)} A_slower=${slower}/6 | fps_diff_mean=${fm.toFixed(2)} fps_sd=${fs.toFixed(2)} fps_ci95=[${(fm - fhalf).toFixed(2)},${(fm + fhalf).toFixed(2)}] fps_floor80=${ffloor.toFixed(2)} | change_fps=${(aFps - bFps).toFixed(2)} (${((aFps - bFps) / bFps * 100).toFixed(2)}%) change_ms=${m.toFixed(3)}`);
}
