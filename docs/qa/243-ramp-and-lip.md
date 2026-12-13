# 243 — the sluice ramp and the lip escape

Piece 243, 13 December 2026, work toward 11.55. Not a build cut: the version stays
`godot-alpha.11.54`, no zip and no `SHA256SUMS` were touched, and
`windows-11.54-final/` and `windows-11.55-turn/` were not opened. No new content,
no save key, no perf bar, no version bump. The Meadow sun clock gate and the Grove
curtain are untouched.

Start: `HEAD = origin = 232c48501b321e28d5f75fe27fa3c6e4dce513fc`, branch
`godot-development`, tree clean.

Audit 242 left two things open on 241: the ramp foot a child bounces off on the
way to the sluice, and a 24-heading lip sweep that let her out at 14 headings but
would not reproduce. Both are closed here, and each has a root cause measured in
the running game, not inferred.

**Corrections, audit 244.** Three lines below were wrong and are fixed where they
stand, with the old claim left visible: the ribbon is **not** entirely below the
walkable surface, the skirt log prints **+10.55 / +10.79** and not the arithmetic,
and "0.33 m inside" is **0.33–0.61 m to the wall face**. Audit 244
(`docs/qa/244-audit-243.md`) found them; no code changed for any of them.

## 1. Fault 1 — the sluice ramp's foot

**What a child met.** A plain walk from the path toward the gate stopped 2.13 m
short, on a face 0.66 m above the ground, and needed a jump to get up. Audit 242
measured 2.1 m short and called the stopper the ramp's own 0.45 m foot; its log
also shows the ground flat (`docs/qa/242/gate.log`: 0.214–0.216 for three
metres).

**Root cause, measured.** The ramp's foot height came from
`_on_ground(approach)`, a **layer-1 ray**, and that ray caught the top of a
**village stall** standing beside the path, not the ground:

```
RAMP243 foot_at=(6.80,16.90) ground=0.878 terrain=0.213 under=VillageStall3
```

So the foot was placed 0.66 m up, and the slab then sloped **down** to the deck:
its walked surface was 0.822 m at the foot and 0.483 m at the deck
(`S243_TOP` profile, x 6.8). A child walking up met the high end first — a wall,
then a downhill plank. The same fault existed before 241; 241 looked at it, called
it a "0.22 m terrain step at z = 17" and left it.

**The fix.**

- The ramp's foot and landing heights now come from the **terrain layer**
  (`_terrain_height`, layer 4), with the ordinary ground ray only as a fallback.
  A prop can never set them again. `build()` takes the terrain callable, and the
  island passes it (`sluice.build(quest, _ground_at, _terrain_height)`).
- `_ramp` no longer places the box's **centre line** on the two points. It builds
  the basis from the run and drops the box half its thickness along that plane's
  own up, so the slab's **top face** passes through both ends. That is the walked
  surface: no lip at the foot, no lip at the deck.
- The head is the deck's own top (`deck.position.y + DECK_SURFACE`, the same 0.07
  the deck body uses), not the deck origin + 0.20, so the plank meets the deck's
  walkable surface.
- The gate is not lowered and no invisible step-up collider was added.

**Measured, before and after** (`docs/qa/243/before.log`, `after-ramp.log`;
`qa_243_probe.gd walk`). A plain walk, W only, no jump, from 2.6 m before the
deck's entry point:

| | Before | After |
| --- | --- | --- |
| Walked surface at the foot | **0.822 m** (ground 0.213) | **0.19 m** (ground 0.213) |
| Surface at the head (deck) | 0.483 m, **downhill** | **0.48 m**, the deck's top |
| Furthest point reached | 2.13 m **short** of the gate's plane | **0.43 m** from it, on the deck |
| Why she stops there | the ramp's 0.66 m wall | her own radius against the **shut** gate |
| Largest feet rise in one frame | — (no climb) | **0.049 m** |
| Feet at the stop | 0.235 (on the ground) | **0.503** (deck top 0.474) |
| Gate open: same walk | — | **crosses 1.74 m past** the plane, still no jump |

The 0.43 m is not a gap: the blocker is 0.18 m thick and the child's radius is
0.35 m, so 0.43 m from the plane is contact. With the gate opened through its own
`_pull()`, the same walk carries her through.

`RAMP243 entry foot=(6.80,0.19,16.90) head=(6.80,0.48,15.60) rise=0.29 run=1.30`
is printed by the build itself, so the pack's own log shows the new height.

## 2. Fault 2 — the lip escape

