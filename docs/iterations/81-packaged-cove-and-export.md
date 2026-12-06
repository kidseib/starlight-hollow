# Iteration 81 — the packaged build runs, and the persistent-HUD-visible Cove win is measured

**Date:** 6 December 2026
**Branch:** `godot-development`
**Code:** `ab82f68` (on top of the W-13 slice `f87b0a1`; no new tag)
**Start:** 20:56:56 local (session resumed from `e8b3399`)

## What shipped

### The export race, and its fix

The old `build.ps1` exported directly to `StarlightHollow.exe`, then checked for
that path immediately. Reproduced on this machine: the script reported
`Export reported success but ...StarlightHollow.exe is missing`, left
`StarlightHollow.tmp` at 109 MB and no target (the earlier hidden-HUD attempt
left 195 MB). Five seconds later the final
212 MB executable existed. Godot's Windows export returns before its deferred
rename lands; the immediate `Test-Path` was racing the exporter, not detecting a
missing template or a bad preset.

The fix exports to a unique staging name
(`StarlightHollow.export-<pid>.exe`), waits for a file larger than 1 MB whose
size is stable for two consecutive polls (up to 120 s), then moves it to
`StarlightHollow.exe`. A failed export leaves the previous build untouched, and
the import step's exit code is checked before export so stale imported resources
cannot mask a failed import. The script also writes `BUILD.txt` from the actual
staged size.

`project.godot` said `godot-alpha.11.1` while `VERSION` was
`godot-alpha.11.3`; that made `smoke.ps1` reject an otherwise valid package. It
is now `godot-alpha.11.3`, matching the version the packaged benchmark reports.

### Packaged measurement path

`QaBenchmark` gained `--qa-cove-batch`. It starts the real meadow scene, enters
play, travels to Pebblecount Cove, applies low tide, stages the same
`landmark + (-5.0, 0, 5.4)` camera aimed at `landmark + (0, 3.5, 0)` used by
`qa_cove_lighthouse_capture`, disables VSync, hides Honey and every particle and
stops the remaining actors/lessons in both states (matching the native still
staging), then samples authored and merged batching in the same packaged world.
It writes `cove_packaged.json` and two viewport stills with the HUD left
visible. The persistent-HUD-visible packaged condition is therefore separate from the
hidden-HUD native 690 → 408 sample; 620 is its own authored baseline.

`cove_packaged.ps1` launches the exported EXE with a throwaway `--data-root`,
records the process peak working set while it runs, and pixel-compares the two
stills. `smoke.ps1` continues to verify the ordinary packaged benchmark and
version.

## Packaged evidence — 1920×1010, persistent HUD visible

Build: `godot/build/windows/StarlightHollow.exe`, **212,008,448 bytes**,
`BUILD.txt` says `godot-alpha.11.3`; the same EXE passed the ordinary packaged
smoke benchmark at **959 frames / 119.8 fps mean / 657 draw calls mean**.

VSync is disabled for the sample, matching the native capture's attributable
renderer condition.

| State | Draw calls (mean) | Draw max | Frame mean |
|---|---:|---:|---:|
| Authored, persistent HUD | **620.0** | **620** | 6.20 ms |
| Merged, persistent HUD | **350.0** | **350** | 5.83 ms |
| **Saved** | **270.0 (43.5%)** | | |

Peak process working set: **728.5 MiB** (763,867,136 bytes). Video memory:
161.5 MiB. The `PERFORMANCE.MEMORY_STATIC_MAX` monitor reads 0 in the release
build, so the process peak working set is the memory evidence; it is recorded in
`cove_packaged.json` as `process_peak_working_set_bytes`.

Artifacts:

- `godot/build/windows/StarlightHollow.exe`
- `godot/build/windows/BUILD.txt`
- `godot/build/qa/w13-packaged-final/cove_packaged.json`
- `godot/build/qa/w13-packaged-final/packaged-cove-authored.png`
- `godot/build/qa/w13-packaged-final/packaged-cove-merged.png`
- `build/qa/w13-packaged-final-run.log`
- `build/qa/w13-final-export4.log`
- `build/qa/w13-final-smoke2.log`
- `godot/build/qa/w13-final-gate2/` (suite, island, headless campaign and native campaign)

The authored/merged stills were opened and inspected. The lighthouse, all
stalls/signs (4/5/6), posts, foliage, shoreline, water, clouds, HUD task card
and control legend are present in both; the transient caption/prompt are hidden
in both, matching the native still staging. The gated pixel comparison found
**390 of 1,939,200 pixels (0.0201%)** differing by more than 12/765 and **334**
by more than 30/765, maximum 291; the thresholded bounding box is
`x 0–1524, y 602–704` in the bottom grass/shore band, not on a prop, sign,
silhouette, HUD element or material. The wrapper fails above 0.5% differing
pixels, a localized difference above 500/765, or a thresholded bbox outside the
bottom 55–80% band. This is a
packaged, persistent-HUD-visible result; it does not replace the hidden-HUD editor sample
(690.0 → 408.0) as the same-condition historical comparison, because the
persistent-HUD-visible package has its own scene baseline.

## Verification

| Check | Result | Artifact |
|---|---|---|
| Windows export | **PASS — 212,008,448-byte EXE, staging/wait fix** | `godot/build/windows/`, `build/qa/w13-final-export4.log` |
| Packaged benchmark smoke | **PASS — 959 frames, 119.8 fps mean, version matched** | `build/qa/w13-final-smoke2.log` |
| Packaged persistent-HUD Cove comparison | **PASS — 620 → 350, saved 270 (43.5%), 1920×1010, persistent HUD visible** | `godot/build/qa/w13-packaged-final/` |
| Peak memory | **728.5 MiB process peak working set** | `cove_packaged.json` |
| Full headless suite | **PASS — 32 scripts, 0 failures** | `godot/build/qa/w13-final-gate2/`, `build/qa/w13-final-gate2.log` |
| Island hours | **PASS — 232 checks, 0 failures** | `godot/build/qa/w13-final-gate2/island_hours.log` |
| Headless quest campaign | **PASS — 207 checks, 0 failures** | `godot/build/qa/w13-final-gate2/quest_campaign.log` |
| Native `qa_complete_campaign` | **PASS — 108 checks, 0 failures, 413 s**, 505 turn / 51 pitch, 0 look / 2 move fallbacks, exit 0 | `godot/build/qa/w13-final-gate2/campaign/qa_complete_campaign.log` |

## What remains

- W-13 is still **partial**: this proves a packaged persistent-HUD-visible Cove sample and
  records its memory, but there is no agreed memory ceiling and no next-busiest
  scene (Lantern Hollow/Falls) sample yet.
- The hidden-HUD editor sample remains the historical same-condition
  comparison; the packaged persistent-HUD-visible sample is a separate condition.
- Human visual review, controller/touch, child play and real hardware playtest
  remain open evidence gaps.
- No new alpha tag was created.

## Commits

- `f87b0a1` — final batcher guards and fixture.
- `60fb5da` — export staging/wait, version sync, packaged Cove harness and the
  first record.
- `5e86424` — VSync-off sample, HUD-stable stills, 450/saving/still gates and
  recorded bbox.
- `ab82f68` — import-failure check, max-diff/bottom-band gate, dead-state
  cleanup; final records follow.
