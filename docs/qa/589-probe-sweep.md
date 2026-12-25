# 589 — Register the route probes and sweep unregistered probes

Probes and suite list only. No game code, no build, no version stamp, no
Desktop change.

## 1. Two new suite entries

Added to `godot/tools/qa/run_suite.sh` (windowed, same form as the other
`|window|` entries):

```
  "flow_380|window|tools/qa/qa_380_flow.gd"
  "flow_386|window|tools/qa/qa_386_flow.gd"
```

The suite goes from **110 to 112 entries**. Neither probe changed: `qa_380_flow`
is 13 checks / 0 failures and `qa_386_flow` is 26 checks / 0 failures, as left
by piece 588.

## 2. Sweep scope

Before adding the two route probes, there were **394** `.gd` files under
`godot/tools/qa/`, **58** registered in `run_suite.sh` and **336** unregistered
files. One of those is `qa_base.gd`, the shared base script, not a probe. So the
sweep scanned **335 unregistered probe scripts** for both patterns:

- Pattern A: an unconditional `Q` tap after the Mossy Puff rescue, when piece
  509 already stows the Leafwhisk.
- Pattern B: a hold on the lantern or another target using the old head-ray aim
  (`_turn_to` + `_pitch_to`, or the older `_aim_at` helper that aims from the
  head), when piece 491 makes the third-person shot follow the chase camera
  centre ray and needs `_aim_shot_at`.

After registration the unregistered list is 334 files (333 probes plus
`qa_base.gd`); the full list is in the appendix at the end of this record.

## 3. Probes with a stale pattern

All runs use the real Windows harness (`qa.ps1 -Scenario ...`), sequentially.
Counts are `checks / failures`; exit code is the probe process exit code.

| Probe | Pattern | Before | After | What changed |
|---|---|---|---|---|
| `qa_388_grove_speech.gd` | A + B | 12 / 6, exit 1 | **21 / 0, exit 0** | A: check the 509 auto-stow, tap Q only if the whisk is still out. B: lantern aimed with `_aim_shot_at` before the real E hold. |
| `qa_first_fifteen.gd` | A | 20 / 6, exit 1 | 21 / 7, exit 1 | A: check the auto-stow, tap Q only if the whisk is still out. Still red: see section 4. |
| `qa_playthrough_a.gd` | A | 13 / 8, exit 1 | 25 / 3, exit 1 | A: check the auto-stow, tap Q only if still out. All opening route checks now pass; still red on three older probe checks, see section 4. |
| `qa_complete_campaign.gd` | A (inherits `qa_playthrough_a._scenario`) | 13 / 7, exit 1 | 26 / 4, exit 1 | Fixed by the parent probe edit. Still red on inherited older checks, see section 4. |
| `qa_opening_loop.gd` | A | 7 / 2, exit 1 | 7 / 2, exit 1 | A: check the auto-stow, tap Q only if still out. Not reached: the probe stops earlier at the rescue hold, see section 4. |
| `qa_331_perf.gd` | B (old `_aim_at` lantern hold) | 6 / 2, exit 1 | 7 / 1, exit 1 | Lantern aimed with `_aim_shot_at`; aim ray now lands on the lantern and the real hold lights it (`lit_frame=75`). Only the probe completion guard remains red. |
| `qa_331_stills.gd` | B (old `_aim_at` lantern hold) | 24 / 1, exit 1 | 24 / 1, exit 1 | Lantern aimed with `_aim_shot_at`; relight now catches (`relight_lit=true waited=67`, `hold=true`). Only the probe completion guard remains red. |
| `qa_356_cove_check.gd` | B (old `_aim_at` Cove lantern hold) | 90 / 2, exit 1 | 90 / 1, exit 1 | Cove lantern aimed with `_aim_shot_at`; "holding the hand lights the dark lantern" now passes. Only the older jetty assertion remains red. |
| `qa_feel.gd` | B (old `_aim_at` synthetic hold/tap target) | 14 / 3, exit 1 | 14 / 3, exit 1 | Clean synthetic target aimed with `_aim_shot_at`. It still stays out of the camera ray on the landing slope; see section 4. |

