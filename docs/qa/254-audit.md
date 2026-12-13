# 254 — audit of piece 253

253 changed game code, a HUD ordering rule, and two suite scripts. This piece
proves or disproves its claims from the tree and from real runs. It changes no
game code, no game value, no version string and no build.

**State checked first.** `git rev-parse HEAD` and `origin/godot-development` both
gave `37629ca5e040bede02d222ceab4974870a8cdc05`, branch `godot-development`,
`git status --porcelain` empty. `godot/VERSION` and `godot/project.godot` both say
`godot-alpha.11.56`, and `git diff 570ee50 37629ca -- godot/VERSION
godot/project.godot` is empty, so the version string did not move. Build 11.56
stays sealed: this piece read `godot/build/windows-11.56-final/`, wrote nothing
there and cut no export. `sha256sum -c SHA256SUMS` inside that folder gives
**18 of 18 OK**.

**What 253 changed.** `git diff --name-status 570ee50 37629ca` lists the note,
its logs and stills, and exactly five code files: `godot/player/explorer.gd`,
`godot/player/explorer.tscn`, `godot/ui/hud.gd`,
`godot/tools/qa/qa_third_person.gd`, `godot/tools/qa/qa_197_settings.gd`. No
asset, no version string. 253's probe `godot/tools/qa/qa_253_probe.gd` is not in
the commit and not in the tree, so its numbers cannot be re-run from the tree;
this audit wrote its own probes, `godot/tools/qa/qa_254_audit.gd` and
`qa_254_before.gd`, deleted before the commit.

Commands, from the repository root, with
`GODOT=$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe`:

```bash
STARLIGHT_QA_GRABBER=0 "$GODOT" --path godot --audio-driver Dummy \
  --resolution 1920x1080 --fixed-fps 60 \
  --script res://tools/qa/qa_254_audit.gd -- "$PWD/docs/qa/254"

"$GODOT" --path godot --audio-driver Dummy --resolution 1920x1080 -- \
  --qa-first-five --qa-out="$PWD/docs/qa/254/route-1920x1080" \
  --qa-first-five-budget=180 --data-root=/tmp/slh254-1920
# same at 1152x648, and once with the pre-253 game files (below)

powershell -NoProfile -ExecutionPolicy Bypass \
  -File godot/tools/qa/windows/qa.ps1 -Out build/qa/254-suite
```

The "before" route put `570ee50`'s `explorer.gd`, `explorer.tscn` and `hud.gd`
back with `git show`, ran, and restored them with `git checkout --`; `git status`
after the restore shows only this piece's new files.

Logs: `docs/qa/254/probe-1920x1080.log`,
`probe-before-1920x1080.log`, `route-1920x1080.log`, `route-1152x648.log`,
`route-before-1920x1080.log`, `suite-run.log`, `suite-summary.txt`, and the route
folders' `first_five.json`.

---

## 1. The clamp change — **PROVEN**, with one false sentence

**253's claim.** The aim ray and the chase view moved from ±0.9 to ±1.32, the
camera's orbit stayed at 0.9 for position only, and the view tilts with the look
above 0.9.

**What the code does, exactly** (`git diff 570ee50 37629ca -- godot/player/`):

| place | before | after |
|---|---|---|
| `Explorer._look()` input | `clampf(..., -1.32, 1.32)` | `clampf(..., -LOOK_PITCH_LIMIT, LOOK_PITCH_LIMIT)` = **±1.32, unchanged value** |
| aim ray direction | `clampf(look_pitch, -0.9, 0.9)` | `clampf(look_pitch, -LOOK_PITCH_LIMIT, LOOK_PITCH_LIMIT)` = **±1.32** |
| aim assist ray length | `15.0` | `AIM_REACH` = **16.0** |
| chase **position** offset | `clampf(look_pitch, -0.9, 0.9)` | `clampf(look_pitch, -CHASE_ORBIT_LIMIT, CHASE_ORBIT_LIMIT)` where the constant is **0.9** |
| camera orientation | `look_at(head)` | `look_at(head)` then `rotate_object_local(RIGHT, max(look_pitch - 0.9, 0))` |
| Aim `RayCast3D` | `target_position = (0, 0, -12)` | `(0, 0, -16)` |

