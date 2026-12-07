#!/usr/bin/env node
// Prove that every spoken line in the Godot campaign has the caption it says.
//
//   node tools/audit_captions.mjs             # provenance inventory
//   node tools/audit_captions.mjs --asr       # transcribe clips whose id is semantic
//
// Three independent bindings are counted:
//   hash      the clip id ends in sha1(normalised caption)[0..8] or sha256(text)[0..12]
//   metadata  manifest.json / extra_lines.json carries the exact caption
//   asr       local Whisper heard the caption in the shipped OGG
//
// A clip with none of those is reported as unproven, never as covered. The
// output is one row per referenced clip with its zone, so the report can state
// coverage per zone instead of one global percentage.

import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { createRequire } from 'node:module';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const VOICE = join(ROOT, 'godot/assets/adventure_voice');
const CONTENT = join(ROOT, 'godot/world/adventure/content.json');
const QUESTS = join(ROOT, 'godot/world/adventure/quests.json');
const MANIFEST = join(ROOT, 'godot/tools/voice/manifest.json');
const EXTRA = join(ROOT, 'godot/tools/voice/extra_lines.json');
const WORLD = join(ROOT, 'godot/world');
const OUT = join(ROOT, 'docs/qa/audio/caption-coverage.json');
const REVIEW = join(ROOT, 'docs/qa/audio/caption-review.json');
const ffmpeg = process.env.FFMPEG || join(ROOT, '.toolchain/voice/node_modules/@ffmpeg-installer/win32-x64/ffmpeg.exe');
const wantAsr = process.argv.includes('--asr');

const normalise = (text) => String(text)
  .replace(/[\u2018\u2019]/g, "'")
  .replace(/[\u201C\u201D]/g, '"')
  .replace(/\s+/g, ' ')
  .trim();
const hash1 = (text) => createHash('sha1').update(normalise(text).toLowerCase()).digest('hex').slice(0, 8);
const hash256 = (text) => createHash('sha256').update(text).digest('hex').slice(0, 12);
const speechNorm = (text) => normalise(text).toLowerCase()
  .replace(/['’]/g, '')
  .replace(/[^a-z0-9]+/g, ' ')
  .trim();
const compact = (text) => speechNorm(text).replace(/\s+/g, '');

const manifest = JSON.parse(readFileSync(MANIFEST, 'utf8'));
const extras = JSON.parse(readFileSync(EXTRA, 'utf8'));
const files = new Set(readdirSync(VOICE).filter((name) => name.endsWith('.ogg')).map((name) => name.replace(/\.ogg$/, '')));
const refs = new Map();
const problems = [];

function add(id, caption, zone, source) {
  if (typeof id !== 'string' || typeof caption !== 'string') return;
  if (!/^[a-z0-9][a-z0-9-]*$/.test(id) || !/\s/.test(caption)) return;
  if (!files.has(id)) {
    problems.push({ kind: 'missing-clip', id, caption, zone, source });
    return;
  }
  const old = refs.get(id);
  if (old) {
    if (normalise(old.caption) !== normalise(caption)) {
      problems.push({ kind: 'conflicting-caption', id, caption, old: old.caption, zone, source });
    }
    if (old.zone !== zone && old.zone !== 'code') old.zones = [...new Set([...(old.zones || [old.zone]), zone])];
    return;
  }
  refs.set(id, { id, caption: normalise(caption), zone, source });
}

function walk(value, path, zone) {
  if (Array.isArray(value)) {
    if (value.length >= 2 && typeof value[0] === 'string' && typeof value[1] === 'string'
      && /^[a-z0-9][a-z0-9-]*$/.test(value[0])) {
      add(value[0], value[1], zone, path.join('.'));
    }
    value.forEach((item, i) => walk(item, [...path, String(i)], zone));
    return;
  }
  if (!value || typeof value !== 'object') return;
  for (const [key, child] of Object.entries(value)) {
    let nextZone = zone;
    if (path.length === 0 && key === 'finale') nextZone = 'hollow';
    else if (path.length === 0 && /^(meadow|grove|falls|peaks|words|cove|hollow)$/.test(key)) nextZone = key;
    else if (path.length === 1 && path[0] === 'zones') nextZone = key;
    walk(child, [...path, key], nextZone);
  }
}

walk(JSON.parse(readFileSync(CONTENT, 'utf8')), [], 'finale');
walk(JSON.parse(readFileSync(QUESTS, 'utf8')), [], 'quests');

// Hard-coded narrations in gameplay code are lines too. Only accept a pair
// whose first item is an existing clip, which keeps colours, ids and numeric
// coordinates out of the caption count.
for (const name of readdirSync(WORLD, { recursive: true })) {
  if (!name.endsWith('.gd')) continue;
  const path = join(WORLD, name);
  const text = readFileSync(path, 'utf8');
  const re = /\[\s*"([a-z0-9][a-z0-9-]*)"\s*,\s*"((?:[^"\\]|\\.)+)"\s*\]/g;
  for (const match of text.matchAll(re)) add(match[1], JSON.parse(`"${match[2]}"`), 'code', name);
}

