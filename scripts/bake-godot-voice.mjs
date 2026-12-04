#!/usr/bin/env node
// Bake the Godot narration library with Kokoro-82M (Apache-2.0), on CPU,
// entirely offline once the weights are cached.
//
//   node scripts/bake-godot-voice.mjs             # bake anything missing
//   node scripts/bake-godot-voice.mjs --check     # exit 1 if the library is stale
//   node scripts/bake-godot-voice.mjs --force     # re-bake everything
//   node scripts/bake-godot-voice.mjs --only=honey
//
// The engine is a build dependency and is never shipped: only the .ogg files
// land in `godot/assets/adventure_voice/`. Weights live in `.toolchain/voice`
// (gitignored), so a clean checkout downloads them once.
//
// Incremental by content hash. Every finished clip is written to the manifest
// immediately, so an interrupted bake resumes instead of starting over.
//
// Line sources, in this order (all optional; missing files are skipped):
//   godot/world/adventure/honey_lines.json     Honey's spoken pools
//   godot/tools/voice/extra_lines.json         anything else authored later
//
// Ids are computed the same way the game computes them:
//   honey-<slug(text)>-<sha256(text)[0..12]>
// so a changed line misses its clip instead of playing the old recording.

import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, renameSync, statSync, unlinkSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(HERE, '..');
const OUT = resolve(ROOT, 'godot/assets/adventure_voice');
const MANIFEST = resolve(ROOT, 'godot/tools/voice/manifest.json');
const TOOL = resolve(ROOT, '.toolchain/voice');
const CACHE = resolve(ROOT, '.toolchain/voice/hf');
const MODEL = 'onnx-community/Kokoro-82M-v1.0-ONNX';
const SAMPLE_RATE = 24000;

const argv = process.argv.slice(2);
const force = argv.includes('--force');
const checkOnly = argv.includes('--check');
const only = (argv.find((a) => a.startsWith('--only=')) || '').slice(7);
const limit = Number((argv.find((a) => a.startsWith('--limit=')) || '').slice(8)) || 0;

const slug = (text) =>
  text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')
    .slice(0, 32)
    .replace(/-$/, '') || 'line';
const sha = (text) => createHash('sha256').update(text).digest('hex').slice(0, 12);
const clipId = (text) => `honey-${slug(text)}-${sha(text)}`;

function readJson(path, fallback) {
  try {
    return JSON.parse(readFileSync(path, 'utf8'));
  } catch {
    return fallback;
  }
}

/** Every line the game can speak through this bake. */
function collectLines() {
  const lines = [];
  const honeyPath = resolve(ROOT, 'godot/world/adventure/honey_lines.json');
  const honey = readJson(honeyPath, null);
  if (honey && honey.pools) {
    for (const [pool, entries] of Object.entries(honey.pools)) {
      for (const entry of entries) {
        const text = String(entry.text || '').trim();
        if (!text) continue;
        lines.push({
          id: clipId(text),
          text,
          voice: honey.voice || 'af_sky',
          speed: Number(honey.speed || 1.0),
          pool,
        });
      }
    }
  }
  	  // NPCs carry their own voice and their own stable ids: a character's voice
	  // is part of the character, not something a text hash should silently own.
	  if (honey && honey.npcs) {
	    for (const [name, npc] of Object.entries(honey.npcs)) {
	      for (const entry of npc.lines || []) {
	        const text = String(entry.text || '').trim();
	        if (!text) continue;
	        lines.push({
	          id: entry.id || `npc-${name}-${sha(text)}`,
	          text,
	          voice: entry.voice || npc.voice || honey.voice || 'af_sky',
	          speed: Number(entry.speed || npc.speed || 1.0),
	          pool: `npc:${name}`,
	        });
	      }
	    }
	  }
	  const extraPath = resolve(ROOT, 'godot/tools/voice/extra_lines.json');
  const extra = readJson(extraPath, null);
  if (Array.isArray(extra)) {
    for (const entry of extra) {
      const text = String(entry.text || '').trim();
      if (!text) continue;
      lines.push({
        id: entry.id || clipId(text),
        text,
        voice: entry.voice || 'af_sky',
        speed: Number(entry.speed || 1.0),
        pool: entry.pool || 'extra',
      });
    }
  }
  const seen = new Set();
  return lines.filter((line) => (seen.has(line.id) ? false : (seen.add(line.id), true)));
}

function ffmpeg() {
  const candidates = [process.env.FFMPEG, resolve(TOOL, 'node_modules/@ffmpeg-installer/win32-x64/ffmpeg.exe')];
  for (const candidate of candidates) {
    if (candidate && existsSync(candidate)) return candidate;
  }
  try {
    const require = createRequire(pathToFileURL(resolve(TOOL, 'package.json')));
    return require('@ffmpeg-installer/ffmpeg').path;
  } catch {
    return null;
  }
}

