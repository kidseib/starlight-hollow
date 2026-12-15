# 331 — First-five-minutes game feel: snap, reward beat, streak, relight, guide

Branch `godot-development`. Start HEAD `83e8202` (the 329 record-slip commit).
Build 11.62 stays sealed: `godot/VERSION` untouched, no export, no seal touched.
No pickups, secrets, zone layout, story lines or save format changed; no input
action added (still 13, no crouch).

## What changed and what the child sees

### 1. The take: snap, flash, sparkles, rising chime
- `godot/world/fun_pass.gd:1124` `_tween_pop`: rises 0.9 m and overshoots scale to
  1.58 / 1.46 / 1.58 in 0.10 s, then shrinks away and hides at ~0.29 s. The old
  smooth rise is gone; the pop still hides before portal travel can fire
  (the 329 `_portal_safe_at` placement and ordering are untouched).
- `godot/world/fun_pass.gd:242` `_build_feel`, `:747` `_take_flash`: four pooled
  additive flash meshes (`FLASH_POOL = 4`), one shown per take at the orb,
  swelling 1.31× (1.47× at streak cap) in 0.16 s and fading by 0.20 s. No node
  is created at take time.
- `godot/world/fun_pass.gd:1187` `_burst`: sparkle count 18 + 3 × streak level
  (clamped 7..40), faster and larger with the streak.
- `godot/world/fun_pass.gd:872` `_chime_stream`, `:902` `_play_chime`,
  `:731` `pickup_answer`: prebuilt 16-bit sine chime streams cached by notes:
  three rising notes for a take, three lower/bright notes for a big orb, five
  higher notes from the 3rd streak take, pitch +0.05 per streak level.
- Evidence (`godot/tests/game_feel_smoke.gd`, headless): orb pop `scale 1.58`
  at 0.12 s, still visible at peak, hidden by 0.29 s; pooled flash visible on
  the first frame; sound asked for: `fun-chime notes=987.8,1318.5,1975.5
  pitch=1.00 dur=0.350 gain=-1.5 player=FunAudio` (big first orb) and on the
  third quick take `fun-chime notes=880.0,1174.7,1568.0,2093.0,2637.0
  pitch=1.10 dur=0.460 gain=-1.5 player=FunAudio` (log in
  `game_feel_smoke` run; 43 PASS / 0 fail).

### 2. Reward beat on the player: flying star and bumping counter
- `godot/ui/hud.gd:756` `prize_flight`: on each `FunPass.prize_taken` the HUD
  starts a star (`✦`) at the orb's screen point (`camera.unproject_position`,
  clamped to the canvas; fallback below centre when off-screen) and arcs it on
  a quadratic curve to the top-right tally in 0.56 s (0.68 s for a big orb).
  Flights are capped at 8; no allocation per frame beyond small dictionaries.
- `godot/ui/hud.gd:776` `_land_star`: the number only increases when the star
  lands (`pickup_tally += 1`), and that same frame sets `tally_bump = 1.0` and
  `tally_flash = 1.0`; `_draw` at `:605` draws the chip growing up to 35% with
  a gold ring expanding out from it, then settling in ~0.3 s.
- `godot/ui/hud.gd:739` `sync_pickup_tally`: tally is reset only on zone change
  and shown only in the three opening zones (`meadow`, `grove`, `words`); the
  save sparkle count and the adventure card counter are unchanged.
- Wiring: `godot/world/adventure/island_runtime.gd:9` signal, `:3650` relay
  from `FunPass`; `godot/world/meadow.gd:3752` `_on_fun_prize` forwards to
  `hud.prize_flight`; `godot/world/meadow.gd:3111` syncs on `_refresh_status`.
- Evidence: smoke checks: 3 takes → `star_flights_started=3`,
  `star_flights_landed=3`, `tally_bumps=3`, `pickup_tally=3`; stills
  `331-star-flight.png` (star in the air) and `331-counter-bump.png` plus
  `331-counter-bump-hud-crop.png` (pill ring at the landing, tally reads 2).
  I looked at both crops: dark round pill, gold rim and expanding gold ring
  overlap, star glyph and the new number.

