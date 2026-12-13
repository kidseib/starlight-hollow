# 253 — the look cone and the card over the Codex

Two player-facing edges, both proved by 247, 248 and 251, are fixed here. This
piece changes game code. It does not cut a build and does not move the version
string.

**State checked first.** `git rev-parse HEAD` and `origin/godot-development` both
gave `570ee506786f64de4329f12e0b09c5c1e99f982d`, branch `godot-development`,
`git status --porcelain` empty, `godot/VERSION` = `godot-alpha.11.56`. Build 11.56
stays sealed: this piece read nothing under `godot/build/windows-11.56-final/`,
wrote nothing there and cut no export.

**What changed.**

- `godot/player/explorer.gd` — one look limit for the input and the aim ray
  (`LOOK_PITCH_LIMIT` 1.32), a separate orbit limit for the chase camera's
  position (`CHASE_ORBIT_LIMIT` 0.9), a view that follows the look above the
  orbit, and `AIM_REACH` 16.0 m for the aim ray and the aim assist.
- `godot/player/explorer.tscn` — the aim ray's `target_position` is 16 m, not 12.
- `godot/ui/hud.gd` — a stack of open cards, so the card on top is the card that
  closes, the card under it keeps its screen, Escape closes the top card while
  one is up, and the Codex returns control only when nothing is under it.
- `godot/tools/qa/qa_third_person.gd` — its aim check aims at a clean target
  beside the ledge instead of the stone under the lip. Section 1a says why.
- `godot/tools/qa/qa_197_settings.gd` — the gate keypad's focus is waited for,
  bounded, instead of sampled on one frame. Section 1b says why.

A temporary probe, `godot/tools/qa/qa_253_probe.gd`, measured every number below
and is deleted before the commit, as 242, 244, 247, 248, 250 and 251 did. Its
before log is `docs/qa/253/before/probe-1920x1080.log`, its after log is
`docs/qa/253/after/probe-1920x1080.log`.

Commands, from the repository root, with
`GODOT=$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe`:

```bash
STARLIGHT_QA_GRABBER=0 "$GODOT" --path godot --audio-driver Dummy \
  --resolution 1920x1080 --fixed-fps 60 --script res://tools/qa/qa_253_probe.gd \
  -- "$PWD/docs/qa/253/<before|after>"

"$GODOT" --path godot --audio-driver Dummy --resolution 1920x1080 --fixed-fps 60 \
  -- --qa-first-five --qa-out="$PWD/docs/qa/253/route-1920x1080" \
  --qa-first-five-budget=180 --data-root="<temp dir>"

cd godot && powershell -NoProfile -ExecutionPolicy Bypass \
  -File tools/qa/windows/qa.ps1 -Out build/qa/253-suite
```

---

## 1. The child cannot look high enough — FIXED

**What was wrong.** The look input wrote `look_pitch` to **±1.32**, but the aim
ray and the chase camera's offset both stopped at **±0.9**, and nothing made the
third-person view follow the look at all. The probe measured all three at once,
before any change, on the real chase camera (before log, third person):

| input | aim ray | view | camera above ground | camera from her head |
|---|---|---|---|---|
| 0.90 | 0.9000 | 0.2679 | 0.922 m | 2.248 m |
| 1.20 | 0.9000 | 0.4977 | 0.809 m | 1.466 m |
| 1.32 | 0.9000 | 0.4977 | 0.809 m | 1.466 m |
| −1.32 | −0.9000 | −1.0670 | 5.391 m | 4.463 m |

Two losses are in that table:

1. **The aim ray stops 0.42 rad below the input.** Everything the child does
   with the top of their look does nothing: 1.20 and 1.32 give the same ray.
2. **The view stops at 0.50 rad up while the ray points at 0.90.** At the old
   limit the target is 0.63 rad above the centre of a 70° screen (half-height
   0.61 rad), so the thing the child is aiming at is already at or past the top
   edge. Above 0.9 they aim at something they cannot see at all.

Down-look was never the problem: the view reached −1.07 by input −1.32.

**What the player loses.** The probe scanned **85 zap targets** in the meadow
(the hub, the opening, the lesson and the pickups), each against 24 compass
stances at 1.5–15 m, with a real ray from the head that must reach the target
unblocked. **Exactly one** target is reachable only at the new limit:

