# 647f — the sleepy ending card: hand check first, then the island_hours check reworked

Tree: main, branch `godot-development`, start HEAD `529a3df`. No VERSION bump, no export,
no build, no full suite. Game code (`godot/player/explorer.gd`) untouched this turn. Only
`godot/tests/island_hours_smoke.gd` changed (the one failed check and a header comment).

## 1. Hand check first (`scripts/hand_check_sleepy_card.gd`, `logs/hand-*.log`)

Words island, Page Puff story stand (stand at (20, 0, 29), sleepy card at (19, 1, 29),
starry at (20, 1, 29)), third person (the game default), child on the ordinary approach
2.4 m south of the stand at (20, 0, 31), the same spot `island_hours_smoke` uses. The
look is turned the way a player aims: start with the look line on the card, then close the
loop on the real chase camera (measure the angle from the settled camera forward to the
card, add it to yaw and look_pitch, let the camera settle, repeat) until the reticle dot
is on the card; then the game's own target tick runs and a press is made.

| launch | display / window / viewport | dot off axis | aim target | shot ray | aim_blocked | press | checks |
|---|---|---|---|---|---|---|---|
| headless | headless / – / 1152x1152 | 0.008 m | the sleepy card | the sleepy card | false | zapped 1, sleepy ending chosen, page and ending shown | 11 / 0 |
| 1200x690 | Windows / 1920x1010 / 1231x648 | 0.008 m | the sleepy card | the sleepy card | false | zapped 1, sleepy ending chosen, page and ending shown | 11 / 0 |
| 1280x720 | Windows / 1920x1010 / 1231x648 | 0.009 m | the sleepy card | the sleepy card | false | zapped 1, sleepy ending chosen, page and ending shown | 11 / 0 |

- In all three: the camera centre ray hits the sleepy card, the card is on screen and in
  the camera frustum, the shot ray from her head hits the card (`StoryCardTargetMossy`),
  `current_target` is the card, `aim_blocked` is false, the reticle reads clear.
- One press: the card is zapped (1), `chosen` = `grove-story-mossy`, the page and the
  sleepy tableau show, both choice cards leave the stand.
- On this host `--resolution` does not change the window: both windowed runs used a
  1920x1010 window and a 1231x648 viewport (same as the earlier windowed probe runs).
- The card IS reachable in play. No game bug. (The first script version nudged yaw and
  pitch in 2-frame steps and diverged in windowed runs; the final script closes the loop
  on the settled camera, 15-17 steps.)

## 2. The reworked check (`godot/tests/island_hours_smoke.gd`, line 607 area)

Before:

```gdscript
explorer.aim.look_at(mossy_target.global_position, Vector3.UP)
explorer.aim.force_raycast_update()
_check(explorer.aim.get_collider() == mossy_target, "The sleepy ending is visible from the ordinary approach")
```

Now: the probe turns `explorer.rotation.y` and `explorer.look_pitch` (the same fields the
look input writes) with the loop from the hand check, so the chase camera centre ray lands
on the sleepy card, lets the game's own target tick run, and asserts the same check label
with all of these together:

- the shot ray from her head hits the sleepy card (`explorer.aim.get_collider() == card`),
- the reticle picks the card (`explorer.current_target == card`),
- the shot is not blocked (`not explorer.aim_blocked`),
- the camera centre ray hits the card and the card is on screen and in the frustum.

It prints one line of the measured values (`PAGE647F sleepy approach dot_off=… steps=…
cam_hit=… aim_hit=… current=… blocked=… on_screen=…`). The card is not moved, the ray is
not shortened, no tolerance lets a near miss pass, and no extra or removed checks: still
one check with the same label. A header comment at the top of the file says the probe now
aims the way a player aims and why.

## 3. Results (`logs/`)

| run | result |
|---|---|
| `island_hours_smoke.gd` headless | **290 checks, 0 failures**, exit 0; `PAGE647F … dot_off=0.008 steps=14 cam_hit=true aim_hit=true current=true blocked=false on_screen=true` |
| `qa_492_hit_miss_guard.gd` headless | 36 checks, 0 failures |
| `qa_third_person.gd` headless | 54 checks, 0 failures; third 0.92 / first 0.96; AIM283 gap 0.18097 rad |

No `.import` file changed in these runs (no suite `--import` ran).

## 4. Open

- The full suite was not re-run after the probe edit (the user's rule); the rest of the
  suite is unchanged and was green except this check at 529a3df.
- No human play; no packed build.
