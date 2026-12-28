# 647d — the third-person shot's answer follows the reticle dot

Tree: main, branch `godot-development`, start HEAD `8c7f8d2` (647c) + this change.
No VERSION bump, no export, no build. **The full suite was not run** (60-minute cap);
the suite plus build 11.115 is the next piece.

## 1. What was wrong (647c open item)

With 647c, when the camera centre ray hit nothing the head ray ran parallel to it and
touched a box beside or above the dot (audit579_aim 1, audit581_book 1). And when the
centre ray hit a surface that is not a zap target (the ground, a far static body), the
head ray aimed at that hit point swept a band up to 1.6 m below the centre line near the
child and could touch a box the dot was not on (the debug run for 579 showed the camera
hit on a static body at 7.0 m and the head ray hitting the seed on the way; for 581 the
camera hit the ground body `Walkable_col` at 4.7 m and the head ray hit the page post).

## 2. What changed (`godot/player/explorer.gd`, third-person target tick only)

1. The camera centre ray from the chase camera decides what the reticle is on (same
   mask, reach, far end as before: 16.45 m past the head along the centre line).
2. Hit in front of her head, any surface: the shot ray runs from her head to that hit
   point (0.15 m past it). It may cover only that same body. If it reports something
   else (a box beside or above the dot that it sweeps through, a wall before the dot's
   target), the shot is changed to a miss and reads as blocked.
3. Centre ray hits nothing, or only a target behind her head: the shot ray is a 1 cm
   ray from her head and hits nothing. A press at empty sky gets nothing.
4. A surface under the dot that is not a zap target and is nearer than the look focus
   marks the shot blocked (same 0.05 m test as 491, now from the camera hit position).
5. A near miss is left to the near-miss help only: the same cone along her look that
   first person uses (`_assist_target`, unchanged).
6. First person branch untouched.

Kept from 647c: an orb (or any target) between the camera and the child is not a target
and does not switch the near-miss help off. It is zapped by nothing.

## 3. Probe rewording approved by the user (`godot/tools/qa/qa_574_a5_seed_aim_redirect.gd`)

The user approved rewording the three checks that checked the old raw camera ray, as the
probe places its dummy clickable on the camera-to-seed line at 35 % from the camera, i.e.
between the camera and the child. Fixture, dummy, place and all other checks unchanged.
Measured values stay in the log prints.

- `A5 stowed: the raw aim ray does not hit the dummy clickable between the camera and the child (647c)`
  (was: `... hits the dummy clickable before the seed`)
- `A5 whisk: the raw aim ray still does not hit the dummy clickable between the camera and the child (647c)`
  (was: `... still hits the dummy clickable`)
- `A5 whisk: the aim is empty, neither the seed nor the dummy behind her back (%s)`
  (was: `... the aim stays on the clickable under the reticle (%s)`), now checks `current_target == null`
- The probe header comment was updated to the same intent.

## 4. Results (logs in `docs/qa/647d/logs/`)

| probe | launch | result | note |
|---|---|---|---|
| qa_third_person | headless | 54 / 0 | third 0.92, first 0.96; AIM283 gap 0.18097 rad |
| qa_third_person | windowed 1280x720 | 56 / 0 | third 0.92, first 0.96; AIM283 gap 0.17243 rad |
| qa_491_3p_aim | windowed (1920x1044) | 41 / 0 | |
| qa_585_assist_line_of_sight | headless | 20 / 0 | |
| qa_574_a5_seed_aim_redirect | windowed | 11 / 0 | three checks reworded, user approved |
| qa_579_aim_quest_objects | windowed | 21 / 0 | seed sky: ray none, reticle clear, named seed wins, press plants |
| qa_581_book_named_click | windowed | 23 / 0 | beside: ray none, block '', named post wins, press opens |
| qa_492_hit_miss_guard | headless | 36 / 0 | |
| qa_534_whisk_clicks | headless | 59 / 0 | |
| qa_574_a2_gone_target | windowed | 23 / 0 | |

Intermediate step kept in the history: a first version that turned every non-target
centre hit into a miss made audit585_assist red (3: "the centre ray meets the unmarked
cube first (none)") because that probe reads the blocking body from the raw shot ray; the
final rule above (aim at the centre hit for any surface, but only accept that same body)
keeps 585 at 20 / 0. That intermediate log was overwritten by the final run.

## 5. Hand check (`scripts/hand_check_dot_follow.gd`, headless, 12 checks / 0 failures, `logs/hand-dot-follow.log`)

Grove stand beside SqueakPuff1; targets 10 m out in open air (5 cm boxes, 0.4 m lantern);
`FunPickup26` orb 1.55 m behind her head (behind dot -1.55). Third person: the reticle is
put on each point the way a player aims (yaw and pitch nudged until the camera centre
ray passes through it).

- 3P, reticle 12 degrees above a seed: camera hit none, shot ray none, aim target empty;
  press: 0 zaps on that seed, the other targets and the orb.
- 3P, reticle 1.8 m beside a post: camera hit none, shot ray none, aim target empty;
  press: 0 zaps.
- 3P, reticle on a lantern ahead: camera ray hits the lantern, shot ray hits the lantern,
  aim target = lantern (the orb is 1.55 m behind the dot); press: lantern zapped (1),
  orb 0, orb still there.
- 1P, reticle 12 degrees above the seed: shot ray none; press: 0 zaps.
- 1P, reticle 1.8 m beside the post: shot ray none; press: 0 zaps.
- 1P, reticle on the seed: shot ray = the seed; press: seed zapped (1), orb 0.
- The 0.95 m beside and the ground-under-the-dot cases are covered by qa_581_book (green)
  and the seed-sky case by qa_579_aim (green), both on the real book post and Star Seed.

## 6. Not proven / open

- Full 125-entry suite: **not run** (cap). The next build (11.115) is blocked on it.
- The suite-wide effect of the accepted-body rule on other probes is not measured; only
  the probes listed above ran.
- No packed build, no export, no human play.
- 579/581 seed and book probes were run windowed at 1280x720 (the probe opens its own
  1920x1044 window for 491 as before); no headless run of those three.