**What the sweep saw.** Audit 242's 24-heading sweep reported 8 Cove and 6 Falls
headings "outside", with the sweep's own log showing the child **below the floor**
after a stand (`docs/qa/242/lip2b.log`: `S242B_NOSTAND zone=falls i=6 stand_y=0.65
feet_y=-0.33`) and every escape landing on the same frame (38/39) with the zone
spawn as its end position.

**What 243 found.** Three facts, measured.

1. **No heading gets out through the wall.** 24 headings per zone, **one heading
   per run** (48 runs, `docs/qa/243/lip2/`), standing 3 m inside the lip on the
   ground, W only. Every one of the 48 stops with her body against the ribbon —
   **0.33–0.61 m to the wall face** by audit 244's own chest rays, 0.35–0.90 m from
   her centre to the polyline — and none snaps:
   `S243_LIP … far_r 46.67 of 47.00, depth +0.33`. The escapes do not reproduce,
   one per run, in either zone.
2. **The "outside" test was a radius, not the wall.** The ribbon is a polyline
   between 96 ring points, and a chord sits *inside* the point-to-point radius. At
   the Cove's 14th heading the walk ends 0.03 m **beyond** the ring point's radius
   while still **0.33 m inside the wall** (`over=+0.03 depth=+0.33`). A test of
   `r > lip_r + 0.02` calls that an escape; it is a bulge. Audit 242's sweep used
   that test and also re-stood the child between headings, which is how its rows
   end on one frame and on the spawn.
3. **The wall really did leave daylight underneath.** This is the one real gap,
   and it is vertical, not lateral. The ribbon's bottom was `lip height − 1.0`,
   and the lip height is the **highest vertex in a 2 m cell**, so at some headings
   the ground at the ribbon's own line is lower than that sample. Measured against
   the ground under each ring point (`docs/qa/243/skirt-before.log`):

   | Zone | Heading | Ground under the wall | Ribbon bottom (old) | Daylight under it |
   | --- | --- | --- | --- | --- |
   | Falls | 0 (east) | **−2.31** | −1.86 | **−0.45 m** |
   | Falls | 2 | −2.16 | −1.75 | −0.41 m |
   | Falls | 4 | −1.96 | −1.57 | −0.39 m |
   | Falls | 6 | −0.60 | −0.45 | −0.15 m |
   | Cove | 6 | −0.76 | −0.54 | **−0.21 m** |

   The other 43 headings had 0.36–1.03 m of skirt below the ground.

**The fix, at the source.** The skirt is now its own number, `RIM_DEPTH := 6.0`
below the lip, and the height above the lip is `RIM_ABOVE := 5.0` — the same top
11.54 shipped, so nothing above the rim moved. Collision only and invisible: only
the **new skirt** is below the walkable surface, and the ribbon's top still stands
**5.73 m** above the lip at the Falls and **6.23 m** at the Cove. It cannot take a
path from the child or reshape a view. The dead `RIM_INSET := 0.45` constant is
deleted: it was declared and never read, and 241's note wrongly described the wall
as inset.

**A trap on the way, found and fixed.** The old code had one constant,
`RIM_HEIGHT := 6.0`, added to the **bottom** of the strip. So the wall was 6 m tall
from a 1 m skirt — 5 m above the lip, 1 m below — and deepening the skirt with
that shape **lowered the top of the wall**: at 6 m the top came out flush with the
ground and the wall disappeared, and at 12 m it was entirely underground. The
first version of this fix did exactly that, and heading 12 walked straight out
(`S243_LIP … depth -0.41`). Above and below are separate constants now, and the
probe's wall ray confirms the ribbon is back in front of her:
`S243_WALLRAY dist=3.00 body=RimWall`.

Measured after the change (`docs/qa/243/skirt-final.log`, this tree, `skirt falls`
and `skirt cove`): the ribbon reaches below the ground all round both rings — the
worst point is **4.55 m** under it at the Falls (`i=0`, ground −2.31) and **4.79 m**
at the Cove (`i=6`, ground −0.76), all 24 headings each.

The earlier `docs/qa/243/skirt-after.log` does **not** print those figures. It
prints `S243_SKIRT_WORST zone=falls i=0 gap=+10.55` and
`zone=cove i=6 gap=+10.79`, where `gap` is the ground height minus the ribbon's
bottom vertex. Those two readings are **6.00 m more** than the shipped skirt gives
at the same points, which is what a 12 m skirt would print; the log does not
record its own depth, so it is not the 6 m build's number. The ribbon's mesh is
13.02 m tall at the Falls (`aabb y −7.30 … +5.72`) and 12.73 m at the Cove.

The Words shares this builder, so its ribbon is 12 m deep as well. Nothing about
the Words changed above the lip: its build line is the same 96 points, one shape
owner, `visible=false`; only the vertices below the rim moved.

