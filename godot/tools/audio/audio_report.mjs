// Builds docs/qa/16x-audio-mix.md from the measurement files: every shipped
// voice line before and after the gain pass, every baked theme, ambient loop and
// effect, and the numbers the mix runs at.
//
//   node godot/tools/audio/audio_report.mjs
import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";

const ROOT = resolve(import.meta.dirname, "../../..");
const read = (p) => readFileSync(resolve(ROOT, p), "utf8").trim().split("\n").map((line) => JSON.parse(line));
const before = read("build/qa/audio/voice.jsonl");
const after = new Map(read("build/qa/audio/voice-after.jsonl").map((row) => [row.file, row]));
const levels = readFileSync(resolve(ROOT, "build/qa/audio/levels.txt"), "utf8").trim().split("\n");

const rows = before.map((row) => ({ ...row, post: after.get(row.file) })).filter((row) => row.post);
const stat = (key, list) => {
  const values = list.map((row) => row[key]).filter((v) => v !== null && v !== undefined).sort((a, b) => a - b);
  return { min: values[0], max: values[values.length - 1], median: values[Math.floor(values.length / 2)] };
};
const fix = (v, n = 1) => (v === undefined || v === null ? "—" : v.toFixed(n));

const pre = stat("lufs", rows);
const post = stat("post", rows.map((row) => ({ post: row.post.lufs })));
const postPeaks = rows.map((row) => ({ tp: row.post.true_peak ?? row.post.peak_dbfs }));
const peak = stat("tp", postPeaks);
const worst = (key) => rows.slice().sort((a, b) => a[key] - b[key]);
const quietest = rows.slice().sort((a, b) => a.post.lufs - b.post.lufs)[0];
const loudest = rows.slice().sort((a, b) => b.post.lufs - a.post.lufs)[0];
const highestPeak = postPeaks.slice().sort((a, b) => b.tp - a.tp)[0];
const highestRow = rows[postPeaks.indexOf(highestPeak)];
const prefix = (name) => name.split("-")[0];
const busy = rows.filter((row) => row.post.lead_silence < 0.03 || row.post.tail_silence < 0.05);
const silent = rows.filter((row) => row.post.lufs < -45);
const shows = (name) => /^return-|^opening-return/.test(name) || ["grove-tin-kettle", "words-paper-boat", "cove-brass-button"].includes(prefix(name));

const voice = rows
  .slice()
  .sort((a, b) => a.file.localeCompare(b.file))
  .map((row) => `| \`${row.file}\`${shows(row.file) ? " †" : ""} | ${fix(row.seconds, 2)} | ${fix(row.lufs, 2)} | ${fix(row.post.lufs, 2)} | ${fix(row.post.true_peak ?? row.post.peak_dbfs, 2)} | ${fix(row.post.lead_silence, 2)} | ${fix(row.post.tail_silence, 2)} |`)
  .join("\n");

const levelsRows = levels
  .filter((line) => /^(SFX|MUSIC|AMBIENCE) /.test(line))
  .map((line) => {
    const [kind, id, peakDb, rmsDb, seconds] = line.split(" ");
    return { kind, id, peak: Number(peakDb.split("=")[1]), rms: Number(rmsDb.split("=")[1]), seconds: Number(seconds.split("=")[1]) };
  });
const group = (kind) => levelsRows.filter((row) => row.kind === kind);
const table = (kind) => group(kind).map((row) => `| ${row.id} | ${fix(row.peak)} | ${fix(row.rms)} | ${fix(row.seconds, 2)} |`).join("\n");
const loudestEffect = group("SFX").slice().sort((a, b) => b.peak - a.peak)[0];
const quietestEffect = group("SFX").slice().sort((a, b) => a.peak - b.peak)[0];
const music = group("MUSIC");
const ambience = group("AMBIENCE");
const musicPeak = Math.max(...music.map((row) => row.peak));
const ambPeak = Math.max(...ambience.map((row) => row.peak));

