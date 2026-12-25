# Piece 585 — aim through scenery: the 11.98 regression fixed

25 December 2026. Branch `godot-development`, start HEAD `834d8a6`
(584 record, tree clean and level with origin). Read first:
`docs/qa/584-falls-camera-and-frames.md`,
`docs/qa/579-aim-and-pointer.md`, `docs/qa/582-audit-581.md`, and the
`qa_556_d33_small_solid` logs under `docs/qa/584/probes/` and
`docs/qa/584/qa_556_d33_on-*.log`.

No build, no Desktop change, no version stamp. `godot/VERSION` stays
`godot-alpha.11.75`. No cone, reach, angle or tolerance constant changed. No
probe was relaxed.

## 1. What was wrong

Piece 579 removed `and not aim_blocked` from the near-miss assist call site in
`godot/player/explorer.gd`, so the assist cone ran on a frame where the centre
ray hit solid scenery first. The cone is cast from the child's head along the
look ray; in third person the camera ray and the head ray are offset by the
chase camera. That let the cone reach a Star Seed or Starberry behind an
unmarked 1.9 m or 1.0 m cube, and `if target != null: aim_blocked = false`
cleared the block, so the press planted or took through the cube. The marked
small-prop named case in the same probe was collateral damage: the earlier
press through the unmarked 1.9 m cube had already planted the seed, so the
marked case found no live prompt (it resolves true again once the earlier
press does nothing).

## 2. What changed and why

- `godot/player/explorer.gd` (the assist call site only; +12/-10 lines):
  when the assist returns a target on a frame with `aim_blocked`, the target is
  accepted only if `_named_line_of_sight(assisted)` is true. That is the same
  camera-to-target line test the named rule uses (557/571): an unmarked solid
  always blocks it whatever its size, a marked small prop in the
  `named_small_scenery` group and a plain clickable target are ignored, and
  the named path is unchanged. A target found through solid scenery is
  dropped, so `aim_blocked` stays true and the press does nothing. When the
  centre ray is not blocked, the assist is unchanged (579 keeps working: Puff
  9.0 m, celebration book 3.7 m, seed sky, 581 book Click).
- `godot/tools/qa/qa_585_assist_line_of_sight.gd` (new headless guard, added
  to `run_suite.sh` as `audit585_assist`): a plain ZapTarget 5 m ahead. On the
  target the reticle aim and one press zaps it; an unmarked 1.9 m cube and an
  unmarked 1.0 m cube on the camera-to-target line 0.8 m in front both leave
  the centre ray blocked and let the assist cone still reach the target
  (`assist=true`), the line of sight is blocked (`los=false`) and one press
  zaps nothing; a marked 1.4 m small prop in the same place has `los=true`, so
  the assist target is accepted and one press zaps it.
- `godot/tools/qa/qa_585_aim_through_scenery.gd` (new windowed still guard,
  not in `run_suite.sh`): Meadow Star Seed, third person. Captures the two
  stills and checks the pill words and the press result.
- `godot/tools/qa/run_suite.sh`: one new suite entry `audit585_assist`.

## 3. Proof

All counts below are from this tree (fixed), logs in `docs/qa/585/probes/`.

Required guards and probes:

| probe | checks / failures | exit | log |
|---|---|---|---|
| `qa_556_d33_small_solid` (headless, 14 s) | 20 / 0 | 0 | `qa_556_d33_small_solid.log` |
| `qa_541_cam_occluders` (windowed, 88 s) | 11 / 0 | 0 | `qa_541_cam_occluders.log` |
| `qa_579_aim_quest_objects` (windowed, 19 s) | 21 / 0 | 0 | `qa_579_aim_quest_objects.log` |
| `qa_579_vines_pointer` (windowed, 11 s) | 12 / 0 | 0 | `qa_579_vines_pointer.log` |
| `qa_581_book_named_click` (windowed, 22 s) | 23 / 0 | 0 | `qa_581_book_named_click.log` |
| `qa_581_hud_legibility` (windowed, 28 s) | 19 / 0 | 0 | `qa_581_hud_legibility.log` |
| `qa_581_captions_clear` (windowed, 28 s) | 17 / 0 | 0 | `qa_581_captions_clear.log` |
| `qa_585_assist_line_of_sight` (new, headless, 7 s) | 20 / 0 | 0 | `qa_585_assist_line_of_sight.log` |
| `qa_585_aim_through_scenery` (new, windowed, 12 s) | 10 / 0 | 0 | `qa_585_aim_through_scenery.log` |