## 3. The 24 headings, per zone, on the fixed build

One heading per run, child settled on the ground 3 m inside the lip, W only, 240
frames. `lip_r` is the ring point's radius, `far_r` the furthest radius she
reaches, `depth` her signed distance to the wall (+ inside), `y` her feet's range.

| Zone | i | lip_r | far_r | over | depth | y range | snapped |
| --- | --- | --- | --- | --- | --- | --- | --- |
| cove | 0 | 48.00 | 47.67 | -0.33 | +0.33 | [0.00,0.80] | no |
| cove | 1 | 47.00 | 46.69 | -0.31 | +0.33 | [0.59,1.05] | no |
| cove | 2 | 48.00 | 47.60 | -0.40 | +0.33 | [0.19,0.98] | no |
| cove | 3 | 36.00 | 35.67 | -0.33 | +0.33 | [1.22,1.25] | no |
| cove | 4 | 48.00 | 47.60 | -0.40 | +0.33 | [0.14,0.86] | no |
| cove | 5 | 47.00 | 46.69 | -0.31 | +0.33 | [0.29,0.72] | no |
| cove | 6 | 52.00 | 51.67 | -0.33 | +0.33 | [-0.12,0.48] | no |
| cove | 7 | 47.00 | 46.69 | -0.31 | +0.33 | [0.41,0.77] | no |
| cove | 8 | 47.00 | 46.64 | -0.36 | +0.33 | [0.35,0.77] | no |
| cove | 9 | 36.00 | 35.67 | -0.33 | +0.33 | [0.75,0.84] | no |
| cove | 10 | 46.00 | 45.67 | -0.33 | +0.33 | [-0.10,0.16] | no |
| cove | 11 | 46.00 | 45.67 | -0.33 | +0.33 | [-0.19,0.08] | no |
| cove | 12 | 45.00 | 44.67 | -0.33 | +0.33 | [-0.23,-0.04] | no |
| cove | 13 | 45.00 | 44.61 | -0.39 | +0.33 | [-0.54,-0.30] | no |
| cove | 14 | 43.00 | 43.03 | +0.03 | +0.33 | [-0.26,-0.02] | no |
| cove | 15 | 36.00 | 35.67 | -0.33 | +0.33 | [0.87,1.21] | no |
| cove | 16 | 46.00 | 45.67 | -0.33 | +0.33 | [-0.14,0.18] | no |
| cove | 17 | 46.00 | 45.67 | -0.33 | +0.33 | [-0.13,0.15] | no |
| cove | 18 | 47.00 | 46.67 | -0.33 | +0.33 | [-0.23,0.42] | no |
| cove | 19 | 46.00 | 45.67 | -0.33 | +0.33 | [0.04,0.33] | no |
| cove | 20 | 48.00 | 47.60 | -0.40 | +0.33 | [-0.61,0.15] | no |
| cove | 21 | 36.00 | 35.67 | -0.33 | +0.33 | [0.77,0.77] | no |
| cove | 22 | 47.00 | 46.64 | -0.36 | +0.33 | [-0.10,0.30] | no |
| cove | 23 | 47.00 | 46.69 | -0.31 | +0.33 | [0.07,0.52] | no |
| falls | 0 | 50.00 | 49.67 | -0.33 | +0.33 | [-1.83,-0.00] | no |
| falls | 1 | 49.00 | 48.62 | -0.38 | +0.33 | [-0.82,0.19] | no |
| falls | 2 | 50.00 | 49.67 | -0.33 | +0.33 | [-1.70,0.07] | no |
| falls | 3 | 36.00 | 32.83 | -3.17 | +3.17 | [0.29,0.29] | no |
| falls | 4 | 50.00 | 49.67 | -0.33 | +0.33 | [-1.51,0.24] | no |
| falls | 5 | 49.00 | 48.62 | -0.38 | +0.33 | [-0.52,0.45] | no |
| falls | 6 | 52.00 | 51.67 | -0.33 | +0.33 | [0.01,0.57] | no |
| falls | 7 | 49.00 | 48.62 | -0.38 | +0.33 | [-0.52,0.55] | no |
| falls | 8 | 47.00 | 46.64 | -0.36 | +0.33 | [0.48,0.79] | no |
| falls | 9 | 36.00 | 35.67 | -0.33 | +0.33 | [0.49,0.56] | no |
| falls | 10 | 48.00 | 47.60 | -0.40 | +0.33 | [-0.62,0.11] | no |
| falls | 11 | 47.00 | 46.69 | -0.31 | +0.33 | [-0.44,-0.08] | no |
| falls | 12 | 47.00 | 46.67 | -0.33 | +0.33 | [-0.39,-0.00] | no |
| falls | 13 | 47.00 | 46.69 | -0.31 | +0.33 | [-0.41,-0.08] | no |
| falls | 14 | 47.00 | 46.65 | -0.36 | +0.33 | [-0.43,-0.13] | no |
| falls | 15 | 36.00 | 35.67 | -0.33 | +0.33 | [-0.13,0.21] | no |
| falls | 16 | 47.00 | 46.65 | -0.36 | +0.33 | [-0.40,-0.09] | no |
| falls | 17 | 47.00 | 46.69 | -0.31 | +0.33 | [-0.23,0.17] | no |
| falls | 18 | 47.00 | 46.67 | -0.33 | +0.33 | [-0.22,0.09] | no |
| falls | 19 | 47.00 | 46.69 | -0.31 | +0.33 | [-0.10,0.24] | no |
| falls | 20 | 48.00 | 47.60 | -0.40 | +0.33 | [-0.33,0.34] | no |
| falls | 21 | 36.00 | 35.67 | -0.33 | +0.33 | [0.53,0.53] | no |
| falls | 22 | 47.00 | 46.64 | -0.36 | +0.33 | [0.18,0.55] | no |
| falls | 23 | 47.00 | 46.69 | -0.31 | +0.33 | [-0.01,0.33] | no |

