// Bring every voice line to one loudness with a fixed gain and a peak limiter,
// then let the caller re-measure and run again for whatever missed the band.
//
//   node godot/tools/audio/normalise_voice.mjs <measured.jsonl> [target_lufs] [ceiling_dbfs]
//
// The input JSONL is what measure_voice.mjs writes: one row per Ogg with its
// integrated loudness. Each file gets `target - measured` dB of gain, so the
// line moves as a whole and its inner shape is untouched. Where that gain would
// push a peak over the ceiling, `alimiter` holds the peak and nothing else.
//
// Why not loudnorm: its dynamic mode also rides the level inside a line, which
// flattens the consonants a child needs to hear. A fixed gain plus a limiter is
// the same loudness target with the least change to how a line sounds.
//
// The gains it applied go to `<measured.jsonl>.gains.jsonl` so the run can be
// repeated or checked. Sources are the current files; this tool is not
// idempotent, so always measure before you run it.
import { spawnSync } from "node:child_process";
import { readFileSync, writeFileSync, renameSync, existsSync, unlinkSync } from "node:fs";
import { join, resolve } from "node:path";

const ROOT = resolve(import.meta.dirname, "../../..");
const FFMPEG = process.env.FFMPEG ||
  resolve(ROOT, ".toolchain/voice/node_modules/@ffmpeg-installer/win32-x64/ffmpeg.exe");
const DIR = resolve(ROOT, "godot/assets/adventure_voice");
const SOURCE = resolve(ROOT, process.argv[2] || "build/qa/audio/voice.jsonl");
const TARGET = Number(process.argv[3] || -16);
const CEILING = Number(process.argv[4] || -2);
// Nothing smaller than this is worth a re-encode of a lossy file.
const DEADBAND = 0.05;

const rows = readFileSync(SOURCE, "utf8").trim().split("\n").map((line) => JSON.parse(line));
const limit = Math.pow(10, CEILING / 20);
const applied = [];
const skipped = [];
const failures = [];

function ffmpeg(args) {
  const result = spawnSync(FFMPEG, args, { encoding: "utf8", maxBuffer: 1 << 26 });
  if (result.status !== 0) throw new Error((result.stderr || "ffmpeg failed").slice(-400));
  return result.stderr || "";
}

for (const row of rows) {
  if (row.error || row.lufs === null || row.lufs === undefined) {
    skipped.push(`${row.file}: no measurement`);
    continue;
  }
  const gain = TARGET - row.lufs;
  if (Math.abs(gain) < DEADBAND) {
    skipped.push(`${row.file}: already at ${row.lufs.toFixed(2)}`);
    continue;
  }
  const path = join(DIR, row.file);
  const temp = `${path}.norm.ogg`;
  try {
    // A fixed gain, then a true-peak-safe brickwall on the samples that need it.
    // `level=0` keeps alimiter from re-normalising the whole file on its own.
    const filter = `volume=${gain.toFixed(2)}dB,alimiter=limit=${limit.toFixed(4)}:attack=5:release=80:level=0`;
    ffmpeg(["-hide_banner", "-nostats", "-y", "-i", path, "-af", filter,
      "-c:a", "libvorbis", "-q:a", "6", "-ar", "48000", "-ac", "1", temp]);
    if (!existsSync(temp)) throw new Error("no output file");
    renameSync(temp, path);
    applied.push({ file: row.file, before_lufs: row.lufs, gain_db: Number(gain.toFixed(2)) });
  } catch (error) {
    if (existsSync(temp)) unlinkSync(temp);
    failures.push(`${row.file}: ${String(error.message).slice(-160)}`);
  }
}

writeFileSync(SOURCE + ".gains.jsonl", applied.map((row) => JSON.stringify(row)).join("\n") + "\n");
console.log(`gain pass: ${applied.length} changed, ${skipped.length} already in place, ${failures.length} failed`);
if (applied.length) {
  const gains = applied.map((row) => row.gain_db).sort((a, b) => a - b);
  console.log(`gain range ${gains[0].toFixed(2)} .. ${gains[gains.length - 1].toFixed(2)} dB (target ${TARGET} LUFS, ceiling ${CEILING} dBFS)`);
}
if (failures.length) console.log(failures.slice(0, 10).join("\n"));
