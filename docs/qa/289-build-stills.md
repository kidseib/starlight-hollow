# 289 — the built stills carry 288's stands, and the child walks to both puff uses

Version stays `godot-alpha.11.57`. `godot/VERSION` was not touched, no build was
cut, and no bar moved. `HEAD` was `50c1f3f` at the start.

`godot/build/windows-11.57-final/` was not written to: `sha256sum -c
SHA256SUMS` is **18 of 18 OK** after this piece, and
`godot/build/StarlightHollow-ally-11.57.zip` is still
`4e1a20e8d5be1df242580c9c7e32bbe522b2d527c77410236587ca0396d17bc8`. I opened two
of the sealed stills, 07 and 03, to compare their hour with the retakes; that
reads them and changes nothing.

## 1. The five stands are in the packaged still script

**Verdict: ported, and the script now writes all nine stills from the stands 288
framed, with the same nine names.**

The build stills come from `godot/world/qa_170_build.gd`, the script the sealed
EXE runs under `--qa-build-170`. 288 framed five shots in `qa_288_stills.gd` and
recorded that the packaged script still held the 11.57 stands. Those five stands
are now in the packaged script:

| Still | 11.57 stand | 289 stand |
| --- | --- | --- |
| `170-01-meadow-pads-sign` | chase camera, child at (9.9, 17.9) | free camera **(12.0, +2.0, 18.0) fov 64**; child at (8.2, 20.6) facing (7.0, 21.6) |
| `170-02-meadow-sun-wheel-air` | free camera beside the south pad, fov 70 | free camera **(-1.0, +2.6, 25.5) fov 66**, aimed at the pad's top (+2.3 m) |
| `170-03-falls-wide` | free camera at (-2.0, +7.5, 35.5) fov 70 | free camera **(-4.0, +9.0, 20.0) fov 74**, looking at (8.0, +1.4, 23.0) |
| `170-07-market-path` | child at (1.2, 12.0) → (7.6, 5.2), chase | child **(6.9, 0.2) → (7.4, 6.6)**, chase, looking north into the square |
| `170-08-market-close` | child at (3.9, 9.2) → (7.6, 5.4), chase | child **(6.4, 6.4) → (8.6, 4.6)**, free camera **(4.6, +2.2, 9.0) fov 66** |

`170-04-words-dusk`, `170-05-words-night`, `170-06-meadow-arrival` and
`170-09-bridge-lantern-lit` keep their 11.57 stands: the brief named five shots
and these four are not among them.

The script was made driveable so the stills could be retaken without cutting a
build: `driven = true` stops it starting on its own and stops it quitting the
tree, and `qa_289_stills.gd` boots the real scene, hands the node the game, and
awaits its own `_run()`. In the built game the flag is never set, so the pack
runs the script exactly as before.

### Two places where the port is not a copy of 288's script, both on purpose

- **Falls 01.** 288's own constant stands the camera at (11.6, 2.0, 18.4). The
  brief gave **(12.0, 2.0, 18.0)**, so the port uses the brief's numbers: 0.47 m
  further east, same fov 64, same subject.
- **Falls 02.** 288 rode the **north** pad and aimed at (7.0, 1.8, 22.0). The
  packaged script shot its ride still from the **south** pad's launch, and the
  shelf stands at (4.2, 0.29, 24.0) — between that camera at (-1.0, +2.6, 25.5)
  and the south pad at (7.0, 24.0). The first port therefore photographed the
  shelf's own cream side and cut the child's head off at the frame's top edge;
  that frame is not kept. The still now rides the **north** pad, the same pad 288
  rode, and the camera aims at the pad's top (+2.3 m) instead of +1.7 m so the
  child is inside the picture. Both pads are still flown and checked; only which
  of the two carries the still changed.

## 2. Walked to both spots, on foot

**Verdict: both 288 spots are reachable on foot from the zone spawn, the badge
comes up at each, and one puff solves each use. The first attempt also shows the
puff is not forgiving of a stand the child is still turning out of.**

