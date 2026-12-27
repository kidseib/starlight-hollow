// Piece 628: export the shot hit and miss clips for a person to listen to.
//
//   bun godot/tools/audio/render_628_clips.mjs <dir with sfx-zap.wav and
//       sfx-zap_hit.wav> <out dir> <prefix>
//
// The game synthesises `zap` (shot; a miss plays it alone) and `zap_hit` (the
// hit answer) at 22050 Hz (qa_audio_levels.gd dumps them as sfx-*.wav). A hit
// plays both together from the same start, so the "hit" clip here is the sum
// `zap + zap_hit`, and the "miss" clip is `zap` alone. Both are resampled to
// 48000 Hz mono 16-bit WAV with linear interpolation and keep their exact game
// levels (no normalisation), so the files sound as loud relative to each other
// as they do in the game.
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { resolve } from "node:path";

const [srcDir, outDir, prefix] = process.argv.slice(2);
if (!srcDir || !outDir || !prefix) {
  console.error("usage: render_628_clips.mjs <src dir> <out dir> <prefix>");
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
const miss = readWav(resolve(srcDir, "sfx-zap.wav"));
const hit = readWav(resolve(srcDir, "sfx-zap_hit.wav"));
const n = Math.max(miss.x.length, hit.x.length);
const mix = new Float64Array(n);
for (let i = 0; i < n; i += 1) {
  mix[i] = (i < miss.x.length ? miss.x[i] : 0) + (i < hit.x.length ? hit.x[i] : 0);
}
mkdirSync(outDir, { recursive: true });
const files = [
  [`${prefix}-hit.wav`, mix, hit.rate],
  [`${prefix}-miss.wav`, miss.x, miss.rate],
];
for (const [name, x, rate] of files) {
  let peak = 0;
  for (let i = 0; i < x.length; i += 1) peak = Math.max(peak, Math.abs(x[i]));
  const y = resample(x, rate, OUT_RATE);
  writeWav(resolve(outDir, name), y, OUT_RATE);
  console.log(`628CLIP ${name} src_rate=${rate} out_rate=${OUT_RATE} secs=${(y.length / OUT_RATE).toFixed(3)} peak_dbfs=${(20 * Math.log10(peak)).toFixed(2)}`);
}