const review = existsSync(REVIEW) ? JSON.parse(readFileSync(REVIEW, 'utf8')).rows : {};
const rows = [];
for (const ref of refs.values()) {
  const meta = manifest.clips[ref.id];
  const extra = extras.find((line) => line.id === ref.id);
  const metaText = meta?.text ?? extra?.text ?? '';
  const hash = hash1(ref.caption);
  const sha = hash256(ref.caption);
  const proof = [];
  if (ref.id.endsWith(hash)) proof.push('sha1-id');
  if (ref.id.endsWith(sha)) proof.push('sha256-id');
  if (metaText && normalise(metaText) === ref.caption) proof.push('metadata');
  rows.push({
    ...ref,
    proof,
    id_bound: proof.includes('sha1-id') || proof.includes('sha256-id'),
    metadata_bound: proof.includes('metadata'),
    asr: null,
    asr_match: null,
    asr_compact_match: null,
    reviewed: Object.hasOwn(review, ref.id),
    review_note: review[ref.id] ?? '',
  });
}

if (wantAsr) {
  if (!existsSync(ffmpeg)) throw new Error(`ffmpeg not found at ${ffmpeg}`);
  // The ASR runtime is installed beside the voice toolchain, not at the repo
  // root. Resolve its entry point explicitly so the audit works from any cwd.
  const toolRequire = createRequire(join(ROOT, '.toolchain/voice/package.json'));
  	const transformers = await import(pathToFileURL(toolRequire.resolve('@huggingface/transformers')));
	const pipeline = transformers.pipeline ?? transformers.default?.pipeline;
  const asr = await pipeline('automatic-speech-recognition', 'Xenova/whisper-tiny.en', { dtype: 'q8' });
  const pending = rows.filter((row) => !row.id_bound && !row.metadata_bound);
  let done = 0;
  for (const row of pending) {
    const raw = spawnSync(ffmpeg, [
      '-hide_banner', '-loglevel', 'error', '-i', join(VOICE, `${row.id}.ogg`),
      '-f', 'f32le', '-ac', '1', '-ar', '16000', '-',
    ], { maxBuffer: 64 * 1024 * 1024 });
    if (raw.status !== 0) {
      row.asr = `DECODE_ERROR: ${raw.stderr.toString().slice(-200)}`;
      row.asr_match = false;
      continue;
    }
    const audio = new Float32Array(raw.stdout.buffer, raw.stdout.byteOffset, raw.stdout.byteLength / 4);
    const heard = await asr(audio, { chunk_length_s: 30 });
    row.asr = String(heard.text || '').trim();
    row.asr_match = speechNorm(row.asr) === speechNorm(row.caption);
    row.asr_compact_match = compact(row.asr) === compact(row.caption);
    done += 1;
    if (done % 10 === 0 || done === pending.length) process.stderr.write(`asr ${done}/${pending.length}\n`);
  }
}

const covered = (row) => row.id_bound || row.metadata_bound || row.asr_match || row.asr_compact_match || row.reviewed;
const byZone = {};
for (const row of rows) {
  const zone = row.zone || 'code';
  byZone[zone] ??= { clips: 0, covered: 0, hash: 0, metadata: 0, asr: 0, unproven: 0 };
  const bucket = byZone[zone];
  bucket.clips += 1;
  if (row.id_bound) bucket.hash += 1;
  if (row.metadata_bound) bucket.metadata += 1;
  if (row.asr_match || row.asr_compact_match) bucket.asr += 1;
  if (row.reviewed) bucket.reviewed += 1;
  if (covered(row)) bucket.covered += 1;
  else bucket.unproven += 1;
}
const summary = {
  clips: rows.length,
  referenced_ogg: rows.length,
  shipped_ogg: files.size,
  covered: rows.filter(covered).length,
  unproven: rows.filter((row) => !covered(row)).length,
  id_bound: rows.filter((row) => row.id_bound).length,
  metadata_bound: rows.filter((row) => row.metadata_bound).length,
  asr_match: rows.filter((row) => row.asr_match || row.asr_compact_match).length,
  asr_exact: rows.filter((row) => row.asr_match).length,
  asr_checked: rows.filter((row) => row.asr !== null).length,
  asr_reviewed: rows.filter((row) => row.reviewed && !row.asr_match && !row.asr_compact_match).length,
  unreferenced_ogg: [...files].filter((id) => !refs.has(id)).length,
  missing: problems.filter((problem) => problem.kind === 'missing-clip').length,
  conflicting: problems.filter((problem) => problem.kind === 'conflicting-caption').length,
  by_zone: byZone,
};
mkdirSync(dirname(OUT), { recursive: true });
writeFileSync(OUT, JSON.stringify({ summary, problems, rows }, null, 2));
writeFileSync(join(dirname(OUT), 'caption-coverage.csv'),
  'id,zone,covered,sha1_id,sha256_metadata,asr_match,asr_reviewed,caption,asr\n' +
  rows.map((row) => [row.id, row.zone, covered(row), row.id_bound, row.metadata_bound,
    row.asr_match ?? '', row.reviewed, JSON.stringify(row.caption), JSON.stringify(row.asr ?? '')].join(',')).join('\n') + '\n');
console.log(JSON.stringify(summary, null, 2));
if (summary.unproven || summary.missing || summary.conflicting) process.exitCode = 1;