`qa_289_walk.gd`, windowed, on the ordinary forward key, two legs per zone: a
long leg to 7 m out, then the last few metres. Nothing was teleported: the only
moves are the game's own `forward` action, its own turn, and its own travel.

| | Falls log | Words bird |
| --- | --- | --- |
| Anchor | (-27.00, 0.42, 3.00) | (-27.00, -0.38, 4.00) |
| Approach leg | 35.32 m walked in 5.3 s | 34.66 m in 5.2 s |
| Last leg | 3.04 m in 0.4 s | 3.20 m in 1.5 s |
| Stand from the anchor | 4.35 m | 4.22 m |
| Her feet over the anchor's ground | +0.01 m | +0.17 m |
| `is_on_floor()` | true | true |
| Badge at 7 m out | `hinted=false` | `hinted=false` |
| Badge at the stand | `✧  Puff the wind here` | `✧  Puff the wind here` |
| One puff | `solved=true`, `prop_hits=1`, `wind_puffs=1` | `solved=true`, `prop_hits=1`, `wind_puffs=1` |
| `PUFF287 moved` | `kind=log` | `kind=bird` |

No leg printed a `WALK_DIAG` line, so no leg ran out of dodges or time.

Two things a reader should not take wrongly:

- **The ray at her own feet is not the ground.** It reads 1.90 m in the Falls and
  1.27 m in the Words where the anchor's ground is 0.42 m and −0.38 m: it lands
  on a **loose prop** that 288 rings the use with at 2.6 m, and one of those
  stands 1.5 m tall beside her. The standing check therefore measures her feet
  against the anchor's own ground, and both numbers are printed side by side in
  the log rather than one being dropped.
- **The first attempt is kept as a finding.** It stopped 3.07 m out with the
  child still facing the line she walked in on, 27° off the bird: the puff moved
  **nothing** (`solved=false`, `prop_hits=0`, no `PUFF287 moved` line), because
  the cone is 6.0 m and 0.55 rad either side. The second run stands further out
  and turns her to face the prop, and one puff solves both. Two things changed
  between the two runs — the stand distance and the facing — so this is a play
  note (**the puff is not forgiving of a stand the child is still turning
  through**), not a measurement of which one fixed it. No cone value was changed.

The frames: `289-falls-walk-in`, `289-falls-arrived`, `289-falls-after-puff`,
`289-words-walk-in`, `289-words-arrived`, `289-words-after-puff` in
`godot/build/qa/289/walk/`.

- `289-falls-walk-in`: the child 7 m short of the log, the two stone posts and
  their beam ahead, the Counting Fell's dials (5, 10, 8, 15, one `?`) on their
  stand at the right. The band reads `✦  Zap a sign` — the badge is not up yet,
  which is the point of stopping here.
- `289-falls-arrived`: she stands on the grass facing the posts, the
  `✧  Puff the wind here` badge up in the band, the HUD's own banner over the
  corner (`The Counting Falls • Tallybrook Falls`, `Find paddle 1 • 0/3 fitted`),
  a bee and a pale mushroom-headed prop at the right edge, the mill wheel at the
  top right.
- `289-falls-after-puff`: the beam has swung out of the gap between the posts —
  the way the log closed is open — and she is still on the same ground with the
  badge up.
- `289-words-walk-in`: the glade at dusk, the child 7 m out under a lit lantern
  with a tall dark tree and a boulder beside her, no badge; the signposts are
  small in the distance.
- `289-words-arrived`: she stands on the glade floor facing the bird's way, the
  badge up, the signposts and a lantern behind.
- `289-words-after-puff`: same stand, badge still up; the paper bird is a small
  pale speck at this distance and the hour is dark, so **this frame proves the
  walk and the badge, not the lift** — the lift is the probe's `prop_hits=1` and
  `solved=true`.

## 3. The nine stills, opened and checked

