// The voice-over-everything margin, computed from the shipped signals at the
// gains the game runs them at. The engine's capture effect returns silence on
// this machine, so the mix is summed here instead of tapped.
//
//   node godot/tools/audio/mix_margin.mjs voice.ogg effect.wav music.wav amb.wav
//
// Gains, from adventure_sound.gd: music -4.2 dB and ambience -11.9 dB while a
// line speaks (the ducks off the 1.8 and -3.4 dB idle beds), an effect -10 dB.
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const ROOT = resolve(import.meta.dirname, "../../..");
const FFMPEG = process.env.FFMPEG ||
  resolve(ROOT, ".toolchain/voice/node_modules/@ffmpeg-installer/win32-x64/ffmpeg.exe");
const MUSIC_DB = -4.2;
const AMB_DB = -11.9;
const EFFECT_DB = -10.0;
const RATE = 22050;

function decode(path, rate = RATE) {
  const pcm = execFileSync(FFMPEG, ["-v", "quiet", "-i", path, "-f", "f32le", "-ac", "1", "-ar", String(rate), "-"],
    { maxBuffer: 1 << 30 });
  const out = new Float32Array(Math.floor(pcm.length / 4));
  for (let i = 0; i < out.length; i += 1) out[i] = pcm.readFloatLE(i * 4);
  return out;
}

function wav(path) {
  const data = readFileSync(path);
  // Our dumps are a plain 44-byte header then s16 mono.
  const bytes = data.subarray(44);
  const out = new Float32Array(Math.floor(bytes.length / 2));
  for (let i = 0; i < out.length; i += 1) out[i] = bytes.readInt16LE(i * 2) / 32768;
  return out;
}

function gain(db) { return Math.pow(10, db / 20); }

function rmsDb(values) {
  let sum = 0;
  for (const v of values) sum += v * v;
  return 10 * Math.log10(Math.max(sum / Math.max(values.length, 1), 1e-14));
}

const [voicePath, effectPath, musicPath, ambPath] = process.argv.slice(2).map((p) => resolve(ROOT, p));
const voice = decode(voicePath);
const effect = wav(effectPath);
const music = wav(musicPath);
const ambience = wav(ambPath);
// Loop the beds over the voice line.
const length = voice.length;
const bed = new Float32Array(length);
for (let i = 0; i < length; i += 1) {
  bed[i] = music[i % music.length] * gain(MUSIC_DB) + ambience[i % ambience.length] * gain(AMB_DB);
}
const effectScaled = new Float32Array(length);
for (let i = 0; i < Math.min(length, effect.length); i += 1) effectScaled[i] = effect[i] * gain(EFFECT_DB);
const mix = new Float32Array(length);
let peak = 0;
for (let i = 0; i < length; i += 1) {
  mix[i] = voice[i] + bed[i] + effectScaled[i];
  peak = Math.max(peak, Math.abs(mix[i]));
}
const voiceDb = rmsDb(voice);
const bedDb = rmsDb(bed);
const effectDb = rmsDb(effectScaled);
const restDb = rmsDb(Float32Array.from(mix, (v, i) => v - voice[i]));
console.log(`MIX voice_rms=${voiceDb.toFixed(1)} dBFS`);
console.log(`MIX bed_rms=${bedDb.toFixed(1)} dBFS (music ${MUSIC_DB} dB, ambience ${AMB_DB} dB)`);
console.log(`MIX effect_rms=${effectDb.toFixed(1)} dBFS (land at ${EFFECT_DB} dB)`);
console.log(`MIX everything_but_voice_rms=${restDb.toFixed(1)} dBFS`);
console.log(`MIX margin_db=${(voiceDb - restDb).toFixed(1)} (voice above the rest of the mix)`);
console.log(`MIX mix_peak_linear=${peak.toFixed(3)} (${(20 * Math.log10(peak)).toFixed(1)} dBFS)`);