### 3. Streak cue, readable and short
- `godot/world/fun_pass.gd:26` window 2.5 s, flourish every 3, cap 5. On the
  third quick take the 5-note chime plays at pitch 1.10 and the burst is
  larger (checked 27 particles); `_land_star` at `hud.gd:784` sets
  `"3 in a row!"` for 1.15 s when the third star lands.
- `godot/ui/hud.gd:615` draws the flourish in its own dark pill with a gold
  rim under the tally chip (same fade life), so it stays readable over bright
  sky and grass instead of floating pale text.
- Evidence: smoke `streak==3`, `last_streak>=3`, `streak_text=="3 in a row!"`,
  `streak_timer>0`; stills `331-streak-take.png` (third take popping with
  sparkles), `331-streak.png` and `331-streak-hud-crop.png` (`✦ 3` with gold
  bump ring and `3 in a row!` dark pill). I viewed the full shot and crop:
  open meadow view over the stalls/pond, HUD flourish clear at top right.

### 4. Relight and portal beat
- `godot/world/adventure/zone_lantern.gd:148` `_build_relight_fx`: one golden
  growing ring (`flash_ring`, additive, built hidden once at setup) and one
  20-mote `RelightBurst` `CPUParticles3D` (one-shot, gravity −2.8). `_pay`
  (`:295`) turns both on, boosts glow energy to 1.6× and range to 3.5× during
  the flare, grows the halo 0.55× and lets the pool spread as before.
- `godot/world/adventure/zone_lantern.gd:267` `_hold_step` now calls
  `_pay(true)`. The optional `with_hold` flag lets existing probes that call
  `_pay()` directly keep their camera and timing: they still get the ring,
  burst, sound and portal pulse, but no camera hold. Under
  `reduced_motion`, the ring/burst and camera hold are skipped.
- `godot/world/adventure/zone_lantern.gd:328` emits `relit_beat(zone, opened,
  hold)` after `host.refresh_portals()`; `island_runtime.gd:13`, `:3055` relay
  it with the lantern world position.
- `godot/world/adventure/island_runtime.gd:656` each frame animates a newly
  unlocked portal: `swirl` scales up to 2.15× and back, its `glow_mat`
  emission rises 0.42 → 2.32, `veil_mat` alpha 0.19 → 0.45, over 0.9 s, then
  restores exactly. `:3689` starts the pulse only inside the
  `locked → unlocked` branch of `refresh_portals`; `portal_open_events` and
  `portal_pulses_done` count them.
- `godot/world/adventure/adventure_sound.gd:88` new `"relight"` clip
  `_tone([392.0, 523.25, 659.25, 783.99, 1046.5, 1567.98], 1.35, 0.22, 0.04)`;
  `:363` records `last_effect`/`effect_plays`. `godot/world/meadow.gd:3758`
  `_on_relit_beat` plays it and, only for a real hold (`hold==true`, active,
  not reduced motion), calls `explorer.begin_beat_look(lantern_at +
  UP * 1.72, 1.25)`.
- `godot/player/explorer.gd:1241` `begin_beat_look` / `:1257`
  `cancel_beat_look`; `:637` while holding the beat the explorer ignores
  movement, jump, zap and look input and eases yaw/look_pitch onto the lantern
  (camera lead eases to zero); `active` stays true, so the world keeps
  ticking. Control returns on the same facing after 1.25 s; `meadow.gd:2660`
  cancels the beat on `_travel` so the hold can never leak across a zone.
- Zone voice line: the existing per-zone light line (`moss-light-meadow`,
  “One lantern back. The Grove way is open now.”) still plays through
  `lantern.lit → narrated` on the same relight. No story line was changed.
- Evidence: smoke: `FEEL331 RELIGHT zone=meadow opened=["grove"] hold=true
  sound=relight beat=1.25`, lantern lit, ring visible with alpha 0.85, burst
  visible, `portal_open_events=1`, pulse running, `beat_look_starts=1`,
  `beat_look_time=1.25`, no movement during the first 0.35 s, after 1.45 s
  `beat_look_time=0`, `beat_look_ends=1`, ring hidden, `portal_pulses_done=1`,
  no pulse left, and pressing forward moves the child again. Stills:
  `331-relight-flash.png` (bright ring at the lantern, small sparkles, child
  facing it), `331-relight-beat.png` (larger ring, camera held on the lantern),
  `331-relight-settled.png` (lantern warm and pool spread, ring gone);
  `331-portal-locked.png`, `331-portal-pulse.png` (double gold ring and glow
  swelling round the Grove arch) and `331-portal-open.png` (settled open arch).
  I viewed all six, plus the smoke log line.
