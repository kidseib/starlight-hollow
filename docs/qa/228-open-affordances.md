# 228 — two places that now say what they are for

A child walked past the market and over the bridge without knowing either was a
place for something. Both were judged from where a child stands — third person,
on the ground, 5–8 m away — and both were changed there, not in the air.

Stills: `docs/qa/228-open-affordances/`, each after beside its before, same stand,
same probe. Probe: `godot/tools/qa/qa_228_places.gd`, four standing views, 1920×1080
windowed, chase camera, the same four look numbers `qa_look_play` prints, plus the
draws and primitives in that frame and a 300-frame mean.

## What a child now sees at the market

**Before.** Three timber frames with a bunting line above them: posts, a thin roof
edge, a pale board across the middle, small goods behind it. From the path it read
as scaffolding with washing on it.

**After.** Three cloth-draped booths. Each of the square's stalls carries:

- a cloth apron over the counter face, and a second cloth panel over the pale
  timber board above it, so the whole side is cloth and not fence;
- six vertical cloth stripes in that stall's own awning colour, alternating with
  cream — the stripe is what says "market" at a glance;
- a cream rail at hand height and five scalloped cloth tabs under it;
- goods standing over the counter lip: three shapes at three heights.

The square also gained a **brass bell on its own small frame** at the open corner,
with a yoke and a clapper. The walk-in ring the square already played now swings
it (`ring_bell()` from `_market_arrival`): same trigger, same clip
(`bell_market.wav`), no new sound and no new system — the sound finally has
something to come from. A barrel with hoops and a crate stack with goods sit
beside the two counters. The three lantern globes over the counters and the
square's warm pool are brighter, so the market is the warmest spot in that frame.

No story line was added, no beat, no collider, no walk.

## What a child now sees at the bridge

**Before.** The near bank showed a deck, a pond and a wall of dark hedge. The far
bank carried a lit post and a paper lantern, and both were lost against the
leaves.

**After.** The far bank carries a **gate**: two pale stone posts with a warm lamp
on each head, a stone lintel with a warm cloth banner, a lit lantern hung under
the lintel, a warm pool of ground beneath it, and five pale paving stones from
the deck's end to the gate. Pale stone, not timber: the first draft's dark timber
posts vanished into the hedge behind them. It stands as close to the deck as the
ramp allows (the ramp ends 6.45 m out), because at 18–20 m a gate has to be big
to be a gate. The old far-bank post's head gained a warm ring, and the path
stones lead the eye out of the deck and through the gate.

The gate is real geometry on the walked path (path 4 runs (-15, 5) to (-20, 0)),
not a backdrop: the pale stones and the gate stand on the ground the child walks
onto.

## The look numbers, before and after

`qa_228_places.gd`, structure / 4-bit colours, from the saved 1920×1080 still.
Before: `godot/build/qa/228-before228/places.log`. After:
`godot/build/qa/228-after228/places.log`.

| view | stand | before | after | move |
| --- | --- | --- | --- | --- |
| market, 8 m | (1.2, 12.0) aimed at the square | 0.207 / 103 | **0.208 / 109** | +0.001 / +6 |
| market, 5 m | (2.7, 10.4) aimed at the counters | 0.201 / 103 | **0.203 / 100** | +0.002 / **−3** |
| bridge, near bank | (‑7.4, 14.5) aimed at the gate | 0.235 / 116 | **0.231 / 114** | **−0.004** / −2 |
| bridge, past the crown | 2 m beyond the crown | 0.168 / 103 | **0.178 / 109** | **+0.010** / **+6** |

The probe's drift on this measure is about 0.004 per `qa_look_play`'s recorded
history, and this piece's own repeats of the **same** bridge-near frame moved
0.237 → 0.231 → 0.234 with **no geometry change between them** — so the real
swing on this stand is nearer 0.006 than 0.004. On the before/after pair only
**the view from past the crown is outside it (+0.010, colours +6)**; the near-bank
view is **slightly down (−0.004)** and both market views are +0.001/+0.002.

That is the honest reading: the market's frame-wide spread barely changed even
though its still clearly changed, because the market is about a fifth of that
frame and the measure is frame-wide, and cloth in the frame's colours replaces
pale timber with something darker. The evidence for the market is the still and
the hide test below, not the score.

### The hide test: can the stand see it at all?

Hide everything this pass built, draw the same frame again, and count the samples
in the band the place occupies that changed by more than 0.02 luminance:

| stand | group hidden | nodes | samples changed | mean abs Δ |
| --- | --- | --- | --- | --- |
| market, 5 m | `market_read` (aprons, stripes, rails, tabs, goods, bell, frame, barrel, crates) | 32 | **66 of 768 (8.6%)** | 0.0261 |
| bridge, near bank | `bridge_arch` (posts, beam, banner, lamps, lantern, light, pool) | 11 | **45 of 768 (5.9%)** | 0.0111 |

