# Iteration 92 — the Falls and Cove zone lift

**Date:** 7 December 2026 · **Version:** `godot-alpha.11.15` · **No new tag**

This is the 11.15 sweeping pass. It lifts the two weakest whole areas by the
owner's standard rather than adding a new island: the answer row becomes a
physical verb in Tallybrook Falls and Pebblecount Cove, and each zone gains one
authored post-star reason to come back. It reuses the existing `carry` and
`step` lesson bodies, the existing reward/page plumbing and the existing
character models. It adds no new system and does not touch the story spine or
the Star Tree finale.

## What changed

| Zone | Station | Old row | New verb | Teaching content |
|---|---|---|---|---|
| Falls | `falls-count` | 3 cards | carry | Count the pictured berries, carry the five-berry stone to the hollow |
| Falls | `falls-add` | 3 cards | carry | Carry the five-berry stone after counting two and three |
| Falls | `falls-more` | 3 cards | carry | Carry the seven-berry stone, the larger group |
| Falls | `falls-sub` | 3 cards | carry | Carry the three-berry stone left after five take away two |
| Falls | `falls-order` | 3 cards | step | Step 1, 2, 3, 4 on four numbered pads |
| Cove | `cove-count` | 3 cards | carry | Count the pictured shells, carry the five-shell stone |
| Cove | `cove-add` | 3 cards | carry | Carry the five-shell stone after two and three |
| Cove | `cove-take` | 3 cards | carry | Carry the three-apple stone after five take away two |
| Cove | `cove-match` | 3 cards | carry | Carry the five-fish stone matching the numeral |
| Cove | `cove-more` | 3 cards | carry | Carry the seven-crab stone, the larger group |

`cove-memory` is the one row kept in these zones. Its objective is remembering
a sequence the sea friends demonstrate; converting it to carry or step would
remove the demonstration and change the learning objective. That exception is
guarded by `zone_lift_smoke`, so a later pass cannot quietly convert it or
silently restore a row elsewhere.

Counts after the pass: **29 stations, 12 quiz-shaped, 17 physical**. The staged
puzzle budget is unchanged at 18 puzzles (14 `pick`/`sequence`). Every converted
station keeps its id, sign, choices, answer, prompt, hint, reward and completion
signal; only `kind` and `physical` changed (and the body the existing lesson
builder chooses from those fields).

## Return reasons and character staging

- **Falls:** `falls-test-flight` is a new authored test-flight gantry in Wick's
  yard. It appears only when `falls` was already starred when the island loaded,
  so earning the star on this visit cannot pop it into the same visit. Wick
  moves from the bench to the gantry on that return; the first zap plays the
  authored "mostly down" line and awards one Story page. A repeat zap retells
  the moment without paying twice.
- **Cove:** `cove-review-stand` is the same pattern beside the lighthouse.
  Admiral Pinch moves to the stand; the first zap plays his review and awards
  one Story page.
- The hero mill wheel and lighthouse were already authored in 11.3. The new
  props are the second authored landmark/character anchor in each zone, not a
  second replacement of the same hero landmark. They occupy reserved empty
  patches; they are additions and are not counted in W-09. The later 11.15
  W-09 slice replaces the repeated portal arch, moving the count to **6/10**.
  The moon observatory is a bonus sixth landmark kind and is not counted.

Both props are gated on the star already existing at island load. That is the
same test that the focused smoke uses: star in this load does not build the
keepsake; leaving and returning does. A separate windowed run (`zone_lift_windowed.log`)
lets the real loading veil finish, asserts both previews were built, and solves
both beats through the player surface: walk into range, aim the camera, press E.
The direct target call is no longer the only evidence.

## Authored assets

- `godot/assets/models/falls-test-flight.glb` — 24 meshes / 554 triangles /
  78,680 bytes. SHA-256
  `f9e6af339f46616fc7f21e974c29e1f2ebb97075ad376c2fc0e6aa3ab32fce5c`.
- `godot/assets/models/cove-review-stand.glb` — 35 meshes / 1,346 triangles /
  170,268 bytes. SHA-256
  `751a61b3f32d2fe6e1cb56ebd5a8d7284edc22a4e93c938c7874b0a8471e7a09`.
- Source: `tools/blender/build_zone_keepsakes.py` (10,263 bytes, SHA-256
  `ca1b5ade0582b863158dbad8a3fd2ab3add4c2829993b053cebb990ece6e588b`), run
  with Blender 4.5.3 in background mode. Original project work; no third-party
  mesh, texture or reference image. Credits are in `godot/ASSET_CREDITS.md`
  and `docs/ASSET_CREDITS.md`.

## Evidence

Before/after stills are in `docs/screenshots/11.15-zone-lift/` and embedded in
the top-level README. The before pass was captured from the last committed
answer-row build (`f29f765`) in a detached worktree, not by restoring files by
hand; the after pass is the current tree with both stars and both shards applied
so the return props are shown in their real post-star state.

Focused checks:

- `warmup_targets_smoke` — **0 failure(s)**. The first guard added in this pass
  asserts that the marker/trail/nest/signpost warm targets stay in
  `_warmup_points()`.
- `zone_lift_smoke` — **0 failure(s)**. Covers the physical bodies, the kept
  memory row, the star-gated keepsake, the resident relocation, one Story page
  per zap, no second page, reload persistence, and the prop settling on the
  ground.
- `lesson_budget_smoke` — **0 failure(s)**: 29 stations (12 quiz, 17 physical),
  18 staged puzzles (14 quiz).

Full suite: `suite.log` in the evidence folder is **36 scripts, 36 `ok`, `SUITE
PASSED`, exit 0**; the parse gate is **142 scripts, 3 shaders, 0 broken**. The
stamped Windows build is `builds/2026-12-07_0737_11.15/`, **196,123,160 bytes**,
SHA-256
`f248b625259acfe0faa64c8b1ddcc2b495ae7fe35cddf1a364840093d17895d9`,
version `godot-alpha.11.15`, built 2026-12-07 07:37 UTC. The packaged 1920×1080
46-check route passed twice on this binary, both clean: **0 frames over 22.2
ms**, mean **132.0 / 131.7 fps**, p95 **11.67 / 11.67 ms**, worst **13.89 /
14.68 ms**. The earlier pre-audit binary also passed 46/46 three times, but one
of those runs contains a non-repeating **139.6 ms first-control outlier** (2
frames over budget), kept as `route-preaudit-1.*`. The final binary did not
repeat it. All reports and logs are in `docs/qa/11.15-zone-lift/`.
