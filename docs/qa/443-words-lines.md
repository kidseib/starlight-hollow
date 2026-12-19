# Piece 443 — re-voice the three Words lines for the removed gate

19 December 2026, `godot-development`, start HEAD = origin `1dfd443`, version
`godot-alpha.11.75` (not bumped). Branch `godot-development`, only chat on the
repo. Code commit `fd4222a`; docs commit after.

The 442 audit (`docs/qa/441-audit.md` §9) failed piece 441 on one defect: 441
removed the Words arrival gate (`WordsGate`), but three voiced lines still
pointed at it:

| id | where | old text |
| --- | --- | --- |
| `return-words-5a9f2d33` | `island_runtime.gd:76` `OPENING_LAMP_LINES["words"]` | A little lantern by the gate. The words glow on its glass. |
| `secret-post-9c4e5a12` | `content.json` `words.secrets[3].found` (item `words-gate-pebble`) | A smooth pebble behind the gate post. It is still warm from the sun. |
| `secret-words-paper-boat` | `content.json` `words.secrets[4].found` (item `words-paper-boat`) | A paper boat under the gate step. Somebody wrote a wish on the sail. |

The gate stays gone (the review said remove gate or bunting; arch + stage is
the hero). The three lines were rewritten to name what is now visibly there.

## 1. What the Words scene actually holds

Measured with a scratch windowed probe (`443-work/tools/qa_443_scan.gd`,
D3D12 1280×720, logs `443-work/scan-scene.log`, `scan-scene2.log`; MultiMesh
transforms need the real renderer) on `1dfd443` + the 443 code:

| Landmark | Measured |
| --- | --- |
| `WordsStoryArch` | at `(0.00, -0.03, 14.00)`, bbox x −4.18..4.18, y −0.03..8.57, z 12.84..15.40, 1 mesh |
| Stage | `landmark` at `(0, -0.03, 14)`, `StorysongStage` + `landmark_target` present |
| Return lantern | `ReturnLantern` at `(-2.20, 0.10, 24.50)` (small glowing orb on a post, `return_lantern.gd`) |
| Bunting / flags | one span at z 23.00 on poles `(±4.40, 23.00)`, 4.9 m tall; 23 flags, 24 ropes; from the return lantern: 21 flags within 6 m, **7 within 2 m**, nearest **1.50 m** at `(-2.20, 4.26, 23.00)` |
| Round path-edge stones | `WordsDressPebbles` = 30 (plus `WordsTrailPebbles` = 88); from the pebble find `(3.0, 26.5)`: 12 within 6 m, **6 within 2 m**, nearest **0.37 m** at `(3.37, 0.16, 26.56)` |
| Tall grass | `WordsDressGrass` = 263 straw clumps (grass drift centred `(5.8, 29.2)` r 2.4); from the boat find `(5.6, 28.9)`: 64 within 6 m, **16 within 2 m**, nearest **0.80 m** at `(5.29, 0.12, 29.64)` |
| Flowers | `WordsDressBlooms` = 96; from the boat find: 30 within 6 m, 5 within 2 m, nearest 0.78 m |
| Gate | `WordsGate` node absent (removed by 441) |

Ground heights: pebble `(3, 26.5)` y = 0.12; boat `(5.6, 28.9)` y = 0.11.

## 2. New text

No geometry was added back: each line now names a landmark that is already
there and is the nearest visible dressing at the find or lantern.

| id | where now | new text | words per sentence | scene anchor |
| --- | --- | --- | --- | --- |
| `return-words-5a9f2d33` | `island_runtime.gd:76`; caption copy in `qa_find_line.gd` `BUSY["words"]` | **A little lantern by the flags. The words glow on its glass.** | 6 + 6 | flags span nearest 1.50 m (7 flags within 2 m) |
| `secret-post-9c4e5a12` | `content.json` `words.secrets[3].found`; `extra_lines.json`; `manifest.json` | **A smooth pebble beside the round stones. It is still warm from the sun.** | 7 + 8 | round path-edge stones nearest 0.37 m (6 within 2 m) |
| `secret-words-paper-boat` | `content.json` `words.secrets[4].found`; `extra_lines.json`; `manifest.json` | **A paper boat in the tall grass. Somebody wrote a wish on the sail.** | 7 + 7 | tall grass clumps nearest 0.80 m (16 within 2 m) |