**Verdict: nine stills, nine names, 1280x720 each. Three are clear improvements
on 11.57 (07, 08, 01), one had to be re-shot to stop cutting the child (02), one
is honest but weak (03), and the four unchanged stands still carry the faults 285
named.**

Shot by the build's own script at the editor window, `godot/build/qa/289/stills/`.
The log's `BUILD170_EXPORT` line: engine `4.7.2-stable`, version
`godot-alpha.11.57`, renderer `gl_compatibility`, adapter `AMD Radeon Graphics`,
**window (1280, 720)**, `falls_build_ms=1202`.

| Still | Bytes | What it shows |
| --- | --- | --- |
| `170-01-meadow-pads-sign` | 641,773 | The child centre on the worn ground with her back to the camera, facing the Meadow's two leaf pads. The `Sunbeam Meadow` sign hangs over the arch at the upper left, the hour stand's pale pillar and dial stand behind her, the brine and a pad at the left, the market's edge at the right. |
| `170-02-meadow-sun-wheel-air` | 619,424 | The child clearly in the air, arms out, 3.93 m over the north pad, centre frame and not cut. The sun-wheel frame and the counting dials at the left, the hour stand and the perch's cream tower right of centre, a pale slab in the bottom-left corner. |
| `170-03-falls-wide` | 671,592 | The whole Falls from the west and 9 m up: the sun-wheel frame and its dial bottom left, both leaf pads centre left, the shelf's cream stand centre, the perch's cream tower with its lamp centre right, the hour stand right, the child a small figure on the stone boards at the right, a flat grey sky band across the top. |
| `170-04-words-dusk` | 661,209 | The Words glade at dusk: the child centre on the worn way facing the arch and the paper lanterns, stones and lamps either side, and the tall pale column rising out of frame left of centre. Unchanged stand. |
| `170-05-words-night` | 656,222 | The same glade at night: dark blue sky, the lanterns and paper lights the brightest things, the child centre, the same pale column. Unchanged stand. |
| `170-06-meadow-arrival` | 843,286 | The Meadow on arrival: the child on the brown path with her back to the camera, the big tree with its lanterns ahead, the market's roofs and signs to the right, a yellow sunbeam at the top right. Unchanged stand. |
| `170-07-market-path` | 674,661 | The market from the south line: the child centre on the path facing north into the square, the red-awning stall and the blue-awning stall ahead and right, lanterns, crates and jars. The Star Tree is **not in the frame**. A brown trestle crosses the bottom-right corner. |
| `170-08-market-close` | 409,007 | Between the stalls: the orange counters with white and navy panels left and right, the awnings above them, the child centre with a crate at her feet, and a large glowing lantern globe filling the bottom-right corner. |
| `170-09-bridge-lantern-lit` | 526,424 | The bridge and its lit lantern: the white lantern cube on the left post, the gate's crossbar and pale ring centre, the big lamp cut off at the top, the pond at the left, and the child's head and shoulders at the very bottom edge. Unchanged stand. |

### Against the four things 285 flagged

| Flag | Verdict on these nine |
| --- | --- |
| No single prop owning a third of the frame | **Holds in 01, 07, 08.** 07 is the fix that mattered: the Star Tree is out and the square is read from the way in. In **02** and **03** the hour stand and the perch are large pale masses — together about the middle third of 03, and the largest thing in 02 after the child, who is still its subject. 09's lamp owns the top strip. |
| The child a clear figure | **Holds in 01, 02, 04, 05, 06, 07, 08.** Fails in **03** (small figure at the right edge) and in **09** (head and shoulders only, at the bottom edge — the fault 285 named, still there). |
| The market reading as a place | **Holds.** 07 has the way in, awnings, crates, jars and lanterns; 08 is inside the square between two stalls. The violet hour is **not** a change: the sealed 11.57 `170-07` is violet with lit lanterns too, so only the stand moved. |
| The WindPerch part of the scenery, not the subject | **Partly.** In 01 it is out of the frame; in 02 it is one cream column among several behind the flight. In **03** it is still a pale column near the middle, as 288 said it would be: a camera cannot hide a 6.4 m tower that stands 18 m away in a wide frame. |

