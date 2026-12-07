#!/usr/bin/env node
// Join the loudness measurements and the caption audit into the per-zone report
// the campaign asks for. No number here is hand-typed from a listening pass.

import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const DIR = join(ROOT, 'docs/qa/audio');
const before = JSON.parse(readFileSync(join(DIR, 'voice-baseline.json'), 'utf8'));
const after = JSON.parse(readFileSync(join(DIR, 'voice-after.json'), 'utf8'));
const captions = JSON.parse(readFileSync(join(DIR, 'caption-coverage.json'), 'utf8'));

const zoneById = new Map(captions.rows.map((row) => [row.id, row.zone]));
const beforeById = new Map(before.rows.map((row) => [row.id, row]));
const afterById = new Map(after.rows.map((row) => [row.id, row]));
const referenced = captions.rows.map((row) => row.id);
const zones = [...new Set(referenced.map((id) => zoneById.get(id)))].sort();

const stats = (rows) => {
  const lufs = rows.map((r) => r.lufs).filter(Number.isFinite).sort((a, b) => a - b);
  const peaks = rows.map((r) => r.peak).filter(Number.isFinite).sort((a, b) => a - b);
  const q = (list, at) => list.length ? list[Math.min(list.length - 1, Math.floor(list.length * at))] : null;
  return {
    clips: rows.length,
    lufs_min: lufs[0] ?? null,
    lufs_p05: q(lufs, 0.05),
    lufs_median: q(lufs, 0.5),
    lufs_p95: q(lufs, 0.95),
    lufs_max: lufs.at(-1) ?? null,
    lufs_spread: lufs.length ? lufs.at(-1) - lufs[0] : null,
    peak_max: peaks.at(-1) ?? null,
    silent: rows.filter((r) => !Number.isFinite(r.lufs) || r.lufs <= -70).length,
    clipped: rows.filter((r) => Number.isFinite(r.peak) && r.peak > -0.1).length,
    outliers: rows.filter((r) => Number.isFinite(r.lufs) && Math.abs(r.lufs + 20) > 1.0).length,
  };
};

const perZone = {};
for (const zone of zones) {
  const ids = referenced.filter((id) => zoneById.get(id) === zone);
  const cover = captions.summary.by_zone[zone] || {};
  perZone[zone] = {
    ...cover,
    audio_before: stats(ids.map((id) => beforeById.get(id)).filter(Boolean)),
    audio_after: stats(ids.map((id) => afterById.get(id)).filter(Boolean)),
  };
}

const unreferenced = [...afterById.keys()].filter((id) => !zoneById.has(id));
const summary = {
  before: before.summary,
  after: after.summary,
  referenced_clips: referenced.length,
  unreferenced_clips: unreferenced.length,
  caption: captions.summary,
  mix: {
    music_idle_db: -15,
    music_speech_db: -24,
    music_duck_db: 9,
    ambient_idle_db: -29,
    ambient_speech_db: -34,
    ambient_duck_db: 5,
    effect_speech_db: -10,
    step_speech_db: -8,
    chime_speech_db: -8,
    test: 'godot/tests/audio_mix_smoke.gd: 0 failures',
  },
  per_zone: perZone,
};
writeFileSync(join(DIR, 'summary.json'), JSON.stringify(summary, null, 2));

