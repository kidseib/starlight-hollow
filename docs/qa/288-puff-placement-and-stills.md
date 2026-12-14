# 288 — the puff uses moved clear of the lesson stations, five stills reframed, and the lift measured

Version stays `godot-alpha.11.57`. No build was cut. `godot/VERSION` is unchanged,
and `godot/build/windows-11.57-final/` and
`godot/build/StarlightHollow-ally-11.57.zip` were not opened, re-packed or
re-hashed. `HEAD` was `0da2501` at the start.

Four jobs: move the two puff uses off the lesson stations, fix the market still
framing, fix the WindPerch in the three Falls stills, and measure the puff lift
that 287 never traced.

The aim ray and its 0.50 rad guard, the look clamp, the glide numbers and the
1.03 s jump air time are untouched. No bar was moved.

## 1. The two puff uses moved clear of the lesson ring

**Verdict: both moved, and the separation is measured from the child's own stand
in the game's own chase camera — the nearest lesson station is no longer in the
frame at all.**

287 placed every use 3.6 m out from the first lesson stop of its zone. That is
**4.44 m from the station itself**, inside its footprint: the Falls log and
`falls-count` shared every frame, and the same for the Words bird and
`words-sound`.

| Zone | Prop | Old anchor | Old nearest station | New anchor | New nearest station |
| --- | --- | --- | --- | --- | --- |
| Falls | chain-hung log | (-13.40, 0.41, 19.60) | `falls-count` **4.44 m** | **(-27.00, 0.42, 3.00)** | `falls-count` **17.20 m** |
| Words | paper bird | (-14.40, -0.14, 18.60) | `words-sound` **4.44 m** | **(-27.00, -0.38, 4.00)** | `words-sound` **15.00 m** |

The rule is one authored table in `meadow.gd` (`WIND_USE_AT`); the Meadow keeps
its sunbeam, which is not a lesson stop. The old rule is still there as the
fallback for any zone without an entry, so nothing else moved.

### The two do not share a frame, measured in the game's chase camera

`qa_288_places.gd` stands the child 3.8 m from the use, facing it, lets the chase
camera settle, and asks the camera itself (`is_position_in_frustum`) which lesson
stations are inside the picture. Before, at 287's spot, the station was 9.6 m
away and in the frame. After:

```
PLACE288 zone=falls current=(-27.00, 0.42, 3.00) nearest=falls-count gap=17.20 m
PLACE288 zone=falls current_stand=(-30.78, 0.47, 3.42) current_cam=(-34.54, 3.86, 4.69)
          in_frame=["falls-sub@29.6m", "falls-more@35.0m", "falls-add@51.6m", "falls-order@61.7m"]
PLACE288 zone=words current=(-27.00, -0.38, 4.00) nearest=words-sound gap=15.00 m
PLACE288 zone=words current_stand=(-30.76, -0.40, 4.56) current_cam=(-34.48, 2.99, 5.97)
          in_frame=["words-animals@32.5m", "words-cat@34.5m", "words-rhyme@52.0m", "words-clap@62.1m", "words-dog@55.6m"]
```

In the Falls no station nearer than **29.6 m** is in the frame; in the Words none
nearer than **32.5 m**. The station that used to fill the shot (`falls-count` at
9.6 m) is gone from it.

### Reachable, and on ground the child already has

Both spots answer the probe the same way as the stations' own ground: a ground
height exists (−27 → 0.42 m in the Falls, −0.38 m in the Words), a 0.32 m sphere
where the child's chest would be hits **nothing** (`blocked=0`), and the stand
she puffs from is 3.8 m away — inside the 6.0 m cone with 2.2 m to spare. The
loose props ring the new anchor at 2.6 m, so the things that stir are around the
prop, not around the station.

`288-falls-use-approach.png` and `288-words-use-approach.png` are what she sees
walking in: the log's two stone posts and its beam dead ahead with the
`✧ Puff the wind here` badge up, and behind it, 17 m off, the Counting Falls
frame — one picture, two separate things.

## 2. The market stills

**Verdict: both retaken from the path line and the square reads as a place. The
Star Tree is out of both frames, the stalls and awnings fill the middle, and the
child is a clear figure.**

The prop the audit called a stump face is the **Star Tree** (its trunk is ~2.35 m
across at the foot and `_fit_tree_face` puts the eyes and the smile on it; the
keyhole is its own panel). 11.57 stood the child at (1.2, 12.0) and looked
north-east at (7.6, 5.2), which is a line from the tree's own side of the path,
so its trunk took the left third.

The camera, not the world. The market's layout is untouched — no stall, prop,
pennant or rope moved a millimetre — and the still is the only thing that changed.