So the market pieces are plainly in that stand's frame, and the gate is visible
from the near bank but covers about 6% of the band it sits in. Stills
`market-near-after-nomarket.png` and `bridge-near-after-noarch.png` are the same
frames with the pieces hidden.

### The other zones, as controls

`qa_look_play.gd`, same probe, one run with the change stashed
(`godot/build/qa/228-look-before/look.log`) and one with it
(`godot/build/qa/228-look-after/look.log`):

| zone | before | after |
| --- | --- | --- |
| grove | 0.144 / 89 | 0.144 / 89 |
| falls | 0.143 / 121 | 0.143 / 121 |
| peaks | 0.139 / 99 | 0.139 / 99 |
| words | 0.140 / 85 | 0.141 / 86 |
| cove | 0.147 / 82 | 0.147 / 82 |

Four of five are identical to the digit; words moved +0.001, inside drift. The
change is in the Meadow's own world and no island zone can see it.

## Draws and primitives

Same four stands, same probe, average of 300 frames each:

| stand | draws before → after | primitives before → after |
| --- | --- | --- |
| market, 8 m | 478 → **522** (+44) | 741,696 → 745,824 |
| market, 5 m | 425 → **469** (+44) | 730,586 → 734,714 |
| bridge, near bank | 445 → **464** (+19) | 757,219 → 760,121 |
| bridge, past the crown | 207 → **225** (+18) | 606,028 → 608,848 |

The market's +44 is the cloth MultiMesh (one draw), the bell and its frame, the
barrel, the crate stack and the goods. The bridge's +18 is the gate, its five
paving stones and the pool.

**Six materials for the whole pass, made once and shared.** The first draft used
twelve (one per apron, a separate fruit, cream, iron and timber for each prop) and
it cost a **1.5 s frame** the first time the route saw the market — see the route
section. The stable count matters more than the shape count on this renderer
(224: a material is a shader program to compile the first time it is drawn).

## Frame cost at the stands, and why it is not quoted as a change

300-frame means at the four stands: 7.76 / 7.80 / 8.38 / 9.40 ms after, against
8.34 / 8.43 / 9.91 / 11.15 ms before. **Those two sets are not comparable**: the
same stand on the same tree read 7.12 ms in one run and 10.51 ms in another while
this piece was being built, a swing of 30% with no code change. The route sample
below is the cost evidence; the stand means only say that every stand stays well
inside 22.2 ms (worst frame 22.0 ms of 300 at one stand, no frame over 22.2 in
any of the 16 samples).

## Route: three runs

`qa_route_perf.gd` — the Meadow route, the only one that walks past the market.
1920×1080, vsync off, `QA_QUALITY=low`. Final code:

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 (`r4`) | 125.3 | 11.8 ms | **141.7 ms** | 33 | **0 of 60** | 188.0 m |
| 2 (`r5`) | 92.4 | 15.3 ms | **143.2 ms** | 34 | **0 of 60** | 187.7 m |
| 3 (`r6`) | 91.6 | 15.4 ms | **139.6 ms** | 34 | **0 of 60** | 192.2 m |

No slow second in any run, no frame above 143.2 ms, against the ~250 ms watch
line. Logs `godot/build/qa/228-route/r4–r6.log`.

**The first draft failed this gate and the note keeps it.** With twelve materials
the same probe, three runs, read:

```
r1  fps_mean=71.6 slow_seconds=2 of 59 ms_max=1527.1 creeps=32 moved=172.5
r2  fps_mean=74.6 slow_seconds=3 of 60 ms_max=1142.1 creeps=33 moved=172.6
r3  fps_mean=82.0 slow_seconds=3 of 60 ms_max=930.9  creeps=33 moved=172.4
```

A 0.9–1.5 s frame the first time the route turned to the market: the new
materials' shader programs compiling at first draw. Cutting to six shared
materials and removing every collider this pass added brought the same probe to
0 slow seconds and a 143 ms worst frame. The logs of the failed set are
`godot/build/qa/228-route/r1–r3.log` and are left in place.

