#!/usr/bin/env node
// Measure (and optionally normalise) every shipped voice clip with EBU R128.
//
//   node tools/audit_voice.mjs --measure
//   node tools/audit_voice.mjs --normalize --target=-18 --peak=-1.5
//
// The normaliser is linear where it can be: a single gain to the target, then
// a true-peak limiter only when that gain would push a clip past the ceiling.
// No clip is ever made louder than the ceiling, and no clip is gated to silence.

import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync, copyFileSync, rmSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const VOICE = join(ROOT, 'godot/assets/adventure_voice');
const REPORT_DIR = join(ROOT, 'docs/qa/audio');
const MANIFEST = join(ROOT, 'godot/tools/voice/manifest.json');
const PRELOAD = join(VOICE, 'preload.txt');
const EXTRA = join(ROOT, 'godot/tools/voice/extra_lines.json');
const ffmpeg = process.env.FFMPEG || join(ROOT, '.toolchain/voice/node_modules/@ffmpeg-installer/win32-x64/ffmpeg.exe');

const args = new Map(process.argv.slice(2).map((arg) => {
  const [key, ...rest] = arg.split('=');
  return [key, rest.length ? rest.join('=') : true];
}));
const measureOnly = args.has('--measure') || !args.has('--normalize');
const target = Number(args.get('--target') ?? -18.0);
const ceiling = Number(args.get('--peak') ?? -1.5);
if (!existsSync(ffmpeg)) throw new Error(`ffmpeg not found at ${ffmpeg}`);

const files = readdirSync(VOICE).filter((name) => name.endsWith('.ogg')).sort();
if (!files.length) throw new Error('no OGG voice clips found');

function run(file) {
  const result = spawnSync(ffmpeg, [
    '-hide_banner', '-nostats', '-i', join(VOICE, file),
    '-af', 'ebur128=peak=true', '-f', 'null', '-',
  ], { encoding: 'utf8', maxBuffer: 4 * 1024 * 1024 });
  const text = `${result.stdout}\n${result.stderr}`;
  const summary = text.slice(text.lastIndexOf('Summary:'));
  const i = Number((summary.match(/I:\s+(-?[\d.]+|-inf) LUFS/) || [])[1]);
  const peak = Number((summary.match(/Peak:\s+(-?[\d.]+|-inf) dBFS/) || [])[1]);
  const time = (text.match(/time=(\d+):(\d+):([\d.]+)/) || []);
  const seconds = time.length ? Number(time[1]) * 3600 + Number(time[2]) * 60 + Number(time[3]) : 0;
  const lra = Number((summary.match(/LRA:\s+(-?[\d.]+) LU/) || [])[1]);
  return { file, seconds, lufs: i, peak, lra, ok: result.status === 0 };
}

function stats(rows) {
  const values = rows.map((row) => row.lufs).filter(Number.isFinite).sort((a, b) => a - b);
  const peaks = rows.map((row) => row.peak).filter(Number.isFinite).sort((a, b) => a - b);
  const median = values.length ? values[Math.floor(values.length / 2)] : NaN;
  const quantile = (list, q) => list.length ? list[Math.min(list.length - 1, Math.floor(list.length * q))] : NaN;
  return {
    count: rows.length,
    measured: values.length,
    lufs_min: values[0] ?? null,
    lufs_p05: quantile(values, 0.05),
    lufs_median: median,
    lufs_p95: quantile(values, 0.95),
    lufs_max: values[values.length - 1] ?? null,
    lufs_spread: values.length ? values[values.length - 1] - values[0] : null,
    peak_min: peaks[0] ?? null,
    peak_median: quantile(peaks, 0.5),
    peak_max: peaks[peaks.length - 1] ?? null,
    silent: rows.filter((row) => !Number.isFinite(row.lufs) || row.lufs <= -70).length,
    clipped: rows.filter((row) => Number.isFinite(row.peak) && row.peak > -0.1).length,
    short: rows.filter((row) => row.seconds < 0.4).length,
  };
}

function zoneOf(file, manifest, extras, preload) {
  const id = file.replace(/\.ogg$/, '');
  if (manifest.clips[id]?.pool) return manifest.clips[id].pool.split(':')[0];
  const extra = extras.find((line) => line.id === id);
  if (extra?.pool) return extra.pool.split(':')[0];
  const prefix = id.split('-')[0];
  return prefix || 'unknown';
}

const manifest = JSON.parse(readFileSync(MANIFEST, 'utf8'));
const extras = JSON.parse(readFileSync(EXTRA, 'utf8'));
const preload = new Set(readFileSync(PRELOAD, 'utf8').split(/\r?\n/).map((line) => line.trim()).filter(Boolean));