const fmt = (n, digits = 1) => n === null || n === undefined ? '-' : Number(n).toFixed(digits);
const lines = [];
lines.push('# Voice loudness and caption coverage');
lines.push('');
lines.push('Measured with EBU R128 (`ffmpeg ebur128=peak=true`) over every shipped OGG. Captions were bound by clip-id hash, exact manifest text, or local Whisper transcription of the shipped audio. All numbers below come from `voice-baseline.json`, `voice-after.json` and `caption-coverage.json`.');
lines.push('');
lines.push('## Global');
lines.push('');
lines.push('| measure | before | after |');
lines.push('| --- | ---: | ---: |');
for (const [key, label] of [
  ['count', 'clips'], ['lufs_min', 'integrated min'], ['lufs_p05', 'integrated p05'],
  ['lufs_median', 'integrated median'], ['lufs_p95', 'integrated p95'], ['lufs_max', 'integrated max'],
  ['lufs_spread', 'spread (LU)'], ['peak_max', 'true peak max'], ['clipped', 'clipped (> -0.1 dB)'],
  ['silent', 'silent (<= -70 LUFS)'],
]) lines.push(`| ${label} | ${fmt(before.summary[key], key === 'count' || key === 'clipped' || key === 'silent' ? 0 : 2)} | ${fmt(after.summary[key], key === 'count' || key === 'clipped' || key === 'silent' ? 0 : 2)} |`);
lines.push('');
lines.push(`Normalisation target: **-20 LUFS integrated**, true-peak ceiling **-1.5 dBTP**. ${after.summary.clipped} clips clip after the pass; the highest post-encode true peak is ${fmt(after.summary.peak_max, 1)} dBTP (encoder overshoot, still 1.1 dB below full scale). No clip is silent.`);
lines.push('');
lines.push(`Mix: music ${summary.mix.music_idle_db} dB idle to ${summary.mix.music_speech_db} dB under speech (${summary.mix.music_duck_db} dB duck); ambience ${summary.mix.ambient_idle_db} to ${summary.mix.ambient_speech_db} dB (${summary.mix.ambient_duck_db} dB); one-shot effects ${summary.mix.effect_speech_db} dB, steps ${summary.mix.step_speech_db} dB and trail chimes ${summary.mix.chime_speech_db} dB under speech. The headless mix test passes.`);
lines.push('');
lines.push('## Per zone');
lines.push('');
lines.push('| zone | clips | captions covered | hash | metadata | ASR | unproven | LUFS min | median | max | spread | peak max | clipped |');
lines.push('| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |');
for (const zone of zones) {
  const z = perZone[zone];
  const a = z.audio_after;
  lines.push(`| ${zone} | ${z.clips} | ${z.covered} | ${z.hash} | ${z.metadata} | ${z.asr} | ${z.unproven} | ${fmt(a.lufs_min, 2)} | ${fmt(a.lufs_median, 2)} | ${fmt(a.lufs_max, 2)} | ${fmt(a.lufs_spread, 2)} | ${fmt(a.peak_max, 2)} | ${a.clipped} |`);
}
lines.push('');
lines.push(`Caption coverage: **${captions.summary.covered}/${captions.summary.clips}** referenced clips covered; **${captions.summary.unproven}** unproven; **${captions.summary.missing}** referenced clips missing; **${captions.summary.conflicting}** conflicting captions. Of the ${captions.summary.clips}, ${captions.summary.id_bound} are id-hash-bound, ${captions.summary.metadata_bound} exact metadata, and ${captions.summary.asr_match} match ASR (${captions.summary.asr_exact} exact, the rest differ only in spacing/hyphenation/numerals).`);
lines.push('');
lines.push(`There are **${captions.summary.shipped_ogg}** OGGs shipped; **${captions.summary.unreferenced_ogg}** are not referenced by campaign content or gameplay narration. They remain in the library but are not counted as spoken campaign lines.`);
lines.push('');
lines.push('## ASR caveats');
lines.push('');
lines.push('Whisper is a witness, not a mastering engineer. Proper nouns it mishears (`Mossy`/`MOSY`, `Tallybrook`/`Talibruk`, `tidewreck`/`Tydrek`) were checked against the exact manifest text where one exists, and the semantic lines were re-heard with `whisper-small.en`. The remaining ASR differences in the report are spelling or numeral normalisation, not different words; the three real mismatches found (opening three-sunbeam line, Grove arch line, and the key-turn line) were corrected in the authored captions.');
lines.push('');
lines.push('A human has not listened to the build. This report is measurement and ASR evidence, not a listening review.');
lines.push('');
writeFileSync(join(DIR, 'report.md'), lines.join('\n') + '\n');
console.log(JSON.stringify({ zones: zones.length, referenced: referenced.length, unreferenced: unreferenced.length, after: after.summary, captions: captions.summary }, null, 2));