All 48 runs: **0 out, 0 snapped, 0 FAIL lines**. Every heading ends with her body
against the wall: **0.33–0.61 m to the face** and **0.35–0.90 m from her centre to
the ribbon** by audit 244's chest rays — her own radius against it, the same contact
the 241 probe measured. The `depth` column above is this probe's own signed reading,
which lands on her radius; it is not a second measurement of the face.
Two rows look odd and are not:

- **Falls, heading 3 (45°)** ends 3.17 m *inside* the ring, not 0.33. The outline has
  an inward notch there (two ring points 4.5 m apart) and she walks into the corner
  the ribbon follows. That is inside the wall, so it is a pass.
- **Cove, heading 14** has `over = +0.03` — her centre 0.03 m past the ring point's
  own radius — with `depth +0.33`. The ring is a polyline, not a circle: at that
  point the wall's chord lies further out than the vertex radius, so a radius test
  overstates her. The signed distance to the wall itself is what decides, and it
  says inside by 0.33 m. This is the artefact 242 misread as an escape.

Frames: 240 per run except the 31-frame exits where she stops against the wall
early. `y` is her feet's range over the run; the Falls east shelf dips to −1.83 m,
which is the lip shelf itself, and the leash never fired in any run.

## 4. Route and cached returns

**The 60 s route**, `qa_215_words_route.gd`, editor, window 1920×1080, viewport
1152×648 (`docs/qa/243/route.log`): **4,914 frames in 60.0 s, slow seconds 0 of
60, `ms_max` 145.6**, p95 16.1, p99 18.6, mean 81.9 fps, 10 frames under 45 fps,
moved 355.7 m. The probe is a tool script and cannot run inside a pack, so this
number is the editor's, as in 240 and 241.

**Cached returns, six zones on the new EXE**, 1 run × 3 rounds per zone
(`docs/qa/243/entry/`). Round 1 is the zone's build; rounds 2 and 3 are the
returns:

| Zone | Round 1 build / worst frame | Round 2 worst | Round 3 worst | Over 45 in rounds 2–3 |
| --- | --- | --- | --- | --- |
| Meadow | 53.3 / 134.5 ms | 23.8 | 11.5 | 0 |
| Falls | 869.1 / 138.9 ms | 37.2 | 28.5 | 0 |
| Words | 799.9 / 139.3 ms | 27.4 | 29.5 | 0 |
| Grove | 766.1 / 138.0 ms | 34.3 | 33.3 | 0 |
| Peaks | 791.4 / 134.5 ms | 26.9 | 22.1 | 0 |
| Cove | 1285.6 / 136.0 ms | 33.6 | 25.1 | 0 |

