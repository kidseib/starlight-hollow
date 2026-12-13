# 255 — the steep-look check audit 254 said we lost

Piece 253 moved the third-person aim check in `qa_third_person.gd` onto a marker
the test made for itself, 2.6 m ahead and 1.2 m up: a look of **−0.093 rad**.
The check still asserted a real hit, but it no longer aimed at anything in the
world and no longer covered a steep look, so a look limit that stops the child
reaching something could not fail it. Audit 254 (item 5) called it
**WEAKENED** and named the honest check that was available.

This piece puts an authored, in-world target back under the look, at a steep
angle both ways, and proves the check can fail. **Test scripts only**: no game
code, no game value, no version string and no build changes.

**State checked first.** `git rev-parse HEAD` and `origin/godot-development` both
gave `c3b447f86f34ab17cafe574dae60653043ee6992`, branch `godot-development`,
`git status --short` empty, `godot/VERSION` = `godot-alpha.11.56`. Build 11.56
stays sealed: nothing was written under `godot/build/windows-11.56-final/` and no
export was cut.

Commands, from the repository root, with
`GODOT=$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe`:

```bash
# the entry alone, headless, as the suite runs it
"$GODOT" --headless --path godot --audio-driver Dummy \
  --script res://tools/qa/qa_third_person.gd

# the probe, on the real GPU window, for the steep stands and the two edges
STARLIGHT_QA_GRABBER=0 "$GODOT" --path godot --audio-driver Dummy \
  --resolution 1920x1080 --script res://tools/qa/qa_255_probe.gd

# the full suite
powershell -NoProfile -ExecutionPolicy Bypass \
  -File godot/tools/qa/windows/qa.ps1 -Out build/qa/255-suite
```

Logs: `docs/qa/255/probe-1-scan.log`, `probe-2-after-pitch-fix.log`,
`third-person-HEAD.log`, `third-person-pre253.log`, `suite-run.log` and
`suite-summary.txt`. Two temporary probes, `qa_255_probe.gd` and
`qa_255_surface.gd`, are deleted before the commit, as 242–254 did.

---

## 1. The aim check aims at its own marker again — FIXED

**What was wrong.** `git diff 570ee50 37629c0` (253) replaced
`_aim_at(stone.global_position)` with a spawned `ZapTarget` box 2.6 m ahead and
1.2 m up, and asserted that the aim found it. 254's suite log shows the line the
entry printed:

```
AIM clean=AimProbe at=(4.199999, 4.990523, 26.6) stand=(4.2, 3.750648, 24.0) look=-0.093 hit=AimProbe
```

The old check aimed at an authored target at look **−1.151**. So the entry kept
a real assertion but lost both properties 254 asked for: **no authored target**,
**no steep look**.

**What I changed** (`godot/tools/qa/qa_third_person.gd`):

- The spawned aim marker and its check are removed. Nothing the entry aims at is
  spawned by the entry any more.
- `_steep_up_look()` — runs in the meadow before the travel to the Falls. The
  target is the **golden bud** (`meadow-sunbeam-root`, the sunbeam's own zap
  collider, found through `game.opening.beams`, so it is named in the content
  data, not by position). She stands on the real ground at `(0.0, 9.0)` — the
  route's own stand from 253 — and the look is **1.2489 rad (71.6°) up**, 15.3 m
  from her head.
