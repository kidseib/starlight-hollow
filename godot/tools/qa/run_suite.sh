#!/usr/bin/env bash
# Headless regression suite runner for Starlight Hollow.
# Usage: tools/qa/run_suite.sh [--fast]
#   --fast  skip the slow full-campaign tests
# Exits non-zero if any script fails or prints a non-zero failure count.
set -uo pipefail

# 689a: parity with tools/qa/windows/qa.ps1 (line 51), which sets this for every
# entry. The marker tells the game a QA runner owns the window, so
# hud._start_window() (piece 259) keeps the project's 1280x720 window (scale
# window_scale 1.1111 on this 1920 px desktop) instead of growing it to the
# display's usable area (1920x1044, window_scale 1.6121), and _snap uses the
# engine grab instead of waiting for an external grabber. Without it a windowed
# entry in the gate ran in a 1920x1044 window: audit594_look and audit606_look
# read 0.1919 deg/px instead of 0.2785 (bar 0.25) and roll_stand missed its
# frame bars (p95 31.5 ms against 22.2 ms) while all three passed in the
# 1280x720 window. Set it to 1 in the environment to keep an external grabber.
export STARLIGHT_QA_GRABBER="${STARLIGHT_QA_GRABBER:-0}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ENGINE="${GODOT:-/workspace/tools/Godot_v4.7.2-stable_linux.x86_64}"
LOG_DIR="${QA_LOG_DIR:-$ROOT/build/qa}"
mkdir -p "$LOG_DIR"

FAST=0
[ "${1:-}" = "--fast" ] && FAST=1

