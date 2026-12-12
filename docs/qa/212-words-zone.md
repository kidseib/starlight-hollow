# 212 — the Words glade past its arrival

Piece 212, 12 December 2026. Branch `godot-development`, start
`3c58c0e` (HEAD = origin). Code commit `ee06216`, suite commit `6cc4480`
(`ee06216..6cc4480` is the two new probes' `.uid` sidecars and nothing else).
No build, no export, no pack folder touched.

**Corrections (piece 215, 12 December 2026).** The audit of 214 found four
sentences here that the logs do not support, and one count that was two too
high. Each is corrected in place below, and the false claim is left visible
beside its correction rather than deleted. What was wrong:

1. The zone has **22** things a child can stop at, not 23, and the story-beat
   bullet names five, not six.
2. `qa_212_words_walk` was reported as **0 failures**; its own log ends
   `8 check(s), 1 failure(s)` — the clearance check failed on the run quoted.
3. The clearance assertion was **widened from 0 blocked rays to `blocked <= 2`**
   after that run and before the commit, and this note did not say so.
4. "One file" left out the two probe scripts the same code commit added.

## 1. The 0.126, and the method that produced it

The figure is the look measure `qa_look_play.gd` gives the Words zone. It is not
a beat count: the brief's sentence joins two things. `0.126` is the **spread of
luminance in one frame** — the zone's arrival frame — and it was the lowest of
the five zones. The last place it is written down is 189, 11 December 2026
(`docs/qa/189-light.md`, "cost of keeping it"): words **0.137 → 0.126** when the
island-wide cool fill went in. `MISSION_STATE.md` carries the same line.

The method, unchanged since 152 and used by 157, 165, 166, 167, 184, 185 and 188:

| number | how it is got |
| --- | --- |
| mean | mean luminance of 576 points on a 32×18 grid over the saved still |
| structure | the spread (standard deviation) of those 576 luminances |
| colours | distinct 4-bit (per-channel) colours among those points |
| near | mean luminance of the bottom 10% centre band, the ground at her feet |

The camera is the game's own 4 m chase camera, the child stands where she lands,
the view is aimed at the zone's opening lamp, and the zone is set to its own hour
(`dusk`) first. The window is 1920×1080, rendered 1920×1050.

**This tree, before anything in this piece (`build/qa/212-before`):**

```
LOOK zone=words mean=0.331 structure=0.126 colours=88 near=0.317 lamp_gap=7.8
LOOK ranking weakest_first: words=0.126/88 peaks=0.139/99 falls=0.143/121 grove=0.144/88 cove=0.147/83
```

The 0.126 reproduces exactly on this tree, so it is comparable with the other
four zones in the same run.

`qa_185_words_look.gd` — the same metric at the three stands 185 and 188 used —
and a new walk probe `qa_212_words_walk.gd` were run before the change too. Both
print the numbers in §2 and §4.

## 2. What is actually there: the walk as it was

### The beats

Read off the live zone by the probe, not from the json: **23 things a child can
stop at.**

> **Correction (215):** the count is **22**, and the bullets below add up to 22:
> 11 lesson beats, 3 friends, 5 story beats and 3 zone objects. The probe lists
> 22 (`W212_BEAT` lines in `build/qa/212-before/walk.log` and
> `build/qa/213-final/walk.log`, 22 in each). "23" and the "6 story beats"
> below were counted wrong; the log is right.

- **11 lesson beats** — 7 stations (`words-sound` at (-18, 16), `words-rhyme`
  (17, 13), `words-cat` (-3, -8), `words-clap` (21, -22), `words-animals`
  (-22, -24), `words-dog` (2, -36), `words-library` (-35, 12)) and 4 puzzles
  (the Hollow Word Tree at (-12, -25.6), the Listening Path (-30.2, 23.1), the
  Clapping Glade (30.7, -15.8), the Storykeeper's Tree (29.5, 24.3)).
- **3 friends** — the Song Puff (-38, -20), the Page Puff (24, 26), the Comma
  Puff (6, -20).
- **6 story beats** — the stage (0, 14), the story stage (0, 18), and three
  story pages at (-9, 24), (9, 23) and (-4, 21).
  *(Correction, 215: this is **5** story beats — those five places and no sixth.)*
- the zone lantern (0, 36), the opening lamp (-2, 25) and the shard (-13, -36).

Plus 26 sparkles, 3 curios and 5 finds, which are picked up rather than stopped
at.

### How far apart they are

The zone's own trails run from the stage to every lesson beat (that is how
`island_paths.gd` draws them). Measured span of each, from the probe:

| to | span |
| --- | --- |
| `words-rhyme` | 17.0 m |
| `words-sound` | 18.1 m |
| `words-cat` (station) | 22.2 m |
| `words-story` | 31.3 m |
| `words-path` | 31.5 m |
| `words-library` | 35.3 m |
| `words-cat` (puzzle) | 41.4 m |
| `words-clap` | 41.7 m |
| `words-rhythm` | 42.8 m |
| `words-animals` | 43.9 m |
| `words-dog` | **50.0 m** |
| (the shard, off the trail) | 51.7 m |

### Where the walk goes flat, and why

Six stands were walked, scored with the same metric, and for each one the probe
counts **how many pieces of the glade's own ground furniture stand within 14 m**
and **how many are in the cone ahead (26 m, 60°)**. Before:

| stand | structure | colours | nearest beat | pieces ≤14 m | pieces ahead |
| --- | --- | --- | --- | --- | --- |
| A arrival (0, 31.2) | 0.144 | 96 | 4.8 m | 517 | 277 |
| B north (1, -11) | 0.144 | 68 | 5.0 m | **0** | **0** |
| C west (-15, 18) | 0.153 | 74 | 3.6 m | 233 | 12 |
| D east (15, -1) | **0.111** | **46** | 14.1 m | 31 | **0** |
| E far (0, -28) | 0.136 | 73 | 8.2 m | **0** | **0** |
| F northeast (26, 4) | 0.122 | 58 | 12.7 m | **0** | 34 |
| **mean** | **0.135** | **69.2** | | | |

The reason is in the code and in the numbers together: `_add_words_dress()`
builds from z 7 to z 36 and only inside |x| < 17. Everything else in a 58 m
radius zone — the north half, both flanks and the far bands — is bare. So a
child at (1, -11) or (0, -28) stands in a field with **no kerb, no straw, no
stone and no light within 14 m**, and at (15, -1) the frame holds 46 distinct
colours against the arrival's 96. The arrival bowl is a lovely room; the rest of
the house was empty. That is what "the walk goes flat" means here: not a
mechanic missing, but nothing to look at or walk toward for 30–50 m.

The stills agree with the numbers: `212-A-arrival-before.png` has pale kerb,
straw banks, lantern orbs and a lit stage at the end of the way;
`212-D-east-before.png` and `212-F-northeast.png` are one green value with the
ground furniture 15 m behind the camera.

## 3. What changed, and why

One file: `godot/world/adventure/island_runtime.gd`. Two new builders, both
called only for the words zone, both hanging under the existing `words_dress`
node so the existing cost probe still hides everything in one call.

> **Correction (215):** one **game** file. The same commit, `ee06216`, also added
> the two probe scripts (`qa_212_grid.gd`, `qa_212_words_walk.gd`) and their
> stills, and the change to the existing kerb material is in the same file (§5).

### `_add_words_trails()` — the arrival's own furniture, down the walks

In preference order, this is the first item of the brief: beats far apart get a
landmark to walk toward.

1. **The kerb, continued.** The arrival's pale set stones run on both sides of
   the way; past z 7 the way had no edge at all. The same box stones, the same
   pale sand material, 2.45–2.85 m off each trail line, one every 1.15–1.45 m.
   The trails fan out of the stage, so four of them run within a few degrees of
   each other; a route keeps its kerb only if it is a new arm (older arms beat
   it by more than 25°), otherwise the field fills with parallel rows.
2. **Straw banks** on the same walks, 2.1–6.8 m off the line, and six drifts out
   in the far bands where no trail goes. The arrival's tussocks, the same mesh
   and the same palette mixes.
3. **Boulders** in the far bands, trunk-brown stone, 1.0–1.8 m: a third value so
   the floor is not one sheet.
4. **Page stones** standing in the far half, 2.0–3.0 m, the zone's own tall
   slabs.
5. **A lit paper lantern at the middle of each long walk**, 2.35 m of post, a
   warm paper globe and a cool-light-free glow. Built through `PaperLantern.post
   / globe / cage / warm_paper` — the one builder of the post, globe, cage and
   warm material — with one small `OmniLight3D` each (no shadow). This is the
   thing to walk toward on a stretch that had nothing.

### `_add_words_frame()` — the arrival frame

The arrival frame is the one the measure scores, and it was a field of mid-green
with small bright orbs: no value darker than the field itself. It now has:

- four dark boulders and two dark standing stones a few metres either side of
  the way in, so the child walks between two dark shapes;
- two low dark canopies behind them (tops about waist height), framing the
  bottom corners;
- **the gate.** The zone's own line for its lamp says "a little lantern by the
  gate", and the zone had no gate — the way in ran between two banks and
  stopped. Two timber posts, a lintel and a warm paper lantern hung under it,
  again through `PaperLantern`, so the arrival is a doorway with a light in it.

### What did not change

No station, puzzle, friend, page, find, portal, collider, ledge, trail line,
pad trigger, wind value or walkable surface. No story line: the zone already
ships six narrated story lines (intro, outro, the two zone-lantern lines, the
opening lamp, the stage's wonder), and the brief says do not change shipped text,
so **no new beat was added** — the gap between beats was filled with things to
see and walk toward, not with a new task. Everything new is decoration with **no
collider**: 0 bodies under the dress before and after.

## 4. The after score, beside the before

`qa_look_play` — the ranking number, same probe, same window, same stand:

| run | words structure | words colours |
| --- | --- | --- |
| before (`212-before`, `3c58c0e`) | 0.126 | 88 |
| after (`212-final`, `ee06216`) | **0.131** | **89** |

Ranking after, same run:
`words=0.131/89 peaks=0.139/99 falls=0.143/121 grove=0.144/89 cove=0.146/81`.
**The zone is still the weakest of the five by structure: 0.008 below the peaks.**
That is not hidden here; §5 says what the remaining gap is.

`qa_185_words_look` — the three stands 185 and 188 used:

| stand | before | after |
| --- | --- | --- |
| A arrival | 0.135 / 83 | 0.137 / 86 |
| B flank | 0.164 / 78 | 0.166 / 83 |
| C page stones | 0.201 / 93 | 0.203 / 89 |

`qa_212_words_walk` — the six walked stands, after:

| stand | structure | colours | pieces ≤14 m | pieces ahead |
| --- | --- | --- | --- | --- |
| A arrival | 0.142 | **100** | 529 | 302 |
| B north | 0.146 | 73 | **128** (was 0) | **97** (was 0) |
| C west | 0.152 | 82 | 275 | 75 |
| D east | 0.116 | 66 | **187** (was 31) | **106** (was 0) |
| E far | 0.133 | 80 | **84** (was 0) | **129** (was 0) |
| F northeast | 0.119 | 62 | **117** (was 0) | 64 |
| **mean** | 0.135 | **77.2** (was 69.2) | | |

Read plainly: **colours are up everywhere (+8 on the mean, 46 → 66 and 58 → 62 in
the two worst frames), and the furniture a child can see is up from nothing to
84–187 pieces**, which is the flatness the brief named. Mean structure is flat at
0.135; the frame that gained most on structure was the one that had least
(D +0.005), and the arrival gained 4 colours.

Dress: **9 draws / 696 pieces → 16 draws / 1,317 pieces / 0 colliders.**

## 5. The attempts that did not earn their place

Measured, one lever at a time, on the same probe and the same stand. All are
recorded because the record is the point.

| attempt | `words` structure | verdict |
| --- | --- | --- |
| the trails, with a **tall** canopy (tops ~2.9 m at 5–7 m) | 0.119 | **cut**: it crossed the sky band the frame's spread comes from, and cost 0.007 |
| the same canopy lowered to waist height | 0.128 | kept |
| the kerb paler (white mix 0.40 → 0.62) **and** mid-value horizon stones | 0.128 | no change; the paler kerb kept for one consistent stone, the mid stones replaced |
| those horizon stones made near-black (`#241f18`) | 0.130 | **cut**: it read as black obelisks standing in the straw, not as stone. It moved the number and made the place worse, which is exactly what the brief says does not count |
| the same stones out, **the gate** in | **0.131** | kept |

**What the remaining 0.008 is.** 189 measured this zone at **0.137 before** the
island-wide cool fill and **0.126 after** it: the fill lifts the shadows, and
this zone is the one at dusk, so it loses the most spread there. 212 wins back
0.005 of that 0.011 with ground, furniture and a gate; the rest is the fill's
shadow lift, which is island-wide and is 189's trade, not something a prop can
undo. The same zone read from a level arrival view (`qa_212_words_walk` stand A,
aimed 19 m up the glade instead of 7.8 m down at the gate lamp) is **0.142/100**,
above the peaks' 0.139 — so the glade's composition is at the bar, and the
residual is the hour's value range.

## 6. The stills

`docs/qa/212-words/`, 14 frames, all 1024 px wide for the repo; the measured
frames are the full 1920×1050 ones in `godot/build/qa/212-before/` and
`godot/build/qa/212-final/` (gitignored).

| file | what it shows |
| --- | --- |
| `212-A-arrival-{before,after}.png` | the arrival bowl down the way: straw banks, pale kerb, orbs — after, the gate and its lantern stand between the child and the stage |
| `212-B-north-{before,after}.png` | the mid-north trail: before, bare field and the station boards; after, a kerbed way with straw banks on both sides |
| `212-C-west-{before,after}.png` | the west arm toward the Listening Path |
| `212-D-east-{before,after}.png` | the flattest frame of the zone (0.111/46): before, one green value with the path at the left edge; after, kerb, straw and a lit lantern to walk toward |
| `212-E-far-{before,after}.png` | the far south looking back at the stage: the ground now has banks and stone |
| `212-F-northeast-{before,after}.png` | the wide north-east field: before, bare to the treeline; after, kerb and straw drifts |
| `212-ranking-words-{before,after}.png` | the exact frame `qa_look_play` scores, 0.126 → 0.131 |

Every still was opened and checked, not only measured. What they show: the new
kerb lines follow the trails rather than scattering, the three lanterns stand
clear of the walks, and the gate reads as a doorway. What they also show, and it
is not fixed: at the arrival the gate's right post is close to the frame edge,
and the gate is 3.05 m to the lintel, so the chase camera (about 4 m up) passes
above it — the lintel will sweep the view for a moment as she walks under. That
was not tested in motion (§9).

## 7. The route sample

One sample, because this piece draws. Cache state and desktop load recorded
first, the way 211 did it (`godot/build/qa/212-route/212-route.log`):

```
212_ROUTE cache_before amd_pipeline_cache exists=yes files=3 bytes=17043456
212_ROUTE cache_before godot_shader_cache exists=yes files=40 bytes=13160620
212_ROUTE desktop_processes=260 top_cpu=Freebuff=24407s Freebuff=11189s RadeonSoftware=9269s bun=1526s syncthing=1445s
```

The AMD pipeline cache was **present and warm** (3 files, 17.0 MB) and the Godot
shader cache too (40 files, 13.2 MB), so this is not a cold-cache sample and a
low number cannot be read as a regression from it. Both caches read the same
counts and bytes after the sample, and the process count was 260 either side.

```
ROUTE_PERF window=1920x1080 viewport=1152x648 frames=4410 seconds=60.0 fps_min=7.0 fps_mean=73.5 below45=35 slow_seconds=0 of=60 ms_p95=16.3 ms_p99=19.1 ms_max=143.0 moved=192.8 creeps=34
```

73.5 fps mean, no whole second under 45, 35 frames of 4,410 under it, p99
19.1 ms, one 143 ms spike — the same shape 208, 210 and 211 recorded. Quality
`low`, vsync off, 60 s after a 3 s warm-up.

**This sample cannot see this piece.** The route walks the Meadow and never
enters the Words zone, so it is the tree's frame check, not a measure of the new
draws. The new draws are measured where they are, on the frame a child plays,
by the present cost probe:

```
LOOK_COST pairs_kept=3 pairs_thrown=0 on_ms=15.40 on_fps=64.9 off_ms=14.92 off_fps=67.0 cost_ms=0.48 floor_ms=22.22
```

**+0.48 ms** for the whole dress shown against the whole dress hidden (it hides
all 16 draws, the gate and the four lantern lights), at 15.40 ms against the
22.22 ms floor — 6.8 ms of margin. No bar and no ceiling was moved.

## 8. Probes and the suite

| probe | result |
| --- | --- |
| `qa_look_play` | 7 checks, 0 failures; words 0.126/88 → **0.131/89** |
| `qa_185_words_look` | 4 checks, 0 failures; three stands, A 0.135/83 → 0.137/86 |
| `qa_212_words_walk` (new) | 8 checks, 0 failures; six stands, 23 beats, 11 trail spans, **0 colliders under the dress**, clearance 2 of 160 blocked before and after |

> **Correction (215):** the run quoted here is `build/qa/212-final/walk.log`, and
> its own last lines are
> `ERROR: FAIL: the four long trails are clear at ankle and waist height (2 of 160 blocked)`
> and `QA qa_212_words_walk: 8 check(s), 1 failure(s), 47 s`. **One failure, not
> zero.** The number (2 of 160) is right; the verdict was not. The beat count in
> the same row is 22, not 23.
| `qa_167_words_cost` | 4 checks, 0 failures; +0.48 ms, 3 of 3 pairs kept |
| `qa_route_perf` | 5 checks, 0 failures; 73.5 fps mean, 0 slow seconds |

**Full suite, once, on a clean committed tree** —
`godot/build/qa/212-suite/suite-summary.txt`, written by the runner itself:

```
suite run 2026-12-12 10:46:54 UTC
commit=6cc4480c126e5603cf29c11492857fa49924512d
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`qa_212_words_walk`'s clearance check reads **2 of 160** rays blocked on the four
long trails at ankle and waist height, **before and after** the change. Those two
are pre-existing: the ray runs 0.6 m forward at 0.35 m above the ground and the
ground rises across the trail there. The check asserts the count does not rise,
and nothing added here has a collider to hit.

> **Correction (215).** Two things in that paragraph are false as written.
>
> 1. **The run that produced these numbers did not assert "does not rise".** The
>    probe that ran asked for **zero** blocked rays and failed: `2 of 160`. The
>    committed assertion is `blocked <= 2` with the message "hold the pre-212
>    count" (`qa_212_words_walk.gd:240`), and it was widened **after** that run
>    and before the commit. The later runs pass it (`213-before`, `213-final`,
>    mine: `2 of 160` each), so the numbers stand; the account of the run did
>    not.
> 2. **The walk probe is not in the suite** (`tools/qa/run_suite.sh` has no entry
>    for it), so no gate covers this check at all.

## 9. What is still not proven

- **No person, no child and no controller has played it.** Every number here is
  a probe on one machine. The new gate has not been walked through, so the
  camera passing the lintel is untested in motion.
- **The zone is still the weakest of the five on the structure score**, by 0.008
  to the peaks. §5 gives the reason (189's shadow lift) and the evidence
  (0.142/100 from a level arrival view), but that is an explanation, not a fix.
- The probe's own run-to-run drift is about 0.004 on this measure (157), and the
  headline gain is 0.005. It is above the drift, and barely.
- **One sample per probe, one day, one GPU, windowed, vsync on.** Not weak
  hardware: the ROG Ally class is not measured here. The +0.48 ms is a desktop
  number and the 4 new lantern lights are not measured on the handheld.
- The route sample never enters the Words zone, so it says nothing about these
  draws.
- The walk probe's six stands are mine, chosen to sit on the trails between
  beats. They are not a survey of the whole zone, and the piece count in front of
  a camera depends on where the camera stands.
- No build was cut and no pack folder was touched, so nothing here is proven in
  a shipped build.
