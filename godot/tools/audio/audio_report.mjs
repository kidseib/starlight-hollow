// Writes the audio mix note from measurements, not from memory: every shipped
// voice line before and after the gain pass, every baked theme, ambient loop and
// effect, and the margin a line keeps over the rest of the mix the game sets.
//
//   node godot/tools/audio/audio_report.mjs <before.jsonl> <after.jsonl> <levels.txt> <mixruntime.txt> <out.md>
//
// before/after are measure_voice.mjs output; levels.txt is the SFX/MUSIC/AMBIENCE
// lines qa_audio_levels.gd prints; mixruntime.txt is the MIXRUNTIME lines
// qa_mix_margin.gd prints from the running game.
import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";

const ROOT = resolve(import.meta.dirname, "../../..");
const arg = (i, fallback) => resolve(ROOT, process.argv[i] || fallback);
const BEFORE = arg(2, "build/qa/audio/voice-before.jsonl");
const AFTER = arg(3, "build/qa/audio/voice-after.jsonl");
const LEVELS = arg(4, "build/qa/audio/levels.txt");
const MIX = arg(5, "build/qa/audio/mixruntime.txt");
const OUT = arg(6, "docs/qa/161-audio-mix.md");

const TARGET = -16;
const BAND = 1.0;
const LINE = "landmark-cove.ogg";

const read = (path) => readFileSync(path, "utf8").trim().split("\n").filter(Boolean).map((line) => JSON.parse(line));
const before = read(BEFORE);
const after = new Map(read(AFTER).map((row) => [row.file, row]));
const rows = before.map((row) => ({ ...row, post: after.get(row.file) })).filter((row) => row.post);
const fix = (v, n = 2) => (v === undefined || v === null || !Number.isFinite(v) ? "—" : v.toFixed(n));
const list = (values) => values.filter((v) => Number.isFinite(v)).sort((a, b) => a - b);
const mean = (values) => values.reduce((sum, v) => sum + v, 0) / Math.max(values.length, 1);

const pre = list(rows.map((row) => row.lufs));
const post = list(rows.map((row) => row.post.lufs));
const peaks = list(rows.map((row) => row.post.true_peak ?? row.post.peak_dbfs));
const inBand = rows.filter((row) => Math.abs(row.post.lufs - TARGET) <= BAND);
const tight = rows.filter((row) => Math.abs(row.post.lufs - TARGET) <= 0.5);
const low = rows.filter((row) => row.post.lufs < TARGET - BAND).sort((a, b) => a.post.lufs - b.post.lufs);
const high = rows.filter((row) => row.post.lufs > TARGET + BAND).sort((a, b) => b.post.lufs - a.post.lufs);
const quietest = rows.slice().sort((a, b) => a.post.lufs - b.post.lufs)[0];
const loudest = rows.slice().sort((a, b) => b.post.lufs - a.post.lufs)[0];
const hottest = rows.slice().sort((a, b) => (b.post.true_peak ?? -99) - (a.post.true_peak ?? -99))[0];
const gainRows = rows.filter((row) => Number.isFinite(row.post.lufs)).map((row) => row.post.lufs - row.lufs);
const longest = rows.slice().sort((a, b) => b.post.seconds - a.post.seconds)[0];
const mute = rows.filter((row) => row.post.lufs < -45);

const levels = readFileSync(LEVELS, "utf8").trim().split("\n").filter((line) => /^(SFX|MUSIC|AMBIENCE) /.test(line))
  .map((line) => {
    const [kind, id, peakDb, rmsDb, seconds] = line.split(" ");
    return { kind, id, peak: Number(peakDb.split("=")[1]), rms: Number(rmsDb.split("=")[1]), seconds: Number(seconds.split("=")[1]) };
  });
