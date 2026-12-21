# Piece 512 — Mossy Puff blocker (D1), guide follows Mossy (D2), pond camera note (D3), D4

Date: 21 December 2026. Branch `godot-development`. Start HEAD `3acdf5a` (511 record).
Code commit `075e07e` (D1 + D2). No export, no build stamp: Desktop build `godot-alpha.11.81`
is untouched.

## Right now, in one screen

- **Cause (D1), measured:** `_send_mossy_home` tweened the creature's local `position`
  toward the world-space `mossy_home` (4.6, y, 9.4), but `StorybookCreature._process`
  holds `position.x` at `base_x` and `position.y` at `base_y + hop_lift`, so only z moved:
  after the rescue Mossy Puff stood at **(-7.8, -0.96, 9.4)** (pond south rim, inside the
  rim leaves) instead of (4.6, -0.66, 9.4) by the Star Tree. The puff target and the aim
  layer were fine all along (layer 2, mask 3, hit when aimed at the body where he stood);
  at home by the Star Tree there was nothing to zap, and the aim ray went into the ground.
- **Fix:** `StorybookCreature.walk_to(at, seconds)` tweens `place(from.lerp(local, t))`
  (moves the anchor with the tween) and `_send_mossy_home` uses it. One place changed.
- **Guide (D2):** the opening guide now follows the live objective — after the rescue the
  marker and the edge arrow sit on Mossy at home, then move to the floating trail sunbeam
  after his zap.
- **D3 (pond camera): not fixed.** Measured, see §4. The reed camera-only shape was tried
  and reverted because it made the one collapsed spot worse (boom 0.54 m → 0.17 m, camera
  inside its own occluder).
- **D4:** left as it is (not a one-line change; unchanged timing).
- **Hand play:** fresh scratch save, by hand 0 of 3 → **1 of 3** (Mossy at home: solid
  reticle, LMB, hop, card 1 of 3, `meadow-sunbeam-mossy` saved). Steps 2 and 3 (trail jump,
  golden bud), the "lands are open" line and the Grove entry were **not reached by hand**
  (§6).