if (measureOnly) {
  const rows = [];
  for (let i = 0; i < files.length; i += 1) {
    const row = run(files[i]);
    row.id = files[i].replace(/\.ogg$/, '');
    row.zone = zoneOf(files[i], manifest, extras, preload);
    rows.push(row);
    if ((i + 1) % 100 === 0 || i + 1 === files.length) {
      process.stderr.write(`measured ${i + 1}/${files.length}\n`);
    }
  }
  mkdirSync(REPORT_DIR, { recursive: true });
  writeFileSync(join(REPORT_DIR, 'voice-before.json'), JSON.stringify({ target, ceiling, summary: stats(rows), rows }, null, 2));
  writeFileSync(join(REPORT_DIR, 'voice-before.csv'), 'id,zone,seconds,lufs,true_peak,lra\n' +
    rows.map((row) => [row.id, row.zone, row.seconds.toFixed(3), row.lufs, row.peak, row.lra].join(',')).join('\n') + '\n');
  console.log(JSON.stringify(stats(rows), null, 2));
} else {
  const before = JSON.parse(readFileSync(join(REPORT_DIR, 'voice-before.json'), 'utf8')).rows;
  const byFile = new Map(before.map((row) => [row.file, row]));
  const backup = join(ROOT, '.toolchain/voice/backup-before-normalise');
  mkdirSync(backup, { recursive: true });
  const temp = join(ROOT, '.toolchain/voice/normalise-temp');
  mkdirSync(temp, { recursive: true });
  const rows = [];
  for (let i = 0; i < files.length; i += 1) {
    const file = files[i];
    const old = byFile.get(file);
    if (!old || !Number.isFinite(old.lufs) || old.lufs <= -70) {
      rows.push({ ...old, file, action: 'skipped-silent' });
      continue;
    }
    if (!existsSync(join(backup, file))) copyFileSync(join(VOICE, file), join(backup, file));
    const gain = Math.min(24, Math.max(-24, target - old.lufs));
    // Keep the limiter in circuit only when the requested gain would cross the
    // ceiling; otherwise the clip is a pure linear gain and its dynamics survive.
    const predicted = old.peak + gain;
    const filters = predicted > ceiling
      ? `volume=${gain.toFixed(2)}dB,alimiter=limit=${Math.pow(10, ceiling / 20).toFixed(4)}:level=disabled`
      : `volume=${gain.toFixed(2)}dB`;
    const out = join(temp, file);
    const result = spawnSync(ffmpeg, [
      '-y', '-hide_banner', '-loglevel', 'error', '-i', join(VOICE, file),
      // Godot's Ogg importer expects Vorbis, not Opus. Keep the same 48 kHz
      // mono q4 the bake pipeline uses so every clip imports and plays.
      '-af', filters, '-c:a', 'libvorbis', '-q:a', '4', '-ac', '1', '-ar', '48000', out,
    ], { encoding: 'utf8', maxBuffer: 4 * 1024 * 1024 });
    if (result.status !== 0 || !existsSync(out)) {
      rows.push({ ...old, file, action: 'failed', error: result.stderr.trim().slice(-400) });
      continue;
    }
    copyFileSync(out, join(VOICE, file));
    rmSync(out, { force: true });
    const after = run(file);
    rows.push({
      ...after,
      id: file.replace(/\.ogg$/, ''),
      zone: old.zone,
      action: predicted > ceiling ? 'gain+limit' : 'gain',
      gain_db: gain,
      before_lufs: old.lufs,
      before_peak: old.peak,
    });
    if ((i + 1) % 100 === 0 || i + 1 === files.length) {
      process.stderr.write(`normalised ${i + 1}/${files.length}\n`);
    }
  }
  const summary = stats(rows);
  mkdirSync(REPORT_DIR, { recursive: true });
  writeFileSync(join(REPORT_DIR, 'voice-after.json'), JSON.stringify({ target, ceiling, summary, rows }, null, 2));
  writeFileSync(join(REPORT_DIR, 'voice-after.csv'), 'id,zone,seconds,lufs,true_peak,lra,gain_db,action\n' +
    rows.map((row) => [row.id, row.zone, row.seconds.toFixed(3), row.lufs, row.peak, row.lra, row.gain_db ?? '', row.action].join(',')).join('\n') + '\n');
  console.log(JSON.stringify({ target, ceiling, summary, actions: rows.reduce((out, row) => { out[row.action] = (out[row.action] || 0) + 1; return out; }, {}) }, null, 2));
}
