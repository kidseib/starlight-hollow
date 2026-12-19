# 447 — Independent confirming audit of piece 445: Cove and Hollow look cuts, observatory move, draws and clean-tree suite

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `d2cbd1b` (446 docs on top of 445 code `7853b27` and 445 docs `fe4c463`), version `godot-alpha.11.75`.
Audit scope: read-only review of piece 445. No game code, probe, asset, threshold or configuration was changed; only docs changed (this file, §11 appended to `docs/qa/445-look-cuts-3.md`, `HANDOFF.md`, `MISSION_STATE.md`).

**Verdict: PASS WITH CORRECTIONS.** The confirming full clean-tree suite on `7853b27` passed; the cuts, moves, booth restyle, observatory collision and interaction, voiced/save invariants, old-tree probe failure and after-side draws re-measure are verified. No functional defect was found. The 445 record and the 445 headlines in `HANDOFF.md`/`MISSION_STATE.md` contain several wrong or unsupported numbers/wording and the deletion record is incomplete; these are listed in section 8 and appended as §11 of the 445 record.

**Working-tree note.** Another chat was editing piece 448 in the main tree during this audit (`godot/assets/models/player.glb`, `godot/ASSET_CREDITS.md`, `docs/licence-audit.md`, `godot/tools/qa/run_suite.sh`, new atlases/scripts); those edits were left untouched. The confirming suite and all probes ran in a separate git worktree at `7853b27` (`godot/build/qa/447-work/clean`, own import cache); the old-tree probe ran in a second scratch worktree at `e3936e8` (`godot/build/qa/447-work/old`). `git diff 7853b27..d2cbd1b -- godot/` is empty, so `7853b27` has the same `godot/` content as the 446 docs HEAD for audit purposes. Logs are in gitignored `godot/build/qa/447/` and `godot/build/qa/447-work/`. Both scratch worktrees were removed after the audit.

## 1. Scope checked

- 445 code commits: `1bb8916` (deleted `grove-storybook.glb` + `.import`, `pack_allowlist.txt`, `content.json`, `island_runtime.gd`, `landmark_art.gd`, `lesson_station.gd`, `wishing_lights.gd`, `scenery.gd`, `storybook_scenery.gd`, `run_suite.sh`, new `qa_445_look_cuts_3.gd` + `.uid`) and `7853b27` (`content.json` Hollow `spawn_yaw` 0.42 → 0.0). Docs commit `fe4c463`; 446 docs commit `d2cbd1b`.
- `godot/VERSION` stays `godot-alpha.11.75`; no guard, preset, `qa.ps1`, workflow or build/export path changed in 445.
- `qa_445_look_cuts_3.gd` extends `qa_base`, uses its guard, has 28 checks (27 explicit pass-path checks plus 2 early guard branches), calls `_complete()` at the true end of `_scenario()`, and is added by `run_suite.sh` at line 99 directly before `guard_fixture` at line 100. Suite entry count is 86 (was 85).
- No existing probe or threshold was modified in 445.

## 2. Claims verified against the code and logs

All counts below were read from the `7853b27` blobs and the audit's clean-worktree runs; "before" values are from the 445 archived logs on `e3936e8` or the diff, not from a new before run except the old-tree probe in section 3.

