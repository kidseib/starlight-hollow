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
import { fileURLToPath } from 'node:url';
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
    return require('@ffmpeg-installer/ffmpeg').path;
  } catch {
    return null;
  }
}

function encode(wav, out) {
  const bin = ffmpeg();
  if (!bin) {
    throw new Error('no ffmpeg: install @ffmpeg-installer/ffmpeg or set FFMPEG');
  }
  // 24 kHz mono, 24 kbps: speech stays clear and the whole 476-line library
  // fits in a few megabytes, which matters on a phone download.
  execFileSync(bin, ['-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libopus', '-b:a', '24k', '-ac', '1', '-ar', '24000', out]);
}

let clips = {};
try {
  clips = (await import('../src/voice-clips.js')).default.clips;
} catch { /* first bake */ }

const stale = [];
for (const line of LINES) {
  const hash = hashOf(line.text);
  const file = `${line.id.replace(/[^a-z0-9-]/gi, '-')}.ogg`;
  const existing = clips[line.id];
  const fileUrl = new URL(file, OUT_DIR);
  const present = existing && existing.hash === hash && existsSync(fileUrl) && statSync(fileUrl).size > 0;
  if (force || !present) stale.push({ line, hash, file });
}

if (checkOnly) {
  if (stale.length) {
    console.error(`bake-voice: ${stale.length} of ${LINES.length} lines have no current clip (run npm run voice:bake)`);
    process.exit(1);
  }
  console.log(`bake-voice: all ${LINES.length} clips are current`);
  process.exit(0);
}

async function main() {
  console.log(`bake-voice: ${stale.length} clips to bake`);
  mkdirSync(OUT_DIR, { recursive: true });
  mkdirSync(TMP, { recursive: true });

  // transformers.js defaults its cache to `.cache/` inside its own package.
  // On a Windows runner that path came back `system error number 13`, the bake
  // died, and the package gate refused a voiceless build. Keep the model in the
  // workspace scratch dir, which is always writable.
  const HF_CACHE = new URL('.voice-cache/hf/', ROOT);
  mkdirSync(HF_CACHE, { recursive: true });
  try {
    const transformers = await import('@huggingface/transformers');
    transformers.env.cacheDir = fileURLToPath(HF_CACHE);
  } catch { /* kokoro-js resolves its own copy */ }

  const { KokoroTTS } = await import('kokoro-js');
  console.log('bake-voice: loading Kokoro-82M (q8, cpu)…');
  const model = await KokoroTTS.from_pretrained('onnx-community/Kokoro-82M-v1.0-ONNX', {
    dtype: 'q8',
    device: 'cpu',
  });

  // Checkpointed after every clip: a 40-minute bake that loses everything to
  // one interruption is a bake nobody has the patience to rerun.
  const save = () => {
    let totalMs = 0;
    let totalBytes = 0;
    const ordered = {};
    for (const line of LINES) {
      const clip = clips[line.id];
      if (!clip) continue;
      // Build the shipped entry explicitly: a manifest restored from the cache
      // may still carry `text`, and copying the cached object verbatim would
      // copy that duplicate text straight back into the bundle.
      ordered[line.id] = {
        id: clip.id, file: clip.file, ms: clip.ms, voice: clip.voice, hash: clip.hash, bytes: clip.bytes,
      };
      totalMs += clip.ms;
      totalBytes += clip.bytes;
    }
    // A plain object, not JSON.parse of a file: the bundler treats it
    // like any other module, with no import attributes to remember.
    const data = {
      engine: 'Kokoro-82M v1.0 (Apache-2.0), q8 ONNX, CPU',
      generated: new Date().toISOString().slice(0, 10),
      totalMs,
      totalBytes,
      clips: ordered,
    };
    writeFileSync(MANIFEST, `// Generated by scripts/bake-voice.mjs — do not edit by hand.\n// ${data.engine}, ${Object.keys(ordered).length} clips, ${(totalMs / 1000).toFixed(1)} s.\nexport default ${JSON.stringify(data)};\n`);
    return { totalMs, totalBytes };
  };

  // Rewrite the manifest even when every clip is current: a cache hit
  // must never keep an older manifest format alive.
  if (!stale.length) {
    console.log(`bake-voice: all ${LINES.length} clips are current`);
    save();
    return;
  }

  let made = 0;
  for (const { line, hash, file } of stale) {
    const wav = new URL(`${line.id}.wav`, TMP);
    // `URL.pathname` is `/D:/…` on Windows, and resolving that produces
    // `D:\D:\…`: the first Windows bake died on exactly that and, because the
    // step is best-effort, shipped a package with no clips at all. Convert the
    // file URL to a native path instead of reading its pathname.
    const wavPath = fileURLToPath(wav);
    const started = Date.now();
    const audio = await model.generate(line.text, { voice: VOICES[line.voice] ?? VOICES.pip });
    await audio.save(wavPath);
    const out = new URL(file, OUT_DIR);
    const outPath = fileURLToPath(out);
    encode(wavPath, outPath);
    rmSync(wavPath, { force: true });
    // Kokoro renders at 24 kHz; the encoded length is what the player needs.
    const samples = audio.audio.length;
    const ms = Math.round((samples / (audio.sampling_rate || 24000)) * 1000);
    clips[line.id] = {
      id: line.id,
      file: `voice/${file}`,
      ms,
      voice: line.voice,
      hash,
      bytes: statSync(outPath).size,
      // No `text` here on purpose: the manifest ships to every device, and the
      // sentences already live in the spoken script. At 552 clips the copied
      // text alone was ~50 kB of duplicate JavaScript, enough to break the
      // bundle budget for no benefit. Change detection uses `hash`.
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
