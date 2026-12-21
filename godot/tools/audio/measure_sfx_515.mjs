// Piece 515: shot sound measurements (before and after), read from the 16-bit
// mono WAVs that qa_audio_levels.gd writes.
//
//   bun godot/tools/audio/measure_sfx_515.mjs <dir> [key ...]
//
// For each clip it prints: duration, peak dBFS, RMS dBFS, attack to 90% and to
// peak (ms), peak time, spectral centroid (whole clip), energy share above
// 4 kHz (whole clip and in the first 50 ms), energy share in the four bands,
// first/last sample, largest sample step against peak, clipped samples, and a
// 10 ms RMS envelope in dB relative to peak (the waveform shape). When both
// `zap` and `zap_hit` are present it also prints the played hit mix (zap +
// zap_hit summed from the same start, the way the game plays a hit) and the
// played miss (zap alone).
import { readFileSync, readdirSync } from "node:fs";
import { resolve } from "node:path";

const dir = process.argv[2];
const only = process.argv.slice(3);

function readWav(path) {
  const b = readFileSync(path);
  const rate = b.readUInt32LE(24);
  const dataLen = b.readUInt32LE(40);
  const n = Math.min(dataLen, b.length - 44) / 2;
  const x = new Float64Array(n);
  for (let i = 0; i < n; i += 1) x[i] = b.readInt16LE(44 + i * 2) / 32768;
  return { rate, x };
}

function fft(re, im) {
  const n = re.length;
  for (let i = 1, j = 0; i < n; i += 1) {
    let bit = n >> 1;
    for (; j & bit; bit >>= 1) j ^= bit;
    j ^= bit;
    if (i < j) { [re[i], re[j]] = [re[j], re[i]]; [im[i], im[j]] = [im[j], im[i]]; }
  }
  for (let len = 2; len <= n; len <<= 1) {
    const ang = (-2 * Math.PI) / len;
    const wr = Math.cos(ang), wi = Math.sin(ang);
    for (let i = 0; i < n; i += len) {
      let cr = 1, ci = 0;
      for (let k = 0; k < len / 2; k += 1) {
        const ur = re[i + k], ui = im[i + k];
        const vr = re[i + k + len / 2] * cr - im[i + k + len / 2] * ci;
        const vi = re[i + k + len / 2] * ci + im[i + k + len / 2] * cr;
        re[i + k] = ur + vr; im[i + k] = ui + vi;
        re[i + k + len / 2] = ur - vr; im[i + k + len / 2] = ui - vi;
        const nr = cr * wr - ci * wi; ci = cr * wi + ci * wr; cr = nr;
      }
    }
  }
}

function spectrum(x, rate, limit = x.length) {
  const n = Math.min(limit, x.length);
  let N = 1; while (N < n) N <<= 1;
  const re = new Float64Array(N), im = new Float64Array(N);
  for (let i = 0; i < n; i += 1) re[i] = x[i] * (0.5 - 0.5 * Math.cos((2 * Math.PI * i) / Math.max(n - 1, 1)));
  fft(re, im);
  let total = 0, centroidNum = 0, over4k = 0;
  const bands = [0, 0, 0, 0];
  for (let k = 1; k < N / 2; k += 1) {
    const f = (k * rate) / N;
    const p = re[k] * re[k] + im[k] * im[k];
    if (f > 40) { total += p; centroidNum += p * f; }
    if (f > 4000) over4k += p;
    if (f < 500) bands[0] += p; else if (f < 2000) bands[1] += p; else if (f < 5000) bands[2] += p; else bands[3] += p;
  }
  const bandSum = bands.reduce((a, b) => a + b, 0);
  return {
    centroid: total > 0 ? centroidNum / total : 0,
    over4k: total > 0 ? over4k / total : 0,
    bands: bands.map((v) => (total > 0 ? (100 * v) / bandSum : 0)),
  };
}

const db = (v) => 20 * Math.log10(Math.max(v, 1e-9));
const fmt = (v, n = 2) => (Number.isFinite(v) ? v.toFixed(n) : "—");

function measure(name, rate, x) {
  const n = x.length;
  let peak = 0, peakAt = 0, sum = 0, clipped = 0, maxStep = 0;
  for (let i = 0; i < n; i += 1) {
    const a = Math.abs(x[i]);
    if (a > peak) { peak = a; peakAt = i; }
    if (a >= 32767 / 32768) clipped += 1;
    sum += x[i] * x[i];
    if (i > 0) maxStep = Math.max(maxStep, Math.abs(x[i] - x[i - 1]));
  }
  let attack90 = 0;
  for (let i = 0; i < n; i += 1) if (Math.abs(x[i]) >= peak * 0.9) { attack90 = i; break; }
  const whole = spectrum(x, rate);
  const head = spectrum(x, rate, Math.round(0.05 * rate));
  const win = Math.max(1, Math.round(0.01 * rate));
  const env = [];
  for (let start = 0; start < n; start += win) {
    let s = 0, c = 0;
    for (let i = start; i < Math.min(n, start + win); i += 1) { s += x[i] * x[i]; c += 1; }
    env.push(fmt(db(Math.sqrt(s / Math.max(c, 1)) / Math.max(peak, 1e-9)), 0));
  }
  console.log(`SFX515 ${name} secs=${fmt(n / rate, 3)} peak_dbfs=${fmt(db(peak))} rms_dbfs=${fmt(db(Math.sqrt(sum / n)))} ` +
    `attack90_ms=${fmt((attack90 / rate) * 1000, 1)} peak_ms=${fmt((peakAt / rate) * 1000, 1)} ` +
    `centroid_hz=${fmt(whole.centroid, 0)} over4k_pct=${fmt(whole.over4k * 100, 2)} head50_over4k_pct=${fmt(head.over4k * 100, 2)} ` +
    `head50_centroid_hz=${fmt(head.centroid, 0)} band_pct[<500=${fmt(whole.bands[0], 1)} 500-2k=${fmt(whole.bands[1], 1)} 2k-5k=${fmt(whole.bands[2], 1)} >5k=${fmt(whole.bands[3], 1)}] ` +
    `first=${fmt(x[0], 5)} last=${fmt(x[n - 1], 5)} step_over_peak_db=${fmt(db(maxStep / Math.max(peak, 1e-9)), 1)} clipped=${clipped}`);
  console.log(`SFX515 ${name} env10ms_db rel_peak=[${env.join(",")}]`);
}

const files = readdirSync(dir).filter((f) => f.startsWith("sfx-") && f.endsWith(".wav"));
const map = new Map();
for (const f of files) {
  const k = f.slice(4, -4);
  map.set(k, readWav(resolve(dir, f)));
}
const keys = [...map.keys()].filter((k) => only.length === 0 || only.includes(k)).sort();
for (const k of keys) {
  const { rate, x } = map.get(k);
  measure(k, rate, x);
}
if (map.has("zap") && map.has("zap_hit")) {
  const miss = map.get("zap");
  const hit = map.get("zap_hit");
  if (only.length === 0 || only.includes("zap")) measure("play_miss=zap", miss.rate, miss.x);
  if (only.length === 0 || only.includes("zap_hit")) {
    const n = Math.max(miss.x.length, hit.x.length);
    const mix = new Float64Array(n);
    for (let i = 0; i < n; i += 1) mix[i] = (i < miss.x.length ? miss.x[i] : 0) + (i < hit.x.length ? hit.x[i] : 0);
    measure("play_hit=zap+zap_hit", hit.rate, mix);
  }
}