Creeps (the probe's own count of seconds the child could not move) read 32–34 in
both the failing and the passing set, so they are not this piece's: the route's
own blockers and the machine account for them, and the same count appears before
and after the collider removal.

## Cached returns, all five island zones

`godot/world/qa_219_entry.gd`, `--qa-219-entry --qa-rounds=3`, 1920×1080 windowed,
three visits per zone; the first visit builds, the second and third come back from
the zone cache. Millisecond to the first moving frame:

| zone | visit 1 (build) | visit 2 (cached) | visit 3 (cached) | worst frame, cached |
| --- | --- | --- | --- | --- |
| grove | 4,460.7 | **33.5** | **50.7** | 22.0 / 29.2 ms |
| falls | 2,445.0 | **105.5** | **67.2** | 100.5 / 52.2 ms |
| peaks | 6,090.5 | **61.8** | **77.5** | 52.7 / 61.5 ms |
| words | 9,102.7 | **61.1** | **50.4** | 53.3 / 37.5 ms |
| cove | 11,496.3 | **57.8** | **52.6** | 57.2 / 43.3 ms |

The Meadow is the hub and has no entry of its own — it is the frame the game
boots into. All five cached returns are inside 227's recorded 29–63 ms **except
one**: the Falls' second visit read **105.5 ms** with a 100.5 ms worst frame. One
visit, one run, not reproduced in the same zone's third visit (67.2). Logs
`godot/build/qa/228-entry/<zone>.log`.

## Start

`qa_180_fill.gd`, windowed 1280×720, `FILL180 control_ms`. Idle bar **8,000 ms**;
eight-loop bar **10,000 ms**. Eight loops are eight PowerShell `while($true){}`
processes. Logs `godot/build/qa/228-start/`.

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle, desktop quiet | **6,885** | **6,930** | 8,000 | **yes, both** |
| eight loops | **9,318** | **9,651** | 10,000 | **yes, both** |

Neither bar was crossed. 227 crossed the loaded bar twice by 65 and 146 ms on the
same script; this piece does not, and no bar was moved.

## Suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/228-suite4`, on a clean tree at
`ed4ff9a`. `godot/build/qa/228-suite4/suite-summary.txt`:

```
suite run 2026-12-13 00:07:36 UTC
commit=ed4ff9a12541c65f486c29ada40e0672ee3ab4ce
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Same 68 entries and the same 3,094 pass-lines as 212–227. No bar was moved and
no ceiling raised.

This is the run on the pushed code. Three runs before it are recorded, not
dropped:

- `build/qa/228-suite` read `tree=dirty` at `f181291` because this note was
  untracked while it ran — every entry still passed.
- `build/qa/228-suite2` was green and clean at `26cc3bb`, before the cloth
  stripes' height was corrected: one mesh serves the whole MultiMesh, so the
  stripes drew at the tab's 0.34 m and read as small patches instead of
  full-height bands. Their size is now a scale on the instance.
- `build/qa/228-suite3` was started at `ed4ff9a` and cut off by a machine
  restart at 4 of 68 entries, so it is not a result. The run quoted above
  (`build/qa/228-suite4`) replaces it.

## What is still not proven

- **The market's frame-wide look score barely moved** (+0.001 at 8 m, +0.002 at
  5 m) and its colour count at 5 m went **down 103 → 100** — more dark cloth in
  the frame. The still and the hide test (8.6% of that band changes when the
  pieces are hidden) say the place reads differently; the score does not say it
  reads better. That judgement is the reader's, from the stills.
- **The near-bank bridge view is slightly worse on the score** (−0.004), which is
  inside this stand's own 0.006 swing but is not a gain. The gate is 18–20 m away
  and covers about 6% of the band; the view from past the crown is where the gate
  moved the number (+0.010, +6 colours).
- **This probe's own repeats disagree by up to 0.006** on one unchanged frame
  (bridge-near 0.237, 0.231, 0.234), so a move under 0.006 from a single
  before/after pair is not evidence of anything.
- **Nobody has played it.** Motion is not in a still: the bell swings only when
  the walk-in ring fires, the gate lantern drifts, the pennants ripple. The bell's
  swing and the lantern's drift were not watched by a person or by a probe in
  motion.
- **The bell rings on walk-in, not on a button.** The square's trigger is
  proximity (7.8 m of (8.0, 5.6), re-arms past 13.5 m, 24 s floor); the bell now
  has a body, but a child cannot choose when it rings. Buying at the market is
  unchanged and still needs the child close to the pavilion: at the 5 m stand the
  market's own `quote` reads **−1**, so nothing is on offer from there.
- **No collider on anything this pass added.** A child can walk through the
  barrel, the crate stack, the bell frame and the gate posts. That was chosen
  after the first draft's route failed; the colliders were removed together with
  the material cut, so this note cannot say which of the two caused the frame
  spikes, only that the pair did and that removing both fixed it.
- **One machine, one day.** The stand frame means drift by up to 30% between
  runs on this desktop, and the route mean by 30% between runs minutes apart
  (125.3 against 91.6 fps on the same code). Draws and primitives are the stable
  cost numbers; milliseconds are not.
- **The far gate stands 1.6 m past the ramp's end**, as close as the ramp
  allows. Whether a child reads it as "walk through" rather than "a frame on the
  bank" is not measured.
