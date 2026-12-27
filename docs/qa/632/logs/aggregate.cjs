// Piece 632 aggregator: reads P632 LAP lines from docs/qa/632/logs/walk/*/console.txt
// and prints per (tag, cap, place) sample counts and medians.
const fs = require('fs');
const path = require('path');
const root = process.argv[2];
const walkDir = path.join(root, 'walk');
const dirs = fs.readdirSync(walkDir).filter(d => fs.statSync(path.join(walkDir, d)).isDirectory()).sort();
const samples = [];
for (const d of dirs) {
  const f = path.join(walkDir, d, 'console.txt');
  if (!fs.existsSync(f)) continue;
  for (const line of fs.readFileSync(f, 'utf8').split(/\r?\n/)) {
    if (!line.startsWith('P632 LAP ')) continue;
    const o = { run: d };
    for (const tok of line.split(/\s+/).slice(2)) {
      const i = tok.indexOf('=');
      if (i > 0) o[tok.slice(0, i)] = tok.slice(i + 1);
    }
    samples.push(o);
  }
}
function median(arr) {
  const a = arr.slice().sort((x, y) => x - y);
  const n = a.length;
  if (n === 0) return NaN;
  return n % 2 ? a[(n - 1) / 2] : 0.5 * (a[n / 2 - 1] + a[n / 2]);
}
const keys = ['mean_fps', 'median_fps', 'low1_fps', 'median_ms', 'p99_ms', 'worst_ms', 'over22', 'over33', 'over50', 'frames', 'draws', 'objects', 'unfocused'];
const groups = {};
for (const s of samples) {
  const k = `${s.tag}|${s.cap}|${s.place}`;
  (groups[k] = groups[k] || []).push(s);
}
console.log('total samples=' + samples.length + ' runs=' + dirs.join(','));
console.log('group\tn\t' + keys.join('\t') + '\tvsync\tmax_fps\trefresh');
for (const k of Object.keys(groups).sort()) {
  const g = groups[k];
  const row = [k, String(g.length)];
  for (const key of keys) row.push(median(g.map(s => parseFloat(s[key]))).toFixed(key === 'frames' || key === 'over22' || key === 'over33' || key === 'over50' || key === 'unfocused' ? 1 : 3));
  row.push([...new Set(g.map(s => s.vsync))].join('/'));
  row.push([...new Set(g.map(s => s['max_fps']))].join('/'));
  row.push([...new Set(g.map(s => s.refresh))].join('/'));
  console.log(row.join('\t'));
}
console.log('\nper-lap rows:');
console.log('run\tplace\tlap\tframes\tmean_fps\tmedian_fps\tlow1_fps\tworst_ms\tover33\tover50\tdraws\tobjects\tunfocused');
for (const s of samples) {
  console.log([s.run, s.place, s.lap, s.frames, s.mean_fps, s.median_fps, s.low1_fps, s.worst_ms, s.over33, s.over50, s.draws, s.objects, s.unfocused].join('\t'));
}
