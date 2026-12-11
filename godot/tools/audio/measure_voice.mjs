// Measure every shipped voice line: peak, where the peak sits, average level and
// integrated loudness. ffmpeg does the decoding; the numbers come back as JSONL.
//
//   node godot/tools/audio/measure_voice.mjs out.jsonl
//
// Needs .toolchain/voice/node_modules/@ffmpeg-installer/win32-x64/ffmpeg.exe.
import { execFileSync, spawnSync } from "node:child_process";
import { readdirSync, readFileSync, writeFileSync, statSync } from "node:fs";
import { join, resolve } from "node:path";

const ROOT = resolve(import.meta.dirname, "../../..");
const FFMPEG = process.env.FFMPEG ||
  resolve(ROOT, ".toolchain/voice/node_modules/@ffmpeg-installer/win32-x64/ffmpeg.exe");
const DIR = resolve(ROOT, "godot/assets/adventure_voice");
const OUT = resolve(ROOT, process.argv[2] || "build/qa/audio/voice.jsonl");

const files = readdirSync(DIR).filter((name) => name.endsWith(".ogg")).sort();
const rows = [];
let index = 0;
for (const name of files) {
  const path = join(DIR, name);
  const bytes = statSync(path).size;
  let pcm;
  try {
    pcm = execFileSync(FFMPEG, ["-v", "quiet", "-i", path, "-f", "f32le", "-ac", "1", "-ar", "48000", "-"],
      { maxBuffer: 1 << 30 });
  } catch (error) {
    rows.push({ file: name, error: String(error).slice(0, 200) });
    continue;
  }
  const count = Math.floor(pcm.length / 4);
  let peak = 0;
  let peakAt = 0;
  let sum = 0;
  let firstLoud = -1;
  let lastLoud = -1;
  for (let i = 0; i < count; i += 1) {
    const v = pcm.readFloatLE(i * 4);
    const a = Math.abs(v);
    if (a > peak) { peak = a; peakAt = i; }
    sum += v * v;
    if (a > 0.02) { if (firstLoud < 0) firstLoud = i; lastLoud = i; }
  }
  const rms = count ? Math.sqrt(sum / count) : 0;
  const duration = count / 48000;
  // Integrated loudness and true peak from ffmpeg's own loudnorm meter.
  let integrated = null;
  let truePeak = null;
  // loudnorm prints its JSON on stderr even when the run succeeds.
  const meter = spawnSync(FFMPEG,
    ["-i", path, "-af", "loudnorm=print_format=json", "-f", "null", "-"],
    { maxBuffer: 1 << 26, encoding: "utf8" });
  const text = String(meter.stderr || "");
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  if (start >= 0 && end > start) {
    try {
      const json = JSON.parse(text.slice(start, end + 1));
      integrated = Number(json.input_i);
      truePeak = Number(json.input_tp);
    } catch {
      // Leave both null; the row shows it.
    }
  }
  rows.push({
    file: name,
    bytes,
    seconds: Number(duration.toFixed(3)),
    peak_dbfs: Number((20 * Math.log10(Math.max(peak, 1e-9))).toFixed(2)),
    peak_at: Number((peakAt / 48000).toFixed(3)),
    rms_dbfs: Number((20 * Math.log10(Math.max(rms, 1e-9))).toFixed(2)),
    lufs: integrated !== null && Number.isFinite(integrated) ? integrated : null,
    true_peak: truePeak !== null && Number.isFinite(truePeak) ? truePeak : null,
    lead_silence: Number((Math.max(firstLoud, 0) / 48000).toFixed(3)),
    tail_silence: Number(((count - Math.max(lastLoud, 0) - 1) / 48000).toFixed(3)),
  });
  index += 1;
  if (index % 50 === 0) console.log(`measured ${index}/${files.length}`);
}
writeFileSync(OUT, rows.map((row) => JSON.stringify(row)).join("\n") + "\n");
const bad = rows.filter((row) => row.error);
console.log(`wrote ${OUT}: ${rows.length} files, ${bad.length} errors`);
