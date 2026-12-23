# Piece 545 — cleanups: press tolerance, title start, D26 retest, Wick's bench

23 December 2026. Branch `godot-development`, start HEAD `a5b6f3d` (tree clean). Commits:
`b681d0f` (code + two guards), `c5dc1ee` (stills), `1d55049` (prompt hold only for the
world's prompt update), `e8d5c9f` (no hold while the travel veil owns the hands), `0af356a` (reach memory off
while scenery blocks the aim line), and the record/handoff commit. `godot/VERSION` stays
`godot-alpha.11.75`. No art style, scene structure, quest logic, prompt wording or perf
bar changed.

## Part A — one missed press no longer loses a pickup or a click

**Found.** `explorer.gd` zapped `current_target` only on the exact physics tick a press
was pending (`pending_zap`) and the reticle ray was on a `ZapTarget`. A press made a
moment before the ray landed did nothing, a press made a moment after the target left
the ray did nothing, and `hud.set_prompt("")` cleared the prompt the same frame the
reticle left. Piece 544 saw one swallowed `E` at the D14 sun page lose the pickup.

**Changed (one shared place).** `godot/player/explorer.gd`:
- `const ZAP_TOLERANCE := 0.30` — the one window every click uses (the explorer's aim
  ray is the single path for page pickups, Stage/chest clicks, card and book opens).
- Kept press: a press with no target in reach is kept for `ZAP_TOLERANCE`
  (`zap_buffer`); it comes due as soon as a `ZapTarget` is under the reticle, fires
  that one target once, and is cleared so it never repeats. A second press inside the
  running buffer does not start a second one.
- Reach memory: the last target under the reticle (`zap_reach_target`,
  `zap_reach_left`) stays clickable for `ZAP_TOLERANCE` after it leaves; a press on it
  in that window zaps it, once, and clears it. While scenery stops the aim line
  (`aim_blocked`, piece 491) the memory is cleared and `_zap_target_in_reach()`
  returns null, so a blocked shot never zaps through a slab (`0af356a`).
- `zap_fired` (sound, recoil, `zap_hit`) still fires at press time; `zap_grace_fired`
  lets `meadow.gd`'s hit sound play on the late hit as well. Buffers clear on
  deactivation, grab, beat-look, tool switch.
- What the action does is unchanged: still `ZapTarget.zap()`, still one action per
  press, still `hit.has_meta("whisk")` gating a whisk click.

`godot/ui/hud.gd`: `set_prompt(value, hold := false)` — with `hold` true (only
`meadow._update_prompt` passes it, at all four of its calls), a prompt that clears is
held for `Explorer.ZAP_TOLERANCE` (`prompt_hold_left`, ticked in `_process`) before it
disappears; a new non-empty prompt replaces it at once. A plain `set_prompt("")` still
clears at once, so probes that clear and redraw the prompt through the HUD API see the
old behaviour. Commit `1d55049` made that split: the first cut held on every
`set_prompt("")`, which broke the suite's `finds` entry (`qa_238_secrets`, A and C
prompt-drawn checks read 0 px) because that probe clears the prompt with
`hud.set_prompt("")`; on the old tree those checks pass. With the split,
`qa_238_secrets` is 83 checks / 0 failures (104 s). Commit `e8d5c9f`: a second suite run
(suite 2, stopped at 82 of 98 entries for the clock) showed one failure, `hint_prompt`
(`qa_429_hint_prompt`, 19 checks / 1 failure, "The travel veil hides the crouch prompt"):
with the travel veil up (`_find_hands_owned()`) the world's empty prompt update held the
crouch prompt for the window. The hold is now off while the veil owns the hands;
`qa_429_hint_prompt` 19 / 0 (12 s). `qa_232_prompt` (not a suite entry) `qa_232_prompt` (not a suite entry)
was run as a sanity check: old tree 20 checks / 5 failures, new tree 20 / 3 — the
same two C-still failures on both trees (`the retaken still has the prompt painted`,
`the frame the still was taken on had no card`, plus its own end check): a queued
return-lantern caption comes up during that probe on this tree and is not caused by
this change. Prompt text unchanged.

**Guard** `godot/tools/qa/qa_545_press_tolerance.gd` (Falls save from `qa_544`, live
page targets): 0.30 s constant; a press 0.24 s before the reticle lands (early edge)
takes the sun page; a press 0.06 s after the reticle leaves (late edge) takes the dog
page; the prompt stays up just after stepping out of reach; a press older than the
window does not take the hat page; two early presses take it once and zap it once; no
second zap afterwards; one page in hand, two placed. Counts from the Page `zapped`
signals and quest state.