`qa_chapter_two.gd` also contains an old `_aim_at` hold on the chapter-2 little
lantern, but it does not load: a pre-existing parse error (`_wait_control()`
return type does not match `qa_base.gd`). It was run and failed with exit 1 and
no check counts. Its aim line was left unchanged because the probe cannot be
tested until that separate parse error is fixed.

No other unregistered probe has Pattern A (a Q tap after the opening rescue) or
Pattern B (a real hold aimed with the old head ray). The other Q taps are
conditional tool switches, Grove letter work, or unrelated tests.

## 4. Probes left red and what they prove

- `qa_first_fifteen.gd` — fails "Holding the Leafwhisk frees Mossy Puff on the
  route". This is a real player-facing check (holding the whisk at the vines
  frees Mossy Puff), but the probe still uses the pre-419 one-stand 5-second
  hold, which clears only one of the three vines. The opening route of 380/386
  walks to each remaining vine. The later failures (auto-stow and sunbeams) are
  its cascade.
- `qa_opening_loop.gd` — fails "Holding the Leafwhisk frees Mossy Puff on the
  measure" for the same pre-419 one-stand hold, then stops early; completion
  guard is the second failure.
- `qa_playthrough_a.gd` — fails "Explorer becomes active after the opening
  cinematic" and "Mouse is captured for looking". It sends one Enter and checks
  10 frames later; the cold open still holds control at that point (other probes
  wait for the title/control hand-off). The third failure is the universal
  completion guard because this older probe never calls `_complete()`. Every
  route check after those two (first and third sunbeam, opening, lesson, Grove
  letters, Star Seed, Star Tree, Tallybrook Falls) passes.
- `qa_complete_campaign.gd` — inherits the two startup failures from
  `qa_playthrough_a`, then stops at "The opening must reach the planted Grove
  Seed" because its `_finish_chapter` bails out when `errors > 0`, and it also
  lacks `_complete()`. The route itself passes through the Meadow and Grove
  opening checks before that bail-out.
- `qa_331_perf.gd` — `7 / 1`: every real check passes (world playing, fun layer,
  lantern exists, aim ray on lantern target, lantern catches on a real hold);
  only "the probe reached its own end (no script error aborted it)" fails
  because this older probe never calls `_complete()`.
- `qa_331_stills.gd` — `24 / 1`: all saved-still checks pass and the relight
  catches on the real hold; only the same missing `_complete()` guard fails.
- `qa_356_cove_check.gd` — `90 / 1`: "CoveJetty adds no collision body" fails.
  That is a real game property: the jetty now has a collision body. This is an
  old art-pass rule, not Pattern A or B; the check was not removed.
- `qa_feel.gd` — `14 / 3`: "the zap target is in aim" still fails because the
  synthetic 0.4 m box is placed low on the slope and the chase camera ray from
  the pushed-back camera hits terrain first (diagnostic: aim hit a static body,
  not the box). "the camera settles a land in -1 ms" fails because the landing
  camera settle was not sampled in time. The third failure is the missing
  `_complete()` guard.
- `qa_chapter_two.gd` — does not load (parse error, exit 1, no counts). It
  cannot prove anything until the script signature is fixed.

## 5. Full clean-tree suite

Run through the real Windows harness from `godot/`:
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Out build/qa/589-suite`, on the clean tree at commit `88fcc63`. Summary in
`docs/qa/589/suite/suite-summary.txt`:

```
suite run 2026-12-25 09:56:28 UTC
commit=88fcc63b2bc5b9ca62e4e06f2dc2f7e989480561
tree=clean
entries=112
pass-lines=4902
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=112 / pass-lines=4902 / fail-lines=0 / exit=0 / tree=clean — SUITE
PASSED.** The two new entries ran in the suite and passed: `flow_380`
(13 checks / 0 failures) and `flow_386` (26 checks / 0 failures). The pass-line
count grew by 39 (4863 -> 4902), exactly the two route probes' pass lines. The
console summary is in `docs/qa/589/suite/589-suite-console.log`.

## 6. What is still not proven

- No build, no version stamp, no Desktop change; the sealed Desktop 11.99
  build is untouched.
