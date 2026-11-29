# Iteration 42 — The Crate Ferry: counting in fives, and two gates that now tell the truth

Date: 29 November 2026. Release: **v0.1.5-beta.24** — [release page](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.24),
run 46289886115, attempt 1, every job green.

## Why this iteration

HANDOFF named B-12 growth: a group-of-five crossing. The falls already held
counting (1–5) and skip counting by twos, so this station had to teach counting
in fives without becoming either of them. It also carried a second job: the
boot-and-play gate had failed two releases and passed on re-run, which means
nobody knew why it failed.

## What a child does

A wooden ferry waits at the falls with a crane and a raft. Pip gives the
objective once — “five, ten, fifteen!” — and the station speaks the same three
groups after that sentence ends, so the pattern is heard as instruction and
again as demonstration.

Each stone speaks its number. The right next group loads five crates onto the
raft, the stack appears, and the raft edges further across the water. A wrong
stone says its number; Pip counts in fives again and names the next group; a
second miss dims the distractor. No crate is ever unloaded.

At fifteen the raft is fully laden at the far bank and its three lanterns light.
The reward is freight carried across and a lit far bank, not a counter.

## Why it is not the other two stations

| | Counting Steps | Twin Spouts | Crate Ferry |
|---|---|---|---|
| Task | 1–5 in order | 2/4/6/8/10 | 5/10/15 |
| Silhouette | flat brook, stones | cliff of five spouts | dock, crane, raft |
| Progress cue | a stone rises | a spout pours | five crates load, raft edges out |
| Completion | walkable path | flume and lantern boat | full load, far-bank lanterns |

It reuses the sequence, progression, save and input plumbing through the new
kind `groups` and mechanism `crate-ferry`. Nothing was copied out of the older
crossings.

## Numbers reach fifteen

`NUMBER_WORDS` now runs zero…fifteen, so `countWord('15')` is the baked
“fifteen” and the demonstration speaks real words. The older test that treated
“11” as invalid now checks “16” (outside the baked range) and asserts “15” is
spoken; the intent — never invent a number word — is unchanged.

The single distractor comes from `groupDistractor`, which skips every multiple
of five; here it is 6, so no wrong stone can look like a valid group.

## Gate one: the boot-and-play smoke test

The gate measured `renderer.info.render.calls` once, after a fixed delay. The
renderer batches scenery asynchronously: before batching the same scene costs
~980 draw calls and ~158k triangles, after it ~95 calls and ~114k triangles.

A five-boot CI experiment on the unchanged build measured ~980 calls across a
whole second of frames in four boots and 99 in one boot. The gate was timing the
batcher, not the game. That is why releases failed and passed on re-run.

The fix in `scripts/smoke.mjs`, all bounded and recorded in the report:

1. press Play, then wait for the real `state === 'play'` (30 s; one extra press
   only if still on the title, recorded as `clickRetried`);
2. poll the frame cost until it stops moving for six samples (20 s,
   `settledMs`);
3. sample 60 frames and judge the **median**, recording the peak.

The budget is unchanged at 900 draw calls; a build whose batching never happens
still fails it. Five consecutive fresh boots then passed: 94, 97, 98, 97, 95
median draw calls, peaks 95–99, triangles 114,374–114,382, settling in
2.3–2.7 s. This is root-caused and demonstrated stable over five boots, not a
re-run of a failure.

## Gate two: the Windows bake

The first release attempt (which became the unpublished beta.23) failed the
Windows job's voice gate with 0 clips. The job log named the cause:

```
bake-voice: Load model from ...\node_modules\@huggingface\transformers\.cache\
onnx-community\Kokoro-82M-v1.0-ONNX\onnx\model_quantized.onnx failed:
system error number 13
```

transformers.js cached the model inside `node_modules`, and on that Windows
runner the file could not be read (error 13, permission denied). The bake step
is `continue-on-error`, so it died in 9 seconds without failing the job, and the
package gate correctly refused to ship 0 clips.

`bake-voice.mjs` now sets `env.cacheDir` to `.voice-cache/hf/` inside the
workspace before importing kokoro-js. The next release's Windows bake completed
575 clips and passed the same gate.

## Measured release

- Run 46289886115, attempt 1, conclusion **success**; all six jobs green,
  including the smoke gate with its new settling logic and both package gates.
- 161 tests; build green; **954.9 kB JS / 259.2 kB gzip** (budget 1,050/300);
  CSS 18.2 kB / 5.1 kB gzip.
- Local `dist/`, `public/voice/` and `src/spoken-lines.js` deleted, then both
  assets re-downloaded from the release: `sha256sum -c SHA256SUMS.txt` → both
  **OK**.
- **APK** 11,711,377 B; **Windows ZIP** 237,281,253 B; installer 118,716,412 B;
  portable 118,562,989 B; `app.asar` 20,644,802 B.
- **575 clips in the APK and 575 inside the Windows asar**, every one of the 575
  authored lines present (0 missing in both). Voice bytes: APK 7,114,059 B;
  asar 7,111,888 B — the two jobs baked independently, so the encoders differ by
  2,171 B while the clip set is identical.
- Families: market-poor 110, call-site 76, phoneme 43, station-prompt 29,
  station-hint 29, line 27, puzzle-wrong 22, creature-intro 21, creature-fact
  21, number-word 16, secret-clue 13, secret-hidden 13, puzzle-instruction 11,
  puzzle-hint 11, puzzle-success 11, travel-puzzle 11, blend-word 10, gift-line
  9, and the smaller families (6 down to 1) unchanged.
- +11 clips over beta.22: five number words (eleven–fifteen), one each of puzzle
  instruction/hint/success, two wrong-take lines, one travel-puzzle line for the
  new gate.

## Still open

- **Nobody has listened to any clip.** Newest unverified audio: the five new
  number words and the six Crate Ferry lines.
- No hardware playtest; the crane, raft and lanterns have not been seen on a
  phone or a TV.
- The Windows job still runs its own 45-minute bake. It works now, but making it
  reuse the gated `web-dist` artifact would remove that duplicate cost.
- beta.23 was prepared and its version commit landed, but no release was ever
  published from it; beta.24 is the first release containing the Crate Ferry.
- Next task: **B-08/B-09 — a quieter HUD and a pad drawn with the shape
  painter**, so the play screen reads as a place rather than a dashboard.