# name|flags|script
TESTS=(
  "slice||tests/slice_smoke.gd"
  "movement||tests/movement_smoke.gd"
  "movement_feel||tests/movement_feel_smoke.gd"
  "game_feel||tests/game_feel_smoke.gd"
  "first_sixty||tests/first_sixty_smoke.gd"
  "collision||tests/collision_smoke.gd"
  "bridge_cross||tools/qa/qa_bridge_cross.gd"
  "lantern_travel||tools/qa/qa_192_lantern.gd"
  "path_lanterns||tools/qa/qa_path_lanterns.gd"
  "meadow_route||tools/qa/qa_meadow_route.gd"
  "ground_sites||tools/qa/qa_ground_sites.gd"
  "rim_wall||tools/qa/qa_rim_wall.gd"
  "crown_density||tools/qa/qa_crown_density.gd"
  "pad_arc||tools/qa/qa_pad_arc.gd"
  "touch_arc||tools/qa/qa_touch_arc.gd"
  "village_stalls||tools/qa/qa_village_stalls.gd"
  "ledge_grip||tools/qa/qa_ledge_beat.gd"
  "bounce_pad||tools/qa/qa_bounce_pad.gd"
  "pad_bed|window|tools/qa/qa_169_pad_bed.gd"
  "north_walk||tools/qa/qa_north_walk.gd"
  "wind_lift||tools/qa/qa_wind_lift.gd"
  "glide||tools/qa/qa_237_glide.gd"
  "wind_glide||tools/qa/qa_glide.gd"
  "roll_stand|window|tools/qa/qa_roll_stand.gd"
  "solid_props742||tools/qa/qa_742_solid_props.gd"
  "wind_puff||tests/wind_puff_smoke.gd"
  "finds|window|tools/qa/qa_238_secrets.gd"
  "reachability||tools/qa/qa_327_reach.gd"
  "third_person||tools/qa/qa_third_person.gd"
  "collision_audit||tests/collision_audit.gd"
  "warmup_targets||tests/warmup_targets_smoke.gd"
  "zone_lift||tests/zone_lift_smoke.gd"
  "close_clean||tools/qa/qa_234_close_clean.gd"
  "character_beats||tests/character_beats_smoke.gd"
  "lesson_conversion||tests/lesson_conversion_smoke.gd"
  "hollow_chapter||tests/hollow_chapter_smoke.gd"
  "old_save||tests/old_save_smoke.gd"
  "bridge_lantern||tests/bridge_lantern_save_smoke.gd"
  "w09_setpieces||tests/w09_setpieces_smoke.gd"
  "facing||tests/facing_smoke.gd"
  "art_style||tests/art_style_smoke.gd"
  "island_hours||tests/island_hours_smoke.gd"
  "arrival_view||tests/arrival_view_smoke.gd"
  "music||tests/music_smoke.gd"
  "audio_mix||tests/audio_mix_smoke.gd"
  "hit_miss||tools/qa/qa_492_hit_miss_guard.gd"
  "voice_channel||tools/qa/qa_voice_channel.gd"
  "narration||tests/narration_smoke.gd"
  "narration_lifecycle||tests/narration_lifecycle_smoke.gd"
  "opening||tests/opening_smoke.gd"
  "opening_quiet||tests/opening_quiet_smoke.gd"
  "quest_pad_body||tests/quest_pad_body_smoke.gd"
  "progression||tests/progression_smoke.gd"
  "lesson_retry||tests/lesson_retry_smoke.gd"
  "puzzle_variety||tests/puzzle_variety_smoke.gd"
  "lesson_budget||tests/lesson_budget_smoke.gd"
  "physical_lessons||tests/physical_lessons_smoke.gd"
  "input_remap||tests/input_remap_smoke.gd"
  "caption_layout||tests/caption_layout_smoke.gd"
  "camera_collision||tests/camera_collision_smoke.gd"
  "prompt_contrast||tests/prompt_contrast_smoke.gd"
  "moving_targets||tests/moving_targets_smoke.gd"
  "voice_library||tests/voice_library_smoke.gd"
  "voice_preload||tests/voice_preload_smoke.gd"
  "hub_lifecycle||tests/hub_lifecycle_smoke.gd"
  "developer_console||tests/developer_console_smoke.gd"
  "storage_paths||tests/storage_paths_smoke.gd"
  "storage_recovery||tests/storage_recovery_smoke.gd"
  "parent_gate||tests/parent_gate_smoke.gd"
  "settings_pad_touch||tools/qa/qa_197_settings.gd"
  "keys_pad_b_cancel_and_close||tools/qa/qa_199_keys.gd"
  "honey_personality||tests/honey_personality_smoke.gd"
  "mystery_trail||tests/mystery_trail_smoke.gd"
  "story_flags||tests/story_flags_smoke.gd"
  "finale||tests/finale_smoke.gd"
  "version_stamp||tests/version_stamp_smoke.gd"
  "story_protection||tools/qa/qa_404_story_protection.gd"
  "story_gaps||tools/qa/qa_406_story_gaps.gd"
  "parked_clip_guard||tools/qa/qa_408_parked_clip_guard.gd"
  "hint_prompt||tools/qa/qa_429_hint_prompt.gd"
  "speech_gaps||tools/qa/qa_434_speech_gaps.gd"
  "animations||tools/qa/qa_435_animations.gd"
  "look_cuts||tools/qa/qa_441_look_cuts.gd"
  "words_lines||tools/qa/qa_443_words_landmarks.gd"
  "look_cuts_2||tools/qa/qa_444_look_cuts_2.gd"
  "look_cuts_3||tools/qa/qa_445_look_cuts_3.gd"
  "child_model||tools/qa/qa_448_child_model.gd"
  "hero_tools||tools/qa/qa_450_hero_tools.gd"
  "mossy_puff||tools/qa/qa_453_mossy_puff.gd"
  "zone_puffs||tools/qa/qa_454_zone_puffs.gd"
  "aim_491|window|tools/qa/qa_491_3p_aim.gd"
  "hub_clarity||tools/qa/qa_490_hub_guard.gd"
  "first_guide|window|tools/qa/qa_495_first_guide.gd"
  "zone_flow||tools/qa/qa_493_zone_flow.gd"
  "look_flicker|window|tools/qa/qa_489_look_flicker.gd"
  "loading_splash|window|tools/qa/qa_494_loading_splash.gd"
  "flicker||tools/qa/qa_458_flicker.gd"
  "windperch611||tools/qa/qa_611_windperch.gd"
  "guard_fixture||tools/qa/qa_360_fixture_unguarded.gd"
  "audit574_a2|window|tools/qa/qa_574_a2_gone_target.gd"
  "audit574_a3|window|tools/qa/qa_574_a3_chirp_replaces_chirp.gd"
  "audit574_a5|window|tools/qa/qa_574_a5_seed_aim_redirect.gd"
  "audit574_a6|window|tools/qa/qa_574_a6_hold_timebase.gd"
  "audit576_b3|window|tools/qa/qa_576_b3_chirp_cuts_clip_chain.gd"
  "audit579_aim|window|tools/qa/qa_579_aim_quest_objects.gd"
  "audit579_pointer|window|tools/qa/qa_579_vines_pointer.gd"
  "audit581_hud|window|tools/qa/qa_581_hud_legibility.gd"
  "audit581_captions|window|tools/qa/qa_581_captions_clear.gd"
  "audit581_book|window|tools/qa/qa_581_book_named_click.gd"
  "audit585_assist||tools/qa/qa_585_assist_line_of_sight.gd"
  "whisk_clicks||tools/qa/qa_534_whisk_clicks.gd"
  "flow_380|window|tools/qa/qa_380_flow.gd"
  "flow_386|window|tools/qa/qa_386_flow.gd"
  "start_control|window|tools/qa/qa_591_start_control.gd"
  "audit593_verbs|window|tools/qa/qa_593_verbs.gd"
  "audit593_r_hint|window|tools/qa/qa_593_r_hint.gd"
  "audit593_splash|window|tools/qa/qa_593_start_splash.gd"
  "audit594_peaks_pad|window|tools/qa/qa_594_peaks_wrong_pad.gd"
  "audit594_look|window|tools/qa/qa_594_look_sensitivity.gd"
  "audit594_contrast|window|tools/qa/qa_594_dusk_contrast.gd"
  "audit599_card|window|tools/qa/qa_599_closing_card.gd"
  "audit599_menus|window|tools/qa/qa_599_desktop_menus.gd"
  "exit_audio||tools/qa/qa_605_exit_audio_leak.gd"
  "audit606_look|window|tools/qa/qa_606_pad_touch_look.gd"
  "ending643|window|tools/qa/qa_643_ending.gd"
)
if [ "$FAST" -eq 0 ]; then
  TESTS+=(
    "adventure|--fixed-fps 60|tests/adventure_smoke.gd"
    "quest|--fixed-fps 60|tests/quest_smoke.gd"
    "quest_campaign|--fixed-fps 60|tests/quest_campaign_smoke.gd"
  )
