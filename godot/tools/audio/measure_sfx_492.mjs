// Piece 492: measurements for the shot effect set, read from the 16-bit mono
// WAVs that qa_audio_levels.gd writes (so the numbers come from the same buffer
// the game plays, not from a copy).
//
//   bun godot/tools/audio/measure_sfx_492.mjs <dir> [key ...]
//
// For each file it prints: duration, peak dBFS, RMS dBFS, the loudest 50 ms
// K-weighted RMS (a short-term loudness proxy, since the BS.1770 integrated
// gate ignores clips under 0.4 s), spectral centroid, energy share in four
// bands, attack time to 90% of peak, peak time, first and last sample
// amplitude, the largest sample-to-sample step (edge click) and clipped samples.
import { readFileSync, readdirSync } from "node:fs";
import { resolve } from "node:path";

const dir = process.argv[2];
const only = process.argv.slice(3);

function readWav(path) {
  const b = readFileSync(path);
  // 44-byte canonical header written by qa_audio_levels.gd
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

// BS.1770 K-weighting biquads at the clip rate: a high shelf (head) then a
// high-pass (RLB). Coeffs follow the standard's analog prototype, solved at Rs.
function kWeight(x, rate) {
  const f0 = 1681.974450955533, G = 3.999843853973347, Q = 0.7071752369554196;
  const K = Math.tan((Math.PI * f0) / rate);
  const Vh = 10 ** (G / 20), Vb = Vh ** 0.4996667741545416;
  const a0 = 1 + K / Q + K * K;
  const b0 = (Vh + (Vb * K) / Q + K * K) / a0, b1 = (2 * (K * K - Vh)) / a0, b2 = (Vh - (Vb * K) / Q + K * K) / a0;
  const a1 = (2 * (K * K - 1)) / a0, a2 = (1 - K / Q + K * K) / a0;
  const f1 = 38.13547087602444, Q1 = 0.5003270373238773;
  const K1 = Math.tan((Math.PI * f1) / rate);
  const d0 = 1 + K1 / Q1 + K1 * K1;
  const c0 = 1 / d0, c1 = -2 / d0, c2 = 1 / d0;
  const d1 = (2 * (K1 * K1 - 1)) / d0, d2 = (1 - K1 / Q1 + K1 * K1) / d0;
  let x1 = 0, x2 = 0, y1 = 0, y2 = 0, u1 = 0, u2 = 0, v1 = 0, v2 = 0;
  const y = new Float64Array(x.length);
  for (let i = 0; i < x.length; i += 1) {
    const s = x[i];
    const o = b0 * s + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2;
    x2 = x1; x1 = s; y2 = y1; y1 = o;
    const p = c0 * o + c1 * u1 + c2 * u2 - d1 * v1 - d2 * v2;
    u2 = u1; u1 = o; v2 = v1; v1 = p;
    y[i] = p;
  }
  return y;
}

const db = (v) => 20 * Math.log10(Math.max(v, 1e-9));
const fmt = (v, n = 2) => (Number.isFinite(v) ? v.toFixed(n) : "—");

function measure(path) {
  const { rate, x } = readWav(path);
  const n = x.length;
  let peak = 0, peakAt = 0, sum = 0, clipped = 0, maxStep = 0;
  for (let i = 0; i < n; i += 1) {
    const a = Math.abs(x[i]);
    if (a > peak) { peak = a; peakAt = i; }
    if (a >= 32767 / 32768) clipped += 1;
    sum += x[i] * x[i];
    if (i > 0) maxStep = Math.max(maxStep, Math.abs(x[i] - x[i - 1]));
  }
  // Attack: first sample that reaches 90% of the peak.
  let attackAt = 0;
  for (let i = 0; i < n; i += 1) if (Math.abs(x[i]) >= peak * 0.9) { attackAt = i; break; }
  // Loudest 50 ms window of the K-weighted signal (short-term loudness proxy).
  const y = kWeight(x, rate);
  const win = Math.max(1, Math.round(0.05 * rate));
  let run = 0, kMax = 0;
  for (let i = 0; i < n; i += 1) {
    run += y[i] * y[i];
    if (i >= win) run -= y[i - win] * y[i - win];
    const len = Math.min(i + 1, win);
    if (len === win) kMax = Math.max(kMax, Math.sqrt(run / win));
  }
  // Spectrum over the whole clip, Hann windowed, zero padded to a power of 2.
  let N = 1; while (N < n) N <<= 1;
  const re = new Float64Array(N), im = new Float64Array(N);
  for (let i = 0; i < n; i += 1) re[i] = x[i] * (0.5 - 0.5 * Math.cos((2 * Math.PI * i) / (n - 1)));
  fft(re, im);
  let total = 0, centroidNum = 0;
  const bands = [0, 0, 0, 0];
  for (let k = 1; k < N / 2; k += 1) {
    const f = (k * rate) / N;
    const p = re[k] * re[k] + im[k] * im[k];
    if (f > 40) { total += p; centroidNum += p * f; }
    if (f < 500) bands[0] += p; else if (f < 2000) bands[1] += p; else if (f < 5000) bands[2] += p; else bands[3] += p;
  }
  return {
    file: path.split("/").pop(),
    secs: n / rate, peakDb: db(peak), rmsDb: db(Math.sqrt(sum / n)), k50Db: db(kMax),
    centroid: total > 0 ? centroidNum / total : 0,
    bands: bands.map((v) => (total > 0 ? (100 * v) / bands.reduce((a, b) => a + b, 0) : 0)),
    attackMs: (attackAt / rate) * 1000, peakMs: (peakAt / rate) * 1000,
    first: Math.abs(x[0]), last: Math.abs(x[n - 1]), edgeDb: db(Math.abs(x[0])), endDb: db(Math.abs(x[n - 1])),
    maxStepDb: db(maxStep), headroomStep: db(maxStep / Math.max(peak, 1e-9)), clipped,
  };
}

const files = readdirSync(dir).filter((f) => f.startsWith("sfx-") && f.endsWith(".wav"))
  .map((f) => f.slice(4, -4))
  .filter((k) => only.length === 0 || only.includes(k))
  .sort();
for (const k of files) {
  const r = measure(resolve(dir, `sfx-${k}.wav`));
  console.log(`SFX492 ${k} secs=${fmt(r.secs, 3)} peak_dbfs=${fmt(r.peakDb)} rms_dbfs=${fmt(r.rmsDb)} k50_dbfs=${fmt(r.k50Db)} centroid_hz=${fmt(r.centroid, 0)} ` +
    `band_pct[<500=${fmt(r.bands[0], 1)} 500-2k=${fmt(r.bands[1], 1)} 2k-5k=${fmt(r.bands[2], 1)} >5k=${fmt(r.bands[3], 1)}] ` +
    `attack_ms=${fmt(r.attackMs, 1)} peak_ms=${fmt(r.peakMs, 1)} first_db=${fmt(r.edgeDb, 1)} last_db=${fmt(r.endDb, 1)} ` +
    `max_step_dbfs=${fmt(r.maxStepDb, 1)} step_over_peak_db=${fmt(r.headroomStep, 1)} clipped=${r.clipped}`);
}