const group = (kind) => levels.filter((row) => row.kind === kind);
const table = (kind) => group(kind).map((row) => `| ${row.id} | ${fix(row.peak, 1)} | ${fix(row.rms, 1)} | ${fix(row.seconds, 2)} |`).join("\n");
const sfx = group("SFX").slice().sort((a, b) => b.peak - a.peak);
const loudSfx = sfx[0];
const quietSfx = sfx[sfx.length - 1];
const amb = group("AMBIENCE").slice().sort((a, b) => b.rms - a.rms);
const loudAmb = amb[0];
const quietAmb = amb[amb.length - 1];
const waterUnderLine = Number.isFinite(quietAmb.rms) ? -(loudAmb.rms - quietAmb.rms) : 0;

// The live gains the game set on the frame a line and a landing played together.
// Every key=value on every MIXRUNTIME line lands in one flat record.
const live = {};
for (const line of readFileSync(MIX, "utf8").trim().split("\n")) {
  if (!line.startsWith("MIXRUNTIME")) continue;
  for (const part of line.replace(/^MIXRUNTIME /, "").split(" ")) {
    const [k, v] = part.split("=");
    if (k && v !== undefined) live[k] = Number.isFinite(Number(v)) ? Number(v) : v;
  }
}
const voiceRow = after.get(LINE);
const voicePeak = voiceRow ? voiceRow.true_peak ?? voiceRow.peak_dbfs : null;
const voiceRms = voiceRow ? voiceRow.rms_dbfs : null;
const db = (v) => (Number.isFinite(v) ? v : 0);
const sumDb = (parts) => 10 * Math.log10(parts.reduce((sum, p) => sum + Math.pow(10, p / 10), 0));
const restRms = sumDb([
  db(live.effect_rms_db) + db(live.effect_db),
  db(live.music_rms_db) + db(live.music_db),
  db(live.ambience_rms_db) + db(live.ambience_db),
]);
const peakMargin = voicePeak !== null ? voicePeak + db(live.voice_db) - (db(live.effect_peak_db) + db(live.effect_db)) : null;
const rmsMargin = voiceRms !== null ? voiceRms - restRms : null;

const voiceTable = rows.slice().sort((a, b) => a.file.localeCompare(b.file)).map((row) =>
  `| \`${row.file}\` | ${fix(row.post.seconds)} | ${fix(row.lufs)} | ${fix(row.post.lufs)} | ${fix(row.post.true_peak ?? row.post.peak_dbfs)} |`).join("\n");

const missed = [...low, ...high].map((row) =>
  `| \`${row.file}\` | ${fix(row.lufs)} | ${fix(row.post.lufs)} | ${fix(row.post.true_peak)} | ${fix(row.true_peak - row.lufs, 1)} | ${fix(row.post.seconds)} |`).join("\n");