| run | tree | checks | failures |
|---|---|---|---|
| `build/qa/545-redA2` (old tree `a5b6f3d` + final guard) | `a5b6f3d` | 31 | **13** (exit 1) |
| `build/qa/545-fix5-qa_545_press_tolerance` (final code `0af356a`) | `0af356a` | 32 | **0** (exit 0, 23 s) |
| `build/qa/545-fix5-qa_491_3p_aim` (blocked-shot probe, final code) | `0af356a` | 41 | **0** (11 s; red 41/1 in suite 3 before `0af356a`) |

Red failures: no `ZAP_TOLERANCE`; early press loses the sun page (0 zaps); late press
loses the dog page; prompt gone the frame the reticle leaves reach; two early presses
lose the hat page (4 cascades). Green ran one check the red run skipped in its guarded
branch, hence 31 vs 32. Earlier green on `b681d0f`: 32 / 0 (`545-green2`, 24 s).

**Not proven.** Not pressed by hand on a handheld or a real pad; the window (0.30 s)
was chosen, not tuned on hardware. The guard presses via `Input.parse_input_event`
`KEY_E`.

## Part B — Play always leaves the title

**Found.** `meadow._enter()` only hid the title card on the cold-open path
(`cinematic.play()`) or later inside `_begin_play()` after the hidden warm-up
(544 measured 658–816 ms on the seat, longer under load). On a returning save
(3 sunbeams, `opening_ready()` true) a pressed Play sat on the title card for the whole
warm-up, which reads as a dropped press. In headless the warm-up is skipped, so the card
hid at once there.

**Changed.** `godot/world/meadow.gd` `_enter()`: `hud.hide_menu()` first thing, on
every enter path. Title art, layout and wording untouched.

**Guard** `godot/tools/qa/qa_545_title_start.gd`: boots with a returning save (so the
press goes to `_begin_play()`), presses `button.pressed.emit()`, then checks the card
and shade leave within 3 frames, the child reaches control, the card stays gone, the
game marks itself entered. Run headless and windowed.

| run | tree | windowed | headless |
|---|---|---|---|
| `build/qa/545-redB2`, `545-redB2-headless.log` | `a5b6f3d` | 7 checks / **2 failures** (card and shade still up 3 frames after the press; control arrived 69 frames later) | 7 / 0 (headless already hid at once on the old tree) |
| `build/qa/545-greenB2`, `545-greenB2-headless.log` | `b681d0f` | 7 / **0** (control after 68 frames) | 7 / 0 |

Red was taken on the old tree by stashing the four changed game scripts and restoring
them before the green run (see `build/qa/545-redstate.txt`).

**Not proven.** Not clicked by hand with a real mouse in a real window, and not tested
in a hidden console host launch; the guard emits the button's `pressed` signal (it does
not inject a mouse click).

## Part C — D26 retest

`qa_540_prompt_order` on the current tree (Falls save, wheel quest live):
**24 checks / 0 failures, exit 0** — run on `b681d0f` (23 s, `build/qa/545-d26`) and again
on `1d55049` (23 s, `build/qa/545-d26b`). `e8d5c9f` (no hold under the travel veil) and `0af356a` (reach memory off when the line is blocked) came after; the probe was not run again on them (out of clock). At all three spots inside both
the sluice range and the wheel range the pill names the wheel when the reticle is on the
wheel (`✦  Fit paddle 1 to the wheel`), a real Leafwhisk click fits paddle 1, the pill
then reads `✦  Find paddle 2`, and the sluice's own line still shows with the reticle on
the handle. Same count as the packed 11.91 run in 542 (24/0). **D26 is closed** (probe
proof; not a real hand walk).

## Part D — Wick's bench out of the Falls pool water

**Found.** Bench at landmark + (-5.65, 0, 3.35) = world (-5.65, 17.35): pool centred
(-7.6, 16.6), radii 3.3 x 2.4 (rim ratio 1.0), bench centre ratio 0.63, feet in the
water. The "back rail" and "chair stand" are parts of the one `WickBench` mesh (back
board with the ALMOST sign, crank, mug, legs) — there is no separate chair prop in the
code. Neighbour scan within the pool: only the bench (Wick, the pool, and its bank
guard ring are meant to be there). The water was not meant to touch the bench: the
bench's crank is the prop the child works across the water.

**Changed.** `godot/world/adventure/island_runtime.gd`, one offset:
`Vector3(-5.65, 0, 3.35)` → `Vector3(-3.9, 0, 6.1)` = world (-3.9, ground, 20.1), the
bank south-east of the pool. Same facing rule (crank toward the pool), same mesh, no
art, no new prop, no scene change. Re-measured by the scan script: bench rim ratio
1.63 at the centre, nearest corner 1.42 in the scan logs (`scan2.log`/`scan3.log`, which
used a slightly larger 0.78 m half-width footprint box than the real 0.75 m one, so the
real solid corner is at least 1.42; the earlier 1.32 was not reproducible), 5.09 m
from the pool centre, 3.5 m from Wick. Correction (piece 548): 1.32 was wrong. (A first move to (-3.36, 18.39), rim ratio 1.39,
stood in front of Wick and put the bench between camera and Wick; it was never pushed
in that state — the pushed code carries the final offset only.)