- **Full suite on `075e07e`:** `godot/build/qa/512-suite` (`suite-summary.txt`): `commit=075e07e35f20e37d0c647bdc768f3a936a7de4d8`, `tree=dirty` (only the untracked `docs/qa/512-mossy-zap.md` was being written while it ran), `entries=98`, `pass-lines=4624`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`; 98 `ok`, 0 `FAIL`; `first_sixty max_gap=4.6` (limit 5.0); `mossy_puff`, `aim_491`, `first_guide`, `bridge_cross` all ok.
- **Stills:** 9 in `build/qa/512/stills/` (`build/qa` is gitignored).

## 1. D1 — cause as measured (headless probes, no change first)

Probe: `godot/tools/qa/qa_512_mossy_aim.gd` (windowed QA run, own throwaway save base).
Logs `godot/build/qa/512-probe1..9/qa_512_mossy_aim.log`.

What the probe checks: `puff_target.collision_layer` and visible, the `Camera/Aim` ray mask
and collider, whether `current_target` is the puff body, the reticle state from
`hud.third_reticle_state()`, and whether the zap fires (`zap_fired`, `puff_target.zapped`,
`meadow-sunbeam-mossy` saved). It rescues through the real Leafwhisk hold path, waits 4.2 s
for the walk home, then aims from stand spots around the expected home, around where Mossy
actually is, and around the pond rim.

Before the fix (`3acdf5a`, probe4 / probe1):

| Measure | Value |
| --- | --- |
| Mossy after rescue + 4.2 s (`home`) | **(-7.8, -0.96, 9.4)** (expected (4.6, -0.66, 9.4)) |
| `puff_target.collision_layer` at load-in, at the vines, after rescue, after hub sweep | 2 (bits 2), box visible; mask 3 |
| Aim at the vines while held (`vines_centre`) | current_target = a static body, `collider_puff=false`, zap fires, `puff_zapped=0` (vines, not Mossy) |
| Aim at the expected home from the bridge foot (`home_settled`, child (-7.17, 11.52), aim at (4.6, 9.4)) | ray hits `GroundCollision` at (-6.73, -1.2, 6.03), `blocked=true`, `current_target=<null>`, reticle blocked/hollow |
| Aim at the body where Mossy actually stood (child (-7.8, 13.4), `home_spot_0.0_4.0`) | `collider_puff=true`, current_target = puff body, zap: `puff_zapped=1`, `sunbeams=1`, `saved=true` |
| `mossy.place(game.mossy_home)` (the reload path), aim from 4 approach spots | locks and zaps (probe3 `at_true_home`, then `true_home_0.0_4.0` zap) |
| Pond rim where the 511 reticle stayed hollow (`rim_-13.6_13.4`, probe4) | aim ray hits invisible layer-1 `PondEdgeGuard` at (-9.28, -1.08, 10.07), `blocked=true`, reticle blocked; camera at (-13.81, -0.17, 13.49) = 0.31 m from the head, inside rim leaves |
| Leafwhisk target (the one that works) | layer 2, same mask 3, `current_target` = its body — no layer or mask difference anywhere |

So the layers, the mask and the zap handler were correct. The defect was the position of
the creature: he walked 2.8 s in z only. Aiming at the body wherever it is works; the 511
child was looking at the house of an empty spot, the guide pointed at the vines, and the
old home of the creature was behind the rim leaves where the camera sat in the leaves and
the invisible `PondEdgeGuard` caught the ray.

## 2. The fix

Commit `075e07e`:

- `godot/world/adventure/creature.gd`: new `walk_to(at: Vector3, seconds: float) -> Tween`.
  Converts `at` to the parent's local space, tweens `place(from.lerp(local, t))`, so the
  anchor (`position`, `base_x`, `base_y`) moves with the tween. `_process` still pins the
  creature to its anchor, which is the point.
- `godot/world/meadow.gd`: `_send_mossy_home` uses `mossy_creature.walk_to(mossy_home, 2.8)`
  with `TRANS_SINE` / `EASE_IN_OUT` and the same callback (mood HAPPY, `mossy_at_home`).
- No layer, mask or target code was changed, because none of them was wrong.

After the fix (probe9):

| Measure | Value |
| --- | --- |
| Mossy after rescue + 4.2 s (`home`) | **(4.6, -0.66, 9.4)**, `to_local(home)=(4.6, -0.66, 9.4)` |
| Aim at home from (4.6, +4.0) (`home_spot_0.0_4.0`) | `collider_puff=true`, zap: `puff_zapped=1`, `sunbeams=1`, `saved=true`, reticle clear |
| `true_home_0.0_4.0` | zap: `puff_zapped=1`, `sunbeams=2`, `saved=true` |
| Aim at the old spot (`grid_-10.4_11.6`, (-8.4, 11.4), (-9.2, 12.2), (-9.6, 13.0), (-8.0, 12.4)) | no puff on the ray (he is not there any more): the ray reaches other layer-2 scenery or is out of reach — expected |
| Hub sweep `_set_hub_active(false)` → layer 0, box hidden; `true` → layer 2, box visible; target locks again | unchanged (0 ↔ 2 as before) |

## 3. D2 — guide follows the live objective

- `godot/world/adventure/opening_quest.gd`: `guide_live_target` callable; `_live_point()`;
  `current_position()` returns the live point for `meadow-sunbeam-mossy` when it is finite;
  `_marker_lift()` is 2.4 over Mossy himself (7.8 at the old empty rise point);
  `tick()` now sets the marker's x and z as well as y (it only set y before, so a moving
  target would have left the ring behind).
- `godot/world/meadow.gd`: `opening.guide_live_target = Callable(self, "_guide_live_point")`;
  `_guide_live_point()` returns `mossy_creature.global_position` while `rescue_ready`, the
  creature exists and `meadow-sunbeam-mossy` is not collected; `Vector3.INF` otherwise.

Measured (probe):

| Moment | current_pos | marker | HUD guide target | objective |
| --- | --- | --- | --- | --- |
| Before rescue (probe9 `guide_at_rescue`, Mossy still at the vines) | (-7.8, -0.96, 18.0) | (-7.8, 1.63, 18.0) | (-7.8, 7.8, 15.2) | Zap Mossy Puff to wake the sunbeam |
| After rescue, Mossy at home, **before** the tick fix (probe8) | (4.6, -0.66, 9.4) | **(-7.8, 1.83, 18.0)** | **(-7.8, 1.83, 18.0)** | same (marker stayed over the vines) |
| After rescue, Mossy at home, after the fix (probe9 `guide_at_home`) | (4.6, -0.66, 9.4) | **(4.6, 1.84, 9.4)** | **(4.6, 1.84, 9.4)** | same |
| After Mossy's zap (probe9 `guide_after_zap`) | (5.6, 1.8, 13.2) | (5.6, 2.83, 13.2) | (5.6, 2.83, 13.2) | Catch the floating sunbeam; prompt "Space: jump" |

`guide_at_rescue` HUD target (-7.8, 7.8, 15.2) with the marker at (-7.8, 1.63, 18.0): the HUD
edge arrow takes its target inside the same tick; `_refresh_first_guide()` runs on every
tick and reads `opening.marker.global_position`, so the arrow follows the ring from the next
tick. The `guide_at_rescue` print is taken in the same frame as the rescue, before that
tick; not a defect.

## 4. D3 — pond rim camera: measured, not fixed

Probe: `godot/tools/qa/qa_512_pond_cam.gd` (windowed). Stands the child at 8 spots on the
south rim / bridge foot, aims, reports boom length, `cam_safe`, the head→desired ray hit,
the sphere overlapping the camera, and writes a PNG of each spot.
Logs `godot/build/qa/512-pondcam-before/`, `512-pondcam2/`, `512-pondcam4/`, `512-pondcam3/`.

| Spot (child) | before (`-Out 512-pondcam-before`) | after trying the reed occluder = drawn bounds (`512-pondcam2/3`) |
| --- | --- | --- |
| (-13.0, 12.5) facing north | boom 4.47/4.47, safe 1.00, clean | same |
| (-13.64, 13.29) facing NE, giant reed 2.4 m behind | boom **0.54**/4.47, safe 0.12, camera inside the reed blades, child hidden | boom **0.17**/4.47, safe 0.04, ray hits `ReedCameraOccluder` at 0.88 m, sphere overlaps the same occluder at the camera, child hidden |
| (-12.4, 12.0) facing NW | boom 4.47, clean | same |
| (-10.4, 11.6) bridge foot | boom 4.47, clean | same |
| 4 SE approach spots (-11.4, 13.4), (-12.0, 12.6), (-10.8, 13.6), (-12.6, 13.8) | boom 4.47, clean, child visible in all four | — |

What was tried and reverted (`meadow_world.gd` stayed as in `3acdf5a`): the reed camera-only
cylinder was changed from radius `0.85 × scale` to the drawn reed's axis-aligned bounds
(1.91 × 0.81 × 2.12 at scale 1 → radius ~2.2 m, height +0.10). It gave nothing at the 7
clean spots and made the collapsed one worse: the child stands inside the spread of the
giant reed, so a larger occluder puts the camera further inside itself.

The remaining defect is narrow: only the spot where the child stands inside the leaf spread
of a rim reed, with the reed between the child and the chase camera. At every other spot
tested the camera keeps its full 4.47 m boom and the child is visible. Not fixed here.
Options for the next piece: a thin walk collider at the giant reed stem so the child stops
at the leaf edge (changes walking, needs a walk test), or a minimum chase-camera height
above the ground cover when the boom is short (shared camera change, needs the camera
probes).

## 5. Focused checks on `075e07e`

| Check | Result |
| --- | --- |
| `tests/opening_smoke.gd` (headless) | 0 failures — "Mossy Puff becomes zappable after the rescue", "Waking Mossy Puff earns the first sunbeam", "The first sunbeam is saved", "The marker moves to the floating trail sunbeam" |
| `tools/qa/qa_453_mossy_puff.gd` | 46 checks, 0 failures |
| `tools/qa/qa_bridge_cross.gd` | 8 checks, 0 failures |
| `tools/qa/qa_491_3p_aim.gd` | 41 checks, 0 failures |
| `tools/qa/qa_495_first_guide.gd` | 89 checks, 0 failures |
| `tools/qa/qa_512_mossy_aim.gd` | probe, 1 check 0 failures (numbers in §1, §3) |
| `tools/qa/qa_512_pond_cam.gd` | probe, 1 check 0 failures (numbers in §4) |

Other zappable targets were not changed: no layer, mask or target code was edited in this
piece; `qa_491_3p_aim` (third-person aim against other targets) and `qa_bridge_cross` pass.

## 6. Hand play on a fresh save (fixed tree, no export)

Setup: the fixes are in the source tree, not in Desktop 11.81, and no export is allowed in
this piece. A scratch project `build/qa/512/work/scratchproj/` junctions `assets`, `player`,
`ui`, `world`, `tools`, `tests`, `releases`, `licenses`, `.godot` to `godot/` and holds a
copy of `project.godot` with two added lines: `config/use_custom_user_dir=true` and
`config/custom_user_dir_name="SH512Walk"`. All saves, settings and logs went to
`%APPDATA%\SH512Walk\` (fresh; no save existed there). The real `user://` dev saves and the
Desktop build were not touched. The scratch project holds directory junctions into
`godot/`: delete them as links (PowerShell `Remove-Item` on the junction, or `cmd /c rmdir`),
not with a recursive delete that follows links. Files: `build/qa/512/work/` (game.log,
game.pid, w*.png work shots, launch.ps1, mkscratch.ps1, input.ps1, shotc.ps1). Launch: toolchain Godot 4.7.2 from source,
`--path <scratchproj> --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`.
Input: real keys and mouse only (`build/qa/512/work/input.ps1` `SendInput`, `shotc.ps1`
screen grabs). The save file was read to confirm discoveries.

