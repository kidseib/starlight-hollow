// Piece 634: 48 kHz mono 16-bit clips for a person to listen to. No
// normalisation: every file keeps the level the game plays it at.
//
//   bun godot/tools/audio/render_634_clips.mjs <before-dir> <after-dir> <out-dir>
//
// before-dir/after-dir hold the j634-<tag>-<name>.wav dumps from
// godot/tools/qa/qa_634_audio.gd (22050 Hz or the clip's own rate).
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { resolve } from "node:path";

const [beforeDir, afterDir, outDir] = process.argv.slice(2);
if (!beforeDir || !afterDir || !outDir) {
  console.error("usage: render_634_clips.mjs <before dir> <after dir> <out dir>");
  process.exit(2);
}

function readWav(path) {
  const b = readFileSync(path);
  const rate = b.readUInt32LE(24);
  const dataLen = b.readUInt32LE(40);
  const n = Math.min(dataLen, b.length - 44) / 2;
  const x = new Float64Array(n);
  for (let i = 0; i < n; i += 1) x[i] = b.readInt16LE(44 + i * 2) / 32768;
  return { rate, x };
}

function resample(x, from, to) {
  const n = Math.round((x.length * to) / from);
  const y = new Float64Array(n);
  for (let i = 0; i < n; i += 1) {
    const t = (i * from) / to;
    const k = Math.floor(t);
    const f = t - k;
    const a = x[Math.min(k, x.length - 1)];
    const b = x[Math.min(k + 1, x.length - 1)];
    y[i] = a + (b - a) * f;
  }
  return y;
}

function writeWav(path, x, rate) {
  const data = Buffer.alloc(x.length * 2);
  for (let i = 0; i < x.length; i += 1) {
    const v = Math.max(-1, Math.min(1, x[i]));
    data.writeInt16LE(Math.max(-32768, Math.min(32767, Math.round(v * 32768))), i * 2);
  }
  const h = Buffer.alloc(44);
  h.write("RIFF", 0, "ascii");
  h.writeUInt32LE(36 + data.length, 4);
  h.write("WAVE", 8, "ascii");
  h.write("fmt ", 12, "ascii");
  h.writeUInt32LE(16, 16);
  h.writeUInt16LE(1, 20);
  h.writeUInt16LE(1, 22);
  h.writeUInt32LE(rate, 24);
  h.writeUInt32LE(rate * 2, 28);
  h.writeUInt16LE(2, 32);
  h.writeUInt16LE(16, 34);
  h.write("data", 36, "ascii");
  h.writeUInt32LE(data.length, 40);
  writeFileSync(path, Buffer.concat([h, data]));
}

const OUT_RATE = 48000;
const cache = new Map();
function load(dir, name) {
  const key = `${dir}/${name}`;
  if (!cache.has(key)) {
    const p = resolve(dir, `j634-${name}.wav`);
    cache.set(key, existsSync(p) ? readWav(p) : null);
  }
  return cache.get(key);
}

// Sum tracks from the same start; each spec is [dir, name, gainLinear].
function mix(specs) {
  let n = 0;
  let rate = 22050;
  const parts = [];
  for (const [dir, name, gain] of specs) {
    const w = load(dir, name);
    if (!w) continue;
    rate = w.rate;
    parts.push([w.x, gain ?? 1]);
    n = Math.max(n, w.x.length);
  }
  const out = new Float64Array(n);
  for (const [x, g] of parts) for (let i = 0; i < x.length; i += 1) out[i] += x[i] * g;
  return { rate, x: out };
}

const db = (v) => (20 * Math.log10(Math.max(v, 1e-9))).toFixed(2);
mkdirSync(outDir, { recursive: true });
const clips = [
  // pickup moment: before = the only take sound (FunAudio chime at -1.5 dB);
  // after = the warm pickup clip (-26.6 dBFS) + chime at -4.5 dB.
  ["634-before-pickup.wav", mix([[beforeDir, "before-fun_chime", 10 ** (-1.5 / 20)]]), "before: chime only, -1.5 dB"],
  ["634-after-pickup.wav", mix([[afterDir, "after-fun_chime", 10 ** (-4.5 / 20)], [afterDir, "after-pickup", 1]]), "after: pickup clip + quieter chime"],
  // milestone moment: the game plays only the `milestone` clip (no FunAudio
  // chime; `_play_chime` never receives MILESTONE_NOTES) — see 635 audit.
  ["634-after-milestone.wav", mix([[afterDir, "after-milestone", 1]]), "after: milestone clip only (-27.00 dBFS)"],
  // hit moment: before = loud 760 Hz FunPass blip + 628 shot pair;
  // after = soft low answer + the same 628 shot pair.
  ["634-before-hit.wav", mix([[beforeDir, "before-fun_zap_tick", 1], [beforeDir, "before-zap", 1], [beforeDir, "before-zap_hit", 1]]), "before: 760 Hz answer + 628 shot pair"],
  ["634-after-hit.wav", mix([[afterDir, "after-fun_zap_tick", 1], [afterDir, "after-zap", 1], [afterDir, "after-zap_hit", 1]]), "after: soft low answer + 628 shot pair"],
  // station correct answer: before 1.1 ms 1000 Hz blip, after soft 300 Hz answer.
  ["634-before-station-answer.wav", mix([[beforeDir, "before-st_correct1000", 1]]), "before: station correct answer"],
  ["634-after-station-answer.wav", mix([[afterDir, "after-st_correct1000", 1]]), "after: station correct answer"],
  ["634-before-station-solve.wav", mix([[beforeDir, "before-st_solve", 1]]), "before: station solve chime"],
  ["634-after-station-solve.wav", mix([[afterDir, "after-st_solve", 1]]), "after: station solve chime"],
];
for (const [name, w, desc] of clips) {
  let peak = 0;
  let sum = 0;
  for (let i = 0; i < w.x.length; i += 1) {
    peak = Math.max(peak, Math.abs(w.x[i]));
    sum += w.x[i] * w.x[i];
  }
  const y = resample(w.x, w.rate, OUT_RATE);
  writeWav(resolve(outDir, name), y, OUT_RATE);
  console.log(`634CLIP ${name} src_rate=${w.rate} out_rate=${OUT_RATE} secs=${(y.length / OUT_RATE).toFixed(3)} peak_dbfs=${db(peak)} rms_dbfs=${db(Math.sqrt(sum / w.x.length))} :: ${desc}`);
}
