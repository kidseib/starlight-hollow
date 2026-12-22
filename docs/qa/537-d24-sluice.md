# Piece 537 — D24 fixed in source (the boiler's click box no longer covers the Falls sluice handle); hand proof and build 11.90 still open

Date: 22 December 2026. Branch `godot-development`, start HEAD `c06f9c5` (pulled, tree clean). Code commit **`5297fd2`** (D24 fix + probe `qa_537_sluice_aim` + `.uid`). Start 17:51 UTC, stop 19:36 UTC (hard stop reached before the hand proof, the full suite and the build). No build, no export, no art/scene/perf bar change, no suite list change; D18, D8/D9, water notes, answer order and wishes untouched.

**Status in one line:** the fix and its probe are committed and pushed; the probe passes 26/0 on the new box and fails 12 on the old box; the real-window hand click, paddles 1–2 by hand, the full suite and the 11.90 build were **not** done (see §7).

## 1. What covered the handle

- The orange boiler oddity's zap box was `ZapTarget.new(Vector3(2.0, 2.2, 1.6))` at boiler-local (0, 0.9, 0). The boiler stands at world (3.6, 0.22, 16.4) with `rotation.y = atan2(center.x - at.x, center.z - at.z)` (≈ -167.5°), so its world box was x 3.6 ± ~1.0, z 16.4 ± ~0.8 and **y 0.02 … 2.22**.
- The Falls sluice handle stands at world (3.7, 1.64 … 2.2, 16.9): 0.43 m from the boiler's centre and right above the boiler's dome (dome top 1.66). Its own target box is 0.88 × 1.1 × 0.85 at (3.7, 1.72, 16.82).
- So from the wheel side the old boiler box (top 2.22) stood **0.5 m taller and 0.3–0.8 m wider** than the boiler and swallowed the aim ray before it reached the handle's box. The boiler has no `whisk` meta, so a Leafwhisk swing on it does nothing while the pill and the locked reticle still show. Probe on the old box: from all five wheel-side spots the nearest hit was the boiler's box at (2.70–2.72, 1.73–1.75, 16.96–17.06), 1.75–4.21 m from the eye — and the sluice did not open.
- **Second cover found, reported and left (new bug D25):** after the counting-wheel quest is complete, the wheel quest's own `target_zap` box (`island_quest.gd` `_build_target`: 2.2 × 2.2 × 1.3 at (0, 1.15, 0) on the wheel stand at (0, 18); layer 2 stays on, `_finish` only clears it for kind `story`, and `_on_target_zapped` returns early when complete) is the **nearest** hit from directly behind the wheel: probe spots (-0.6, 19.2) hit it at 1.17 m and (-1.6, 19.8) at 2.40 m. A Leafwhisk click there picks that dead box and does nothing. Per the 537 rule ("Do not change any other click box … report it as a new bug and leave it") it is not changed here.

## 2. What changed (`godot/world/adventure/island_oddities.gd`, `_build_contraption()`)

- `ZapTarget.new(Vector3(1.16, 1.46, 1.28))` at boiler-local (0, 0.73, 0) (was `Vector3(2.0, 2.2, 1.6)` at (0, 0.9, 0)), with a 537 comment. Probe: size (1.16, 1.46, 1.28), centre (3.6, 0.95, 16.4), world y 0.22 … 1.68 — 5 cm above the drum/dome top (1.66), half extents 0.58 / 0.64 wrap the drum (r 0.53), the crossbar (±0.61), the pipes and the gauge (z +0.63). The thin chimney and the lever above the dome are no longer clickable; the boiler itself is.
- **Aim:** no code change. The explorer's `$Camera/Aim` `RayCast3D` (mask 3, reach 16 m) already returns the nearest hit and `current_target = aim.get_collider() as ZapTarget`. With the boiler box shrunk, the nearest hit on the golden handle is the sluice's own target from every wheel-side spot: hit point (3.26, 1.75–1.76, 16.93–16.97), 2.29–4.77 m from the eye.
- The boiler, the handle, the sluice and the wheel were not moved; no other click box was changed.

## 3. Probe `godot/tools/qa/qa_537_sluice_aim.gd` (+ `.uid`)