- The five `_aim_at`-family probes were fixed by the same `_aim_shot_at` rule,
  but four of them still have unrelated older failures listed above; only
  `qa_388_grove_speech` is fully green among the probes fixed here.
- `qa_chapter_two.gd` was not run because of its parse error.
- The probes use injected input in a windowed harness, not a person at a
  keyboard.
- No touch, gamepad, sound or Ally hardware test was made.

## Appendix — unregistered probes after registration (334 files)

```
tools/qa/art_meadow.gd
tools/qa/dump_458_geometry.gd
tools/qa/inventory_audit.gd
tools/qa/qa_162_cost.gd
tools/qa/qa_162_toys.gd
tools/qa/qa_165_falls_cost.gd
tools/qa/qa_165_falls_look.gd
tools/qa/qa_165_pad_landing.gd
tools/qa/qa_166_north_still.gd
tools/qa/qa_166_peaks_cost.gd
tools/qa/qa_166_peaks_look.gd
tools/qa/qa_167_words_cost.gd
tools/qa/qa_167_words_look.gd
tools/qa/qa_171_falls_look.gd
tools/qa/qa_173_stills.gd
tools/qa/qa_175_story.gd
tools/qa/qa_176_stills.gd
tools/qa/qa_177_light.gd
tools/qa/qa_178_relight_perf.gd
tools/qa/qa_178_stills.gd
tools/qa/qa_179_fill.gd
tools/qa/qa_180_fill.gd
tools/qa/qa_180_firsts.gd
tools/qa/qa_182_hide.gd
tools/qa/qa_182_look.gd
tools/qa/qa_182_mats.gd
tools/qa/qa_182_name.gd
tools/qa/qa_182_sprites.gd
tools/qa/qa_183_diff.gd
tools/qa/qa_183_stills.gd
tools/qa/qa_184_falls_cost.gd
tools/qa/qa_184_falls_look.gd
tools/qa/qa_185_words_cost.gd
tools/qa/qa_185_words_look.gd
tools/qa/qa_188_words_warm.gd
tools/qa/qa_189_light_cost.gd
tools/qa/qa_191_places.gd
tools/qa/qa_193_bell.gd
tools/qa/qa_193_lantern.gd
tools/qa/qa_201_stills.gd
tools/qa/qa_212_grid.gd
tools/qa/qa_212_words_walk.gd
tools/qa/qa_213_words_light_cost.gd
tools/qa/qa_213_words_route.gd
tools/qa/qa_215_words_route.gd
tools/qa/qa_228_places.gd
tools/qa/qa_229_bundle.gd
tools/qa/qa_230_speech_policy.gd
tools/qa/qa_231_audit.gd
tools/qa/qa_231_prompt.gd
tools/qa/qa_232_prompt.gd
tools/qa/qa_241_route_holes.gd
tools/qa/qa_243_probe.gd
tools/qa/qa_258_jump.gd
tools/qa/qa_259_window.gd
tools/qa/qa_262_clamp.gd
tools/qa/qa_262_delta.gd
tools/qa/qa_263_census.gd
tools/qa/qa_267_first_look.gd
tools/qa/qa_269_env.gd
tools/qa/qa_271_stills.gd
tools/qa/qa_272_stills.gd
tools/qa/qa_274_stills.gd
tools/qa/qa_276_market.gd
tools/qa/qa_282_stills.gd
tools/qa/qa_287_puff_cost.gd
tools/qa/qa_287_puff_stills.gd
tools/qa/qa_288_lift.gd
tools/qa/qa_288_places.gd
tools/qa/qa_288_stills.gd
tools/qa/qa_289_stills.gd
tools/qa/qa_289_walk.gd
tools/qa/qa_293_stand.gd
tools/qa/qa_293_still.gd
tools/qa/qa_294_picture.gd
tools/qa/qa_298_census.gd
tools/qa/qa_308_scene.gd
tools/qa/qa_308_surfaces.gd
tools/qa/qa_316_reach.gd
tools/qa/qa_316_sign.gd
tools/qa/qa_318_sign.gd
tools/qa/qa_321_speech.gd
tools/qa/qa_327_stills.gd
tools/qa/qa_331_perf.gd
tools/qa/qa_331_stills.gd
tools/qa/qa_334_places.gd
tools/qa/qa_337_bridge.gd
tools/qa/qa_340_crouch.gd
tools/qa/qa_343_pickup.gd
tools/qa/qa_346_packed.gd
tools/qa/qa_346_views.gd
tools/qa/qa_347_bridge_perf.gd
tools/qa/qa_347_bridge_views.gd
tools/qa/qa_351_grove_check.gd
tools/qa/qa_351_grove_perf.gd
tools/qa/qa_351_grove_views.gd
tools/qa/qa_351_zone_reads.gd
tools/qa/qa_353_grove_perf_diag.gd
tools/qa/qa_353_grove_positions.gd
tools/qa/qa_353_pickup15.gd
tools/qa/qa_356_cove_check.gd
tools/qa/qa_356_cove_perf.gd
tools/qa/qa_356_cove_positions.gd
tools/qa/qa_356_cove_views.gd
tools/qa/qa_359_fixture_check_fail.gd
tools/qa/qa_359_fixture_early_exit.gd
tools/qa/qa_359_fixture_guarded.gd
tools/qa/qa_359_fixture_unguarded.gd
tools/qa/qa_359_look.gd
tools/qa/qa_359_scene.gd
tools/qa/qa_359_sea_cycle.gd
tools/qa/qa_359_vsync_diag.gd
tools/qa/qa_360_fixture_early_exit.gd
tools/qa/qa_360_look.gd
tools/qa/qa_360_sea_cycle.gd
tools/qa/qa_361_fixture_allow_branch_crash.gd
tools/qa/qa_361_fixture_allow_then_crash.gd
tools/qa/qa_361_fixture_helper_crash.gd
tools/qa/qa_361_fixture_stamp_then_crash.gd
tools/qa/qa_361_input_diag.gd
tools/qa/qa_361_vsync_diag.gd
tools/qa/qa_362_words_check.gd
tools/qa/qa_362_words_cycle.gd
tools/qa/qa_362_words_look.gd
tools/qa/qa_362_words_views.gd
tools/qa/qa_363_dump.gd
tools/qa/qa_363_frame.gd
tools/qa/qa_364_dump.gd
tools/qa/qa_364_peaks_check.gd
tools/qa/qa_364_peaks_cycle.gd
tools/qa/qa_364_peaks_views.gd
tools/qa/qa_365_dump.gd
tools/qa/qa_365_frame.gd
tools/qa/qa_366_dump.gd
tools/qa/qa_366_falls_check.gd
tools/qa/qa_366_falls_cycle.gd
tools/qa/qa_366_falls_views.gd
tools/qa/qa_367_detail.gd
tools/qa/qa_367_dump.gd
tools/qa/qa_367_frame.gd
tools/qa/qa_368_falls_detail.gd
tools/qa/qa_369_detail.gd
tools/qa/qa_369_frame.gd
tools/qa/qa_370_dump.gd
tools/qa/qa_370_meadow_check.gd
tools/qa/qa_370_meadow_cycle.gd
tools/qa/qa_370_meadow_views.gd
tools/qa/qa_371_frame.gd
tools/qa/qa_372_dump.gd
tools/qa/qa_372_market_check.gd
tools/qa/qa_372_market_cycle.gd
tools/qa/qa_372_market_views.gd
tools/qa/qa_373_frame.gd
tools/qa/qa_374_dump.gd
tools/qa/qa_374_pond_check.gd
tools/qa/qa_374_pond_cycle.gd
tools/qa/qa_374_pond_views.gd
tools/qa/qa_375_pond_frame.gd
tools/qa/qa_376_dump.gd
tools/qa/qa_376_far_check.gd
tools/qa/qa_376_far_cycle.gd
tools/qa/qa_376_far_views.gd
tools/qa/qa_377_far_frame.gd
tools/qa/qa_377_still_diff.gd
tools/qa/qa_382_speech_order.gd
tools/qa/qa_388_grove_speech.gd
tools/qa/qa_392_opening_speech.gd
tools/qa/qa_396_story_vs_story.gd
tools/qa/qa_401_fixture_helper_crash.gd
tools/qa/qa_402_story_outside_arc.gd
tools/qa/qa_448_views.gd
tools/qa/qa_450_views.gd
tools/qa/qa_453_views.gd
tools/qa/qa_454_views.gd
tools/qa/qa_458_stills.gd
tools/qa/qa_460_closeups.gd
tools/qa/qa_462_closeups.gd
tools/qa/qa_464_closeups.gd
tools/qa/qa_466_puff_probe.gd
tools/qa/qa_466_wheel_views.gd
tools/qa/qa_470_boat_views.gd
tools/qa/qa_474_moss_views.gd
tools/qa/qa_476_keeper_views.gd
tools/qa/qa_490_hub_views.gd
tools/qa/qa_493_flow_probe.gd
tools/qa/qa_512_mossy_aim.gd
tools/qa/qa_512_pond_cam.gd
tools/qa/qa_515_sign_depth.gd
tools/qa/qa_517_camera.gd
tools/qa/qa_520_resume_look.gd
tools/qa/qa_523_grove_clarity.gd
tools/qa/qa_526_clarity.gd
tools/qa/qa_529_prompts.gd
tools/qa/qa_533_stone_names.gd
tools/qa/qa_536_stone_words.gd
tools/qa/qa_537_sluice_aim.gd
tools/qa/qa_538_wheel_done.gd
tools/qa/qa_540_cascade_cam.gd
tools/qa/qa_540_prompt_order.gd
tools/qa/qa_541_cam_occluders.gd
tools/qa/qa_545_press_tolerance.gd
tools/qa/qa_545_title_start.gd
tools/qa/qa_548_d1_double_zap.gd
tools/qa/qa_552_d28_grove_carry_s.gd
tools/qa/qa_552_d8_third_person_prompt.gd
tools/qa/qa_553_d29_star_seed.gd
tools/qa/qa_555_d30_falls_berry.gd
tools/qa/qa_555_d30_named_front.gd
tools/qa/qa_555_d31_named_clear.gd
tools/qa/qa_556_d32_back_turn.gd
tools/qa/qa_556_d33_small_solid.gd
tools/qa/qa_560_d34_cove_pill.gd
tools/qa/qa_560_d35_hourglass_hint.gd
tools/qa/qa_560_d36_berry_caption.gd
tools/qa/qa_568_o3_berry_line.gd
tools/qa/qa_568_o4_greet_cd.gd
tools/qa/qa_568_o5_bell_hold.gd
tools/qa/qa_568_o8_arch_pill.gd
tools/qa/qa_568_o9_seed_pill.gd
tools/qa/qa_571_l1_cove_chest.gd
tools/qa/qa_571_l1_grove_pills.gd
tools/qa/qa_571_l1_meadow_pills.gd
tools/qa/qa_571_l1_words_pills.gd
tools/qa/qa_571_l3_cut_speech.gd
tools/qa/qa_571_l4_block_wording.gd
tools/qa/qa_571_l5_seed_whisk_target.gd
tools/qa/qa_571_l6_bell_field.gd
tools/qa/qa_585_aim_through_scenery.gd
tools/qa/qa_587_book_prompt_stills.gd
tools/qa/qa_587_book_prompt_sweep.gd
tools/qa/qa_accessibility_capture.gd
tools/qa/qa_alpha10_art.gd
tools/qa/qa_alpha10_characters.gd
tools/qa/qa_alpha10_input.gd
tools/qa/qa_alpha11_5_capture.gd
tools/qa/qa_alpha91_shots.gd
tools/qa/qa_audio_levels.gd
tools/qa/qa_base.gd
tools/qa/qa_bone_list.gd
tools/qa/qa_bridge_capture.gd
tools/qa/qa_bridge_leftedge.gd
tools/qa/qa_bridge_name.gd
tools/qa/qa_bridge_sight.gd
tools/qa/qa_bridge_walk.gd
tools/qa/qa_bridge_walk_frames.gd
tools/qa/qa_camera_parity.gd
tools/qa/qa_canopy_step.gd
tools/qa/qa_chapter_two.gd
tools/qa/qa_character_conversion_capture.gd
tools/qa/qa_character_studio.gd
tools/qa/qa_complete_campaign.gd
tools/qa/qa_cove_lighthouse_capture.gd
tools/qa/qa_falls_cost.gd
tools/qa/qa_falls_middle.gd
tools/qa/qa_falls_perf.gd
tools/qa/qa_falls_steps.gd
tools/qa/qa_falls_wheel_capture.gd
tools/qa/qa_feel.gd
tools/qa/qa_find_line.gd
tools/qa/qa_first_fifteen.gd
tools/qa/qa_first_fifteen_full.gd
tools/qa/qa_first_spark.gd
tools/qa/qa_fun_pass.gd
tools/qa/qa_glow_test.gd
tools/qa/qa_grove_close.gd
tools/qa/qa_grove_perf.gd
tools/qa/qa_held_cost.gd
tools/qa/qa_held_sweep.gd
tools/qa/qa_held_tool.gd
tools/qa/qa_hold_grip.gd
tools/qa/qa_hold_stills.gd
tools/qa/qa_hold_wrist.gd
tools/qa/qa_hollow_capture.gd
tools/qa/qa_honey_emotes.gd
tools/qa/qa_honey_faces.gd
tools/qa/qa_honey_nest_capture.gd
tools/qa/qa_hours.gd
tools/qa/qa_kettle_capture.gd
tools/qa/qa_lantern_children.gd
tools/qa/qa_look.gd
tools/qa/qa_look_play.gd
tools/qa/qa_meadow_perf.gd
tools/qa/qa_meadow_return.gd
tools/qa/qa_mechanics.gd
tools/qa/qa_mix_margin.gd
tools/qa/qa_moonribbon_capture.gd
tools/qa/qa_opening_loop.gd
tools/qa/qa_peaks_spire_capture.gd
tools/qa/qa_physical_tour.gd
tools/qa/qa_player_anim.gd
tools/qa/qa_player_run_still.gd
tools/qa/qa_playthrough_a.gd
tools/qa/qa_playthrough_b.gd
tools/qa/qa_playthrough_c.gd
tools/qa/qa_pond_chase.gd
tools/qa/qa_presentation.gd
tools/qa/qa_probe_grove_letters.gd
tools/qa/qa_probe_island_meshes.gd
tools/qa/qa_probe_layers.gd
tools/qa/qa_probe_plates.gd
tools/qa/qa_probe_rim.gd
tools/qa/qa_probe_terrain.gd
tools/qa/qa_probe_tree_meshes.gd
tools/qa/qa_ray_regions.gd
tools/qa/qa_region_tour.gd
tools/qa/qa_return_of_light.gd
tools/qa/qa_return_stills.gd
tools/qa/qa_return_visibility.gd
tools/qa/qa_returns_walk.gd
tools/qa/qa_rock_kit.gd
tools/qa/qa_rock_scene_stills.gd
tools/qa/qa_rock_sizes.gd
tools/qa/qa_rock_wide_stills.gd
tools/qa/qa_route_perf.gd
tools/qa/qa_scene_dump.gd
tools/qa/qa_second_run.gd
tools/qa/qa_storysong_stage_capture.gd
tools/qa/qa_third_person_perf.gd
tools/qa/qa_third_person_reticle.gd
tools/qa/qa_third_person_still.gd
tools/qa/qa_tool_proportions.gd
tools/qa/qa_trunk_map.gd
tools/qa/qa_trunk_probe.gd
tools/qa/qa_trunk_probe2.gd
tools/qa/qa_visual_grove.gd
tools/qa/qa_visual_tour.gd
tools/qa/qa_w09_capture.gd
tools/qa/qa_wishing_lights.gd
tools/qa/qa_words_story_boot.gd
tools/qa/qa_words_story_capture.gd
tools/qa/qa_world_objects.gd
tools/qa/qa_zone_lift_capture.gd
tools/qa/qa_zone_look.gd
tools/qa/shrink_png.gd
```