All six runs rc 0, `ENTRY219 ok=true`. Every cached return is `over45=0`
`over100=0`, worst **37.2 ms** (the Falls' round 2). That is higher than 241's 6.9
ms on the same machine — the runs are warm-start, one zone per process, and the
machine was building the suite at the same time, so the comparison is not like for
like; what it proves is that no cached return crosses the 45 fps bar.

Round 1 still carries 2–3 frames over 100 ms in every non-Meadow zone, and the
Cove's build is 1285.6 ms, the largest of the six. Neither is new: the first
draw's cost is unchanged from 11.54, and the Falls 116.3 ms question from 239 is
still not settled by this pass.

## 5. The suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/243-suite`, run **on the working tree
of this piece** (so its summary says `commit=232c485` `tree=dirty`):

| Field | Value |
| --- | --- |
| Wedge | `2026-12-13 12:19:46 UTC` |
| Entries | **71** |
| Pass-lines | **3,245** |
| Fail-lines | **0** |
| Exit | **0** |
| Verdict | **SUITE PASSED** |

No bar was moved, no entry changed and no check weakened. `qa_243_probe.gd` is a
standalone probe and is **not** a suite entry; the suite is the same 71 entries and
the same 3,245 pass-lines as 241.

## 6. The export

`godot/tools/qa/windows/build.ps1 -Out godot/build/windows-11.55b-turn`:
**`godot/build/windows-11.55b-turn/StarlightHollow.exe`, 209,424,192 B, version
`godot-alpha.11.54`**, plus `BUILD.txt`. Nothing is sealed: no zip, no
`SHA256SUMS`, and `windows-11.54-final/` and `windows-11.55-turn/` were not
opened. (The script resolves `-Out` against the export root, so the first run
landed in `godot/godot/build/`; the folder was moved to the contracted path
before anything was run from it.)

| Boot from the shipped EXE | rc | pass | fail | `ERROR` lines | lines |
| --- | --- | --- | --- | --- | --- |
| Headless `--qa-build-170` | 0 | 37 | 0 | 0 | 111 |
| Window `--resolution 1920x1050` | 0 | 38 | 0 | 0 | 127 |

The window run wrote its nine stills; their names are in
`docs/qa/243/boot/window.log` (the PNGs are not committed). **The close test
is the 170 probe's own path** — the Falls, then the Words, then the Meadow, then
`quit(0)` — so both runs above are it: rc 0 with two zones still cached.

**The two fixes are visible in the pack's own log**, not only in the probe:

```
RAMP243 entry foot=(6.80,0.19,16.90) head=(6.80,0.48,15.60) rise=0.29 run=1.30
RIM_WALL island=cove vertices=3673 lip=96 points=96 walls=1
RIM_WALL island=falls vertices=3673 lip=96 points=96 walls=1
RIM_WALL island=words vertices=3673 lip=96 points=96 walls=1
STATE221 round=1 gate241 size=(2.05, 3.48, 0.18) top=3.889 open=false layer=1
```

The entry probes were six runs, one per zone, all rc 0; the Falls run prints the
known untraced `ERROR: 2 resources still in use at exit` after the game has closed
(234 showed the same line with the zone cache switched off).

## 7. The stills

The three review frames are in `docs/qa/243/`, taken windowed at 1920×1050 with
the engine grab:

- **`243-falls-ramp.png`** — the child stands at the ramp's foot, the plank meets
the grass beside her and rises to the mill deck; the gate frame stands beyond it.
  The slope is continuous, with no face at the foot, which is what the fix was for.
- **`243-falls-gate.png`** — the gate from the approach: posts, crossbar, spindle
  lattice and the plank deck under it. The frame is unchanged from 11.54, as
  intended; only the collider behind it moved.
- **`243-cove-edge.png`** — 2 m inside the Cove lip looking level over it: the
  grass crest, the far hillside beyond and the sea between. **Nothing is drawn at
  the lip**: no wall, no line, no change of colour, so the edge still reads as the
  ground simply ending. That is the point of the ribbon, and it is what a child
  would see.

**A trap worth recording.** The first still of a windowed run comes back as the
clear colour: the ramp frame was black at two different camera stands (10,307 B
both times, byte-identical) while the second and third stills of the same run were
fine. That is why the ramp still is the first of the three and the probe now
spends a throwaway grab before the real ones. The black frame was not the camera
and not the ramp.

## 8. What is not proved

- **Nobody has played it.** Every number here is a script standing, walking,
jumping or gliding; no person has walked the ramp with a hand on the controls.
- **One adapter.** All frame numbers come from this machine's software
  `gl_compatibility` adapter.
- **The probe cannot run inside a pack.** `qa_243_probe.gd` lives in `tools/`, which
  the export preset excludes; the pack proves the fixes only through the lines it
  prints while building (`RAMP243`, `RIM_WALL`, `gate241`).
- **The 24-heading sweep is 24 frames per zone, one heading per run.** It is not a
  continuous walk around the rim, and it does not fly at the wall tilted.
- **The ramp is a plank, not a path.** It meets both surfaces, but the felt slope on
  a real controller is unmeasured.