26 checks: box size within 1.25 × 1.55 × 1.35 and ≥ 0.95 × 1.3 × 1.0; box wraps the drum horizontally; box spans the boiler's ground (0.22) to the dome top; box top below the golden handle's aim height (1.77); from each of 5 wheel-side standing spots — (-0.9, 17.42) (536's exact failure spot), (-1.5, 17.2), (0.6, 17.1), (1.0, 17.35), (-0.4, 17.2) — the real aim ray at the handle picks the sluice target and the reticle locks; one real Leafwhisk `E` click from (-0.9, 17.42) opens the sluice, sets gate `falls-mill-sluice`, clears blocker layer to 0 and leaves the boiler's `pop_count` unchanged; a stowed click at the boiler's own front (2.4 m from its centre) still pops the boiler (0 → 1). Two spots behind the completed wheel are printed only (D25, §1).

| Run | Box | Result | Log |
| --- | --- | --- | --- |
| Old (`island_oddities.gd` at `5297fd2^`, stashed and restored) | 2.0 × 2.2 × 1.6 at (0, 0.9, 0) | **26 checks, 12 failures, 24 s, exit 1** — 5/5 wheel-side spots pick the boiler box; click spot picks the boiler; sluice stays shut (is_open false, gate false, blocker layer 1); box size, height and top-below-handle checks fail | `docs/qa/537/probe-old.log` |
| New (`5297fd2`) | 1.16 × 1.46 × 1.28 at (0, 0.73, 0) | **26 checks, 0 failures, 23 s, exit 0** — 5/5 wheel-side spots pick `MillSluice`; click opens the sluice (is_open true, gate true, blocker layer 0, pops 0 → 0); boiler front pops 0 → 1 | `docs/qa/537/probe-new.log` |

Run: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --path godot --audio-driver Dummy --resolution 1200x690 --rendering-driver d3d12 --qa-no-focus-pause --data-root=<scratch> --script res://tools/qa/qa_537_sluice_aim.gd -- <outdir>` (real 1200x690 d3d12 window, fixture Falls with the wheel complete and the gate shut).

## 4. Stills

- `docs/qa/537/stills/537-probe-sluice-open.png` — the probe's viewport capture (1200x690, real window) right after the input-path Leafwhisk `E` click from the wheel-side spot (-0.9, 17.42): the crossing open.
- **No still of a hand click.** The hand run reached the wheel side in a real 1200x690 window from the working repo (Falls fixture, wheel live, no paddles; third-person to the wheel, first person `V`, Leafwhisk out with `Q` — screenshots `godot/build/qa/537/work/hand-08.png` … `hand-11.png`) but the reticle was not yet settled on the golden handle at the stop. The F10 developer console did not open in the source-run window (`status`/`inspect` unavailable; `mouselook.ps1 -Key f10` sends VK 0xF10, not VK_F10 0x79, and `SendKeys {F10}` and `--dev` did not open it either), so the walk could not be steered by coordinates.

## 5. Hand results

- **Sluice handle click from the wheel side (Leafwhisk out): not done.** See §4.
- **Paddles 1 and 2 re-picked by hand: not done.** Not reached before the stop.

## 6. Build `godot-alpha.11.90`: not built

No clone, no stamp, no pack, no seal, no zip, no Desktop swap. Nothing on the Desktop was touched: `StarlightHollow-11.89-2026-12-22` and its zip are still there. `godot/VERSION` in the main repo is untouched (`godot-alpha.11.75`). No EXE size/hash, stamp time, seal, zip hash or Desktop path exists for 11.90.

## 7. What is not proven / what is left

- **Hand click** of the sluice handle from the wheel side with the Leafwhisk in a real window, and its still in `docs/qa/537/stills/` (the committed still is the probe's capture).
- **Paddles 1 (-9, 24) and 2 (9, 23)** picked by hand and fitted on the wheel, with what each did.
- **Full suite on a clean tree** for `5297fd2` or later: not run this piece (last suite: 536, SUITE PASSED at `6cfb736`, entries=98, pass-lines=4624, fail-lines=0).
- **Build 11.90** (clone with `core.autocrlf=false`, stamp, gate, pack 2,250/2,250, `SHA256SUMS` 62/62, seal 0, Ally zip 0 backslashes / 0 size mismatches, Desktop swap, delete 11.89 folder + zip and the clone, inside-build check of the lantern stones `moon`/star/`moth` and the wheel-side sluice click).
- Not proven for D24: no pad, no touch, nothing heard by ear, no new frame rate measurement, the 7-inch screen not tested, no hand walk of 11.90.
- **D25 (new bug, left):** the completed wheel quest's own target box still sits on the aim ray from directly behind the wheel; a Leafwhisk click there silently does nothing. Needs an owner decision (e.g. clear the wheel target's layer when the quest completes).
- Suggested next piece: hand click + paddles 1–2 (finish 537's hand proof, maybe with a console key fix or a `--qa-pos` start), full suite, then build 11.90.