- **Cove:** rock shelves 22 → 12, sea rocks 29 → 12 (far rock loop gone), rim rocks 51 → 24; strand driftwood/weed/shells 11/11/11 → 6/5/5 (33 → 16). Rowboat unchanged at `(7.50, 0.88, 21.00)`. Net poles 4 → 3 at `(9.30, 19.90)`, `(10.00, 21.30)`, `(8.90, 23.00)`, boat gaps 2.11 / 2.52 / 2.44 m. All 8 lesson booths kept, 5 harbour looks over 8 booths (looks 0–4: net mender, shell stall, lantern keeper, mast and sail, tide chart), 5 frame wood colours (`#6f5a3e`, `#3f7d84`, `#8a5b3c`, `#3f4f7a`, `#6d5a8a`), 8/8 trimmed with 4–6 trim meshes (5/5/6/4/5/5/5/6). `content.json` changes only the two Hollow fields (landmark `at`, `spawn_yaw`); no station id, lesson id, save key or voiced line changed. The `lesson_station.gd` change is visual trim/wood/leaf colour only and adds no collider or hitbox.
- **Hollow:** landmark `at` `[0,0,22]` → `[10,0,23]`, 10.00 m off the arrival axis (was 0.00); model, `MoonBase`, ray target, wonder and light kept. Station groups `hollow-moon-word` `(-18,28)` at 18.0 m and `hollow-lantern-count` `(22,30)` at 22.0 m are unchanged. Hollow-only scatter thinning consumes the same RNG draws before skipping placement; trees 16, clouds 56 and ridge rings 24+20 are unchanged. Named-family counts: grass 16,000 → 3,200; flower stems/heads 1,100/1,100 → 428/428; shrubs 32 → 11; rocks 44 → 20; mushrooms 22 → 8; petals 180 → 45; blossoms 8 → 4; fireflies 30 → 12. (The aggregate "65,200 → 3,300" is wrong; see section 8 item 1.)
- **Wishing Lights court and batches:** court lanterns 6 → 4 (welcome, wish, 2 court at `(-4.7,10.9)`/`(4.7,10.9)`); path embers 9 → 5; pavers 9 → 5 in one batch; garland 14 beads/18 meshes → 8 beads/12 meshes → 2 batches; book 5 meshes → 3 batches with `ZapTarget` kept; orbit orbs 7 → 1 batch; imported island art 172 meshes → 25 draws in the capture log (33 in the probe log); `HollowMaterials` sharing collapses duplicate base materials; visible material instances 205 in the probe run (limit 300). The lantern-shell and lesson-batch wording in the record is wrong; see section 8 items 2–4.
- **Deleted asset:** `grove-storybook.glb` and its `.import` are absent at `7853b27`; the two `pack_allowlist.txt` lines are gone (2,200 → 2,198 entries); no runtime code loads the old model. The "no other code or script names it" claim is too wide and `peaks-summit-crown.glb` was not removed; see section 8 item 7.
- **Save keys/ids:** unchanged; `extra_lines.json` untouched; 445 does not change any item id or landmark kind.
- **Voiced/story lines:** no line names anything removed or thinned (section 4).
- **Draws/primitives:** archived `before.log`/`after.log` match the 445 table; the audit's after-side re-measure is in section 6.

## 3. Old-tree failure proof for `qa_445_look_cuts_3`

Copied the committed `qa_445_look_cuts_3.gd` and `.uid` into a scratch `e3936e8` tree with a copy of the clean import cache (`godot/build/qa/447-work/old`):

- Command: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --audio-driver Dummy --path godot/build/qa/447-work/old/godot --script res://tools/qa/qa_445_look_cuts_3.gd`
- Log: `godot/build/qa/447-work/probe-before-rerun.log`
- **Exit 1, 28 checks, 20 failures, 13 s.** Old values printed: `shelves=22 sea_rocks=29 strand=11+11+11 nets=4`, `nets_far_from_boat=9999.00` (the old tree has no `placements` metadata), landmark `(0, -1.59, 22)` axis 0, scatter families absent (`-1`), path embers 9, lanterns 6, garland 18, shells 0, materials 497 / keys 178, stations 18.0 / 22.0.
- The committed probe on the clean `7853b27` worktree: **exit 0, 28 checks, 0 failures, 12 s** (`447-work/probe-after.log`).

The old-tree run reproduces the record's 28 checks / 20 failures / exit 1. The record's archived `probe-before.log` value `22.30 m` for the net poles was from an earlier probe revision reading headless MultiMesh transforms; the committed probe prints `9999.00` because the old tree has no placements metadata (section 8 item 9).