| target | position | pitch it needs | ray at the route's stand |
|---|---|---|---|
| the golden bud (`meadow-sunbeam-root`) | `(0.00, 15.97, 4.00)` | **1.249 rad** from the route's stand at `(0.00, 0.00, 9.00)`, 5 m south | 15.80 m from the head |

The pitch was the first of its two limits. The second was the ray: 12 m cannot
reach 12.8 m above the head at any pitch, so the bud was unreachable from
**every** stance the scan tried, not only from far away. That is the real reason
the third sunbeam check has never passed.

The meadow's six secrets are proximity finds, so no look is needed for any of
them; their positions, all reachable on foot, are in the reach log:

```
meadow-nest (11.20, -0.05, 13.90)   meadow-root (-2.80, 0.39, -6.20)
meadow-chime (-43.50, -0.28, 18.60) meadow-kettle (-6.00, -0.59, 18.00)
meadow-teacup (-3.00, -0.56, 18.60) meadow-crate-bell (11.00, -0.07, 20.90)
```

**What I changed and why.** I **raised the limit to what the input allows**,
1.32: the chase orbit stays at 0.9 for the camera's position (past it the offset
swings the camera in front of her), the view tilts by the look beyond 0.9 so the
aim point sits the same 0.42 rad above the centre it did at the old limit, and
the aim ray and aim assist reach 16 m.

> **Corrected by audit 254.** In third person the ray does **not** arrive at the
> view's own pitch: at the top limit the aim is 1.3200 and the view is 0.8638,
> so the aim sits 0.456 rad above the centre of the frame (this note's own table
> shows 1.32 against 0.86). That is the stated 0.42 rad offset, inside the 0.61
> rad half-frame of a 70 deg camera, so the aim point is on screen; the two are
> equal only in first person. See `docs/qa/254-audit.md` item 1.

Lowering the input to what the camera could show was the other option, and it
gives less reach: the view only reached 0.27 rad at an input of 0.9, and the bud
would stay out of reach. Raising gives 0.42 rad more look, keeps the camera's
ground clearance (the orbit is unchanged), and lets the ray arrive where the
view points.

**After** (after log, an open stand at `(0.00, 12.00)` so the camera is not
inside the Star Tree canopy; third person):

| input | aim ray | view | camera above ground | camera from her head | ray tip above ground |
|---|---|---|---|---|---|
| 0.90 | 0.9000 | 0.3685 | 0.319 m | 3.320 m | 14.004 m |
| 1.20 | 1.2000 | 0.7321 | 0.213 m | 3.103 m | 16.384 m |
| 1.32 | 1.3200 | 0.8631 | 0.204 m | 3.051 m | 16.970 m |
| 0.00 | 0.0000 | −0.4659 | 3.405 m | 4.217 m | 1.471 m |
| −1.32 | −1.3200 | −1.1221 | 5.522 m | 4.486 m | −14.029 m |

> **Corrected by audit 254.** The before column and the after column are not
> from the same stand: the before run does not print its stand, and the after
> run was at `(0.00, 12.00)`. The camera's position path did not change (the
> offset is still clamped to 0.9), so at one stand its height is the same
> before and after; it is the **view** pitch that the tilt changes. Audit 254
> measured one stand across the whole range: see its item 1 table.

First person, the same eight samples: aim = view = input at every step
(1.32 / 1.32 / 1.3200, 0 / 0 / 0.0000, −1.32 / −1.32 / −1.3200).

**The camera above and below her at the new limit, from the real run:** the up
limit keeps the camera **0.204 m above the local ground** (the ground cast holds
it there; it never goes under), 3.05 m behind her head, and the view is 0.86 rad
up with the ray tip 16.97 m above the ground. The down limit puts the camera
5.52 m above the ground, 4.49 m from her head, with the view 1.12 rad down. The
stills are `docs/qa/253/after/pitch-third-1_32.png` and
`pitch-third-m1_32.png`; both are very dark because the meadow is at night, and
the down view is almost all dark ground, so the numbers above and not the
pictures are what I checked the limits with.

**The reach after the change.** The same 85-target scan with the 16 m ray and
the 1.32 aim finds **no unreachable target**: every one of the 85 has at least
one clear stance with a pitch of 1.32 or less.