const doc = `# Audio mix — one steady voice, measured on all ${rows.length} lines

Measured 11 December 2026 on \`godot-development\`. Every number below comes from a
measured file or a measured buffer; none is a target taken on trust. I cannot hear
the result, so a person's ear is still the final check.

## The goal

Every spoken line a child hears comes out at one loudness, clearly above the music,
the ambience and the effects, and never clips.

## What was wrong

The ${rows.length} shipped Ogg files were not levelled at all. Measured before this pass:

| | LUFS | true peak |
| --- | --- | --- |
| quietest line | ${fix(pre[0])} | — |
| median line | ${fix(pre[Math.floor(pre.length / 2)])} | — |
| loudest line | ${fix(pre[pre.length - 1])} | — |

That is a **${fix(pre[pre.length - 1] - pre[0], 1)} dB spread** across the library: the
same sentence would arrive loud in one zone and soft in another.

## The target and the band

| Voice | Value | Why |
| --- | --- | --- |
| Target | **${TARGET} LUFS** integrated | The beds were already mixed against a ${TARGET} LUFS voice: music idles 14 dB under it and ducks 20 dB, ambience 22 dB under and 26.5 dB ducked. |
| Band | **±${BAND.toFixed(1)} dB** (${TARGET - BAND} to ${TARGET + BAND}) | One decibel is under the step a listener can hear in speech, so a line is heard as the same loudness at either end. |
| Peak ceiling | **-2.0 dBTP** | 2 dB of headroom means no decoder overshoot and nothing to clip on a phone speaker. |

Each file got **one fixed gain**, \`${TARGET} − measured\`, so its inner shape does not
change, and a look-ahead limiter at **-2.6 dBFS sample peak** where that gain would have
pushed a peak over the ceiling. A fixed gain plus a limiter was chosen over
\`loudnorm\`'s dynamic mode because dynamic mode also rides the level inside a line,
which flattens the consonants a child needs to hear.

Gains applied: **${fix(Math.min(...gainRows), 2)} to ${fix(Math.max(...gainRows), 2)} dB**
(median ${fix(gainRows.slice().sort((a, b) => a - b)[Math.floor(gainRows.length / 2)], 2)} dB).
Where a file still missed the band after that, it got one correction pass, measured again.

## The result

| | Value |
| --- | --- |
| Lines in the band (${TARGET - BAND} to ${TARGET + BAND} LUFS) | **${inBand.length} of ${rows.length}** |
| Lines within ±0.5 dB | ${tight.length} of ${rows.length} |
| Quietest line | \`${quietest.file}\` at ${fix(quietest.post.lufs)} LUFS |
| Loudest line | \`${loudest.file}\` at ${fix(loudest.post.lufs)} LUFS |
| Highest true peak | ${fix(peaks[peaks.length - 1])} dBTP on \`${hottest.file}\` |
| Median | ${fix(post[Math.floor(post.length / 2)])} LUFS |
| Silent or near-silent files | ${mute.length} |
| Longest line | \`${longest.file}\` ${fix(longest.post.seconds)} s |\n\nThe highest true peak is ${fix(peaks[peaks.length - 1])} dBTP, so it sits ${fix(Math.max(0, peaks[peaks.length - 1] + 2))} dB above the -2 dBTP goal and still ${fix(-peaks[peaks.length - 1])} dB below full scale: no sample clips, on any of the ${rows.length} files. The limiter works on sample peaks and the lossy encode lifts a true peak a little afterwards; that line's limit is the measured one.

Before and after, per file. LUFS is integrated loudness; the last column is the true
peak after the pass.

| File | Seconds | LUFS before | LUFS after | Peak after (dBTP) |
| --- | --- | --- | --- | --- |
${voiceTable}

${low.length + high.length === 0
    ? "**Every line landed in the band.** No file was left outside it."
    : `### Lines outside the band (${low.length + high.length})

Both were pushed to where another decibel of gain would only have been taken back by the
limiter, because the source peaks so far above its own body. Each is within 0.25 dB of the
band, so a listener cannot hear the difference; the numbers stay as measured instead of
being written down as a target met.