## 4. Voiced/story lines and save ids

Grep of the live line text in `godot/world/adventure/content.json`, `extra_lines.json` and scripts at `7853b27`:

- No Cove line names driftwood, weed, shells, rim rock, sea rock, rock shelves, strand, net poles, the rowboat or a lesson booth. The Cove "round rock"/"flat rock" lines belong to the `cove-pebbles` puzzle props, which are untouched.
- No Hollow line names the removed/pared garland beads, court pavers, path embers, extra court lanterns, scatter grass/flowers/shrubs/rocks/mushrooms/petals/blossoms/fireflies, or the observatory's old position. The observatory wonder line and all named lamps, bells, book and constellation lines stay true; the observatory moved as a whole with its target, wonder and light.
- Matches for "remember" were incidental; firefly lesson lines belong to Words puzzles; "Blossom" lines are the Star shard collectible; Hollow still has flowers/petals/blossoms (thinned, not removed).
- `qa_443_words_landmarks` on the clean worktree: **exit 0, 49 checks / 0 failures, 8 s** (`447-work/words.log`); `QA443 words lines=178 runtime_lamp=yes landmarks named=20 gate_lines=0`. It covers Words only, so Cove/Hollow text was checked by grep/read above.
- Save keys/ids: the `content.json` diff changes only the two Hollow fields; no save key, station id or item id changed.

## 5. Booths, observatory reachability, collision and both views

Audit scratch probe `godot/build/qa/447-work/tools/qa_447_probe.gd` (not a tracked probe) ran headless on the clean `7853b27` worktree: **23 checks, 0 failures, 28 s, exit 0** (`447-work/physics.log`).

- **Cove booths (8/8):** one own base collider each, radius 2.35 m; base top 0.815–1.576; terrain under each base 0.475–1.274, range ≤ 0.081 m; bottom-to-terrain gap 0.040 m (0.083 m at the two stepped booths); 24/24 vertical collision-layer rays hit the flat base top with spread 0.000 m; 0 outside hits; 4–6 visual trims each, 0 trim colliders; every front stand is on solid ground; the sign interaction fires in both views 8/8 (narrated and aim ray hit).
- **Hollow arrival and route:** spawn `(0,-1.64,31.00)`, yaw 0.000, faces the landmark at 51.34° (bar < 65°); solid walkable ground at spawn; walk from the spawn to `(6,26)` moves 12.81 → 4.55 m from the landmark, grounded gap 0.021 m, clear path; base walk stops at 2.90 m from the landmark (base radius 2.565 + 0.335 capsule clearance), grounded gap 0.020 m, then backs out to 6.96 m. No gap, no step trap, no invisible wall.
- **Observatory:** landmark origin `(10.00,-1.592575,23.00)`, terrain −1.5926, origin gap 0.0000 m; one own `MoonBase` cylinder, radius 2.565 m, height 0.675 m, bottom gap 0.0000 m, top 0.675 m above terrain; 24/24 vertical collision-layer rays hit its flat top (spread 0.0000 m); 0 ray hits and 0 overlaps outside the rim at 3.4 m; terrain ring around it ranges only 0.229 m. Model, `MoonBase`, target and light present. Target world `(10,1.6474,24.08)`, local 4.6 m box scaled 1.35 (6.21 m world). Light exists, visible in tree, energy 0.85, range 7.50, at `(10,2,24)`, in frustum in both views.
- **Both views from the approach stand** at 6.5 m from the landmark (outside the unchanged 6.21 m target cube): on screen 2/2, camera-to-target ray hits 2/2, the walker's own aim ray hits 2/2; pressing E sets `wonder_cooldown` to 7.70 in both first and third person 2/2; light visible and in frustum 2/2. Note: at 4.4 m from the landmark, the third-person aim ray origin (head + 0.45 m) starts inside the 6.21 m cube, so `RayCast3D` does not hit from inside and E does not fire; the target size/offset are unchanged from the older observatory and this near-volume dead zone is pre-existing (the same class 446 noted for Grove), not a 445 regression. First person hits at 4.4 m.
- Headless caveat: reads use collision layer 1 for ground/base rays and the target's own layer for interaction rays; no headless MultiMesh transform is used.