| UTC | Input | What happened |
| --- | --- | --- |
| 12:33:51 | `Enter` | Play accepted (title Play does not take the synthetic click, as in 511). Loading splash. |
| 12:34:20 | — | Load-in, fresh save: card "SUNBEAM MEADOW / Free Mossy Puff from the sleepy vines / ☀ 0 of 3 sunbeams lit", prompt "Q: Leafwhisk tickles vines", child at spawn. Still 01. |
| 12:34:20–12:44:45 | `W` 2.0 s; `W+A` 2.6 s; `W` 1.3 s; mouse-left turns (8×-20 px, 8×-24, 10×-24, 16×-24 px) with `W` 0.7–1.4 s between; `face 5×-20` + `W` 0.9 s; `face 4×-16` + `W` 0.7 s → at the pond-side tangles | `Q` at 12:36:47 (Leafwhisk out, chip "Leafwhisk Basket 0", ring visible, still 00). Held `E` while walking through the vines (12:36:54–12:37:28) — no tangle cleared (the ring was over the pond, not the tangles). Wandered the hub with the ring and the card "Free Mossy Puff…" until holding `E` beside the tangles. |
| 12:44:30–12:44:45 | `face 16×+34 px` (turn right), hold `E`, `W` 1.3 s, `W` 0.5 s, release `E` | **Rescue done.** Card changes to "Zap Mossy Puff to wake the sunbeam / ☀ 0 of 3", caption "Mossy Puff is free! Zap your round friend to wake the first sunbeam.", Leafwhisk stowed by itself (tool chip gone — 509 behaviour). Still 02. |
| 12:45:00–12:46:10 | `face 26×+34`, `W` 2.0 s, `face 24×+34`, `W` 1.4 s, `face 26×-34`, `face 17×-34`, `W` 1.2 s | At 12:46:10 Mossy Puff is in view at the Star Tree side, round green moss body with the guide marker over him (still 06). |
| 12:46:56 | `LMB` 140 ms on a solid reticle that was on a dark-green zappable bush by the market | Not Mossy: sparkles 10 → 11, no sunbeam (note: a solid reticle can also be one of the hub zappables). |
| 12:47:00–12:49:01 | `face 17×+34` (walk toward the ring), `W` 1.5 s, `face 17×+34`, `face 13×+34` (Mossy and his marker shaft in view), `face 1×+67+148` (look down), `face 1×+47+41`, `face 1×+36+14` | **Solid reticle (ink ring + solid dot) on Mossy Puff's head** at 12:49:01, ~3 m away, marker ring over him. Stills 03, 03b, 04, 04b. |
| 12:49:03 | `LMB` 140 ms | **Mossy hops and sneezes; card "Catch the floating sunbeam / ☀ 1 of 3 sunbeams lit"; caption "One sunbeam! Mossy Puff sneezed it out. Two more to find!"** Save `discoveries` = `["meadow-teacup","meadow-sunbeam-mossy"]`. Still 05. |
| 12:49:15–12:53:30 | `face 1×0-78`, `face 34×+34`, `W+A` 1.0 s, `face 26×+34`, `face 10×+34` + `W` 1.4 s, `face 34×+34`, `W+A` 0.9 s, `W` 1.8 s, `face 34×+34`, `W` 2.0 s, `face 17×-34`, … walked to the Star Tree and back out of the market ring, once wedged between two stalls (`W`, `W+D` no move) | Looking for the floating trail sunbeam. Not found before the time box: the guide arrow was followed but the beam was not reached; the walk stopped here, 12:53:45, game closed 12:53:55. |

