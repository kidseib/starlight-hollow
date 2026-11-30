# Iteration 53 — measuring the Broken Span (B-17)

30 November 2026. Release
[0.1.5-beta.43](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.43),
workflow run
[46463891872](https://github.com/kidseib/starlight-hollow/actions/runs/46463891872).
The tag and release did not exist before the run.

Five jobs were read individually as success: Decide version, Tests and web build,
Windows package, Android APK, and Boot and play smoke test. The sixth, Publish
prerelease, created the release and attached the APK, Windows ZIP and
`SHA256SUMS.txt`, then **failed its own re-download step** with a CDN
`stream error: stream ID 3; PROTOCOL_ERROR; received from peer` — not a checksum
mismatch and not a missing asset. The release was then downloaded again from a
clean directory for this iteration and `sha256sum -c` passed against both
packages. The failed job is recorded as a pipeline-infrastructure failure, not
turned into a green badge.

## Outcome

**B-17 is implemented, voiced and played through to a whole bridge.** The
backlog task was one line:

> **B-17.** Measure bridge. Done when: a crossing needs the right length.

The Broken Span in Pattern Peaks is now a two-span ravine crossing. The near gap
is three glowing steps wide; the far gap is five. Three loose planks carry two,
three and five painted step marks. The child compares the rows, zaps the plank
that matches the gap in front, and that span becomes a real walkable bridge. The
first matching plank stays seated while the far stones re-arm, so the child
measures twice rather than guessing once.

It follows the existing station and market path: the same aim-and-press input,
the same forgiving retry rules, no reading, and no new save shape. Measurement
is recorded on the existing `numbers` track.

## What changed

- `src/game/measure.js` is the rules-only module: `MEASURE_GAPS` = `[3, 5]`,
  `MEASURE_PLANKS` = `[2, 3, 5]`, `measureGap`, `plankFits`, `plankLine` and
  `plankGlyph`. No scene, DOM, save or sound leaks into it.
- `src/game/worldPuzzles.js` adds `peaks-bridge` (`kind: 'measure'`,
  `mechanism: 'measure-bridge'`, `gapSteps: [3, 5]`, sequence
  `['three', 'five']`), bringing the world to fifteen challenges and Pattern
  Peaks to two. Its instruction, hint, success and wrong lines are authored
  sentences, not assembled number words.
- `src/world/textures.js` paints a plank glyph: a physical board whose length
  is the answer, plus countable painted footprint pairs. The step rungs use the
  same brush as the rest of the pads, not an emoji font.
- `src/world/puzzleArt.js` builds the ravine, raised banks, framed dark drop,
  glowing three- and five-step rungs, seated spans, broken stubs, collision and
  surface methods. The seated plank is part of the walkable surface, not a
  visual only.
- `src/game/game.js` adds the measure demonstration, correct and wrong plaque
  routing, seated-plank repeat handling, caption updates and the rule that a
  measure bridge never shuffles its stones on the third miss. A seated plank is
  never re-armed.
- `src/engine/audio.js` adds a wooden `plank()` landing sound; the existing
  chime, correct, wrong and effect sounds carry the rest.
- `scripts/voice-script.mjs` adds three `measure-plank` lines and lets the
  existing puzzle and travel builders add their six new sentences.
- `tests/measure-bridge.test.js` adds the logic, copy, wiring and regression
  tests; `tests/worldPuzzles.test.js` moves the challenge count to fifteen and
  Pattern Peaks to two.

## Voice

Nine new lines, all through the bundled Kokoro pipeline, one clip per
utterance. Pip uses `af_heart`; no line is stitched from number words.

| line | clip id |
| --- | --- |
| Two steps. Too short for this gap. | `measure-plank-915c62ac` |
| Three steps. This is the near plank. | `measure-plank-c99ed102` |
| Five steps. This is the far plank. | `measure-plank-aaf17c0a` |
| This bridge has two broken spans. The near gap is three steps wide, and the far gap is five. Each loose plank has painted steps too. Zap the plank that is the same length as the gap in front of you. | `puzzle-instruction-7e8623ac` |
| Count the glowing steps across the gap, then count the step marks on each plank. The near gap is three steps and the far gap is five. Match the plank to the gap you are crossing. | `puzzle-hint-c7ba5995` |
| Three steps, then five! Both planks fit, and the bridge is whole. Walk across the ravine and look at the view! | `puzzle-success-18cddab3` |
| That plank does not match this gap. Count the steps across the gap, then count the step marks painted on the plank. | `puzzle-wrong-73a395bd` |
| The stones are moving. Look again! Count the glowing steps across the gap, then count the step marks on each plank. The near gap is three steps and the far gap is five. Match the plank to the gap you are crossing. | `puzzle-wrong-2980edbd` |
| Follow Pip to The Broken Span. This bridge has two broken spans. The near gap is three steps wide, and the far gap is five. Each loose plank has painted steps too. Zap the plank that is the same length as the gap in front of you. | `travel-puzzle-b541baaa` |

The library goes from **624 to 633 clips**. No old line was re-cut.

## Tests, budget and frame

- `npm test`: **222 pass, 0 fail** (up from 216).
- The release web job's **Bundle budget** step passed on the baked 633-clip
  library. The shipped JavaScript measured **1,131,158 B raw** in the APK and
  **1,131,160 B raw** in the Windows asar. CI's budget step recorded **301,137 B
  gzip**; re-measuring the shipped file here with Node 22's bundled zlib gave
  **302,120 B**, still **5,080 B** under the unchanged 307,200 B ceiling. The
  raw ceiling moved from 1,126,400 B to **1,136,640 B (1,110 kB)** in the same
  measurement commit, leaving **5,480 B** under it. CSS is **35,198 B raw /
  8,900 B gzip**, unchanged for many builds.
- Why the ceiling moved: the first beta.43 attempt baked all 633 clips and
  measured 1,131,158 B raw, 4,758 B over the old raw ceiling while gzip stayed
  inside its unchanged ceiling. The growth is bridge code plus nine clip
  manifest entries; no dependency was added. `scripts/check-budget.mjs` and
  `docs/PERFORMANCE.md` carry the same measurement and reason.
- Fresh-save browser frame at 1280×720: **722 draw calls in play, 732 on the
  title**, **168–178 calls of headroom** under the unchanged 900. The smoke gate
  still enforces 900 (`SMOKE_MAX_DRAW_CALLS` default) and was not weakened.

## Hands-on browser playtest

The real input path was driven in a browser from the title:

1. Started from the title with the real Play button, then walked to Pattern
   Peaks through the same movement path a child uses.
2. Looked at the Broken Span: the two raised banks and the framed black ravine
   read as a crossing; the three- and five-step rungs were visible across the
   gaps. Three loose planks sat beside the approach with painted footprints.
3. Aimed with the camera and pressed real **E** on the three-step plank. Pip
   said, “Three steps. This is the near plank.” and the near span seated. The
   caption changed with the line instead of staying on the old objective.
4. Pressed **E** on the two-step plank. The wrong line played; the seated near
   span stayed; the stones did not reshuffle. The wrong choice did not cost a
   sparkle.
5. Pressed **E** on the five-step plank. The far span seated, the success line
   played, and then real **W** walked from z 6.37 to z −6.76 across both spans
   without falling through the seam.
6. The first playtest also exposed real defects that were fixed before this
   run: the bridge originally read as a flat dock, a half-step seam dropped the
   player through the solved bridge, the far lookout crystal blocked the camera
   at the crossing exit, and the caption stayed on the old objective after a
   correct plank. The banks and spans now rise, the near bank overlaps the first
   plank, the lookout moved to the side, and the bubble updates on the
   seated-plank line.
7. At **390×844** the phone layout kept all four chips visible, had no horizontal
   scroll, and the bubble stayed inside the viewport with no clipping or overlap
   observed. The console had only the cloud GPU's WebGL `ReadPixels` performance
   warnings, no errors.

The local test browser had no baked clips, so the speech was not heard here. The
nine clips are counted and named from the shipped packages below.

## Release and cleanup

The first beta.43 run, 46454588793, baked all three jobs and then stopped at the
Bundle budget gate; it created no tag and no release. Its version-only commit was
reverted and the measured ceiling fix landed separately. The release was
re-dispatched with `bump: prerelease` from the reverted beta.42 source, producing
version commit `469d79d` and run 46463891872.

The one-use helper workflow and its staging payload are removed; only
`release.yml` and `append-devlog.yml` remain in `.github/workflows/`. No
`patches/` directory and no scratch files remain in the repository.

## Verified from clean downloads

The release assets were downloaded again after deleting local release files:

| file | bytes | SHA-256 |
| --- | ---: | --- |
| `Starlight-Hollow-Android-0.1.5-beta.43.apk` | 12,734,831 | `7c61438e8b5855440fdb1521c61a85286d96c70aa449f2e1d2ed455f13828543` |
| `Starlight-Hollow-Windows-x64.zip` | 239,254,237 | `6f8b42e5e432dce0f3ed2880705e85bfaee7a46f8f51310431d2d54123e0d9a2` |
| `SHA256SUMS.txt` | 208 | — |

`sha256sum -c SHA256SUMS.txt` returned **OK for both packages**. The Windows
portable EXE was unpacked through NSIS → `app-64.7z` → `app.asar`, and the APK
through `unzip`; both were measured, not inferred.

| measurement | Android APK | Windows asar | beta.42 APK control |
| --- | ---: | ---: | ---: |
| voice clips | **633** | **633** | 624 |
| voice bytes | **8,093,070** | **8,090,624** | 7,880,689 |
| filename groups | **82** | **82** | 81 |
| JavaScript raw | **1,131,158** | **1,131,160** | 1,120,093 |
| JavaScript gzip (zlib here) | **302,120** | **302,128** | 299,001 |
| CSS raw | **35,198** | **35,198** | 35,198 |
| CSS gzip (zlib here) | **8,900** | **8,900** | 8,900 |

The two packages re-baked the same 633 clip names independently; their Opus
payload bytes differ slightly (APK total 2,446 B larger), so they are reported
per package rather than called byte-identical. The beta.42 control is the
previously published APK, unpacked from its release download.

Clip-name delta against beta.42: **+9 files, +212,381 B**, and exactly one new
filename group:

| group | beta.42 | beta.43 |
| --- | ---: | ---: |
| `measure-plank` (new) | 0 | 3 |
| `puzzle-hint` | 14 | 15 |
| `puzzle-instruction` | 14 | 15 |
| `puzzle-success` | 14 | 15 |
| `puzzle-wrong` | 28 | 30 |
| `travel-puzzle` | 14 | 15 |

No filename group disappeared. The full 82-group APK breakdown, with the same
names and counts in the Windows bundle, is:

`arbor-empty` 1, `arbor-hint` 1, `arbor-line` 6, `basket-hint` 3,
`blend-word` 11, `call-site` 76, `cheer-big` 1, `cheer-small` 1,
`coin-change` 5, `coin-value` 3, `creature-fact` 21, `creature-intro` 21,
`curio-line` 5, `encourage` 4, `gate-open` 2, `gate-teach` 2, `gift-empty` 3,
`gift-full` 3, `gift-line` 9, `goodbye` 1, `greeting` 3, `grotto-open` 1,
`hang-need` 6, `hang-placed` 1, `hollow-asleep` 1, `hollow-gate` 2,
`hollow-wake` 1, `hollow-welcome` 1, `line` 3, `loot-line` 2,
`market-blurb` 4, `market-greet` 1, `market-leave` 1, `market-line` 4,
`market-owned` 5, `market-pay` 4, `market-poor` 110, `market-price` 4,
`meadow-arch` 1, `meadow-goal` 1, `meadow-tree` 1, `measure-plank` 3,
`moon-line` 5, `number-word` 21, `pattern-again` 1, `pattern-watch` 1,
`pause-invite` 1, `phoneme` 43, `pip-gather` 1, `pip-hello` 1, `pip-line` 3,
`pip-look` 1, `pip-repeat` 1, `pip-walk` 1, `pip-zap` 1, `praise` 2,
`praise-perfect` 1, `praise-starberry` 1, `puzzle-hint` 15,
`puzzle-instruction` 15, `puzzle-round` 5, `puzzle-success` 15,
`puzzle-wrong` 30, `retry-gentle` 1, `retry-hint` 1, `secret-clue` 13,
`secret-hidden` 13, `shard-line` 6, `shard-place` 6, `station-hint` 29,
`station-prompt` 29, `stone-fact` 1, `title-look` 1, `title-play` 1,
`title-walk` 1, `title-zap` 1, `travel-arch` 6, `travel-puzzle` 15,
`tree-all` 1, `tree-keep` 1, `tree-wake` 1, `workshop-done` 2.

B-17 markers in both bundles, with beta.42 as the control:

| marker | beta.42 APK | beta.43 APK | beta.43 Windows |
| --- | ---: | ---: | ---: |
| `peaks-bridge` in JS | 0 | 1 | 1 |
| `measure-bridge` in JS | 0 | 2 | 2 |
| `The Broken Span` in JS | 0 | 2 | 2 |
| `measure-plank` in JS | 0 | 15 | 15 |
| new 9 clip filenames | 0 | 1 each | 1 each |

Rules helpers are minified; the preserved puzzle ids, mechanism string,
player-facing title and clip keys are the honest markers.

Preserved B-16 payment, B-10 shelf, title, HUD, pad and hub-batching markers,
each counted in **both** beta.43 bundles: `zapShopJar` **2**, `shop-jar` **11**,
`pay-bowl` **1**, `shop-items` **1**, `discovery-shelf-static` **1**,
`title-screen` **1**, `play-btn` **2**, `goal-pips` **2**, `chip-sparkles` **2**,
`chip-discoveries` **1**, `chip-tool` **1**, `getGamepads` **6**,
`market-stall-static` **1**, `hub-lantern-static` **1**. HTML in both bundles
carries `id="chip-sparkles"`, `id="chip-discoveries"`, `id="chip-tool"`,
`id="chip-goal"`, the `pay-*` tray ids and `id="crosshair"`. The beta.42 control
also has the B-16/B-10/title/HUD/pad strings and zero B-17 strings.

## Playtest and device work still open

- **No child played B-17.** A browser completed the two-span crossing through
  the real input path, including a wrong second choice and a walk across the
  finished bridge; the written acceptance still needs a child.
- **Nobody has listened to the nine new lines** or any other clip. The local
  test browser had no voice library.
- **No Android or Windows hardware run**, no controller, no touchscreen. The
  paths exist and are wired; hardware evidence is zero.
- **B-07 and B-08 child-comprehension acceptance remain unproven.**
- The cloud browser is a virtualised desktop GPU; its frame numbers are not
  phone evidence.
- The publish job's post-upload re-download failed on a CDN stream error. The
  release was independently verified from clean downloads, but the workflow run
  itself is not all-green. Adding a retry around that download is future
  pipeline work.

## Lines that need the user's ear

The three `measure-plank` lines are the new teaching voice: check that “Two
steps. Too short for this gap.” sounds gentle rather than scolding, and that
“near plank” and “far plank” are natural for a five-year-old. Then the long
instruction, hint, success and travel lines, and the two wrong lines — especially
`puzzle-wrong-2980edbd`, the older “stones are moving” sentence, which now only
appears as a generic retry and should not imply the finished near span moved.
The four guided-title clips remain the first audio a child hears.

## Next

**B-13, rhythm clap**: a listen-and-copy rhythm family that needs no hardware.
The alternative child-acceptance work for B-17, B-16, B-07 and B-08 still needs a
child session; device-only tuning still needs an Android phone and a Windows PC.