- Audio note: every test runs `--audio-driver Dummy`. The code and logs above
  prove which stream/clip was asked to play and when; nothing was heard.

### 5. Diegetic guide when the child stands still
- `godot/world/fun_pass.gd:780` `_mind_guide`, `:840` `_emit_guide`: after
  3.8 s still on the floor (and a 4.5 s cooldown), one 10-mote `GuideSparkles`
  one-shot drifts low along the ground (origin + dir 1.1 m at 0.55 m height,
  slight upward lift, gravity +0.35) toward the nearest untaken orb within
  30 m; when the orbs are gone it targets the next open portal or the dark
  lantern. Never a sky marker; fades out in 0.85 s; skipped under reduced
  motion. A soft two-note 0.410 s `fun-guide-chime` at −9 dB is asked for on
  each pulse.
- Evidence: smoke: on the floor at spawn, `guide_pulses` goes 0→1 after
  4.4 s, `last_sound` = `fun-guide-chime notes=1046.5,1318.51 pitch=1.00
  dur=0.410 gain=-9.0 player=FunAudio`; smoke also shows the guide does not
  fire while moving (only the still test trips it). No dedicated guide still
  was captured (the burst is 0.85 s and low to the ground); the probe log is
  the evidence.

### 6. Motion and flow tuning
- `godot/player/explorer.gd:230-231`: `COYOTE_TIME` 0.18 → 0.20,
  `JUMP_BUFFER_TIME` 0.18 → 0.20 for small hands. `GROUND_ACCEL` (58) and
  `GROUND_FRICTION` (62) stay as they were: a trial 62/66 was reverted because
  it shifted the Falls ledge approach enough that the headless third-person
  camera test clipped the wall (25 hits). Run speed 6.8 m/s, jump
  speed/gravity/apex window, air time and glide constants are unchanged.
- `godot/player/explorer.gd:820`: landing squash grows 0.05/0.10 → 0.065/0.13
  (slightly deeper weight on landing).
- Evidence: `movement_feel_smoke.gd` headless passes 0 failures: top speed
  6.80 m/s, 95% speed in 7 frames, jump apex 1.75 m, air time 1.03 s, coyote
  jump accepted inside 0.20 s at 7.10 m/s, buffered jump accepted, glide
  15.98 m vs 7.70 m normal (≥80% more).

### 7. HUD text and accessibility kept
- `godot/world/meadow.gd:2958-2987`: prompts shortened where they read like a
  worksheet: `"Q  Hold ✦ on the vines"`, `"↑  Catch the sunbeam"`,
  `"↻  Play again"`, `"✦  Plant the star at the tree"`. Device prefixes (`Q`,
  `↑`, `↻`, `✦`) remain so the existing `_device_words` pad replacement still
  works. World sign labels, title labels and their ≥24 px sizing were not
  touched. The touch `✧` button, pad D-pad up aim-puff, the 1.45 m walk-in
  circle (ground-plane) and aimed-puff rule for elevated orbs were not
  changed: `qa_327_reach` below re-verifies them.
- Evidence: smoke prompt check empty at spawn (opening arc hides it, `<60`
  chars); reach probe 126/126; first-sixty unchanged (below).

## Measured frame cost (same probe, same command shape, cache warm)

