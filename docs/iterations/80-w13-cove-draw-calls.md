# Iteration 80 — W-13 first slice: the Cove draws less without losing a prop

**Date:** 5 December 2026
**Code:** `d8cfd7e` + audit fixes `f8b13a1`, `73aee29` and `f87b0a1` (records follow; no
new tag)
**Start:** 19:15:30 local (first comparison artifact)
**Wall clock through the code commit:** 50 min 25 s. **Through the final native capture and record close:** 100 min 22 s (19:15:30–20:55:52 local).

## What shipped

The Cove's authored puzzle art, lesson bases, friends, Admiral Pinch's bucket
parts and curio props are now collapsed into one merged mesh per **exact shared
material**. The authored nodes are hidden, never freed. Each merged mesh is
parented inside the same toggle group, so the stage's closed/open and step
toggles still belong to `IslandRuntime._stage_state()`.

The material key is the complete stored `Material` state, not a bake and not an
instance id. Imported props that carry duplicate Material resources still share
one draw when every stored property matches; rim lighting, albedo, transparency,
cast shadows, GI mode and layers remain authored. Deliberately left alone:

- non-uniformly scaled props, because a point transform would skew their normals;
- transparent materials, so authored sorting is unchanged;
- animated descendants, lesson beacons/markers/step pads, skinned meshes,
  overlays and visibility-range props;
- shader materials and any mesh with a visible child node.

`StaticGeometryBatch.set_tree_enabled()` toggles every batch and restores every
source in the same world. The native capture uses that to photograph and sample
the authored tree against the batched tree at the same camera, without a rebuild.

## Measured win — 1920×1010, VSync off, actual Radeon

Both samples come from one native `qa_cove_lighthouse_capture` run, same world,
same camera (`landmark + (-5.0, 0, 5.4)`, aimed at `landmark + (0, 3.5, 0)`),
HUD hidden in both photographs and samples, matching the historical 688.0
baseline condition.

| State | Draw calls (mean) | Draw max | Frame mean | Frame p95 |
|---|---:|---:|---:|---:|
| Authored tree, all batches off | **690.0** | —* | 5.38 ms | — |
| Batched tree | **408.0** | **408** | 5.48 ms | 6.92 ms |
| **Saved** | **282.0 (40.9%)** | | | |

The historical 11.3 baseline was **688.0**; this run's authored control is
**690.0**, a 2-call scene-state difference. Against the historical number the
saving is **280.0 calls (40.7%)**. The 450 target is met with **42 calls of
headroom**; the exact remaining gap is **0** for this scene sample.

`PERF_cove-lighthouse-lowtide` recorded **408.0 mean / 408 max calls, 5.60 ms
mean / 6.92 ms p95**, against a hidden-lighthouse baseline of **401.0** (delta
**7.0**). The batch comparison is the load-bearing evidence; the hidden-landmark
delta is only the landmark's own share. This is a draw-call win, not a claim of
a frame-time speedup: mean frame time moved 5.38 → 5.48 ms in this run.

*`PERF_BATCH` reports the authored mean only; no separate authored max was sampled.

The scene-stage merge reported **4 groups, 449 source meshes → 39 draws**.
Lesson bases, friends, beachcomber parts and curios were merged separately.
The exact HUD-visible count was not captured after the final transparency guard;
the 408 figure excludes HUD in both states, exactly like the 688.0 baseline.

## Visible-equivalence evidence

Artifacts (native engine captures, not software-rendered):

- `godot/build/qa/w13-capture9/cove-batch-authored.png`
- `godot/build/qa/w13-capture9/cove-batch-merged.png`
- `godot/build/qa/w13-capture9/authored-stall.png`
- `godot/build/qa/w13-capture9/merged-stall.png`
- `godot/build/qa/w13-capture9/cove-lighthouse-lowtide.png`
- `godot/build/qa/w13-capture9/cove-lighthouse-night.png`
- `build/qa/w13-capture9.log`
- `godot/build/qa/w13-capture9/cove-tide-mail*.png`