**Stills** (`docs/qa/545/stills/`, 1280x720, probe captures from the same two stands):
- `545-wick-bench-before-01-bank.png` — the bench standing in the teal pool.
- `545-wick-bench-after-01-bank.png` — the bench on the grass at the pool's edge, water
  to the right of it.
- `545-wick-bench-before-02-north.png` — from by Wick: bench on the water beside him.
- `545-wick-bench-after-02-north.png` — from the same spot: pool water clear, Wick on
  the bank, bench out of this frame (off to the right).

**Not proven.** Not walked by hand at this spot after the move, and there is no log of
a walk to the bench in this tree's evidence (the walk check is
`qa_falls_wheel_capture.gd:55`; see piece 548). The guard ring around the pool is
unchanged (layer 16; the probe scan shows the bench clear of it, 1.42 rim in the scan
logs). Correction (piece 548): 1.32 and the walk claim were wrong.

## Full suite

**Not green — stated plainly.** Three suite runs were made on the 545 tree:

- Run 1 (`build/qa/545-suite`) stopped for the clock and holds **44 entry logs** (one log per entry, not 37): the suite entry `finds` (`qa_238_secrets`) was red (2 failures, A and C prompt-drawn checks read 0 px) because the first prompt hold caught every `set_prompt("")`; `island_hours` was also red, 289 PASS / 1 FAIL ("The bench crank is visible from its ordinary approach"). `finds` fixed in `1d55049`; `qa_238_secrets` re-run standalone 83 checks / 0 failures (104 s).
- Run 2 (`build/qa/545-suite2`) stopped for the clock and holds **86 entry logs** (not 82): two failures, `hint_prompt` (`qa_429_hint_prompt`, 19 checks / 1 failure, "The travel veil hides the crouch prompt") and `island_hours` 289 PASS / 1 FAIL ("The bench crank is visible from its ordinary approach", the same open bench failure as run 3). `hint_prompt` fixed in `e8d5c9f`; re-run 19 / 0 (12 s). Correction (piece 548): the first record said one failure and 37/82 logs.
- Run 3 (`build/qa/545-suite3`, the full run on clean `e8d5c9f`, 03:28 → 03:56 UTC): **SUITE FAILED — entries=98, pass-lines=4125, fail-lines=1, exit=1, 7 scripts failed** (`island_hours`, `aim_491`, `flicker`, `guard_fixture`, `adventure`, `quest`, `quest_campaign`); summary commit `e8d5c9f`, `tree=dirty`.
  - `aim_491` (`qa_491_3p_aim`, 41 checks / 1 failure, "a blocked shot does not zap the target behind the slab"): a real regression from the reach memory — with scenery stopping the line the last target stayed in reach. Fixed in `0af356a`; after the fix `qa_491_3p_aim` 41 / 0 and `qa_545_press_tolerance` 32 / 0 (standalone).
  - `flicker`, `guard_fixture`, `adventure`, `quest`, `quest_campaign`: parse errors on class `Explorer`; the `0af356a` edit was half-applied in `explorer.gd` while those five scripts were starting, which is also why the summary says `tree=dirty`. Not a defect of the final code; not re-run in a full suite for the clock.
  - `island_hours`: 1 failure, "The bench crank is visible from its ordinary approach" (the Falls capture path inside that entry, `qa_falls_wheel_capture` lines 47-59). There is no log of a walk to the bench in this tree's evidence; the probe teleports the explorer 2 m in front of the bench (`island_hours_smoke.gd:313`) and aims at the crank; at the new bench spot the third-person camera 4 m behind that spot sits behind Wick, so the aim ray meets Wick before the crank. Correction (piece 548): the earlier "walk to the bench passes" claim was not backed by any log. **Open, not fixed**: it is a consequence of the Part D move and needs the owner's call (bench spot/facing or the probe's approach).
- Final tree `0af356a`: a full-suite run was not repeated after the tree was clean again (hard stop already passed); the probes that cover the changed code were re-run standalone: `qa_491_3p_aim` 41/0, `qa_545_press_tolerance` 32/0, `qa_238_secrets` 83/0 (on `1d55049`), `qa_429_hint_prompt` 19/0 (on `e8d5c9f`), `qa_540_prompt_order` 24/0 (on `1d55049`).

## Not proven (all parts)

Real handheld and 7-inch screen; any change in game feel or missed-press rate on real
hardware; hand walk of the bench spot and hand mouse click of Play; hidden-console-host
launch of Play; pad and touch input (both use the same aim path, not pressed here); no
art, prompt text, quest logic or perf number measured as changed.