Probe: `godot/tools/qa/qa_331_perf.gd` (windowed, Low quality, 1920x1080,
vsync off; 1152x648 canvas; idle 1.2 s, three direct takes 0.38 s apart over
3.4 s, real aim-and-hold Meadow lantern relight through the hold and 1.2 s
after; budget 22.2 ms). Command:
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Scenario tools/qa/qa_331_perf.gd -Out build/qa/331/<dir>`.

| Run | Cache line from log | idle (fps / mean / p95 / p99 / max ms / over22) | pickups (fps / mean / p95 / p99 / max ms / over22) | relight (fps / mean / p95 / p99 / max ms / over22) |
|---|---|---|---|---|
| before (`build/qa/331/before/qa_331_perf.log`) | cold=false imported=16385 user_shader_cache=269 | 66.4 / 15.06 / 16.85 / 17.20 / 17.21 / 0 | 64.0 / 15.62 / 17.17 / 18.06 / 18.82 / 0 | 97.9 / 10.21 / 12.50 / 13.22 / 23.40 / 1 (lit frame 110) |
| after (`build/qa/331/after/qa_331_perf.log`) | cold=false imported=16445 user_shader_cache=269 | 53.6 / 18.64 / 20.49 / 21.15 / 21.30 / 0 | 51.5 / 19.44 / 20.86 / 21.11 / 22.90 / 2 | 74.4 / 13.44 / 15.85 / 16.47 / 27.92 / 1 (lit frame 82) |
| same-session control, old game files (`build/qa/331/now-before/qa_331_perf.log`) | cold=false imported=16446 user_shader_cache=269 | 52.2 / 19.14 / 20.76 / 21.29 / 21.31 / 0 | 51.1 / 19.58 / 21.21 / 22.00 / 22.66 / 2 | 74.4 / 13.44 / 16.10 / 16.56 / 26.42 / 1 (lit frame 81) |

Take-frame frames reported by the probe in the after run: `[0:15.1ms,
19:19.9ms, 39:17.5ms]` — no spike on the take frames. The only over-budget
frame in relight is the single lit frame (27.9 ms, a one-off first draw of the
ring/burst at the relight; the old code also had its one-off there at 23.4 ms).
The host itself drifted during the session: the first baseline measured
66/64/98 fps, while the same old files re-run later measured 52/51/74 fps
(control row). Later repeats on the same host read `now-before2`
50.4/48.8/72.8 vs `after3` 49.5/47.3/68.4 and `after4` 49.1/46.2/70.7
(`build/qa/331/after2..4`, `now-before2`): all mean frame rates stayed above
the 45 fps floor, but the host was below the 75 fps aim even for old code in
this session state, and the pickup phase's p99 slipped to 24.56 ms on
`after4` (contemporaneous old-code `now-before2` had 22.53 ms p99 and 11
frames over 22 ms). I did not raise any ceiling to make a run pass; the
numbers are reported as measured.

## Stills (`godot/build/qa/331/stills/`, 1280x720 PNG + `previews/*.jpg`)

Probe `godot/tools/qa/qa_331_stills.gd`, 23 checks / 0 failures.
Captured with one `RenderingServer.frame_post_draw` (no 0.5 s settle), so
effects are in the frame. Every image below was opened and looked at (preview
JPGs for size; two HUD crops also viewed):

- `331-meadow-first-minute.png`: child on the round spawn glow looking down
  the dirt path; orbs, stalls, arch, pond and trees ahead; HUD shows only the
  control strip at the bottom, no worksheet prompt, no tally yet.
- `331-orb-before.png`: aimed at a large glowing orb over the path, other orbs
  and stalls behind; HUD has no tally yet; existing `Puff the wind here` hint
  strip is up from the earlier wind prop.
- `331-orb-take.png`: the orb is larger and bright yellow-white at the take,
  sparkles start around it, first star flight is live (`STILL331 orb_take
  taken=1 streak=1 shows=1 flight=1`).
- `331-star-flight.png`: sparkle trail over the path, star flying to the
  tally; `hud_tally=1 bump=0.35`.
- `331-counter-bump.png` / `331-counter-bump-hud-crop.png`: tally landing
  (`hud_tally=2 bump=1.00`); crop shows the gold-rimmed dark pill `✦ 2` with
  the expanding gold bump ring around it.
- `331-streak-take.png`: third quick take: bright popping orb with a spray of
  white sparkles over the open meadow; two prior stars already landed.
- `331-streak.png` / `331-streak-hud-crop.png`: `hud_tally=3 bump=1.00
  streak=3 in a row!`; crop shows `✦ 3` with the bump ring and a separate
  dark gold-rimmed pill `3 in a row!`; full shot shows drifting sparkles over
  the meadow, stalls and pond.
- `331-relight-flash.png`: lantern centred, tight bright white-gold ring
  around it, small sparkle motes, tally still `✦ 3`, `beat=1.23`, ring and
  burst on.
- `331-relight-beat.png`: ring expanded wider/brighter around the lantern,
  sparkles rising, camera held on it.
- `331-relight-settled.png`: lantern lit warm with its ground pool spread,
  ring gone; log confirms control returned (`beat_look_time<=0`).
- `331-portal-locked.png`: high QA camera over the rock ring and path toward
  the Grove gate, no gold ring at the gate, `hud_tally=0` in a fresh save.
- `331-portal-pulse.png`: same view with a bright double golden ring and glow
  swelling around the Grove gate mid-relight (`pulse_meta=0.30`,
  `portal_open_events=1`); a bee crosses the foreground.
- `331-portal-open.png`: pulse settled, gate glowing open with bright posts.

I could not photograph the HUD tally on the true first frame of the first-ever
take (the star is still in the air; the pill appears on landing by design), so
the earliest tally pill stills show the count after the first landing.

## Reachability and first sixty seconds (re-run after the pass)

- `qa_327_reach.gd` (`-Out build/qa/331/reach`): `REACH327_SUMMARY
  taken=126/126 failures=0`, 128 checks, 0 failures, 223 s; every row ok=true,
  walk-ins take by walking inside 1.45 m, elevated 24 take only by aimed zap
  (`walk_taken=false aimed=true`), pops 0.895–0.905 m and hide=true, finds
  hold-to-look unchanged. The moved 329 pickups and the pop-before-portal
  guarantee are intact.
- `first_sixty_smoke.gd` headless: `FIRST_SIXTY: seconds=60.00 frames=3600
  reached=38/40 interactions=31 per_minute=31.0 max_gap=4.6`, 0 failures.
  Opening route is unchanged, not worse: `max_gap` is still 4.6 s (was 4.6),
  same reached/interactions, because no pickup, route or layout was touched.
  The new feedback does not add interactions to the density probe.

## Focused test and full suite

- `godot/tests/game_feel_smoke.gd` (new, registered in
  `godot/tools/qa/run_suite.sh` as `game_feel`): headless, `Game feel smoke: 0
  failure(s)`, 43 PASS lines covering takes, flashes/pop, chime logs, streak,
  HUD flights/bumps/tally, idle guide, relight ring/burst/sound/portal pulse,
  camera hold and release, walking again, and prompt length.
- Full suite `build/qa/331/full3/suite-summary.txt` (fresh dir, command
  `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/331/full3`):
  `entries=75 pass-lines=3459 fail-lines=0 exit=0 verdict=SUITE PASSED`, run
  2026-12-15 12:55:29 UTC, start commit `83e8202`, tree dirty (the new piece
  was uncommitted during the gate), 0 failed scripts; the new `game_feel` entry
  is one of the 75. Two earlier full runs (`full`, `full2`) failed only the
  headless `third_person` camera-at-ledge check while the 62/66 acceleration
  trial was in the tree; that trial was reverted, and the headless
  `qa_third_person.gd` pass is 53 checks / 0 failures in the green suite.

## What is not proven
- No child played this; the reaction to the snap, the flying star, the streak
  pill and the relight beat is unmeasured.
- No sound was heard: the suite and probes run the Dummy audio driver. The
  logs/side counters prove the code asked the right clips to play with the
  right notes, pitch, gain and timing, not that they are audible or pleasant
  on the Ally.
- No pad or touch input was exercised on a ROG Ally; touch `✧`, pad D-pad
  up, and the 13 existing actions were left untouched, and the keyboard/aim
  paths were the ones exercised.
- Stills are source-run 1280x720, not the sealed 11.62 build; perf is from
  this host and drifted during the session (control row above), not an Ally
  measurement.
- The idle guide still was not captured (low ground sparkles, 0.85 s); its
  pulse and chime are proven by the smoke log, not by a viewed image.
