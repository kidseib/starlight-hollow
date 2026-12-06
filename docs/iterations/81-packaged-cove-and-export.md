# Iteration 81 — the packaged build runs, and the HUD-visible Cove win is measured

**Date:** 6 December 2026
**Branch:** `godot-development`
**Code:** `f87b0a1` plus this packaging commit (no new tag)
**Start:** 20:56:56 local (session resumed from `e8b3399`)

## What shipped

### The export race, and its fix

The old `build.ps1` exported directly to `StarlightHollow.exe`, then checked for
that path immediately. Reproduced on this machine: the script reported
`Export reported success but ...StarlightHollow.exe is missing`, left
`StarlightHollow.tmp` at 109 MB and no target. Five seconds later the final
212 MB executable existed. Godot's Windows export returns before its deferred
rename lands; the immediate `Test-Path` was racing the exporter, not detecting a
missing template or a bad preset.

The fix exports to a unique staging name
(`StarlightHollow.export-<pid>.exe`), waits for a file larger than 1 MB whose
size is stable for two consecutive polls (up to 120 s), then atomically moves it
to `StarlightHollow.exe`. A failed export leaves the previous build untouched.
The script also writes `BUILD.txt` from the actual staged size.

`project.godot` said `godot-alpha.11.1` while `VERSION` was
`godot-alpha.11.3`; that made `smoke.ps1` reject an otherwise valid package. It
is now `godot-alpha.11.3`, matching the version the packaged benchmark reports.

### Packaged measurement path

`QaBenchmark` gained `--qa-cove-batch`. It starts the real meadow scene, enters
play, travels to Pebblecount Cove, applies low tide, stages the same
`landmark + (-5.0, 0, 5.4)` camera aimed at `landmark + (0, 3.5, 0)` used by
`qa_cove_lighthouse_capture`, freezes moving actors/particles, and samples
authored and merged batching in the same packaged world. It writes
`cove_packaged.json` and two viewport stills with the HUD left visible.

`cove_packaged.ps1` launches the exported EXE with a throwaway `--data-root`,
records the process peak working set while it runs, and pixel-compares the two
stills. `smoke.ps1` continues to verify the ordinary packaged benchmark and
version.

## Packaged evidence — 1920×1010, HUD visible

Build: `godot/build/windows/StarlightHollow.exe`, **212,008,032 bytes**,
`BUILD.txt` says `godot-alpha.11.3`; the same EXE passed the ordinary packaged
smoke benchmark at **960 frames / 119.8 fps mean / 657 draw calls mean**.

| State | Draw calls (mean) | Draw max | Frame mean |
|---|---:|---:|---:|
| Authored, HUD visible | **624.0** | **624** | 8.35 ms |
| Merged, HUD visible | **354.0** | **354** | 8.34 ms |
| **Saved** | **270.0 (43.3%)** | | |

Peak process working set: **932.3 MiB** (977,588,224 bytes). Video memory:
157.4 MiB. The `PERFORMANCE.MEMORY_STATIC_MAX` monitor reads 0 in the release
build, so the process peak working set is the memory evidence; it is recorded in
`cove_packaged.json` as `process_peak_working_set_bytes`.

Artifacts:

- `godot/build/windows/StarlightHollow.exe`
- `godot/build/windows/BUILD.txt`
- `godot/build/qa/w13-packaged-final/cove_packaged.json`
- `godot/build/qa/w13-packaged-final/packaged-cove-authored.png`
- `godot/build/qa/w13-packaged-final/packaged-cove-merged.png`
- `build/qa/w13-packaged-final-run.log`
- `build/qa/w13-final-export.log`
- `build/qa/w13-final-smoke.log`
- `godot/build/qa/w13-packaged-suite2/` (suite, island and campaign logs)

The authored/merged stills were opened and inspected. The lighthouse, all
stalls/signs (4/5/6), posts, foliage, shoreline, water, clouds, HUD card,
caption and control legend are present in both. The pixel comparison found
**1,930 of 1,939,200 pixels (0.10%)** differing by more than 12/765 and **1,484**
by more than 30/765, maximum 291; every differing pixel is in the bottom
grass/shore band (`y 603–775`), not on a prop, sign, silhouette, HUD element or
material. This is a packaged, HUD-visible result; it does not replace the
hidden-HUD editor sample (690.0 → 408.0) as the same-condition historical
comparison, because the HUD-visible package has its own scene baseline.

## Verification

| Check | Result | Artifact |
|---|---|---|
| Windows export | **PASS — 212,008,032-byte EXE, staging/wait fix** | `godot/build/windows/`, `build/qa/w13-final-export.log` |
| Packaged benchmark smoke | **PASS — 960 frames, 119.8 fps mean, version matched** | `build/qa/w13-final-smoke.log` |
| Packaged HUD-visible Cove comparison | **PASS — 624 → 354, saved 270 (43.3%), 1920×1010, HUD visible** | `godot/build/qa/w13-packaged-final/` |
| Peak memory | **932.3 MiB process peak working set** | `cove_packaged.json` |
| Full headless suite | **PASS — 32 scripts, 0 failures** | `godot/build/qa/w13-packaged-suite2/`, `build/qa/w13-packaged-suite2-console.log` |
| Island hours | **PASS — 232 checks, 0 failures** | `godot/build/qa/w13-packaged-suite2/island_hours.log` |
| Real-route campaign | **PASS — 207 checks, 0 failures** | `godot/build/qa/w13-packaged-suite2/quest_campaign.log` |

## What remains

- W-13 is still **partial**: this proves a packaged HUD-visible Cove sample and
  records its memory, but there is no agreed memory ceiling and no next-busiest
  scene (Lantern Hollow/Falls) sample yet.
- The hidden-HUD editor sample remains the historical same-condition
  comparison; the packaged HUD-visible sample is a separate condition.
- Human visual review, controller/touch, child play and real hardware playtest
  remain open evidence gaps.
- No new alpha tag was created.

## Commits

- `f87b0a1` — final batcher guards and fixture.
- This packaging commit — export staging/wait, version sync, packaged Cove
  harness and this record.