So the look input is still 1.32, the aim ray now shares that limit, and the
**camera position path did not change at all** — only the name of its constant,
with the same value. The new code changes only the camera's *orientation*, after
its position is set.

**What I ran.** A windowed 1920x1080 run at `--fixed-fps 60`, on one stand at
`(0, 12)`, with real mouse pixels through `Input.parse_input_event` for the
extremes (`_mouse_move` in `qa_base`). The run reached exactly the limit both
ways:

```
P254 INJECT up look=1.3200
P254 INJECT down look=-1.3200
```

At each input the probe read the game's own aim ray, the chase camera's forward
direction, the camera's height above the terrain under it (`world.height_at`),
its distance from her head, and whether a 0.25 m sphere at the camera overlaps
layer 1. The stand prints below are rounded to whole metres.

```
P254 PITCH up_0.00  look=0.0000 aim=-0.0000 view=-0.4044 d_aim_view=0.4044 cam_y=2.493 cam_above=3.422 cam_from_head=4.448 solid=false
P254 PITCH up_0.45  look=0.4500 aim=0.4500  view=0.0167  d_aim_view=0.4333 cam_y=0.670 cam_above=1.609 cam_from_head=4.405 solid=false
P254 PITCH up_0.90  look=0.9000 aim=0.9000  view=0.3888  d_aim_view=0.5112 cam_y=-0.461 cam_above=0.422 cam_from_head=3.175 solid=false
P254 PITCH up_1.20  look=1.2000 aim=1.2000  view=0.7372  d_aim_view=0.4628 cam_y=-0.517 cam_above=0.355 cam_from_head=2.976 solid=false
P254 PITCH up_1.32  look=1.3200 aim=1.3200  view=0.8638  d_aim_view=0.4562 cam_y=-0.520 cam_above=0.350 cam_from_head=2.941 solid=false
P254 PITCH inject_up  look=1.3200 aim=1.3200 view=0.8649 d_aim_view=0.4551 cam_y=-0.520 cam_above=0.350 cam_from_head=2.935
P254 PITCH inject_down look=-1.3200 aim=-1.3200 view=-1.2349 d_aim_view=-0.0851 cam_y=4.927 cam_above=5.731 cam_from_head=4.431
```