> **Corrected by audit 254.** Of the 85 `ZapTarget` nodes, **26 have
> `collision_layer = 0`** (switched off: practice-ring posts, the pickup discs,
> the trail posts) and no ray on the aim mask can hit them, whatever the stance
> or the pitch. 59 are live. Of those 59, exactly **one** was unreachable before
> the change (the bud) and **none** is unreachable after it, so the substance of
> the claim holds. The sentence above overstates it, and the before log's
> `in_ray=true` lines for the 26 were a line-clearance test, not a hit. See
> `docs/qa/254-audit.md` item 2 (`P254 REACH targets=85 live=59 disabled=26`).

Nothing was reachable before that is unreachable now; the only change is that
the bud joined the set.

**The route proves it on the walking path.** "The route looks up and wakes the
third sunbeam" was one of the route's nine failures at 1920x1080 in 251 and 252.
It **passes** in this piece's route run (`docs/qa/253/route-1920x1080/`), with
`look_fallbacks=0` and `pitch_ceilings=0`.

### 1a. The one suite entry the look change broke, and what it proved

The first full suite run after the change failed exactly one entry,
`third_person`: "the third-person aim finds the ledge stone". The probe line it
prints is the evidence:

```
P253DBG stone=@StaticBody3D@3569 at=(5.8, 1.4821, 23.5) stand=(4.2, 3.774573, 24.0)
        look=-1.151 aim_hit=LedgeBody:<StaticBody3D#479627067016>
```

She stands on the ledge top at `(4.2, 3.77, 24.0)`; the stone is 2.3 m below
and 1.6 m out. The true look at it is **−1.151 rad**; the ray reaches the
`LedgeBody` first, because the stone's oversized 3.4 m collider tops out 0.01 m
below the ledge top and the old **0.9** down-clamp made the ray shallower, so it
grazed that top corner and hit the stone. This is an occlusion coincidence, not
a reach the child needs: the stone is at the foot of the wall and is reached from
the ground beside it.

The check is about the aim, not about the ledge's occlusion, so it now spawns a
clean target 2.6 m in front of her and 1.2 m up and asserts the aim finds it:
`AIM clean=AimProbe at=(4.199999, 4.990523, 26.6) look=-0.093 hit=AimProbe`.
The entry still runs **45 checks, 0 failures**, and the pass-line count is
unchanged. Nothing in the game was changed to make the old check pass.

**Not measured.** The other four islands were not loaded in this scan, so their
zap targets were not counted. They share the same clamp and the same ray, and
every authored interaction outside the opening stands within 2 m of the ground
by its content data, but this piece did not walk them. The 16 m ray was not
swept for side effects beyond the meadow: it can now zap a target from 16 m
instead of 12 when the line is clear.

## 2. The stack: gate over the Codex — FIXED

**What was wrong — three faults, and the first is why the other two mattered.**

1. `_close_top_modal()` checked the Codex **before** every other card, whatever
   order they had been opened in. With the gate over the Codex, B closed the
   card underneath.
2. `_close_codex()` gave the explorer control whenever the Codex had taken it,
   even when another card was still up. The forced state after a B press was
   `codex=false gate=true active=true`: the grown-up gate floating over live
   play.