**Hand-play result: 0 of 3 → 1 of 3.** The 511 blocker is gone by hand: Mossy Puff is at his
home by the Star Tree, the reticle turns solid on him, one click wakes the first sunbeam,
the card and the caption change and the save gets `meadow-sunbeam-mossy`. Steps 2 and 3
(trail jump, golden bud), the "lands are open" line and walking into the first new land
were **not** done by hand.

## 7. Full suite on HEAD (`075e07e`)

Command: `cd godot && powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out build/qa/512-suite`.
Started 12:54 UTC, ended 13:25 UTC. Summary `godot/build/qa/512-suite/suite-summary.txt`:

```
suite run 2026-12-21 13:25:19 UTC
commit=075e07e35f20e37d0c647bdc768f3a936a7de4d8
tree=dirty
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- `tree=dirty` because `docs/qa/512-mossy-zap.md` (this record) was untracked and written while the
  suite ran; `075e07e` is the HEAD commit and no code or test file differed from it.
- 98 `ok` lines, 0 `FAIL` lines. `guard_fixture` is the expected loud crash (`exit=1 failures=2`, ok).
- `first_sixty max_gap=4.6` (limit 5.0). `mossy_puff`, `aim_491`, `first_guide`, `bridge_cross`,
  `opening` all ok.
- Suite counts equal the 510 baseline (`entries=98`, `pass-lines=4624`, `fail-lines=0`, `exit=0`).

## 8. Stills (`build/qa/512/stills/`, clock in every name)

1. `00-1237-leafwhisk-out-ring-at-vine-tangles.png`
2. `01-1234-fresh-save-load-in-meadow-0-of-3.png`
3. `02-1244-rescue-done-card-zap-mossy-caption-leafwhisk-stowed.png`
4. `03-1246-reticle-solid-on-mossy-at-home-3x-crop.png` (3× crop of 03b; this one is the market bush, see §6)
5. `03b-1246-mossy-at-home-reticle-solid-full.png`
6. `04-1249-reticle-solid-on-mossy-head-3x-crop.png` (3× crop of 04b)
7. `04b-1249-mossy-home-solid-reticle-full.png`
8. `05-1249-sunbeam-1-of-3-mossy-sneezed.png`
9. `06-1246-guide-marker-over-mossy-at-home-after-rescue.png`

Stills 03/03b were renamed in error: they show the solid reticle on the dark-green zappable
bush at 12:46:56, not on Mossy. Mossy with the solid reticle is 04/04b.

## 9. What this does not prove

- Steps 2–3 of the opening by hand, the "lands are open" line on screen, and walking into
  Letterleaf Grove: not done by hand in this piece (the probes and the headless
  `qa_first_five` route cover them, not the hand).
- D3 (camera in rim leaves when the child stands inside a reed's leaves): not fixed.
- D4 (hint/prompt behind the opening captions): unchanged.
- No export, no build stamp: Desktop `godot-alpha.11.81` still has the D1 blocker. The
  hand play ran from source through the scratch project.
- No sound was heard, no frame rate measured, and the stills were not reviewed by a human.
- Other zappable targets: checked only through the existing probes/tests above, not by hand.