| Still | Old stand and look | New stand and look |
| --- | --- | --- |
| `170-07-market-path` | child (1.2, 12.0) → (7.6, 5.2) | child **(6.9, 0.2) → (7.4, 6.6)**, chase camera at (6, 3, −4) |
| `170-08-market-close` | child (3.9, 9.2) → (7.6, 5.4) | child **(6.4, 6.4) → (8.6, 4.6)**, free camera (4.6, 2.2, 9.0) fov 66 |

Both are shot in the Meadow's own daylight, the same light as the 11.57 pair.

**What each shows, opened and checked:**

- `170-07-market-path.png` (697 KB, 1280x720): the child stands on the worn way
  facing north into the square, red-awning stall to the right, the blue-awning
  stall and its lantern behind, a crate and a jar at her feet. The Star Tree is
  behind the stalls and **not in the frame**. Nothing owns a third of the picture.
  The hour is later than the 11.57 frame (violet sky, lit lanterns) because the
  retake ran from the ordinary boot save rather than the 170 run's own light.
- `170-08-market-close.png` (416 KB): the red stall fills the left, the blue stall
  fills the right, their counters, jars and crates run along the bottom, the
  child stands between them with a crate at her feet and the sky shows in the gap
  above. The market is the subject and no single prop takes a third.

## 3. The WindPerch out of the Falls stills

**Verdict: reframed, camera only.** 286 named the cream slab: the `WindPerch`
tower at **(14, 0, 24)**, a 4 x 6 x 4 m stone column 6.4 m to its lip, cream
`#E4CF98`, standing **7.6 m** from the 11.57 still camera. Its fog card and the
`WindColumn` (alpha 0.13) stand in front of it. A 6.4 m cream column at 7.6 m is
a wall, whoever it belongs to.

A camera cannot make a 6.4 m tower disappear at 7 m. It can stand so the tower is
beside or behind the subject. Each frame now does:

| Still | New camera | Where the perch is |
| --- | --- | --- |
| `170-01-meadow-pads-sign` | free camera **12.0, +2.0, 18.0** looking at the north pad, fov 64 | behind the camera and to its left: out of frame |
| `170-02-meadow-sun-wheel-air` | free camera **−1.0, +2.6, 25.5** looking at the pad, fov 66; the ride is the game's own pad launch, caught near its top (3.93 m up) | 7 m behind the pad: a cream column in the background |
| `170-03-falls-wide` | free camera **−4.0, +9.0, 20.0** looking at the shelf, fov 74 | centre-right, one pale structure among several, not the frame's subject |

**What each shows, opened and checked:**

- `170-01-meadow-pads-sign.png` (648 KB): the child centre, facing the two leaf
  pads with the "Sunbeam Meadow" sign up to the left and the hour stand behind
  her; the pad, the numbered stone, the brine and the way in. The tower is not in
  the frame. This is the strongest of the five.
- `170-02-meadow-sun-wheel-air.png` (635 KB): the child clearly in the air over
  the north pad, the sun-wheel frame left, the shelf and its plinth behind. The
  cream tower stands centre-right as a background column with its lamp on top —
  still visible, because it is only 7 m behind the pad, but it is scenery now and
  the flight is the subject.
- `170-03-falls-wide.png` (686 KB): the whole Falls in one wide frame — the shelf
  and its plinth centre, the hour stand, both pads, the sun-wheel frame bottom
  left, the child on the stone way at the right. The tower stands centre-right.
  Weakness kept: at this angle it is still a pale column near the middle, and a
  camera-only fix cannot do better without hiding the shelf behind it.

The retakes are `godot/build/qa/288/stills3/` and are copied here. The packaged
still script `godot/world/qa_170_build.gd` still holds the 11.57 stands, so the
next build would shoot the old frames; the new stands are recorded here and in
`qa_288_stills.gd` and were not ported into the packaged script in this piece.

## 4. The puff lift, measured

**Verdict, with numbers: the lift adds 1.772 m above the jump's own apex and
2.20 s of air time. A second puff in the same air time does nothing. The lift
frame costs 42.5 ms against a 16.9 ms mean frame. The value is right for its
purpose and was not changed.**

`qa_288_lift.gd`, windowed and traced, on the Meadow's own ground, one jump at a
time from a standstill:

| Measure | Plain jump | Jump + one puff at the apex |
| --- | --- | --- |
| rise above the start | **2.794 m** | **4.566 m** |
| air time | 1.33 s | 2.20 s |
| velocity when the puff landed | — | apex 0.223 m/s → **5.600 m/s** |
| lifts | 0 | **1** |

**Height above the jump apex: 1.772 m** (4.566 − 2.794). 287's note said "about a
metre"; the measured value is 1.77 m, because the lift is applied at the apex and
the game's own apex gravity (0.58 × 16.5) floats the second rise as well.

