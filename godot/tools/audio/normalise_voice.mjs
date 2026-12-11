// Bring every voice line to one target loudness, in place, with a two-pass
// loudnorm: the first pass measures the file, the second applies the measured
// values, so the result sits on the target instead of near it.
//
//   node godot/tools/audio/normalise_voice.mjs build/qa/audio/voice.jsonl [-16] [-2]
//
// Sources must be the untouched files; run it once per generation of the Oggs.
import { spawnSync } from "node:child_process";
import { readFileSync, writeFileSync, renameSync } from "node:fs";
import { join, resolve } from "node:path";

const ROOT = resolve(import.meta.dirname, "../../..");
const FFMPEG = process.env.FFMPEG ||
  resolve(ROOT, ".toolchain/voice/node_modules/@ffmpeg-installer/win32-x64/ffmpeg.exe");
const DIR = resolve(ROOT, "godot/assets/adventure_voice");
const SOURCE = resolve(ROOT, process.argv[2] || "build/qa/audio/voice.jsonl");
const TARGET = Number(process.argv[3] || -16);
const CEILING = Number(process.argv[4] || -2);

const rows = readFileSync(SOURCE, "utf8").trim().split("\n").map((line) => JSON.parse(line));
let changed = 0;
let skipped = 0;
const failures = [];

// ffmpeg writes the loudnorm report to stderr, so read it from there.
function run(args) {
  const result = spawnSync(FFMPEG, args, { encoding: "utf8", maxBuffer: 1 << 26 });
  if (result.status !== 0) throw new Error((result.stderr || "ffmpeg failed").slice(-400));
  return result.stderr || "";
}

function measure(path) {
  const text = run(["-hide_banner", "-nostats", "-i", path,
    "-af", `loudnorm=I=${TARGET}:TP=${CEILING}:LRA=11:print_format=json`, "-f", "null", "-"]);
  return JSON.parse(text.slice(text.lastIndexOf("{")));
}

for (const row of rows) {
  const path = join(DIR, row.file);
  try {
    const first = measure(path);
    if (!first.input_i || first.input_i === "-inf") { skipped += 1; continue; }
    run(["-hide_banner", "-nostats", "-y", "-i", path,
      "-af", `loudnorm=I=${TARGET}:TP=${CEILING}:LRA=11:measured_I=${first.input_i}:measured_TP=${first.input_tp}:measured_LRA=${first.input_lra}:measured_thresh=${first.input_thresh}:offset=${first.target_offset}:linear=true:print_format=json`,
      "-c:a", "libvorbis", "-q:a", "6", path + ".norm.ogg"]);
    renameSync(path + ".norm.ogg", path);
    changed += 1;
  } catch (error) {
    failures.push(`${row.file}: ${String(error.message).slice(-120)}`);
  }
}
writeFileSync(SOURCE + ".gains.jsonl", rows.map((row) => JSON.stringify(row)).join("\n") + "\n");
console.log(`two-pass normalised ${changed} files, ${skipped} skipped, ${failures.length} failed`);
if (failures.length) console.log(failures.slice(0, 10).join("\n"));