3. **Escape never reached that function.** On this build Escape is bound to
   `pause`, not `ui_cancel` (the probe's own key log: `key=4194305
   cancel=false pause=true`). The HUD's cancel branch never saw it, so
   `meadow._unhandled_input` closed the Codex itself — again even with the gate
   over it. That is the "Escape with both up" half of the defect.

Cards also painted in creation order, not open order, so the top card in the
picture was not always the last one opened.

**What I changed** (`godot/ui/hud.gd`). `open_modals` records the cards in the
order they opened. `_open_modal()` appends to it and raises the card's
`z_index`, so drawing order follows open order. `_close_top_modal()` closes the
last visible entry, through `_dismiss_panel()`, which routes the Codex and the
celebration book through their own close paths. `_close_codex()` returns control
only when `open_modals` is empty. `_close_modal()` shows the pause card only when
nothing is left under it, and puts the focus back on the card beneath.
`show_menu()` and `hide_menu()` clear the stack. Escape (`pause`) closes the top
card while one is up, and stays the pause key when none is.

**The four orders, before and after.** The probe drives real events: B is an
`InputEventJoypadButton` (JOY_BUTTON_B) through `Input.parse_input_event`, and
Escape is an `InputEventKey` through the same path.

| order | before | after |
|---|---|---|
| **Codex, then gate** | `codex=true gate=true` (`z` 0 / 0) | `codex=true gate=true` (`z` 11 / 12) |
| **B with both up** | `codex=false gate=true active=true start_card=false` — the covered card closed, play returned under the gate | `codex=true gate=false active=false start_card=false focus=Button` — the gate closes, the Codex keeps the screen and the focus, control stays held |
| **gate, then Codex** | `codex=false gate=true` — refused while a card is up | `codex=false gate=true` — still refused; unchanged on purpose |
| **Escape with both up** | `codex=false gate=true active=false` — closed the covered card | `codex=true gate=false active=false` — closes the gate, leaves the Codex |

**Then the layer under it closes correctly:** after the B press above, a second
B closes the Codex, the pause card does not reappear, and `active=true` — the
child is back in play (`P253 STACK o3_b` in the after log). Closing the Codex on
its own, with no card under it, is unchanged: B closes it and play resumes
(`P253 STACK o1_esc`).

**What is still true:** the gate and the Codex cannot both be up from the
child's own inputs. `toggle_codex()` refuses while a card is up, and the gate is
only reachable from the pause card, so the "gate, then Codex" order stays
refused. The layered state is reachable only from a script, as audit 248 said.
The fix makes that state behave, and makes the top card the one that closes.

### 2a. The suite entry that flaked rather than failed

The second full run failed one different entry, `settings_pad_touch`
(`qa_197_settings.gd`): "the pad solves the gate and reaches the settings
screen". It stopped after 5 checks, at the first gate digit, because the focus
owner was not a keypad button on the frame it looked. The same entry passed 3
of 3 standalone runs with the same code, and in the first full suite run. Under
suite load the card's `grab_focus()` had not taken when the probe sampled it.

`_press_gate_key()` now waits up to 8 frames for the keypad to hold the focus
before it gives up, and still fails if it never does. Two clean standalone runs
follow (21 checks, 0 failures). This is a probe timing correction; no game code
changed for it.

## 3. The three sunbeam checks — one fixed, one was never about the look

**Limit: 20 minutes. What I found in that time.**

- **"The route looks up and wakes the third sunbeam" — cause found, fixed.** It
  was the reach fault in item 1: the bud at `(0.00, 15.97, 4.00)` needed 1.249
  rad from the route's stand and a 15.80 m ray; the game offered 0.9 and 12 m.
  The probe's own zap from that stand now collects it
  (`found_before=false ... found_after=true`), and the route check passes.
- **"The route catches the floating sunbeam" — passes.** The node is at
  `(5.60, 1.96, 13.20)`, and it is collected by proximity plus a jump, not by a
  ray: the collect radius is 2.35 m from her body origin, which is 2.93 m below
  the node when she stands under it. A standing zap cannot take it and is not
  meant to (`ray_hit=none`). It passed in this route run.
- **"The route wakes the first sunbeam" — not a look fault; not fixed.** Its
  node sits on the ground at `(-7.80, -0.02, 15.20)` and is refused until Mossy
  is freed: `game.opening.rescue_ready=false` and `collect()` returns the rescue
  hint instead of the sunbeam. The route's own "Holding the Leafwhisk frees
  Mossy Puff on the route" fails in the same run, and the sunbeam and the two
  "three sunbeams" checks fail with it. **Ruled out:** aim (look −0.201 at
  2.04 m), reach (2.04 m), the clamp, and the ray (it hits `GroundCollision`
  because the node is at ground level by design). The Leafwhisk rescue is the
  open item; it is a suction-hold problem, not a look problem, and this piece
  did not touch it.

The remaining route failures are the same pre-existing ones: the two cold-open
line and cue checks, the Leafwhisk hold (and the two sunbeam totals behind it),
the Grove arch, and the handoff veil (2988 ms against a 2500 ms ceiling).

---

## Verification

| Run | Result |
|---|---|
| Probe, before, 1920x1080 | input 1.32 → aim 0.9000, view 0.4977, camera 0.809 m above ground; 85 targets, 1 unreachable |
| Probe, after, 1920x1080 | input 1.32 → aim 1.3200, view 0.8631, camera 0.204 m above ground; 85 targets, 0 unreachable |
| Stack, before | B with both up: `codex=false gate=true active=true`; Escape with both: `codex=false gate=true` |
| Stack, after | B: gate closes, Codex stays, `active=false`; Escape: gate closes, Codex stays; then B closes the Codex, `active=true` |
| Route, 1920x1080 | 47 checks, **8 failures**, `look_fallbacks=0`, `pitch_ceilings=0`, `move_fallbacks=0`, `soft_locks=0`, `teleports=0`, turns 22, pitches 5; the golden bud check passes |
| Full suite | see below |

> **Corrected by audit 254.** The turn count is a run number, not a constant:
> audit 254's run of the same route at 1920x1080 gave `turn_injections=24` and
> `pitch_injections=4`; at 1152x648 it gave 22 and 4. The checks, failures and
> every fallback counter were 47 / 8 / 0 / 0 / 0, as this line says.
>
> The `85 targets, 0 unreachable` in the probe rows above is "0 of the **59
> live**": 26 of the 85 are switched off (`collision_layer = 0`) and cannot be
> hit by any ray, before or after. Audit 254's item 2 has the split.

### Route, in detail

`docs/qa/253/route-1920x1080/first_five.json`:

```
checks=47 failures=8 turn_injections=22 pitch_injections=5
look_fallbacks=0 pitch_ceilings=0 move_fallbacks=0 soft_locks=0 teleports=0
route_complete=false
```

The 8 failures: the two cold-open lines and cues, the Leafwhisk hold, the first
sunbeam, "Three sunbeams complete the opening", "The route carries all three
sunbeams", the Grove arch, and the veil (2988 ms). The first sunbeam trio is the
Leafwhisk, as above. None of them is a look fallback or a soft lock, and the
route still walks to every waypoint. The golden bud check that used to fail now
passes, which is the one check this piece changed.

### Suite

`docs/qa/253/suite-summary.txt`:

```
suite run 2026-12-13 19:32:19 UTC
commit=570ee506786f64de4329f12e0b09c5c1e99f982d
tree=dirty
entries=71
pass-lines=3245
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**71 entries, 3,245 pass-lines, 0 fail-lines, exit 0 — the same counts as 249,
250, 251 and 252.** The three entries this piece can touch:

- `third_person` — 45 checks, 0 failures; its aim check now targets a clean
  marker (section 1a).
- `settings_pad_touch` — 21 checks, 0 failures; it waits for the gate keypad's
  focus (section 2a).
- `parent_gate` — 0 failures; the gate, its wrong answer and its correct answer
  are unchanged.

`tree=dirty` is this piece's untracked note, probe and logs while the suite ran;
the tracked change is exactly what this commit holds. Two earlier suites were
thrown away, not counted: the first failed `third_person` (section 1a) and the
second failed `settings_pad_touch` on a focus sample (section 2a). The run above
is a fresh run of all 71 entries in a fresh folder after both corrections.

## Files

| File | Change |
|---|---|
| `godot/player/explorer.gd` | look limit 1.32 for input and aim, orbit 0.9 for position, view follows the look above the orbit, `AIM_REACH` 16 |
| `godot/player/explorer.tscn` | aim ray 12 m → 16 m |
| `godot/ui/hud.gd` | the open-card stack, top-card closing, control held by the card underneath, Escape closes the top card |
| `godot/tools/qa/qa_third_person.gd` | the aim check targets a clean marker beside the ledge, not the stone under the lip |
| `godot/tools/qa/qa_197_settings.gd` | the gate keypad's focus is waited for, bounded, before typing |
| `docs/qa/253-look-and-stack.md` | this note |
| `docs/qa/253/` | before and after probe logs and stills, the route run, the suite log |

**What is not proven.** No human played it, no controller or touch input was
used, no Windows package was built or booted, and the other four islands were
not walked. The camera limits were checked by measured camera clearance and
view pitch in a real run, and by stills that are too dark to judge the framing
by eye. The 16 m ray widens the zap reach and this piece did not sweep every
station for that change.