fi

fail=0
summary=()
# Every run writes its own proof beside its logs, so a later reader never has to
trust a summary line that only ever went to a terminal.
ran=0
pass_lines=0
fail_lines=0
for entry in "${TESTS[@]}"; do
  name="${entry%%|*}"
  rest="${entry#*|}"
  flags="${rest%%|*}"
  script="${rest#*|}"
  out="$LOG_DIR/$name.log"
  # A `window` token in the flags field marks a window-only entry: a probe that
  # reads rendered pixels cannot run under the dummy renderer, so it is started
  # the way qa.ps1 starts a graphical scenario, without --headless. The same
  # token is honoured by godot/tools/qa/windows/qa.ps1.
  windowed=0
  if [[ " $flags " == *" window "* ]]; then
    windowed=1
    flags="${flags//window/}"
  fi
  if [ "$windowed" -eq 1 ]; then
    # shellcheck disable=SC2086
    timeout 900 "$ENGINE" --audio-driver Dummy --resolution 1280x720 \
      --qa-no-focus-pause $flags --path "$ROOT" \
      --script "res://$script" >"$out" 2>&1
  else
    # shellcheck disable=SC2086
    timeout 600 "$ENGINE" --headless --audio-driver Dummy $flags --path "$ROOT" \
      --script "res://$script" >"$out" 2>&1
  fi
  code=$?
  ran=$((ran + 1))
  pass_lines=$((pass_lines + $(grep -c '^PASS' "$out" || true)))
  fail_lines=$((fail_lines + $(grep -c '^FAIL' "$out" || true)))
  failures="$(grep -oE '[0-9]+ failure\(s\)' "$out" | tail -1 | grep -oE '^[0-9]+' || true)"
  # Entries that must leave no engine ERROR line behind. 234: the editor build
  # could leak a cached zone at exit and still return 0, so the exit code alone
  # cannot see it; the leak and the buried sound are both ERROR lines.
  error_lines=0
  case "$name" in close_clean) error_lines=$(grep -c '^ERROR' "$out" || true);; esac
  # guard_fixture (360): the unguarded crash fixture MUST crash and fail loud.
  # The entry passes only when the process exited non-zero, the failure count is
  # at least 1, and the guard's FAIL line is in the log; a guard regression that
  # lets it read ok/exit 0 fails this entry and the suite.
  if [ "$name" = "guard_fixture" ]; then
    if [ "$code" -ne 0 ] && [ -n "$failures" ] && [ "$failures" -ge 1 ] && grep -q "FAIL: the probe reached its own end" "$out"; then
      summary+=("ok   $name (expected loud crash: exit=$code failures=$failures)")
    else
      fail=$((fail + 1))
      summary+=("FAIL $name (guard fixture did not fail loud: exit=$code failures=${failures:-?}) -> $out")
    fi
    continue
  fi
  if [ "$code" -ne 0 ] || { [ -n "$failures" ] && [ "$failures" -ne 0 ]; } || [ "$error_lines" -ne 0 ]; then
    fail=$((fail + 1))
    summary+=("FAIL $name (exit=$code failures=${failures:-?} error-lines=$error_lines) -> $out")
  else
    summary+=("ok   $name${failures:+ ($failures failures)}")
  fi
done

verdict="SUITE PASSED"
status=0
if [ "$fail" -ne 0 ]; then
  verdict="SUITE FAILED: $fail script(s)"
  status=1
fi

# suite-summary.txt: the exit code, the entry count, the PASS and FAIL line
# counts and the commit the suite ran on, saved in this run's own folder.
commit="$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || echo unknown)"
if [ -n "$(git -C "$ROOT" status --porcelain 2>/dev/null)" ]; then
  tree=dirty
else
  tree=clean
fi
{
  echo "suite run $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  echo "commit=$commit"
  echo "tree=$tree"
  echo "entries=$ran"
  echo "pass-lines=$pass_lines"
  echo "fail-lines=$fail_lines"
  echo "exit=$status"
  echo "verdict=$verdict"
} >"$LOG_DIR/suite-summary.txt"

printf '%s\n' "${summary[@]}"
echo "$verdict"
echo "summary $LOG_DIR/suite-summary.txt"
exit "$status"