So the retake fixed what it was asked to fix and **03 remains the weak frame**.
It is reported, not redesigned: a different 03 is a different shot, and this
piece was asked to port 288's stands, not to invent new ones.

## 4. Window, checks, ERROR lines

- **The stills run:** window **(1280, 720)**, not the 1920-wide window the sealed
  EXE's own 170 run used. The frames are 1280x720. Engine 4.7.2 `gl_compatibility`,
  `falls_build_ms=1202`.
  **2 probe checks + 38 checks from the build script, 0 failures, 65 s, 0 ERROR
  lines.**
- **The walk run:** window **1280x720** (the runner's scenario resolution).
  **28 checks, 0 failures, 71 s, 0 ERROR lines.**
- **`qa_third_person` was not run in this piece** — no aim code changed, and this
  piece changed no camera that the aim ray reads. Its check count is not one
  number: **53 in 285, 55 in 287, both 0 failures**. Its aim gap moves with the
  look pitch for the same code: **0.20096 rad at `view_pitch` 1.1457**,
  **0.21794 rad at 1.0939**. Neither is "the" number.
- The suite's own logs are quoted below. The 42 ERROR lines 285 counted came from
  that suite's probe logs (24 `surface_get_format` on `CylinderMesh`, 13
  resources in use at exit, and others); this piece's two runs printed none.

## Suite

`godot/build/qa/289/suite`, the whole suite, no `-Fast`:

```
commit=50c1f3f7282c032ddb3e3ebd93f2d1e550a16466
tree=dirty
entries=72
pass-lines=3277
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**72 entries, 3,277 pass-lines, 0 fail-lines, exit 0, SUITE PASSED**, 21 minutes
of wall time. `commit=50c1f3f` is the tree this piece started from and the run
carried this piece's changes in the working tree, which is why the summary says
`tree=dirty`: it is the stated state of the tree, not a fault in the run. 72
entries and 3,277 pass-lines are exactly 288's counts, so this piece added no suite
entry and broke none — its two probes are scenario runs, not suite entries.

**45 engine error lines, none of them a failure:** 21 `ERROR:` — 16 `N resources
still in use at exit`, 3 `LandmarkArt` guards, 1 read-only install directory, 1
`Point2` condition — and 24 `SCRIPT ERROR: Invalid call. Nonexistent function
'surface_get_format' in base 'CylinderMesh'`, 12 of them in `finds.log` and 12 in
`pad_bed.log`, the same set 285 counted. 285 counted 42 of these in the 284 suite,
whose entry list is one entry shorter; none of them is a `FAIL`, and the shipped
EXE prints none of them (285 checked that boot). Eight entries print no `PASS:`
line and pass on their exit code, the same eight 285 named.

Both of this piece's own runs printed **0 ERROR lines** (logs checked with
`grep -c "^ERROR"`).

## Not proved

- **Nobody played it.** Every still and every walk frame is a windowed frame with
  injected input: no child, no pad, no hand on the machine.
- **These are not the sealed build's stills**, and the sealed folder was not
  written to. They are real windowed frames of this tree at `godot-alpha.11.57`,
  at 1280x720; the pack's own frames are 1920 wide and still show the 11.57
  stands.
- **Only 07, 08, 01, 02 and 03 changed.** 04, 05, 06 and 09 were re-shot from
  their old stands, so their weaknesses (09's cut lamp and half-visible child,
  04 and 05's pale column) are unchanged and unfixed.
- **03 is still weak**: two pale structures own the middle, the child is small.
- **08's lantern globe is close and bright** enough to pull the eye to a corner.
- **The Words frames are dark** and the paper bird is hard to read in them; the
  solve rests on the probe's counters, not on a picture of the lift.
- **Which of the two changes fixed the Words puff** — standing further out, or
  turning to face the bird — was not separated.
- **Nobody checked a pad or a touch screen** against any of these nine frames.
