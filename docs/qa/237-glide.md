# 237 — the sail: a glide she opens with her hands

Piece 237's brief asks for a new traversal move: hold the jump button in the air
and the child opens a paper-boat sail and drifts down slowly, with a little
steering. This note records what the tree already had, what was added, and what
was measured. Every number below comes from a log this piece wrote; the logs are
named beside each table.

State before: `HEAD = origin = 3a5ebaf43c4f9dcce28388dcf9e5f17e4a95c933`,
branch `godot-development`, tree clean.

## 1. The glide was already in the tree; the sail was not

The brief says the model has no glide clip. It has one. Before this piece the
tree already carried:

- `godot/player/explorer.gd`: `gliding`, `GLIDE_FALL = -1.35`,
  `GLIDE_GRAVITY = 5.2`, `GLIDE_CARRY = 7.8`, `GLIDE_MIN_AIR = 0.18`, the
  wind column that outranks the sink, and a 1.12× target speed while gliding.
- `godot/tools/build_player.py:837`, `:953`, `:963`: the `glide` clip and its
  `glide_hold` twin, 24 frames each, in the same nine-plus-nine set.
- Accepted evidence that depends on those numbers: `qa_third_person.gd:98-114`
  (glide opens, clip plays, sink between 0.2 and 4.0 m/s), `qa_wind_lift.gd`
  (the column's climb is measured against the glide's 1.35 m/s sink),
  `movement_feel_smoke.gd:103-105` (a held glide buys more than 1.8× a jump),
  and `docs/qa/165-pad-landing.md` (a pad flight carries her through a glide).

So this piece did **not** retune the glide. Changing `GLIDE_FALL` or
`GLIDE_CARRY` would move the wind column's climb, the pad's 2.5 m margin and
every glide route measured since 161, for a move the child meets in the first
ten minutes. The numbers stayed; what was missing was everything the child
sees and hears, and the proof. Added here:

| what | where |
| --- | --- |
| the sail: three primitives, three shared materials | `godot/player/paper_sail.gd` |
| the sail seated in the free left hand, and the lean and bank | `explorer.gd` `_build_sail()`, `_set_glide_look()` |
| a glide-only steer constant, sharper than the ground | `explorer.gd` `GLIDE_STEER` |
| the wind loop under the voice | `adventure_sound.gd` `glide_wind()` |
| the one-time hint | `hud.gd` `show_hint()`, `meadow.gd` wiring |
| no glide while a beat owns the hands | `explorer.gd` `glide_blocked`, `meadow.gd` `_glide_blocked()` |
| the probe, and its suite entry | `godot/tools/qa/qa_237_glide.gd`, `run_suite.sh` |

## 2. The move's numbers

The constants are the tree's; the measured column is the probe's own log
(`godot/build/qa/237-probe/run-final.log`, three runs, identical).

| thing | constant | measured |
| --- | --- | --- |
| descent while the sail is open | `GLIDE_FALL = -1.35 m/s`, reached at `GLIDE_GRAVITY = 5.2 m/s²` | **1.33–1.37 m/s** sink, `vy = -1.35` every frame |
| forward speed in the air | target `WALK_SPEED × 1.12 = 7.62 m/s`, carry `GLIDE_CARRY = 7.8` | **7.80 m/s** |
| sideways steering, sail open | `GLIDE_STEER = 66 m/s²` (ground 58, plain air 34) plus the sail's carry at 18.7 | **104.1 m/s²** lateral gain over four frames |
| sideways steering, walking | `GROUND_ACCEL = 58 m/s²` | **74.9 m/s²**, same four frames, same axis |
| extra ground from an apex | — | **+6.58 m** (4.18 m plain, 10.76 m sailed) |

A plain fall reaches 7 m/s in under half a second (gravity 16.5 m/s²); the sail
holds her at 1.35 m/s from the frame it opens, so the descent is a fifth of the
fall and constant. The extra ground is not a small margin and the note says so:
from a standing jump's apex the sail carries her **2.6× as far**, which is what
made the pad's guard in 165 necessary in the first place.