- Up limit: camera **0.350 m above the terrain under it** (0.204 m above the
  ground at her stand: `cam_y −0.520` against the stand at −0.724, which is
  253's own 0.204), **2.94 m** from her head, view **0.8638 rad** up.
- Down limit: camera **5.73 m** above the terrain, **4.43 m** from her head, view
  **1.2349 rad** down.
- First person, the same three samples: aim = view = look at every step
  (`1.3200 / 1.3200`, `0.0000 / 0.0000`, `−1.3200 / −1.3200`, `d_aim_view=0.0000`).

**The camera under the ground or through a wall.** Six stands — the open ground
at `(0, 9)`, `(11, 20)`, `(-17, 2)`, `(-8, 15)`, `(6, 13)`, `(4, 22)` — each held
at look 1.32 for 40 physics frames (240 frames in all), sampling the height above
the terrain and the 0.25 m sphere overlap on every frame:

```
P254 CLEAR stand=(0.0, 0.0, 9.0)   look=1.32 frames=40 below_ground=0 inside_geometry=0 min_above=0.350
P254 CLEAR stand=(11.0, -1.0, 20.0) ... min_above=0.350
P254 CLEAR stand=(-17.0, -2.0, 2.0) ... min_above=0.899
P254 CLEAR stand=(-8.0, -1.0, 15.0) ... min_above=0.350
P254 CLEAR stand=(6.0, -1.0, 13.0)  ... min_above=0.350
P254 CLEAR stand=(4.0, -1.0, 22.0)  ... min_above=0.350
```

No frame under the ground, no frame with the camera inside geometry, minimum
clearance 0.350 m. This is six stands, not every stand on five islands.

**Is the aim ray the same pitch the player sees?** In **third person, no.** The
aim is at the look (1.3200) while the view is at 0.8638: the aim sits **0.456
rad (26.1°)** above the centre of the frame. The 70° frame's half-height is 0.611
rad (35°), so the aim point is on screen, but it is not where the view points;
the offset is 0.404 rad at a level look and 0.511 rad at 0.9. In **first person
yes**: aim = view = look to four decimals. 253's own table shows 1.32 against
0.86, so this is a wording fault in one sentence, not a hidden fault.

**Verdict: PROVEN** for the limit, the separate orbit and the position path; the
sentence "lets the ray arrive where the view points" is **FALSE** for third
person and is corrected inside the 253 note.

**The same stand before and after.** A second, smaller probe
(`qa_254_before.gd`, no reference to any 253 constant so it runs on `570ee50`)
repeated the extremes at `(0, 12)` with the pre-253 game files restored:

```
P254B BOOT ray_len=12.00 third=true
P254B PITCH set_0.00  look=0.0000 aim=-0.0000 view=-0.4044 cam_above=3.422 cam_from_head=4.448
P254B PITCH set_0.90  look=0.9000 aim=0.9000  view=0.3680 cam_above=0.511 cam_from_head=3.094
P254B PITCH set_1.20  look=1.2000 aim=0.9000  view=0.4370 cam_above=0.359 cam_from_head=2.966
P254B PITCH set_1.32  look=1.3200 aim=0.9000  view=0.4439 cam_above=0.351 cam_from_head=2.940
P254B PITCH inject_up  look=1.3200 aim=0.9000 view=0.4449 cam_above=0.350 cam_from_head=2.935
P254B PITCH inject_down look=-1.3200 aim=-0.9000 view=-1.2349 cam_above=5.731 cam_from_head=4.431
```

Two things follow, and they are measurements rather than readings of the diff:

- **The aim ray stopped at 0.9000 for inputs of 1.20 and 1.32 alike**, which is
  the lost top of the look; after the change it is 1.3200.
- **The camera's position did not change at all**: at input 1.32 it is
  `cam_above=0.351 / 2.940 m` before and `0.350 / 2.941 m` after, one settling
  frame apart. The view at that input went 0.4439 → 0.8638. So the change is the
  camera's *orientation*, and only that.

**One note on the 253 table.** Its before column and after column are from
different stands (the before run prints no stand). At `(0, 12)` the before view
is **0.4439**, not 0.4977, and the before camera is **2.94 m** from her head, not
1.466 m — the old run's stand, wherever it was, shortened the camera by more than
a metre. The after table's 0.204 m above ground is the ground at her stand; the
terrain under the camera gives 0.350 m. The substance (the view could not rise
past about 0.44–0.50 and the ray stopped at 0.9) is right; the columns are not a
like-for-like comparison, and the 253 note now says so.

## 2. Reach — **PROVEN in substance**, the "85" wording **FALSE**

**253's claim.** The aim ray went from 12 m to 16 m for a target 16.2 m up; one
target was unreachable, the golden bud at `(0.00, 15.97, 4.00)`, needing 1.249
rad and 15.80 m from the stand at `(0, 0, 9)`; after the change no target is
unreachable.

**The height and the distance, from the tree, not the note.**

```
P254 BUD node=(0.0, 15.95552, 4.0) target=(0.0, 15.9692, 4.0) at=(0.0, 16.0, 4.0)
        stand_ground=(0.0, 0.0, 9.0) from_head=15.824 need_pitch=1.2493
```

- The content entry is `"id": "meadow-sunbeam-root", "kind": "bud", "rise":
  16.2, "at": [0, 0, 4]`, so **16.2 m is the rise above its own ground**; the
  node's world height is **15.9555**, and its zap collider's centre **15.9692**,
  which is 253's 15.97.
- The stand's ground is `−0.49`, the head `0.96`, the bud's centre **15.824 m**
  away and **1.2493 rad** up. 253's 15.80 m and 1.249 rad are right.

**My own scan.** Not 253's script: every `ZapTarget` in the meadow, each tried
against 8 rings (1.5 to 15.5 m) × 24 compass stances on the game's own terrain
height, with a first-hit ray on the aim mask (3), at the old limits (pitch ≤ 0.9,
ray 12 m) and the new ones (pitch ≤ 1.32, ray 16 m):

```
P254 SCAN targets=85
P254 REACH targets=85 live=59 disabled=26 unreachable_before=1 unreachable_after=0 newly=1
P254 NEW target=@StaticBody3D@1881 at=(0.0, 16.0, 4.0) stance=(-8.0, -1.0, 6.0) need_pitch=1.1050 dist=17.81
```

- **26 of the 85 are switched off** (`collision_layer = 0`: the practice-ring
  posts, the trail posts, pickup discs) and no ray can hit them from any stance.
  That is why 253's before log could print `ok_0.9=true in_ray=true` for them: it
  tested the line, not a hit.
- **59 are live.** Exactly **one** of them is unreachable at the old limits — the
  bud — and **none** after. Exactly **one** target joined the set: the bud.
- The `dist=17.81` above is the collider's **centre** from that stance; its near
  face is inside 16 m, which is why the 16 m ray meets it.

**The real input path.** From the route's stand, the probe turned with injected
window pixels, raised the look with injected window pixels to the bud, and
pressed E through `InputEventKey`:

```
P254 BUD_ZAP look=1.3200 want=1.2489 target=@StaticBody3D@1881:<StaticBody3D#…>
P254 BUD_ZAP found=true
```

So the bud is woken by a real look-and-zap, not by a direct state write.

**Through geometry.** Every live target my scan accepts is the **first hit** of
the ray from the stance that accepts it, so a target behind anything on layer 1
or 2 cannot be zapped. The same is true of the aim assist: `_assist_target()`
casts `PhysicsRayQueryParameters3D` rays on mask 11 from the aim ray's own start,
so its 1.22 m lateral cone widens the aim but cannot pass through a collider. On
the ledge the aim hits the ledge body before the stone at the true look (253's
`P253DBG … aim_hit=LedgeBody`), which is the same behaviour from the other side:
16 m does not punch through geometry. The risk 253 flagged — that it never swept
the other stations for the longer reach — is now swept **for the meadow**; the
other four islands were not loaded, exactly as 253 says.

**Verdict: PROVEN** for the bud, its height, its pitch and its distance, for the
one target that joined, and for no through-geometry zap. **FALSE** for "every one
of the 85", corrected inside the 253 note.

## 3. The stack — **PROVEN**

**253's claim.** The HUD keeps an open-card stack, the top card closes, control
is held by the card underneath, and Escape was bound to `pause` so it never
reached that path before.

**Code** (`godot/ui/hud.gd`): `open_modals` is appended in open order and each
card's `z_index` is `10 + size`; `_close_top_modal()` walks the array from the
back, skipping hidden entries, and closes the first visible one through
`_dismiss_panel()`; `_close_codex()` returns control only when `open_modals` is
empty; `_close_modal()` shows the pause card only when nothing is left under it
and otherwise focuses the card beneath; `show_menu()` and `hide_menu()` clear the
stack; the cancel test is `ui_cancel`, **or `pause` while `modal_open()`**, or B.

**My run.** Real events through `Input.parse_input_event`: B is an
`InputEventJoypadButton` (JOY_BUTTON_B) press and release, Escape an
`InputEventKey` press and release. The layered state is reached from script, as
253 says it must be, because the child's own inputs cannot make it.

```
P254 STACK codex_only          codex=true  gate=false active=false stack=1 top=codex focus=@Button@2168
P254 STACK codex_b             codex=false gate=false active=true  stack=0
P254 STACK o1_codex_then_gate  codex=true  gate=true  active=false stack=2 top=gate z=11/12 focus=@Button@2194
P254 STACK o1_b                codex=true  gate=false active=false stack=1 top=codex focus=@Button@2168
P254 STACK o1_b2               codex=false gate=false active=true  stack=0 start_card=false
P254 STACK o2_gate_then_codex  codex=false gate=true  active=true  stack=1 top=gate focus=@Button@2194
P254 STACK o2_esc              codex=false gate=false active=true  stack=0 start_card=true
P254 STACK o3_both             codex=true  gate=true  active=false stack=2 top=gate z=11/12
P254 STACK o3_esc              codex=true  gate=false active=false stack=1 top=codex focus=@Button@2168
P254 STACK o3_b                codex=false gate=false active=true  stack=0 start_card=false
```

Reading it in the order the brief asks:

| order | after the press | control | focus |
|---|---|---|---|
| Codex, then gate | both up, `z` 11 / 12, gate on top | held (`active=false`) | gate's button |
| **B with both up** | gate closed, Codex up (`stack=1`) | held | Codex's button |
| one more B | Codex closed, nothing up | **play resumes** (`active=true`), no pause card | none |
| gate, then Codex | **refused**: `codex=false gate=true` | — | gate's button |
| **Escape with both up** | gate closed, Codex up | held | Codex's button |
| one more B | Codex closed | **play resumes** | none |

One behaviour worth writing down: with the gate alone, Escape closes it and the
pause card appears (`o2_esc start_card=true`), because a gate is opened from the
pause card; the next Escape then pauses. That is the pause key acting as the
pause key once nothing is left. No card is ever left over another, and no press
closes a card that is not on top.

**Verdict: PROVEN**, all four orders, the refusal, and play resuming.

## 4. The three sunbeams — **PROVEN**

- **Third sunbeam (the bud).** My real look-and-zap wakes it (`P254 BUD_ZAP
  found=true`), and the route check that failed at `570ee50` passes here: see
  item 6. **PROVEN.**
- **The floating sunbeam.** `content.json` has `"kind": "wisp", "jump": true` for
  `meadow-sunbeam-trail`; `opening_quest.gd` collects a wisp when the player is
  within **2.35 m** of it. The node stands **3.01 m** above the ground under her
  (`P254 SUNBEAM trail at=(6.0, 2.0, 13.0) ground=(6.0, -1.0, 13.0)
  above_body_origin=3.01`), so standing under it is not enough and a jump is; the
  route's check passes at both sizes. It is a proximity collect, not a ray, so
  the look clamp never applied to it. **PROVEN.**
- **The first sunbeam.** With a fresh boot, `rescue_ready=false`, and a direct
  call to the same `collect()` the zap ends in:

  ```
  P254 SUNBEAM first collect hint=true discovered=false
  P254 SUNBEAM first at=(-8.0, 0.0, 15.0) stand=(-8.0, -1.0, 17.0) look=-0.076 dist=2.38 aim_hit=<Object#null>
  ```

  The collect returns the rescue hint and writes nothing, so the refusal is
  `rescue_ready`, not the look. The aim line shows a ray is not even the path
  for this node. The route fails "Holding the Leafwhisk frees Mossy Puff on the
  route" in the same run, which is the cause. **PROVEN** for the reason; the
  Leafwhisk itself is still open.

## 5. The two edited scripts — **one weakened, one honest**

### `qa_third_person.gd` — **WEAKENED (re-pointed)**

The diff, in full:

```diff
-			_aim_at(stone.global_position)
+			# The near stone sits under the lip: its 3.4 m collider tops out
+			# 0.01 m below the ledge top, so the old 0.9 down-clamp grazed that
+			# top corner and a truthful look reaches the ledge body first. …
+			var aim_probe := ZapTarget.new(Vector3(0.6, 0.6, 0.6))
+			aim_probe.name = "AimProbe"
+			game.add_child(aim_probe)
+			var ahead: Vector3 = Basis(Vector3.UP, ex.rotation.y) * Vector3(0, 0, -1)
+			aim_probe.global_position = ex.global_position + ahead * 2.6 + Vector3.UP * 1.2
+			await _frames(2)
+			_aim_at(aim_probe.global_position)
 			await _frames(3)
-			_check(ex.current_target == stone, "the third-person aim finds the ledge stone (%s)" % str(ex.current_target))
+			print("AIM clean=%s at=%s stand=%s look=%.3f hit=%s" % […])
+			_check(ex.current_target == aim_probe, "the third-person aim finds a clean target beside the ledge (%s)" % str(ex.current_target))
+			aim_probe.queue_free()
+			await _frames(2)
```

What changed in substance, not style:

1. **The target is now made by the test.** The old check aimed at an authored
   `ZapTarget` in the world; the new one spawns a `0.6 m` box 2.6 m ahead and
   1.2 m up (a look of `−0.093`). The old look was `−1.151`, a steep down-look.
   The entry still requires a real target within 3.5 m (`_check(stone != null,
   …)`), but it no longer aims at it, so that check is now only a precondition.
2. **The steep look is gone.** The new sample is nearly level. A regression that
   only breaks steep down-aims — the class of fault this piece is about — would
   now pass this entry.
3. It is not a fake: the assertion is real, and my run of the code shows the aim
   at `−0.093` does find the spawned marker. It is also the only look-related
   suite entry.

**Was it needed?** 253's reason is its own probe line: at the true look the ray
meets the `LedgeBody` 0.01 m above the stone's collider top. I could not re-run
that line (the probe is deleted), and my own search at that spot found a
different, live stone. **An honest check is available and I measured it:** a live
authored `ZapTarget` at `(5.80, 0.15, 21.50)` is the first hit from the ground at
`(7.0, −1.06, 23.0)` with look `−0.131`, and from `(4.0, −1.06, 22.0)` with look
`−0.154`:

```
P254 LEDGE ground stand=(7.0, -1.0, 23.0) look=-0.131 aim_hit=@StaticBody3D@1531 target=@StaticBody3D@1531
P254 LEDGE ground stand=(4.0, -1.0, 22.0) look=-0.154 aim_hit=@StaticBody3D@1531 target=@StaticBody3D@1531
```

So the fix should have kept a real target and a clear stance (or asserted the
`LedgeBody` blocker *and* the true look), not replaced the target with a test
fixture. **Verdict: WEAKENED.** It still tests the third-person aim, but less
strictly than before: no authored target, no steep look. The commit that made the
old target fail is the same commit that moved the check.

### `qa_197_settings.gd` — **not weakened (honest fix)**

The diff replaces one frame's focus sample with a bounded wait:

```diff
-	var owner := root.gui_get_focus_owner()
-	var i := 0
-	for child in keypad.get_children(): …
+	for wait in 8:
+		current = -1
+		var owner := root.gui_get_focus_owner()
+		var i := 0
+		for child in keypad.get_children(): …
+		if current >= 0:
+			break
+		await _frames(1)
 	if target < 0 or current < 0:
 		return false
```

It still fails if the keypad never takes the focus, still fails if the focused
key's text is not the digit wanted, and every assertion after it is unchanged. It
does not accept a different focus owner, does not skip a digit and does not
weaken the "reaches the settings screen" check. **Verdict: NOT WEAKENED.** It is
a timing correction for a real one-frame flake, and the bound is 8 frames.

## 6. The numbers — **8 failures PROVEN, "turns 22" FALSE**

**My route runs**, same command and budget 180 at both sizes:

| Run | checks | failures | look_fallbacks | pitch_ceilings | move_fallbacks | teleports | soft_locks | turns | pitches |
|---|---|---|---|---|---|---|---|---|---|
| 1920x1080, `37629ca` | 47 | **8** | 0 | 0 | 0 | 0 | 0 | **24** | 4 |
| 1152x648, `37629ca` | 47 | **8** | 0 | 0 | 0 | 0 | 0 | **22** | 4 |
| 1920x1080, `570ee50` (pre-253) | 47 | **9** | 0 | 0 | 0 | 0 | 0 | 23 | 6 |

The eight failures are the same names at both sizes:

```
The packaged cold open plays its two authored lines
The packaged tree snore and leaf cue fire
Holding the Leafwhisk frees Mossy Puff on the route
The route wakes the first sunbeam
Three sunbeams complete the opening on the route
The route carries all three sunbeams
The Grove arch is open at the end of the route
Handoff: veil 2794 ms (ceiling 2500) at 1920 / 3793 ms at 1152
```

**Each one is present at the pre-253 commit too.** My `570ee50` run has those
eight **and** "The route looks up and wakes the third sunbeam", which passes at
`37629ca`. So the one check 253 changed is the only one that moved, and none of
the other eight is new. 252 reported 11 failures at 1920 and 9 at 1152 on the
same route; my runs give 8 and 8, and the two walking checks 252 saw did not fail
here — the veil and the walking checks move run to run, as 252 itself recorded.

**253's four numbers.** `47 checks`, `8 failures`, `look_fallbacks=0`,
`pitch_ceilings=0`, `move_fallbacks=0` — **PROVEN at both sizes**. "turns 22" is
a 1152 number; at 1920 the same route took 24 injections in my run and 23 before
the change, so it is a run number, not a constant. Corrected inside the 253 note.

**Suite.** 71 entries, **3,245 pass-lines, 0 fail-lines, exit 0**, `SUITE PASSED`
(see the next section).

**Sealed build and version.** `sha256sum -c SHA256SUMS` in
`godot/build/windows-11.56-final/` gives **18 OK, 0 not OK**; `godot/VERSION` and
`godot/project.godot` still say `godot-alpha.11.56`; no file there was written.

## Suite

```
suite run 2026-12-13 20:09:28 UTC
commit=37629ca5e040bede02d222ceab4974870a8cdc05
tree=dirty
entries=71
pass-lines=3245
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`docs/qa/254/suite-summary.txt` is that file. `tree=dirty` is this piece's
untracked note, probes and logs while the suite ran; the tracked change is this
note and the corrections inside the 253 note. **71 entries, 3,245 pass-lines, 0
fail-lines, exit 0 — the same counts as 249, 250, 251, 252 and 253.** No entry
printed a `FAIL` line in any of the 71 logs.

The three entries this piece can touch:

- `third_person` — 45 checks, 0 failures; the re-pointed aim check (item 5)
  prints `AIM clean=AimProbe at=(4.199999, 4.990523, 26.6) stand=(4.2, 3.750648,
  24.0) look=-0.093 hit=AimProbe`. The probe is the test's own box, as the diff
  says.
- `settings_pad_touch` — 21 checks, 0 failures; the bounded focus wait works.
- `parent_gate` — 0 failures, including `PASS: Closing the codex returns to
  play`, the Codex path hud.gd changed.

## Verdict

| Item | 253 says | This audit |
|---|---|---|
| 1. Clamp | aim and view to 1.32, orbit 0.9 for position, view tilts above 0.9 | **PROVEN**; the camera position path is unchanged (0.9 → 0.9); aim and view differ by 0.456 rad in third person and are equal in first; no ground or wall penetration in 240 frames at 6 stands. "the ray arrives where the view points" **FALSE**, corrected |
| 2. Reach | 16 m for a 16.2 m bud, one target gained | **PROVEN** for the bud (15.824 m, 1.2493 rad, woken by real input) and for one gained target; **FALSE** for "every one of the 85" (26 of 85 are switched off), corrected; no through-geometry zap |
| 3. Stack | top card closes, control held, Escape reaches it | **PROVEN** in all four orders, plus the refusal and play resuming |
| 4. Sunbeams | third fixed, floating passes, first refused by the rescue | **PROVEN** |
| 5. Scripts | the ledge test aims a clean marker; the settings test waits | third-person check **WEAKENED (re-pointed to a test-made marker, no steep look)**; settings test **NOT WEAKENED** |
| 6. Numbers | 47 / 8 / 0 / 0 / 0, turns 22, all failures pre-existing | **PROVEN** except "turns 22" (**FALSE**: 24 at 1920 in this run), corrected; every failure present at `570ee50` |

**Anything in 253 that is not true.** Three lines: "every one of the 85 has at
least one clear stance" (26 are switched off), "lets the ray arrive where the
view points" (0.456 rad apart in third person), and "turns 22" as the 1920
count. All three are corrected inside the 253 note with a "Corrected by audit
254" block. The rest of the note matches what I measured.

**Did 253 introduce a new defect?** No defect found in my runs. Two behaviour
changes to watch, both intended: the aim assist now reaches 16 m as well as the
aim ray, so a near miss is forgiven from farther away; and the chase camera's
`rotation.x` now carries the extra tilt, which is the quantity `qa_base._pitch_to`
in 163 scripts watches (the route shows `look_fallbacks=0`, so it did not bite
here). The one real cost is in item 5: a suite entry no longer covers a steep
down-look at an authored target.

**What is not proven.** No human played it; no pad or touch input was used; no
Windows package was built or booted; four of the five islands were not loaded, so
their targets were not scanned; and the 26 switched-off targets are reported as
off, not judged on whether they should be.