- `_steep_down_look()` — runs from the lip of the Falls ledge she has just
  climbed. The target is the **Falls hour stand** (`game.island.hour.target`, the
  island's own hour pedestal), 2.0 m away and the look is **−1.2087 rad (69.3°)
  down**.
- `_look_to()` aims with the look input: one injected mouse step on the measured
  gain, then the heading and pitch closed through `Explorer._look()` — the
  function the mouse handler itself calls (`_input` → `_look`). `_stand_at()`
  puts her on the surface a downward query on the world's collision finds, then
  lets her settle on the floor; it spawns nothing and writes nothing but her
  position.
- Four checks per look: the look reached the angle asked for, the angle is
  steeper than 0.95 rad (so it cannot quietly become a flat check), and the
  ray's **first hit is that target**.

The lines the entry now prints, two runs, headless:

```
STEEP up look=1.2489 hit=@StaticBody3D@1881 target=@StaticBody3D@1881 stand=(0.0, -0.472263, 9.0) at=(0.0, 15.9692, 4.0)
STEEP down look=-1.2087 hit=@StaticBody3D@3569 target=@StaticBody3D@3569 stand=(5.0, 3.210645, 24.4) at=(5.8, 1.4821, 23.5)
QA qa_third_person: 52 check(s), 0 failure(s), 23 s
```

**Proof the check can fail: the pre-253 game code, restored and then put back.**
The look limit regression this piece is about is the code at `570ee50`: the input
ran to 1.32 rad but the aim ray stopped at 0.9 and reached 12 m. I restored those
two files with `git show`, ran the entry, and restored them with
`git checkout --`:

```bash
git show 570ee50:godot/player/explorer.gd > godot/player/explorer.gd
git show 570ee50:godot/player/explorer.tscn > godot/player/explorer.tscn
"$GODOT" --headless --path godot --audio-driver Dummy \
  --script res://tools/qa/qa_third_person.gd
git checkout -- godot/player/explorer.gd godot/player/explorer.tscn
```

Before (`third-person-pre253.log`, exit 1):

```
STEEP up look=1.2489 hit=@StaticBody3D@283 target=@StaticBody3D@1881 stand=(0.0, -0.472263, 9.0) at=(0.0, 15.9692, 4.0)
ERROR: FAIL: the steep up-look finds the golden bud first (<null>)
QA qa_third_person: 52 check(s), 1 failure(s)
```

After (`third-person-HEAD.log`, exit 0):

```
STEEP up look=1.2489 hit=@StaticBody3D@1881 target=@StaticBody3D@1881 stand=(0.0, -0.472263, 9.0) at=(0.0, 15.9692, 4.0)
QA qa_third_person: 52 check(s), 0 failure(s)
```

Read the two `STEEP up` lines together: the look is the same 1.2489 in both,
because the input limit was 1.32 before 253 too. What changed is the **ray**: at
0.9 rad and 12 m it meets another body and `current_target` is null, so the check
fails. That is exactly the fault class audit 254 said the entry had stopped
covering.

**What this proof does not show.** The **down** half passes on the pre-253 code
too. Its target is 2 m away with a 1.9 m tall collider, so a ray shortened by
0.31 rad still meets it. The down check therefore proves the look reaches a steep
down angle and that the first hit is the authored target; it does **not**
discriminate the old aim clamp. The up check is the one that decides pass or fail
on that regression. I also could not find a steeper down target on ground a child
can stand on: every other steep down-look the meadow and the Falls offer starts
on something that is not a walkable place (see below), so a discriminating down
check would need a new stand, not a new aim.

**Stands I looked at and did not use** (surface under each, from
`qa_255_surface.gd`):

```
(0.00, 4.00) y=9.90  body=star_tree_alpha8       the Star Tree canopy, 9.9 m up
(7.07, 17.42) y=0.88 body=VillageStall3 StallCollider  a market stall roof
(8.68, 9.98) y=2.20  a village prop, not a walkable step
```

A steep down-look from the meadow needs 9 m of height, because the target has to
be at least 51° below the head. The only two places that high are the Star Tree
and a stall roof, and neither is a place this piece could show the child stands.
The Falls ledge she climbs is 3.2 m up, which is why the hour stand at its foot
is the one steep down target at a stand she really reaches.

## 2. The aim assist at 16 m — measured, no through-geometry pick

**What 254 flagged.** 253 raised the aim assist's reach from 15 m to 16 m as well
as the aim ray, and its note did not sweep the stations for that (`AIM_REACH` is
used by both). The question is whether a target behind a body or a wall can now
be picked, at any range, when the direct ray is blocked.

**What the code does.** `_assist_target()` casts `PhysicsRayQueryParameters3D`
rays from the aim ray's own start, on mask 11, at offsets of 0.0 / 0.42 / 0.86 /
1.22 m and up to 16 m. Every ray is a first hit, so the assist cannot punch
through a collider — it can only go **around** one within 1.22 m.

**What I measured** (`probe-1-scan.log`). Every live target, one stance per
target in the 12–16 m band where the direct ray's first hit is another body, then
the assist run with the zap flag set:

```
P255 falls assist_occluded_tried=25 assist_through=6      (6 of 25 picked)
meadow ASSIST lines: 10 picked=true, 42 picked=false      (10 of 52)
```

The blockers in the picked cases are narrow: `StallCollider`, `PondRim16`,
`WheelGantryR`, `FallsSteps`, a post, or her own body (`Explorer`). All of them
are inside the 1.22 m lateral cone, so the assist goes round them. A wide wall
does not:

```
P255 meadow WALL open dist=13.41 target=@StaticBody3D@1392 direct=true
P255 meadow WALL assist dist=13.41 blocked_direct=true picked_through=false aim_hit=@StaticBody3D@2156
```

That is an authored target 13.41 m away, a clear direct hit, then a 6 m × 6 m ×
0.2 m wall 4 m along the line: with the wall up, the direct ray is blocked and
the assist does not pick the target. Twice measured, same answer.

**What this does not show.** Two of the five islands were loaded (meadow, Falls); the
other three were not, so their stations were not swept. "Around a thin post" is
recorded as observed behaviour, not judged as a fault: it is the assist doing
what a forgiving aim is for, and it never ignores a collider.

## 3. The camera tilt that `qa_base._pitch_to` reads — FIXED

**What 254 flagged.** Since 253 the chase camera's `rotation.x` carries
`max(look_pitch - 0.9, 0)` of extra tilt. `qa_base._pitch_to()` measured
`camera.rotation.x` and steered the look until *that* matched the wanted angle,
and 19 scripts call it (the audit said 163 scripts read the chase camera; 19 of
them turn the pitch with this helper).

**What I measured** (`probe-1-scan.log`, the bud at 1.2525 rad up):

```
P255 PITCH_TO want_camera=0.9763 camera_x=0.4972 look_pitch=0.9490 aim_hit=@StaticBody3D@283 ok=false
```

`_pitch_to` believed it was close (`camera_x` 0.4972 against its 0.03 band) while
the look was at 0.9490 rad, half a radian short of where the ray had to point, and
the aim missed the bud entirely. A second run settled at 0.8464 with `ok=false`:
the value does not even repeat, because the camera's distance and its tilt both
change as the look rises.

**What I changed** (`godot/tools/qa/qa_base.gd`):

- `_pitch_now()` returns `explorer.look_pitch` — the number the aim ray uses in
  both views — instead of `camera.rotation.x`.
- `_pitch_to()` measures the wanted angle from the point the aim ray starts at
  (her head in third person, the eye in first), and closes on `look_pitch`. It
  keeps **one** injected mouse step, so the mouse chain is still exercised, and
  then closes exactly through `Explorer._look()`; the old loop re-injected
  against a sample that moves with every look and could not settle.

After (`probe-2-after-pitch-fix.log`, same stand, same target):

```
P255 PITCH_TO want_camera=0.9763 camera_x=0.6560 look_pitch=1.2525 aim_hit=@StaticBody3D@1881 ok=true
```

The look now settles exactly on the angle the ray needs (1.2525 rad) and the first
hit is the bud. The injected-only route beside it agrees:
`INJECT want=1.2525 look_pitch=1.2525 ok=true`.

## 4. Where the counts move

`qa_third_person` had **45 checks**. It loses one (the spawned marker) and gains
eight: four for the up-look and four for the down-look (the target exists, the
look reached the angle, the angle is steeper than 0.95 rad, the first hit is the
target). It now runs **52 checks, 0 failures**, twice, headless.

## Suite

`docs/qa/255/suite-summary.txt`:

```
suite run 2026-12-13 20:46:56 UTC
commit=c3b447f86f34ab17cafe574dae60653043ee6992
tree=dirty
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**71 entries, 3,252 pass-lines, 0 fail-lines, exit 0** — the same 71 entries as
249–254, and **7 more pass-lines than the 3,245 they report**. All seven are the
new `qa_third_person` checks (45 → 52; item 4 counts them). Counted back from the
logs, not from the runner: `grep -h "^PASS:" godot/build/qa/255-suite/*.log | wc
-l` gives **3252**, and `FAIL:` gives **0**. No entry log carries a non-zero
`failure(s)` line. `tree=dirty` is this piece's untracked note and logs while the
suite ran; the tracked change is the two test scripts.

The entry this piece changes, from its own suite log
(`godot/build/qa/255-suite/third_person.log`):

```
STEEP up look=1.2489 hit=@StaticBody3D@1881:<StaticBody3D#291420249607> target=@StaticBody3D@1881
STEEP down look=-1.2087 hit=@StaticBody3D@3569:<StaticBody3D#499122192398> target=@StaticBody3D@3569
QA qa_third_person: 52 check(s), 0 failure(s), 24 s
```

The other entry the `qa_base._pitch_to` change can touch, `settings_pad_touch`, is
unchanged at 21 checks and 0 failures; it aims only at menu keys, and no menu key
is above the orbit limit.


## Files

| File | Change |
|---|---|
| `godot/tools/qa/qa_third_person.gd` | the spawned aim marker and its check removed; an authored steep up-look at the golden bud and a steep down-look at the Falls hour stand added, both driven through the look input; `_look_to`, `_stand_at`, `_target_of` helpers |
| `godot/tools/qa/qa_base.gd` | `_pitch_now` and `_pitch_to` follow `explorer.look_pitch` from the aim's own start, and close through `Explorer._look` |
| `docs/qa/255/` | the probe, entry and suite logs |
| `docs/qa/255-third-person-check.md` | this note |

**What is not proven.** No human played this; no pad or touch input was used; no
Windows package was built or booted. The steep-target search loaded two of the
five islands, so the other three were not scanned for steep targets. The down
check is steep and authored but does not discriminate the pre-253 aim clamp (item
1 says why). The `_pitch_to` change affects 19 scripts; the suite is the only
evidence that none of them misbehaves differently, and it is green.