The new guard fails on the 579 call site (only the new line reverted):
20 checks, 3 failures, exit 1, cube1.9 press `zaps=1`, cube1.0 press `zaps=2`
(see `qa_585_assist_line_of_sight-old579.log`). `qa_556_d33_small_solid` fails
20/6 on the 579 code and passes 20/0 with this change.

Other probes that touch picking up or clicking (all windowed, all 0 failures,
exit 0; logs in `docs/qa/585/probes/`):

| probe | checks / failures |
|---|---|
| `qa_491_3p_aim` (suite) | 41 / 0 |
| `qa_512_mossy_aim` | 1 / 0 |
| `qa_534_whisk_clicks` (not in suite) | 59 / 0 |
| `qa_537_sluice_aim` | 26 / 0 |
| `qa_545_press_tolerance` | 32 / 0 |
| `qa_548_d1_double_zap` | 13 / 0 |
| `qa_552_d8_third_person_prompt` | 11 / 0 |
| `qa_553_d29_star_seed` | 19 / 0 |
| `qa_555_d30_falls_berry` | 23 / 0 |
| `qa_555_d30_named_front` | 28 / 0 |
| `qa_555_d31_named_clear` | 17 / 0 |
| `qa_556_d32_back_turn` | 41 / 0 |
| `qa_560_d34_cove_pill` | 16 / 0 |
| `qa_560_d35_hourglass_hint` | 20 / 0 |
| `qa_560_d36_berry_caption` | 18 / 0 |
| `qa_568_o3_berry_line` | 9 / 0 |
| `qa_571_l1_cove_chest` | 11 / 0 |
| `qa_571_l1_meadow_pills` | 17 / 0 |
| `qa_571_l4_block_wording` | 15 / 0 |
| `qa_571_l5_seed_whisk_target` | 10 / 0 |
| `qa_574_a2_gone_target` | 23 / 0 |
| `qa_574_a5_seed_aim_redirect` | 11 / 0 |
| `qa_third_person` (suite, headless) | 53 / 0 |

## 4. Full clean-tree suite

Full suite on the clean tree at commit `743a665` (the code, guard, stills and
probe logs; only this record and the suite logs were added after the run).
Command from `godot/`: `powershell -NoProfile -ExecutionPolicy Bypass -File
tools/qa/windows/qa.ps1 -Out build/qa/585-suite`. Summary in
`docs/qa/585/suite/suite-summary.txt`:

- commit `743a66514cb1daa4321fe5220b93d2b42be87a0a`
- `tree=clean`
- entries 109
- pass lines 4804
- fail lines 0
- exit 0
- verdict SUITE PASSED

Suite runs of the required and click probes (logs in `docs/qa/585/suite/`):
`audit585_assist` 20/0, `audit579_aim` 21/0, `audit579_pointer` 12/0,
`audit581_book` 23/0, `audit581_hud` 19/0, `audit581_captions` 17/0,
`aim_491` 41/0, `third_person` 53/0, `audit574_a2` 23/0, `audit574_a5` 11/0.

## 5. Stills

Windowed 1280x720 (captured 1200x690), Meadow Star Seed, third person:

- `docs/qa/585/stills/585-unmarked-cube-no-pickup.png` — unmarked 1.0 m grey
  cube on the camera-to-seed line; the pill reads `↻ Find a clear view of the
  Star Seed • then Click: plant the Star Seed` (no `Click` start), one press
  plants nothing (`planted=false`).
- `docs/qa/585/stills/585-marked-prop-click.png` — marked 1.4 m small prop in
  the same place; the pill reads `Click  plant the Star Seed`, the named
  target resolves, and one press plants.

## 6. What is still not proven

- The sealed 11.98 Desktop EXE still has the 579 code; it is not rebuilt or
  changed in this piece, so the fix is proven in source and probes only.
- No new frame timing or performance measurement was made; the aim change
  adds one physics ray (12 steps at most) only on blocked-centre assist
  frames.
- The assist line test uses `_named_line_of_sight` from the camera; first
  person blocked-centre assist through marked small scenery was not separately
  probed beyond the shared code path.