function encode(wavPath, oggPath) {
  	const bin = ffmpeg();
	if (!bin) throw new Error('no ffmpeg: install @ffmpeg-installer/ffmpeg in .toolchain/voice');
	// Vorbis, not Opus: Godot's Ogg importer decodes Vorbis and this library's
	// existing clips are all Vorbis at 48 kHz mono. Opus files import as broken.
	execFileSync(bin, [
		'-y', '-loglevel', 'error', '-i', wavPath,
		'-c:a', 'libvorbis', '-q:a', '4', '-ac', '1', '-ar', '48000',
		oggPath,
	]);
}

async function loadEngine() {
  const kokoroPath = resolve(TOOL, 'node_modules/kokoro-js');
  if (!existsSync(kokoroPath)) {
    throw new Error('kokoro-js is not installed in .toolchain/voice (see docs/VOICE.md)');
  }
  		const require = createRequire(pathToFileURL(resolve(TOOL, 'package.json')));
	const kokoro = await import(pathToFileURL(require.resolve('kokoro-js')).href);
	// The package's "main" points at source, which Node cannot run here, so the
	// built Node ESM bundle is imported directly.
	const transformersEntry = resolve(TOOL, 'node_modules/@huggingface/transformers/dist/transformers.node.mjs');
	const transformers = await import(pathToFileURL(transformersEntry).href);
	if (transformers.env) {
		transformers.env.cacheDir = CACHE;
		transformers.env.allowRemoteModels = true;
	}
  return { kokoro, transformers };
}

const lines = collectLines();
if (!lines.length) {
  console.error('bake-godot-voice: no lines found');
  process.exit(2);
}

const manifest = readJson(MANIFEST, { clips: {} });
manifest.clips = manifest.clips || {};

const stale = [];
const report = [];
for (const line of lines) {
  const file = resolve(OUT, `${line.id}.ogg`);
  const entry = manifest.clips[line.id];
  const present =
    entry && entry.hash === sha(line.text) && entry.voice === line.voice && existsSync(file) && statSync(file).size > 0;
  report.push({ line, present });
  if (force || !present) stale.push(line);
}

const missing = report.filter((row) => !row.present).length;
if (checkOnly) {
  for (const row of report.filter((r) => !r.present)) {
    console.error(`stale: ${row.line.id} "${row.line.text.slice(0, 60)}"`);
  }
  console.log(`bake-godot-voice: ${lines.length} lines, ${missing} missing or changed`);
  process.exit(missing ? 1 : 0);
}

console.log(`bake-godot-voice: ${lines.length} lines, ${stale.length} to bake, ${lines.length - stale.length} cached`);
mkdirSync(OUT, { recursive: true });
mkdirSync(dirname(MANIFEST), { recursive: true });
mkdirSync(CACHE, { recursive: true });

if (stale.length) {
  const { kokoro } = await loadEngine();
  const tts = await kokoro.KokoroTTS.from_pretrained(MODEL, { dtype: 'q8', device: 'cpu' });
  const tmp = resolve(TOOL, 'tmp');
  mkdirSync(tmp, { recursive: true });
  let done = 0;
  const batch = limit > 0 ? stale.slice(0, limit) : stale;
  for (const line of batch) {
    if (only && !(line.pool === only || line.id.includes(only))) continue;
    const started = Date.now();
    const audio = await tts.generate(line.text, { voice: line.voice, speed: line.speed || 1 });
    const wavPath = resolve(tmp, `${line.id}.wav`);
    const oggTmp = resolve(tmp, `${line.id}.ogg`);
    writeFileSync(wavPath, Buffer.from(audio.toWav()));
    encode(wavPath, oggTmp);
    const outPath = resolve(OUT, `${line.id}.ogg`);
    // Write the finished clip into place atomically: an interrupted bake leaves
    // either the previous clip or the new one, never a truncated file.
    try {
      unlinkSync(outPath);
    } catch {
      /* first bake */
    }
    renameSync(oggTmp, outPath);
    unlinkSync(wavPath);
    const ms = Math.round(audio.audio ? (audio.audio.length / SAMPLE_RATE) * 1000 : 0);
    manifest.clips[line.id] = {
      hash: sha(line.text),
      voice: line.voice,
      speed: line.speed,
      text: line.text,
      pool: line.pool,
      ms,
      bytes: statSync(outPath).size,
    };
    manifest.updated = new Date().toISOString();
    writeFileSync(MANIFEST, JSON.stringify(manifest, null, 2) + '\n');
    done += 1;
    console.log(
      `[${done}/${batch.length}] ${line.id} ${ms}ms ${manifest.clips[line.id].bytes}B ${Date.now() - started}ms bake`
    );
  }
}

const after = collectLines();
const stillMissing = after.filter((line) => !manifest.clips[line.id]);
console.log(`bake-godot-voice: ${after.length - stillMissing.length}/${after.length} lines available`);
if (stillMissing.length) {
  for (const line of stillMissing.slice(0, 10)) console.error(`missing: ${line.id}`);
  process.exit(1);
}