## 6. Draws and primitives — audit rerun

Audit rerun on clean `7853b27` with the copied 445 views script (`447-work/tools/qa_445_views.gd`), windowed D3D12 12_0 on the AMD Radeon display, 1280x720, third person, HUD hidden, 12 warm frames, same six stands: **7 checks, 0 failures, 49 s, exit 0**, log `447-work/views-after.log`, stills in `447-work/after/` (not viewed).

| Stand | Before (445 archived log) | After (445 archived log) | Audit after rerun | Rerun vs 445 after |
| --- | --- | --- | --- | --- |
| Cove arrival | 403 / 811,708 | 406 / 812,260 | **406 / 812,260** | 0 / 0 |
| Cove mid | 114 / 696,724 | 112 / 692,764 | **114 / 694,420** | +2 / +1,656 |
| Cove east | 255 / 774,654 | 259 / 775,422 | **259 / 775,422** | 0 / 0 |
| Cove harbour | 328 / 799,960 | 332 / 800,728 | **330 / 800,704** | −2 / −24 |
| Hollow arrival | 677 / 783,047 | 481 / 334,474 | **481 / 334,474** | 0 / 0 |
| Hollow mid | 213 / 743,817 | 152 / 266,583 | **151 / 266,103** | −1 / −480 |

The six after-side values reproduce the 445 table within 0–2 draws and ≤ 1,656 primitives; five of six are exact or the same as 445's own earlier after run (114/694,348; 151/266,103). Cove mid is +2 draws over the table's final run and Cove harbour −2; both are inside the 0–2 draw run spread 445 itself recorded. No draw claim is broken. The "before" numbers are 445's archived `before.log` values from clean `e3936e8`; this audit did not re-capture the before side. The 445 table's aim column is wrong (section 8 item 5); the actual script aims at ground-relative offsets, and all six after camera positions match the archived after log. The archived before log has Hollow arrival camera `(1,1,35)` against after `(1,2,35)` because the script's `_ground_at(0,22)` hit the old `MoonBase` top before the move and terrain after it; the other five cameras are identical before and after.

## 7. Confirming full clean-tree suite on `7853b27`

The first job, run in the dedicated clean worktree at `7853b27` with a fresh output directory `godot/build/qa/447`:

`suite run 2026-12-19 11:43:58 UTC`
`commit=7853b27d57e8eaada25181d31f7d9418855efae4`
`tree=clean`
`entries=86`
`pass-lines=3733`
`fail-lines=0`
`exit=0`
`verdict=SUITE PASSED`

Evidence: `godot/build/qa/447/suite-summary.txt`; 86 `.log` files plus the summary; console copy `447-work/suite-console.log` has 86 `ok` lines and 0 `FAIL` lines. `arrival_view.log`: `PASS: hollow arrives facing its landmark (51°)`, 0 failures (the 445 failure on `1bb8916`). `look_cuts_3.log`: `QA qa_445_look_cuts_3: 28 check(s), 0 failure(s), 11 s`. `guard_fixture.log`: the expected loud crash, exit 1, 2 failures. The pass-line count is one more than 445's 3,732 because the fixed `arrival_view_smoke` check now passes. This closes 445's unre-run suite; the worktree was clean at the end of the suite.

## 8. Corrections to the 445 record

Applied as §11 of `docs/qa/445-look-cuts-3.md`; the 445 record already ends at §10.