Both full stills and the right-stall crop were opened and inspected. The
lighthouse, all four left stalls, signs 1–6 (including arithmetic 4 / 5 / 6),
posts, foliage, shoreline, water, clouds, wishing lights, palette and silhouettes
are the same. A pixel comparison over the 1,939,200-pixel frame found **318
pixels (0.016%)** differing by more than 12/765 and **266** by more than 30/765;
the differences are confined to the bottom grass/shore band (`y 602–722`), not
to any prop, sign, silhouette or material. Moving actors and particles were
frozen or removed from both stills so the comparison is not a frame-timing test.

Temporary diagnostic probes occasionally caught alternating leaf-shading frames
while **all batching was disabled** as well; this is a pre-existing
capture/frame-readback artifact, not a batching difference, and it does not
appear in the final inspected pair. It is recorded as an open evidence gap, not
as a fixed defect.

## Verification on the final code

| Check | Result | Artifact |
|---|---|---|
| Full headless suite | **PASS — 32 scripts, 0 failures** | `godot/build/qa/w13-final2-suite/`, `build/qa/w13-final2-suite-console.log` |
| Island hours | **PASS — 232 checks, 0 failures** | `godot/build/qa/w13-final2-suite/island_hours.log` |
| Full campaign through the real route (`quest_campaign`) | **PASS — 207 checks, 0 failures** | `godot/build/qa/w13-final2-suite/quest_campaign.log` |
| Native Cove capture + real route | **PASS — 36 checks, 0 failures, 62 s** | `godot/build/qa/w13-capture9/` |
| Native 1920×1010 VSync-off samples | **690.0 → 408.0 calls** | `build/qa/w13-capture9.log` |
| Windows export | **NOT VERIFIED** — the export left a 195 MB `StarlightHollow.tmp` and the build script refused a missing `.exe`; no green claim | `build/qa/w13-export.log` |

The capture walked the Cove arrival path to the lighthouse, zapped the real
target, collected the Tide Mail on the continuous path, checked the exact
voice/caption, opened the Codex, rebuilt the island, reloaded and confirmed no
respawn or double pay. It only staged the close beauty camera after that route.
The capture used `--audio-driver Dummy` after a native audio-device stall on
this machine. An independent default-audio run on the pre-fix code passed
**36/0 in 70 s** with the same saving, so Dummy is an evidence-session choice,
not a product requirement and not a gameplay limitation.

`island_hours` grew from 212 to **232** checks. New assertions cover:

- the stage batch count and all 449 batched source meshes, plus all 573
  authored stage meshes still present after subtracting the batch draws;
- every merged stage surface uses one of its actual source materials;
- merged surfaces preserve cast shadows;
- source nodes stay valid and are never freed;
- opening and closing a merged mechanism still swaps closed/open visibility;
- turning batching off restores every island source and hides every batch;
  turning it on restores every batch and hides every source;
- a focused fixture proves a parent with a visible child, a shader prop and a
  transparent prop all stay authored;
- every lesson base and friend root has its batch;
- Admiral Pinch's bucket parts are batched;
- reduced motion and normal motion leave merged stage transforms unchanged.

## What remains

- W-13 is **partially** satisfied: the Cove scene sample is 408 calls (under
  450) but the target's packaged-EXE wording, a HUD-visible sample, memory
  bounding and other busy scenes are not yet measured/gated.
- The Windows export gate is red/open on this machine; the `build.ps1` path
  produced a temp pack and no final executable.
- Human visual review, controller/touch, child play and a real hardware
  playtest are still open evidence gaps.
- No new alpha tag was created; all thin slices remain on `godot-development`.

## Commits

- `d8cfd7e` — batch Cove static art; tests, capture and QA focus recovery.
- `f8b13a1` — all-or-nothing node merging, transparent/no-reduction skips,
  dead bake/MultiMesh removal and same-world restore assertions after the first
  independent audit.
- `73aee29` — shader/parent-child guards, exact source-material and
  source/authored-mesh conservation checks after the second independent audit.
- `20cf26f`, `93d378d`, `00c046e` — records checkpoints; `00c046e` is the final records commit.
- `f87b0a1` — BaseMaterial3D transparency guard and focused parent/shader/
  transparent fixture; exact 449/573 conservation.
- This records commit (final HEAD) — `MISSION_STATE.md`, `ROADMAP.md`,
  `CHANGELOG.md`, `docs/BACKLOG.md`, `HANDOFF.md`, this file.
