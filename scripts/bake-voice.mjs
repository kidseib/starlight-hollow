#!/usr/bin/env node
// Bake the authored voice script into shipped Ogg Opus clips.
//
// Kokoro-82M (Apache-2.0 weights and code) runs locally on CPU via kokoro-js ->
// onnxruntime-node. Nothing is uploaded, nothing is paid, and the engine is
// never shipped: only the audio it produces is.
//
// One-time setup on any machine (not needed on a play device):
//   ONNXRUNTIME_NODE_INSTALL_CUDA=skip npm install --no-save kokoro-js@1.2.1 @ffmpeg-installer/ffmpeg
//   python3 -m pip install --user imageio-ffmpeg      # alternative encoder
//
// Then:
//   node scripts/bake-voice.mjs            # bake anything missing or changed
//   node scripts/bake-voice.mjs --force    # re-bake everything
//   node scripts/bake-voice.mjs --check    # exit 1 if the library is stale
//
// Output: public/voice/<id>.ogg plus src/voice-clips.js (id, file, ms, voice,
// hash). Clips are keyed by the hash of their text, so editing one line
// re-bakes one clip, and `--check` in CI catches a script change that was never
// baked.

import { readFileSync, writeFileSync, mkdirSync, existsSync, rmSync, statSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { createRequire } from 'node:module';
import { LINES, VOICES } from '../src/dialogue.js';

const ROOT = new URL('..', import.meta.url);
const OUT_DIR = new URL('public/voice/', ROOT);
const MANIFEST = new URL('src/voice-clips.js', ROOT);
const TMP = new URL('.voice-cache/', ROOT);

const args = new Set(process.argv.slice(2));
const force = args.has('--force');
const checkOnly = args.has('--check');

const hashOf = (text) => createHash('sha256').update(text).digest('hex').slice(0, 12);

function ffmpeg() {
  const candidates = [process.env.FFMPEG, '/usr/bin/ffmpeg', '/usr/local/bin/ffmpeg'];
  for (const path of candidates) {
    if (path && existsSync(path)) return path;
  }
  // CI runners do not ship ffmpeg. This package is a static binary installed
  // alongside kokoro-js (`npm install --no-save @ffmpeg-installer/ffmpeg`).
  try {
    const require = createRequire(import.meta.url);
    const bundled = require('@ffmpeg-installer/ffmpeg').path;
    if (bundled && existsSync(bundled)) return bundled;
  } catch { /* fall through */ }
  try {
    return execFileSync('python3', ['-c', 'import imageio_ffmpeg;print(imageio_ffmpeg.get_ffmpeg_exe())'], { encoding: 'utf8' }).trim();
  } catch {
    return null;
  }
}

const ff = ffmpeg();
if (!ff) {
  console.error('bake-voice: no ffmpeg.');
  console.error('  npm install --no-save @ffmpeg-installer/ffmpeg   (or have ffmpeg on PATH)');
  process.exit(1);
}

function readManifest() {
  try {
    const raw = readFileSync(MANIFEST, 'utf8');
    return JSON.parse(raw.slice(raw.indexOf('{'), raw.lastIndexOf('}') + 1));
  } catch { return { clips: {} }; }
}

/** Encode a 24 kHz mono WAV to Ogg Opus at 24 kbps — clear speech, tiny files. */
function encode(wavPath, outPath) {
  execFileSync(ff, [
    '-y', '-loglevel', 'error', '-i', wavPath,
    '-c:a', 'libopus', '-b:a', '24k', '-ar', '24000', '-ac', '1',
    '-application', 'voip', outPath,
  ]);
}

async function main() {
  const previous = readManifest();
  const clips = {};
  const stale = [];

  for (const line of LINES) {
    const hash = hashOf(`${line.voice}:${line.text}`);
    const file = `${line.id}.ogg`;
    const known = previous.clips?.[line.id];
    const onDisk = existsSync(new URL(file, OUT_DIR));
    if (known && known.hash === hash && onDisk && !force) {
      clips[line.id] = known;
      continue;
    }
    stale.push({ line, hash, file });
  }

  if (checkOnly) {
    if (stale.length) {
      console.error(`bake-voice: ${stale.length} line(s) need baking:`);
      for (const { line } of stale) console.error(`  ${line.id}`);
      process.exit(1);
    }
    console.log(`bake-voice: ${LINES.length} clips up to date`);
    return;
  }

  if (!stale.length) {
    console.log(`bake-voice: nothing to do (${LINES.length} clips)`);
  }

  mkdirSync(OUT_DIR, { recursive: true });
  mkdirSync(TMP, { recursive: true });

  let tts = null;
  if (stale.length) {
    try {
      ({ KokoroTTS: tts } = await import('kokoro-js'));
    } catch {
      console.error('bake-voice: kokoro-js is not installed.');
      console.error('  ONNXRUNTIME_NODE_INSTALL_CUDA=skip npm install --no-save kokoro-js@1.2.1');
      process.exit(1);
    }
  }

  let model = null;
  if (tts) {
    console.log('bake-voice: loading Kokoro-82M (q8, cpu)…');
    model = await tts.from_pretrained('onnx-community/Kokoro-82M-v1.0-ONNX', { dtype: 'q8', device: 'cpu' });
  }

  // Write after every clip. A bake is a long CPU job and the model download is
  // the only slow part of a re-run; losing the manifest meant re-baking
  // everything from scratch after an interruption.
  const save = () => {
    const ordered = Object.fromEntries(LINES.map((line) => [line.id, clips[line.id]]).filter(([, c]) => c));
    const totalMs = Object.values(ordered).reduce((n, c) => n + c.ms, 0);
    const totalBytes = Object.values(ordered).reduce((n, c) => n + (c.bytes ?? 0), 0);
    // A JS module rather than JSON: Vite, Electron and `node --test` all import
    // it the same way, with no import attributes to remember.
    const data = {
      engine: 'Kokoro-82M v1.0 (Apache-2.0), q8 ONNX, CPU',
      generated: new Date().toISOString().slice(0, 10),
      totalMs,
      totalBytes,
      clips: ordered,
    };
    writeFileSync(MANIFEST, `// Generated by scripts/bake-voice.mjs — do not edit by hand.\n// ${data.engine}, ${Object.keys(ordered).length} clips, ${(totalMs / 1000).toFixed(1)} s.\nexport default ${JSON.stringify(data, null, 2)};\n`);
    return { totalMs, totalBytes };
  };

  let made = 0;
  for (const { line, hash, file } of stale) {
    const wav = new URL(`${line.id}.wav`, TMP);
    const started = Date.now();
    const audio = await model.generate(line.text, { voice: VOICES[line.voice] ?? VOICES.pip });
    await audio.save(wav.pathname);
    const out = new URL(file, OUT_DIR);
    encode(wav.pathname, out.pathname);
    rmSync(wav.pathname, { force: true });
    // Kokoro renders at 24 kHz; the encoded length is what the player needs.
    const samples = audio.audio.length;
    const ms = Math.round((samples / (audio.sampling_rate || 24000)) * 1000);
    clips[line.id] = {
      id: line.id,
      file: `voice/${file}`,
      ms,
      voice: line.voice,
      hash,
      bytes: statSync(out.pathname).size,
      text: line.text,
    };
    made++;
    save();
    console.log(`  ${line.id.padEnd(20)} ${String(ms).padStart(6)} ms  ${(Date.now() - started)} ms wall`);
  }

  // Drop clips whose line no longer exists, so the library cannot drift.
  const ids = new Set(LINES.map((l) => l.id));
  for (const file of existsSync(OUT_DIR) ? (await import('node:fs')).readdirSync(OUT_DIR) : []) {
    const id = file.replace(/\.ogg$/, '');
    if (file.endsWith('.ogg') && !ids.has(id)) rmSync(new URL(file, OUT_DIR), { force: true });
  }

  const { totalMs, totalBytes } = save();
  const count = LINES.filter((line) => clips[line.id]).length;
  console.log(`bake-voice: ${made} baked, ${count} clips, ${(totalMs / 1000).toFixed(1)} s, ${(totalBytes / 1024).toFixed(0)} kB`);
}

main().catch((error) => {
  console.error(`bake-voice: ${error.message}`);
  process.exit(1);
});