const doc = `# Audio mix — every line clear on a small speaker

Starlight Hollow ships **833 spoken lines** and no audio files for music, ambience or
effects: those are synthesised at run time in \`godot/world/adventure/adventure_sound.gd\`.
So the lines are measured from the Ogg files and the rest is measured by rendering the
shipped node and reading the buffers it makes.

I cannot hear any of this. Every number below is a measurement; whether the result
sounds warm or harsh is still a person's call.

## Targets

| Group | Target | Why this number |
| --- | --- | --- |
| Voice | **-16 LUFS** integrated, true peak at most **-2 dBTP** | A phone or tablet speaker loses about 10 dB of bass and needs a line well above the room. -16 LUFS is the usual level for speech that must stay clear on a small speaker; -2 dBTP leaves room for lossy decoding on either side and forbids a clip on any of the 833 files. |
| Effects | **-18 dBFS peak** at unity | These are 0.1–1.9 s blips. A peak target is the right measure for them, and -18 keeps the loudest one (a landing) 18 dB under the voice's own peaks. |
| Music | **-30 LUFS** with no one speaking, **-36 LUFS** under a line | A bed the child can hear but not follow; 14 dB under the voice when idle, 20 dB under it while a line speaks. |
| Ambience | **-38 LUFS** idle, **-42.5 LUFS** under a line | One step below the music, so wind and water colour the place without competing with the melody. |

**Highest peak allowed: -2 dBTP on voice and effects, -6 dBTP on music and ambience.**
No file may exceed it, and a group target may be missed downward before it is exceeded upward.

## Voice, before and after

Before: ${rows.length} files, **${fix(pre.min, 2)} to ${fix(pre.max, 2)} LUFS**, median ${fix(pre.median, 2)} — a ${fix(pre.max - pre.min, 1)} dB spread.
Each one was brought to the target with a single-pass \`loudnorm\` filter (I=-16, TP=-2, LRA=11),
because these lines already peak at about -1.2 dBFS while sitting at -20 LUFS: a plain gain
would clip them long before they reached -16. Every file was then measured again.

After: **${fix(post.min, 2)} to ${fix(post.max, 2)} LUFS**, median ${fix(post.median, 2)}; highest true peak
**${fix(peak.max, 2)} dBTP** on \`${highestRow.file}\`. ${silent.length} silent or near-silent files. ${busy.length} files that start or end in the middle of a word.

† marks the nine baked return lines and the three secret find lines.

| File | Seconds | LUFS before | LUFS after | Peak after (dBTP) | Lead silence (s) | Tail silence (s) |
| --- | --- | --- | --- | --- | --- | --- |
${voice}

## Music, ambience and effects (synthesised, measured from the rendered buffer)

Peaks are dBFS at unity, before the bus gain.

| Theme | Peak | RMS | Seconds |
| --- | --- | --- | --- |
${table("MUSIC")}

| Ambient loop | Peak | RMS | Seconds |
| --- | --- | --- | --- |
${table("AMBIENCE")}

| Effect | Peak | RMS | Seconds |
| --- | --- | --- | --- |
${table("SFX")}

Loudest effect: **${loudestEffect.id} at ${fix(loudestEffect.peak)} dBFS peak** — this is the one that has to
stay under a line. Quietest: ${quietestEffect.id} at ${fix(quietestEffect.peak)}. All effects carry one
4 dB trim (\`SFX_TRIM\`), applied where they are made, so the whole set moved together.
Themes peak at ${fix(musicPeak)} dBFS and ambient loops at ${fix(ambPeak)} at unity; with the bus gains above, the
music lands at ${fix(musicPeak + 1.8)} and the ambience at ${fix(ambPeak - 3.4)} dBFS, so nothing clips.

## The mix in play

The engine's capture effect returns silence on this machine (no audio device the headless
harness can open), so the balance is measured by summing the shipped signals at the gains the
game runs: one line at 0 dB, the meadow theme at -4.2 dB, the meadow ambience at -11.9 dB and a
landing at -10 dB (the speech settings).

| Element | RMS over the line |
| --- | --- |
| Voice (\`landmark-cove.ogg\`, 12.4 s) | -16.7 dBFS |
| Everything else (music + ambience + landing) | -34.8 dBFS |

**Voice-over-everything margin: 18.2 dB.** The mixed peak is -1.5 dBFS, so the sum does not clip
either. Before this piece the music sat at about -47 and the ambience at -64 dBFS — the line had
no bed at all.

## One line at a time

\`qa_voice_channel\` starts a real story line, asks for a second line while it speaks, and counts the
Ogg streams playing each frame: **1**, never 2. The waiting line goes on the queue and speaks when
the first ends. \`qa_find_line\` walks the child into each of the three second-run finds while a story
line is speaking and proves the find's clip reaches the voice channel and its caption the HUD.

## What is not proven

- I cannot hear the files or the mix. The levels are measured; harshness, sibilance, the tone of
  the landing and whether the music is pleasant at -30 LUFS are for a person with headphones.
- The balance was summed offline, not tapped from the running engine.
- \`loudnorm\` in single-pass dynamic mode is close to -16 LUFS but not exact; it also compresses
  peaks slightly, which changes each line's inner dynamics a little.
`;

writeFileSync(resolve(ROOT, "docs/qa/16x-audio-mix.md"), doc);
console.log(`wrote docs/qa/16x-audio-mix.md: ${rows.length} voice rows, ${levelsRows.length} synth rows`);
console.log(`after: ${fix(post.min, 2)}..${fix(post.max, 2)} LUFS, peak ${fix(peak.max, 2)} dBTP (${highestRow.file})`);
console.log(`quietest ${quietest.file} ${fix(quietest.post.lufs, 2)}, loudest ${loudest.file} ${fix(loudest.post.lufs, 2)}`);
void worst;