1. **Aggregate scatter headline unsupported (§3, HANDOFF, MISSION_STATE).** "65,200 → 3,300" appears in no log, code path or probe output. The nine named-family numbers 445 itself lists sum to **18,538 → 4,164** instances when flower stems/heads and mushroom stems/caps are counted separately (16,000+1,100+1,100+32+44+22+180+8+30 = 18,538; 3,200+428+428+11+20+8+45+4+12 = 4,164), or **18,516 → 4,156** when each paired stem/head or mushroom pair is counted once (the probe prints `mushrooms=8` once). The per-family counts in the record's table are correct; the aggregate headline is not.
2. **Wishing lantern shell batching wording (§3, HANDOFF, MISSION_STATE).** The record says "13 shell meshes per lantern + Paper → 3 batch draws per lantern + Paper". The capture log shows `StaticGeometryBatch: wishing_lantern 12 meshes -> 2 draw(s)` four times: 12 of the 13 shells merge into **2 batch draws** per lantern, one shell stays unbatched, and Paper stays separate. The probe's `max_visible=3` is the maximum number of visible shell meshes (2 batch outputs + 1 unbatched shell), not three batch draws.
3. **Hollow shared-material count provenance (§3).** "`HollowMaterials shared=236` keys collected in the probe run" is wrong: the probe log prints `HollowMaterials shared=227`; `shared=236` is the capture `after.log` line. The probe-run visible instance count 205 and limit 300 are correct.
4. **Lesson batch list count (§3).** "the lesson stations keep their existing 263 batches (8 lists, 6–12 draws each in the probe log)" conflates Cove and Hollow. The Hollow probe log has **7** `STATIC263` lesson lists (10, 12, 6, 12, 8, 11, 8 draws); the 8 lists belong to the Cove booths (6–7 draws each).
5. **Draw table aim column and Hollow arrival camera height (§4).** The recorded aim coordinates are wrong. The archived `qa_445_views.gd` aims at `(x, ground + offset, z)`: Cove arrival `(0,3,14)`, Cove mid `(0,3,14)`, Cove east `(16,2,14)`, Cove harbour `(11,1,21)`, Hollow arrival `(0,3,22)`, Hollow mid `(0,2.5,22)` — not `(0,17)`, `(0,17)`, `(16,16)`, `(11,22)`, `(0,25)`, `(0,24.5)`. Also the archived before log has Hollow arrival camera `(1,1,35)` and the after log `(1,2,35)` because `_ground_at(0,22)` hit the old `MoonBase` top before the move and terrain after; the other five cameras are identical. The draw/primitives numbers are unaffected.
6. **Hollow observatory ground height (§10).** "`ground` −0.92 at `(10, 23)`" is wrong: −0.9176 is the `MoonBase` **top** after placement. Terrain at `(10,23)` is −1.5926; the landmark origin y −1.592575 sits on the terrain with gap 0.0000 m, and the base top is 0.675 m above terrain.
7. **Deleted model references and crown leftover (§1 deleted-asset list, §10).** The claim "No other code or script loads, packs or names the old model" is too wide: `godot/tools/build_grove_storybook.py:18` still writes `godot/assets/models/grove-storybook.glb`, and `godot/ASSET_CREDITS.md:196` still credits it (the record acknowledges the credits as history but not the build script). Also 445 did not remove `peaks-summit-crown.glb`: it is still on disk at 112,832 B and in `pack_allowlist.txt` at lines 586 and 1937 at `7853b27` (446 flagged it as the same cleanup class); the record does not mention it. Neither is loaded by the runtime.
8. **Probe source text inaccuracies (§5).** The probe header describes the strand cut as "33 -> 15 (5+5+5)" but the actual counts are 6/5/5 = 16; and a failure message hard-codes "was 7.06 m" while the true old farthest net-pole gap was 7.39 m. Neither changes a threshold or the 28-check count (the checks range 12–18 and ≤ 3.5 m), but the record repeats the header wording.
9. **Old-tree probe log provenance (§5).** The archived `445-work/probe-before.log` (kept by 445) prints `nets_far_from_boat=22.30`, which comes from an earlier probe revision reading MultiMesh transforms in headless (no instance buffer). The committed probe on scratch `e3936e8` prints `nets_far_from_boat=9999.00` (the old tree has no `placements` metadata) with the same 28 checks / 20 failures / exit 1 (section 3). The record calls the archived log "first probe revision", so the check/failure count provenance is disclosed; the specific 22.30 value was not reproduced.
10. **Typo (§8).** The viewed preview list has `covemid`; the stand name is `cove-mid`.