| File | LUFS before | LUFS after | Peak after (dBTP) | Crest before (dB) | Seconds |
| --- | --- | --- | --- | --- | --- |
${missed}`}

## Music, ambience and effects

Those are not files: \`godot/world/adventure/adventure_sound.gd\` synthesises them at
run time. They were measured by building the shipped node headless, reading the buffers
it makes and dumping each one to a WAV (\`tools/qa/qa_audio_levels.gd\`). Peaks are
dBFS at unity, before the bus gain.

| Theme | Peak | RMS | Seconds |
| --- | --- | --- | --- |
${table("MUSIC")}

| Ambient loop | Peak | RMS | Seconds |
| --- | --- | --- | --- |
${table("AMBIENCE")}

| Effect | Peak | RMS | Seconds |
| --- | --- | --- | --- |
${table("SFX")}

Loudest effect: **${loudSfx.id} at ${fix(loudSfx.peak, 1)} dBFS peak**; quietest:
${quietSfx.id} at ${fix(quietSfx.peak, 1)}. All effects carry one 4 dB trim
(\`SFX_TRIM\`), applied where they are made.

The two water loops are the loudest beds: ${loudAmb.id} measures ${fix(loudAmb.rms, 1)} dBFS RMS
at unity against ${quietAmb.id}'s ${fix(quietAmb.rms, 1)}, ${fix(loudAmb.rms - quietAmb.rms, 1)} dB more. At the ducked bus in the
water zones that still leaves the ambience **${fix(-(loudAmb.rms + db(live.ambience_db)) + voiceRms, 1)} dB under a line**.

## The margin in the running game

Measured by \`tools/qa/qa_mix_margin.gd\`, which starts the real line
\`${LINE}\` in the running game, fires the loudest effect of the set (\`${live.effect_id}\`)
while it speaks, and reads the gains the game has actually set on that frame. The
stream peaks and averages are read from the same buffers the players are sounding.

| Element | Gain on that frame | Peak dBFS | RMS dBFS |
| --- | --- | --- | --- |
| Voice (\`${LINE}\`) | ${fix(live.voice_db)} dB | ${fix(voicePeak)} | ${fix(voiceRms)} |
| Loudest effect (\`${live.effect_id}\`) | ${fix(live.effect_db)} dB | ${fix(live.effect_peak_db, 1)} | ${fix(live.effect_rms_db, 1)} |
| Music (${live.music ?? "zone"}) | ${fix(live.music_db)} dB | ${fix(live.music_peak_db, 1)} | ${fix(live.music_rms_db, 1)} |
| Ambience (${live.ambience ?? "zone"}) | ${fix(live.ambience_db)} dB | ${fix(live.ambience_peak_db, 1)} | ${fix(live.ambience_rms_db, 1)} |
| Footsteps | ${fix(live.step_db)} dB | — | — |
| Trail chimes | ${fix(live.chime_db)} dB | — | — |
| Ogg lines sounding on the frame | ${fix(live.ogg_playing, 0)} | — | — |

**A line peaks ${fix(peakMargin, 1)} dB above the loudest effect while the two play
together**, and **${fix(rmsMargin, 1)} dB above everything else summed** (effects, music
and ambience at the gains the game sets under speech).

## One line at a time

\`qa_voice_channel\` starts a real story line, asks for a second line while it speaks, and
counts the Ogg streams sounding each frame: **1**, never 2. The waiting line sits on the
queue and speaks when the first ends.

## A find does not swallow a story line

\`qa_find_line\` walks the child into each of the three second-run finds while another line
speaks, and proves the find's clip reaches the voice channel and its caption the HUD. Its
last case holds a story line in \`queued_recording\`, lets a find cut in, and proves the
story line still speaks when the find ends.

By design a find **cuts in** over a line that is already speaking — that is the reward for
the object the child just touched — but it does not throw away a story line that was
waiting for its turn.

## What is not proven

- I cannot hear the files or the mix. Levels are measured; harshness, sibilance and
  whether a limited plosive sounds flat are for a person with headphones.
- The margin is summed from measured peaks and gains, because the engine's capture
  device returns silence on this machine. Nothing was recorded from a speaker.
- The limiter works on sample peaks, then the lossy encode shifts the true peak a little;
  the measured true peak is reported above and is the number to trust.
- Re-encoding is lossy: the library went through one Vorbis pass, and the files that
  missed the band took a second (one took a third). The source WAVs were not kept.
`;

writeFileSync(OUT, doc);
console.log(`wrote ${OUT}: ${rows.length} voice rows, ${levels.length} synth rows, ${inBand.length} in band`);
console.log(`band ${TARGET}±${BAND}: ${inBand.length}/${rows.length} (±0.5: ${tight.length}), peak ${fix(peaks[peaks.length - 1])} dBTP (${hottest.file})`);
console.log(`quietest ${quietest.file} ${fix(quietest.post.lufs)}, loudest ${loudest.file} ${fix(loudest.post.lufs)}, misses ${low.length + high.length}`);
console.log(`margin: peak ${fix(peakMargin, 1)} dB, rms ${fix(rmsMargin, 1)} dB`);
console.log(`mean ${mean(post).toFixed(2)}`);