**Steering.** `GLIDE_STEER` is new and gated to `gliding`, so nothing on the
ground or in a plain fall changed. The measured lateral gain includes the
sail's own carry (`GLIDE_CARRY` pulled at `AIR_ACCEL × 0.55`), which is why the
air number is 104 and not 66: the two forces pull the same way. The brief asked
for "a little sharper in the air than on the ground"; it was **34 m/s²** before
this piece, lazier than the ground, and it is 66 now.

## 3. The sail

A paper-boat sail on a short stick, in the child's **free left hand**, so the
Starbolt stays in her right:

- **Three primitives**: a 6-sided cylinder stick (0.44 m), a prism sail
  (0.34 × 0.28 m, the same `PrismMesh` the Words paper-boat trophy uses), and a
  small warm prism pennant at the head.
- **Three shared materials**, minted once and held as statics on `PaperSail`:
  cream paper `#fff4de` with 0.26 glow (the trophy's own colour), timber
  `#b0895c`, honey pennant `#ffd489`. No texture, no shader, no new material per
  child: `Scenery.material()` mints a new one per call, so the sail asks for
  three and keeps them.
- **No animation file, no Blender.** The body's `glide` clip does the pose; the
  sail is a mesh in the hand and nothing else.
- **Seated at the hand, held upright.** The sail reads `hand.L`'s position each
  frame and keeps its own upright frame, turned 0.55 rad off her heading so the
  chase camera behind her sees the paper and not only its edge. The first
  attempt parented the sail to the bone itself and the stick lay along the
  swinging arm, flat out to her left like a wing; the stills from that run are
  gone — the probe rewrites its own folder — and the note records the cause
  instead of the picture: a bone turns with the arm, so the sail reads the
  hand's position and keeps its own frame.
- **The lean and bank**: the body eases 0.24 rad forward and banks up to 0.42 rad
  into her sideways speed, so a turn curves the whole child and not just the
  path.
- **Visible only while gliding.** `_set_glide_look()` writes
  `sail.visible = gliding and active` in the same physics frame the state
  changes, and hides it in `set_active(false)` too.

Stills (1280×720, from the probe's own window run,
`godot/build/qa/237-stills/`): `237-01-ground` no sail, `237-02-sail-open` the
sail up at the start of the drift, `237-03-sail-late` twenty frames later,
`237-04-landed` no sail, only the landing dust. All four looked at. At eight
steps (about 6 m) the sail is a pale triangle about 25 px tall against dark
grass and grey stone — readable, not large.

## 4. The three inputs

Each press is a real event on the project's own action: a key event
(`InputEventKey`, physical Space), a pad button event (`InputEventJoypadButton`,
device 0, `JOY_BUTTON_A`, which is what the ROG Ally's XInput pad sends for the
jump action), and a touch press (`InputEventScreenTouch` at the HUD's own jump
button point). Same probe, same save, same spot.

| input | press reaches jump | glide opens | frame it opened | sink | air speed | one glide counted |
| --- | --- | --- | --- | --- | --- | --- |
| keyboard | yes | yes | 30 frames | 1.33 m/s | 7.80 m/s | yes |
| pad | yes | yes | 30 frames | 1.33 m/s | 7.80 m/s | yes |
| touch | yes | yes | 30 frames | 1.36 m/s | 7.80 m/s | yes |

**No new touch button was added.** The HUD already draws a `↑` jump button and
the touch path already sets `jump_hold` while a finger is on it, which is the
same flag the keyboard and pad read. A second button would have been a second
way to do one thing.

## 5. The hint

One line, in the prompt's own badge band:

> `↑  Hold to float down on your sail`

The probe counts 9 space-separated tokens and seven words of text. It fires on
the first fall that has room for it (0.30 s airborne, 0.90 m of ground below,
falling, no sail yet), once a session: `glide_hinted` is set and the signal is
never sent again. The probe measures the second fall and gets no second hint.

**It follows the card, not the timer** — 232's rule. The badge is drawn under
`not caption_card.visible`, the same predicate the prompt uses, and never under
`caption_time`. Two stills prove both directions:

- `237-06-hint-timer-no-card.png`: `caption_time = 3.2`, captions off, card
  hidden, **hint drawn**.
- `237-07-hint-card-up.png`: a card on screen with the timer running, **no hint
  badge** — it returns when the card goes.

While the hint is up it takes the band and the prompt waits, so a child never
reads two lines at once. Starting the glide clears it.

## 6. Rules of use

The sail opens only from `not grounded`, with the jump held, after 0.18 s in the
air, and not while `glide_blocked`. `glide_blocked` is written each frame by
`meadow._update_prompt()` from `_glide_blocked()`: true while the **lantern is
carried** (`star_lantern.carrying`) and while a **travel veil** is up
(`entry_beat`). A beat that pauses her — the opening cinematic, the pause card,
the codex, settings, the developer console — already takes the hand through
`set_active(false)`, which now also closes the sail and its sound on the frame
she loses control. The probe measures that path.

Two of the brief's four cases do not own the hand in this tree, and the note
says so rather than claiming a gate it does not have:

- **The opening arc** is a prompt filter. `meadow._opening_arc()` decides
  whether teacher text is shown; it never deactivates the explorer. Three suite
  entries (`third_person`, `wind_lift`, `movement_feel`) glide inside it, and
  `docs/qa/165-pad-landing.md` relies on a child who has learned to glide during
  it. Blocking it would have changed accepted behaviour and broken them.
- **A caption-driven beat** does not exist as a hand owner. `hud.say()` starts a
  timer and paints a card; the child keeps walking, jumping and steering under
  it, and a tap only advances the line. There is nothing to gate.

No gap, collider, jump height, pad, wind value or route was changed. The only
movement constant touched is `GLIDE_STEER`, which is read only when `gliding`.

## 7. The defect the probe found

The first probe run printed `gliding=true` with `floor=true`: a glide that
reaches the ground at 1.35 m/s never trips the landing block (`fall_speed < -2.0`),
so the sail stayed open and the 1.12× glide speed stayed on while she walked.
That is pre-existing — the glide's own soft landing is why — and it is the one
thing this move must never show. Fixed in `explorer.gd`: any landing frees the
sail (`if was_grounded: gliding = false; glide_time = 0.0`), before the hard-land
block. The probe now checks the first frame after the glide ends and the ground
after it.

## 8. The route, with the move never used

`qa_215_words_route.gd`, 1920×1080, `QA_QUALITY=low`, three runs,
`godot/build/qa/237-route/r1–r3.log`:

| run | fps mean | p99 | ms_max | slow seconds |
| --- | --- | --- | --- | --- |
| 1 | 90.4 | 17.4 ms | 135.4 ms | **0 of 60** |
| 2 | 90.7 | 17.1 ms | 135.6 ms | **0 of 60** |
| 3 | 91.3 | 16.9 ms | 204.7 ms | **0 of 60** |

232's three runs on the same probe read 0/0/0 with 128.0 / 215.7 / 207.5 ms. The
route never presses jump, so this is the same walk with one hidden mesh and one
hidden `Node3D` in the tree.

## 9. Cached returns, all six zones

`qa_219_entry.gd`, `--qa-zone`, 3 rounds, 2 runs per zone, 1920×1050,
`godot/build/qa/237-entry/`. Rounds 2 and 3 are the cached returns; ms to first
frame:

| zone | run 1 | run 2 | worst frame | frames over 100 ms |
| --- | --- | --- | --- | --- |
| meadow | 42.6 / 36.9 | 40.4 / 42.2 | 48.6 | 0 |
| grove | 80.7 / 79.4 | 74.8 / 72.2 | 52.1 | 0 |
| falls | **132.3** / 57.3 | 63.6 / 60.6 | **116.3** | **1** |
| peaks | 60.6 / 54.6 | 67.9 / 71.0 | 60.9 | 0 |
| words | 44.9 / 54.6 | 52.7 / 48.0 | 51.1 | 0 |
| cove | 52.6 / 56.3 | 54.7 / 52.0 | 50.0 | 0 |

**One cached visit out of 24 had a frame over 100 ms**: the Falls, run 1,
round 2 — 116.3 ms, to a first frame of 132.3 ms. Two more runs of the same zone
on the same tree came back clean (57.7/50.4 with worst 58.4, and 59.2/53.3 with
worst 56.7, both 0 over 100), so it is reported as a one-off and not as fixed.
Every other zone's cached returns are 36.9–80.7 ms and every one of them hits
its cache (`CACHE221 hit` at least three times in every log).

## 10. The suite

`run_suite.sh` gained one entry, `glide||tools/qa/qa_237_glide.gd`, so the move
is in the suite from now on. Full suite on the clean tree at `f9d62bc`,
`godot/build/qa/237-suite2/`:

```
suite run 2026-12-13 07:16:43 UTC
commit=f9d62bceab1148f0127822cd742f7e56d5527a7b
tree=clean
entries=70
pass-lines=3162
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Beside 235's 69 entries and 3,109 pass lines: one more entry (the glide) and 53
more pass lines (the probe's own 54, one of which is the still it takes in a
window).

**The first full run of this piece was red**, and the note keeps it: 70 entries,
tree=clean, 3,145 pass lines, 0 FAIL lines, **one script failed**, `meadow_route`
(`exit=1`, no failure count). Its log was never written — Windows' redirect never
opened the file — and the same script run alone on the same tree gave **39
checks, 0 failures, exit 0**. The suite was then run again from the top; the green
run above is that second one, and every one of its 70 entries wrote its log.

## 11. The exported build

`godot/build/windows-11.53d-turn/StarlightHollow.exe`, from
`godot/tools/qa/windows/build.ps1`: **208,486,712 B**, sha256
`d97ac544b4aa9c1b8e70cbb90ceab2b758f3fb092956c32c934b062168556720`, version string
`godot-alpha.11.53` (not bumped, as the brief asked). **Not sealed**: no zip, no
`SHA256SUMS`, nothing moved into a package folder. The 11.52 zip, the 11.53 zip
and every earlier export folder are untouched.

| run | exit | `ERROR` lines | checks |
| --- | --- | --- | --- |
| headless 1 | **0** | 0 | `ok=true`, 37 checks, 0 failures |
| headless 2 | **0** | 0 | `ok=true`, 37 checks, 0 failures |
| headless 3 | **0** | 0 | `ok=true`, 37 checks, 0 failures |
| window 1920×1050 | **0** | 0 | `ok=true`, 38 checks, 0 failures |

The window log is **124 lines** and ends on its own lines — `CACHE234 drop
cached=2 mem_mb=0.0`, then the known `WARNING: 6 ObjectDB instances were leaked
at exit`. The nine stills are 1920×1050 in `godot/build/qa/237-exe/stills/`.

**The close test** is the headless run: the 170 probe travels into the Falls with
the zone cache on, walks both shelf pads and the wind, and quits. Every one of
the three runs returns **0 with zero `ERROR` lines** — 234's fault stays gone
with this piece's new signals and loop in the build.

## 12. What is still not proven

- **Nobody has played this.** Every keyboard, pad and touch press here is an
  injected event on the project's own actions. No real XInput pad, no real touch
  screen, no child has held the button.
- **The sound is wired, not heard.** `glide_wind()` starts a looped noise stream
  on `glide_started` and stops it on `glide_ended`; no one has listened to it, and
  no loudness was measured against the voice. The harness runs with a dummy audio
  driver, so the probe proves the calls, not the mix.
- **The sail's readability is judged by eye** from the chase camera at about 4 m
  in one place, in one window run. There is no still from eight steps, and no
  second camera angle.
- **One cached return was slow**: the Falls' first cached return in the first
  pass had a 116.3 ms frame. Two re-runs of that zone were clean; the cause was
  not traced, and it is not claimed to be fixed.
- **The extra ground is 6.58 m, not a small margin.** The glide already crossed
  more than a jump could before this piece; the 165 pad guard and the wind
  column's perch depend on that, and neither was retuned or re-measured here.
- **The hint is once a session**, not once ever: it is a flag on the explorer,
  not a save key, so it comes back on the next launch. No save key was added.
- **Route and entry numbers are from the editor build**, not from this EXE: the
  only frame timing taken from a shipped binary this piece is the window boot's
  own checks.