## 9. Open items and judgment

- **`peaks-summit-crown.glb` leftover — not a 445 defect, but still open.** It remains on disk and in `pack_allowlist.txt`; same cleanup class as the Grove storybook model 445 deleted. A follow-up cleanup item.
- **`build_grove_storybook.py` still writes the deleted model — cleanup follow-up.** The runtime and pack allowlist no longer use `grove-storybook.glb`, but re-running the old build script would recreate it. Record corrected; owner may retire or label the script.
- **Observatory target near-volume dead zone — pre-existing, observation only.** The 6.21 m world target cube is unchanged from the older observatory; at the 4.4 m close stand the third-person aim ray begins inside it and misses, while first person hits and both views work from the 6.5 m approach stand. Not a 445 regression.
- **Cove mid/harbour draw rerun differences — not a defect.** +2/−2 draws and ≤ 1,656 primitives sit inside the 0–2 draw run spread 445 recorded; the before side was not re-captured.
- **445's missing suite — closed by this audit.** The clean-tree suite on `7853b27` passed 86/86 entries, 3,733 pass lines, 0 fail, exit 0.
- **Record corrections — docs only.** No game code, probe, asset or threshold needs changing for any correction in section 8.

## 10. What was proved, what was not

**Proved:** the first job — clean-tree suite on `7853b27` passed (86 entries, 3,733 pass lines, 0 fail, exit 0, `tree=clean`, 2026-12-19 11:43:58 UTC); the Cove cuts, 3 net poles and boat gaps, 8 restyled booths with 5 looks/5 woods/4–6 trims and no collision/station/save/voiced change; the Hollow observatory at `(10,23)` 10.00 m off axis with model/MoonBase/target/wonder/light, grounded and reachable, flat solid base, no gap/step trap/invisible wall, both-view aim and E wonder from the approach stand, spawn facing 51.34° and clear route; station groups unchanged at 18.0/22.0 m; named scatter counts and unchanged trees/clouds/ridges; no voiced/story line naming removed things and no save id/key change (`qa_443_words_landmarks` 49/0 plus text grep); committed `qa_445_look_cuts_3` on old scratch `e3936e8` exit 1 / 28 checks / 20 failures / 13 s, and on clean `7853b27` exit 0 / 28 / 0 / 12 s; probe guard, `_complete()` last, `run_suite.sh` line 99 before `guard_fixture`, 86 entries; after-side draws/primitives re-measured (section 6); booths' flat floor patches and every booth interaction (8/8, both views).

**Not proved:** visual look/feel and a child's judgment of clutter (audit stills in `447-work/after/` were not viewed; 445's previews were 445's evidence); frame time/FPS (draws and primitives only); other resolutions, hours or first-person stills; the 445 before-side draws were taken from the archived `before.log` plus diff, not re-captured; jump-on/jump-off the observatory base was not simulated (walk-in stops at the rim and back-out passes; the base is one 0.675 m cylinder with no other collider); no manual playthrough of the whole Hollow/Cove route; `check_pack.ps1`/export/seal/zip and workflow dispatch were not run (no export claimed by 445); the archived `445-work/probe-before.log` 22.30 m value was not reproduced by the committed probe (section 8 item 9); cleanup of `peaks-summit-crown.glb` and `build_grove_storybook.py` is left open.