The second sentence of each line (and the return lantern's glass image) is
unchanged, so meaning and rhythm stay the same. Item ids and save keys are
unchanged (`words-gate-pebble`, `words-paper-boat` stay stable); only the
spoken/caption text changed. Every sentence is under 12 words (max 8); the
new probe checks that rule on the three lines.

## 3. Rebake and loudness

Same bake pipeline as the earlier library: `scripts/bake-godot-voice.mjs`
(Kokoro-82M q8, CPU, Vorbis `libvorbis -q:a 4`, 48 kHz mono), run with the
portable `.toolchain/node/node-v22.14.0-win-x64/node.exe`. Voice and speed are
unchanged: **`af_sky`, speed 1.05** for all three (`extra_lines.json`).

`--check` before the bake: `248 lines, 3 missing or changed` (exactly these
three). Bake log `443-work/bake.log`:

```
bake-godot-voice: 248 lines, 3 to bake, 245 cached
[1/3] secret-post-9c4e5a12 4775ms 37566B
[2/3] return-words-5a9f2d33 4050ms 32658B
[3/3] secret-words-paper-boat 4500ms 35532B
bake-godot-voice: 248/248 lines available
```

The raw Kokoro clips were quieter than the library band, so they were levelled
with `godot/tools/audio/normalise_voice.mjs` (fixed gain + limiter), the same
tool used for piece 161. Raw and intermediate measurements (ffmpeg `loudnorm`
meter, same as `measure_voice.mjs`; scratch helper `443-work/tools/measure_three.mjs`,
logs `443-work/loudness-before.jsonl`, `loudness-raw.jsonl`, `loudness-after.jsonl`,
`loudness-after2.jsonl`):

| id | before (bytes) | raw LUFS / true peak | pass 1 gain (ceiling −2.0) | pass 1 LUFS / true peak | pass 2 gain (ceiling −2.6) | **final LUFS** | **final true peak** | final bytes / duration |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `return-words-5a9f2d33` | 40,671 B, −16.45 LUFS, −2.39 dBTP | −24.72 / −7.29 | +8.72 dB | −16.25 / −1.85 | +0.25 dB | **−16.24** | **−2.52 dBTP** | 41,325 B / 4.079 s |
| `secret-post-9c4e5a12` | 46,390 B, −16.54 LUFS, −2.48 dBTP | −24.21 / −5.24 | +8.21 dB | −16.68 / −1.86 | +0.68 dB | **−16.44** | **−2.32 dBTP** | 47,199 B / 4.809 s |
| `secret-words-paper-boat` | 44,730 B, −16.93 LUFS, −2.41 dBTP | −23.97 / −4.57 | +7.97 dB | −16.91 / −1.87 | +0.91 dB | **−16.40** | **−2.47 dBTP** | 45,511 B / 4.516 s |

The first pass hit −16 LUFS but the Vorbis re-encode overshot the −2.0 dBTP
ceiling (true peaks −1.85..−1.87), so a second pass with a −2.6 dBFS sample
limiter brought all three under −2.0 dBTP while staying in band. Final state:
**3 of 3 in the −17..−15 LUFS band** (−16.24, −16.44, −16.40) and **3 of 3
true peaks at or below −2.0 dBTP** (−2.52, −2.32, −2.47). Nobody listened;
these are file measurements only (Dummy audio driver in every Godot run).

Manifest (`godot/tools/voice/manifest.json`) was rewritten by the bake for the
three ids: `af_sky`, speed 1.05, new text, hash `sha256(text)[0..12]`
(`e367c496ec63`, `34cfd063b64d`, `14322ad4fa31`), bake-time bytes/ms (the
normaliser then re-encoded to the final bytes above, as in earlier passes; the
manifest `bytes` has always been bake-time). Re-imported with
`--headless --path godot --import` (exit 0, 0 ERROR lines, `import3.log`).

Final SHA-256 of the shipped clips:

| file | bytes | SHA-256 |
| --- | --- | --- |
| `return-words-5a9f2d33.ogg` | 41,325 | `e5261df88b23f8e469696c839ffcb43181bc330102569dcc6d3677811f775c98` |
| `secret-post-9c4e5a12.ogg` | 47,199 | `461db46120a408312f7ca1d53bef324bf036ed64270e46d9ffbbdcd153e9127c` |
| `secret-words-paper-boat.ogg` | 45,511 | `a1ad53df5bf6d8fcdc29e2342b23f0fd95a80a3f92bedadf0112fd3a4ccf7239` |

Docs updated: `docs/VOICE.md` (new section + note on the 11.24 table) and
`godot/ASSET_CREDITS.md` (the two listed clips' bytes/hashes + the paper-boat
clip note).

## 4. New guarded probe: `qa_443_words_landmarks` (`words_lines`)

`godot/tools/qa/qa_443_words_landmarks.gd` (+ `.uid`): extends `qa_base`, calls
`_complete()` last, added to `run_suite.sh` line 97 before `guard_fixture`
(line 98). **Suite entries: 84** (was 83).

What it checks (49 checks, 0 failures, 6 s headless, log
`443-work/focused/words_lines.log`):

1. **Lines collected (178)** from the live sources: `content.json`'s `words`
   zone (175 unique [id, text] pairs; `dusk`/`night` hour lists excluded),
   `IslandRuntime.OPENING_LAMP_LINES["words"]`, `IslandRuntime.ZONE_LANTERNS["words"]`
   light/leave, and the `opening-lantern-words` pair read from
   `starlight_lantern.gd`.
2. **Scene landmarks the lines name exist** in the Words scene: arch (1 mesh),
   stage (`StorysongStage`), `ReturnLantern`, `ZoneLantern`, flags (23),
   round stones (`WordsDressPebbles` 30 + `WordsTrailPebbles` 88), tall grass
   (263 clumps), flowers (96 blooms); `WordsGate` stays absent; 11 stops = 11
   lessons with 10 distinct kinds.
3. **Every named landmark phrase exists**: a fixed 23-phrase vocabulary (`gate`,
   `arch`, `stage`, `flags`, `bunting`, `round stones`, `tall grass`,
   `flowers`, `lantern`, `stones`, `pebbles`, `path`, `tree`, `books`, `drums`,
   `frog`, `fireflies`, `frame`, `pages`, `door`, `sail`, `animals`,
   `beat lights`). Each phrase found in any line maps to a scene node/instance
   count, a lesson id or a content entry; current lines name 20 of the phrases
   and all resolve. `gate` is special: any gate mention while `WordsGate` is
   absent fails. Current state: 0 gate lines, gate absent.
4. **The three rewritten lines** say the expected landmark and use sentences
   under 12 words, with no `gate` mention.
5. **Manifest parity**: of the collected Words lines, the 9 present in
   `manifest.json` (`physical-prompt-words-echo`, `physical-hint-words-echo`,
   `secret-words-curtaincall`, `secret-post-9c4e5a12`, `secret-words-paper-boat`,
   `return-words-5a9f2d33`, `boat-light-words`, `boat-leave-words`,
   `opening-lantern-words`) must have manifest text == caption, manifest hash ==
   `sha256(caption)[0..12]` and a shipped `.ogg`. This fails if a caption is
   edited without a re-bake.

**Failure proof on the old text:** a scratch copy of the same probe
(`443-work/tools/qa_443_old_text.gd`, only the three captions overwritten with
the old gate wording) runs exit 1, **46 checks / 7 failures**, 9 s wall
(`focused/old_text.log`): the gate rule fails with 3 gate lines; the three
explicit line checks fail; the three manifest checks fail (`text false, hash
false`). Not run on a separate old tree; this is the same tree with the old
captions injected.

**Environment trap found and fixed (no tracked change):** `godot/build/qa/441-work/backup/`
held `.gd` copies of four `class_name` scripts (`island_runtime.gd`,
`fun_pass.gd`, `meadow_world.gd`, `village_stalls.gd`). The editor import scan
after 441 had rewritten `.godot/global_script_class_cache.cfg` to point
`IslandRuntime`, `FunPass`, `MeadowWorld` and `VillageStalls` at those old
backups, so a probe run after `--import` read the old words line. The four
backup files were renamed to `.gd.bak` (gitignored scratch) and `--import` was
run again; the class cache now points at `res://world/...` / `res://world/adventure/...`.
Do not keep `.gd` `class_name` backups under `godot/`.

## 5. Focused probes

All logs in `godot/build/qa/443-work/focused/`, run on the 443 code before the
code commit (`fd4222a` has the same content):

| probe | mode | result | wall |
| --- | --- | --- | --- |
| `qa_443_words_landmarks` | headless | **exit 0, 49 checks / 0 failures** | 9 s |
| `qa_443_old_text` (scratch, old captions) | headless | exit 1, 46 / 7 (expected) | 9 s |
| `qa_441_look_cuts` | headless | **exit 0, 37 / 0** | 14 s |
| `qa_434_speech_gaps` | headless | **exit 0, 12 / 0** | 22 s |
| `qa_404_story_protection` | headless | **exit 0, 19 / 0** | 36 s |
| `qa_406_story_gaps` | headless | **exit 0, 16 / 0** | 28 s |
| `qa_408_parked_clip_guard` | headless | **exit 0, 27 / 0** | 48 s |
| `qa_386_flow` | windowed | **exit 0, 25 / 0** | 114 s |
| `qa_find_line` (edited caption copy; not in suite) | headless + windowed | exit 1, 28 / 3 both times | 30 s / 41 s |

`qa_find_line` note: its Words case fails because `busy=opening-lantern-words.ogg`
(the opening guide line from `starlight_lantern.gd`) takes the channel and the
probe's find clip does not start within its 4 s window; the find does pay and
the guide line stays on the channel. The only edit 443 made there is the
`BUSY["words"]` caption text (to mirror the new line). The failure is a
pre-existing speech-policy interaction (pieces 392/404/406) in a probe that is
not in `run_suite.sh`, `qa.ps1`, `build.ps1` or CI; it was not fixed here.

## 6. Full clean-tree suite

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/443`
on clean `fd4222a`:

```
suite run 2026-12-19 08:54:18 UTC
commit=fd4222a93ce9c4ac04f17eb773d0f5df777ee42b
tree=clean
entries=84
pass-lines=3681
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Runner exit 0; 84 logs; `grep -h '^PASS'` sum **3,681**; `grep -h '^FAIL'` 0.
- Log times 00:29:09–00:54:18 PST (08:29:09–08:54:18 UTC, 25.2 min).
- `words_lines.log`: **49 / 0, 7 s**; `look_cuts.log`: 37 / 0, 12 s;
  `first_sixty.log`: 0 failures, max gap 4.6 s, 31.0/min, 38/40.
- Only `guard_fixture.log` has expected failure lines (`QA qa_360_fixture_unguarded:
  4 check(s), 2 failure(s), 3 s`).
- Console: 84 `ok` lines including `ok look_cuts (0 failures)`,
  `ok words_lines (0 failures)` and `ok guard_fixture (expected loud crash:
  exit=1 failures=2)`, ending `SUITE PASSED`.

## 7. What was not proven

- Nobody listened to the three new clips. Loudness and true peak are measured
  from the files with ffmpeg's `loudnorm` meter; every Godot run used the Dummy
  audio driver. The voice match is by pipeline settings only: same Kokoro-82M
  q8 pipeline, same voice `af_sky`, same speed 1.05.
- The new probe was not run against the old tree; the failure proof is a
  scratch copy of the probe with the three old captions injected (7 failures).
- The landmark vocabulary is a fixed list of 23 phrases. A future line that
  names a scene object outside the list is not caught by the vocabulary check
  (the three fixed lines and all current 178 lines are covered; 20 phrases
  matched). The probe also does not measure how close a landmark is to a find,
  only that the scene holds it; the nearness figures in §1 are from the scratch
  scene scan.
- No listening, child, controller or hardware check. No rendering, FPS or
  draw-call change was made or measured (voice/text only, plus the probe).
- No export, seal, zip, desktop copy, workflow run or release; `godot/VERSION`
  stays `godot-alpha.11.75`. No Grove/Peaks/Cove/Hollow look cuts were started.
- `qa_find_line` remains red for its pre-existing Words busy-line issue (§5).
- The 441 snapshots/old probes were not touched.