**Total height reached: 4.566 m above the ground she jumped from.**

**Second puff in the same air time:** six frames after the lift, at 4.693 m/s
rising, the game refuses it — velocity after the second puff is **4.541 m/s**
(gravity only, no new push), `puff_lifts` stays **1**, and the rule itself reads
`puff_lift_allowed(airborne, used, gliding)` false for `used = true`.

**Frame cost of the lift frame:** 42,470 µs (42.5 ms) on the frame the lift lands
on, against a 16,902 µs mean over the 132 frames of the run — **+25.6 ms**, with
`TIME_PROCESS` 17.8 ms on that frame. It is one frame, once per air time.

**Is it wrong for the world?** No, on the evidence:

- It clears a low wall: 1.77 m is above any wall the child walks past, which is
  what 287 built it for.
- It does not beat the glide. The glide is the long-distance tool (a slow
  descent), not a climb, so a 1.77 m boost on top of a jump does not compete
  with it.
- **One number worth a decision later:** a jump plus a puff reaches **4.566 m**,
  which is above the **3.19 m Falls shelf top** that the two bounce pads exist to
  throw her onto. The lift does not make the pads useless (the pads are the fast
  way, and the puff needs flat ground next to the shelf), but a child can now
  start the climb with the puff. That is a design question for a later piece, not
  a measurement fault, and no value was changed here.

The lift value stays `PUFF_LIFT_SPEED := 5.6` (`explorer.gd:202`), old = new.

## The probes

- `godot/tools/qa/qa_288_places.gd` — anchors, distance to every station, a body
  fit at each candidate, the chase camera's own frustum, and the two approach
  stills. **5 checks, 0 failures**, 61 s.
- `godot/tools/qa/qa_288_lift.gd` — the jump, the puff, the refused second puff,
  the frame cost. **9 checks, 0 failures**, 44 s.
- `godot/tools/qa/qa_288_stills.gd` — the five retakes, **6 checks, 0 failures**, 57 s.

## `qa_third_person`

The check count varies and must be quoted as a range: **53 checks in 285 and 55
in 287, both 0 failures**. The aim gap varies with the look pitch for the same
code — **0.20096 rad at view_pitch 1.1457**, **0.21794 rad at 1.0939** — and the
0.50 rad guard holds in both. This piece changed no aim code and ran no
third-person probe.

## Suite

`godot/build/qa/288-suite2`, run on **`43de25a` with a clean tree** (the commit
carries this piece's code, notes and stills):

```
commit=43de25a4b4d7b2e2905b5ed9b5d2299983a808a9
tree=clean
entries=72
pass-lines=3277
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**72 entries, 3,277 pass-lines, 0 fail-lines, exit 0, SUITE PASSED.** 72 entries
and 3,277 lines are exactly 287's counts, so this piece added no test and broke
none: the moved puff anchors and the retaken stills change no rule a test reads,
and every entry — `wind_puff` included — still passes.

The first attempt at this suite (`build/qa/288-suite`) was killed at 37 of its 71
entries when the work machine restarted. It left no summary and no verdict, so it
is not evidence and is not counted; this run is a full one from a clean tree.

## Not proved

- **Nobody played it.** Every still is a windowed frame with injected input. No
  child, no pad, no touch looked at the five reframed pictures.
- **The retakes are not the sealed build's stills.** They are real windowed
  frames of this tree at `godot-alpha.11.57`, shot by `qa_288_stills.gd` at the
  1280x720 window; the sealed folder still holds the 11.57 frames and was not
  written to. `godot/world/qa_170_build.gd` still holds the old stands, so the
  next build would shoot them again; porting the five stands into it is the next
  small job.
- **The Falls tower is still visible in 02 and 03.** It is 6.4 m of cream stone
  7–14 m from those cameras; a camera-only fix could not remove it, only demote it
  from subject to scenery, which is what these frames do.
- **The 07 retake's hour is later than the 11.57 frame.** The leaves and awnings
  read, but the sky is violet and the lanterns are lit, because the retake ran on
  the ordinary boot save rather than the 170 run's own light.
- **No one walked to either new puff use.** Reachability is measured (ground,
  a chest sphere that hits nothing, 3.8 m stand, 2.2 m inside the 6.0 m cone), not
  travelled: the probe places her at the stand.
- **The lift was measured on the Meadow's flat spawn ground.** On a slope, a step
  or a pad the numbers would differ; nothing else was sampled.
- **The 4.566 m total against the 3.19 m shelf** is a number and a question, not a
  finding: no play test says a child would rather puff than use the pad.
- **The suite ran while the machine was otherwise idle**, but Windows timing is
  not a hardware guarantee; no frame budget in this piece depends on it.
