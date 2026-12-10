# Starlight Hollow

**A gentle first-person adventure where ages 5–7 learn letters, sounds, words and
numbers by exploring — not by answering quizzes.**

You wake in Sunbeam Meadow with a small firefly-bird named **Pip** on your
shoulder. Six arches lead to floating islands full of soft grass, paper lanterns,
bouncy creatures and hidden corners; a seventh place, **Lantern Hollow**, is not
on any arch until you have made a real wish.
There is a sleeping Star Tree to wake, a garden to grow, a market to visit,
keepsakes to find and a Star Tree Workshop to finish.

No timers. No lives. No wrong-answer punishment. Everything a child meets is
spoken aloud, so reading is never a requirement to play.

[Releases](https://github.com/kidseib/starlight-hollow/releases) ·
[Master plan](PLAN.md) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md) ·
[Agent handoff](HANDOFF.md) · [Design reference](docs/GAME_DESIGN.md) ·
[Report feedback](https://github.com/kidseib/starlight-hollow/issues/new)

> **Status:** the latest prerelease ships a Windows x64 ZIP and an Android test
> APK built by `.github/workflows/release.yml` from one commit, with SHA-256
> checksums. The current build has been played by one child; the next pass is
> watching more children play without prompting. See `docs/PLAYTEST.md`.

The current plan is in **[PLAN.md](PLAN.md)**: stability first, then a shipped
voice (recorded, not text-to-speech), then new activity types, then art.

## Why it feels different

- **Exploration is the reward.** Islands hide keepsakes, lantern trees, moonpetal
  ponds and quiet corners. You can ignore every sign and still have a place worth
  wandering.
- **Learning lives in the world.** A sign is a wooden board with pictures and
  symbols; a wrong answer fades to grey and leaves two friendly choices; hints
  arrive by themselves. Nothing is graded.
- **Everything is spoken, repeatable on demand.** Speech carries every
  instruction; on-screen text only mirrors it.
- **Gentle by design.** Calm-motion mode, no failure states, no streaks, no "come
  back tomorrow", no advertising, no purchases, no accounts, no network needed.

## The world

| Place | What is there |
| --- | --- |
| **Sunbeam Meadow** | Home. The Star Tree, Pip's garden and Moon Arbor, Momo's Wisp Market, the keepsake shelf, the Moonwell Grotto and six arches |
| **Letterleaf Grove** | Letter names, letter sounds, blending and first words |
| **Tallybrook Falls** | Counting, number order, addition and subtraction |
| **Pattern Peaks** | Picture patterns and watch-then-copy memory |
| **Storysong Glade** | Beginning sounds, rhymes, syllables and word building |
| **Pebblecount Cove** | Pictured quantities and small number puzzles |
| **Lantern Hollow** | The final chapter: a moonpetal pond, a lantern walk, four physical lessons, three staged puzzles, four hidden prizes and a moonword gate |

## Build 11.32 — chapter 1's flake is fixed, and the count is honest

The chapter 1 route now meets its 86 s bar in five runs out of five: **83.6,
83.4, 83.5, 83.6 and 83.5 s**, each with **15 interactions**. The old count of
13 was the harness: the rebuilt Meadow starts its own counter, and the total
keyed by zone name dropped its two touches. The count is now the child's real
count.

The slow runs that read 91–114 s on the same code carried frame stalls (5–25
frames over 22.2 ms); they were not an extra pickup. The chapter 2 payoff check
is green on this tree: 32/0, worst frame 17.21 ms, none over budget.

**What you'll notice in this build:** nothing new to see. The market still
stands solid, and its counter face still looks flat from four metres. This
build is a candidate, not a certified release (see
`godot/build/windows/11.32-market/BUILD.txt`).

## Build 11.31 — Momo's market stands up

The market in Sunbeam Meadow now has four solid stalls in the clearing south-east
of the path, each with counters, shelves and props that stop the child instead of
letting him walk through them. The counter fronts carry seams, a skirt and wear;
from the path they read as a shaded band and not as boards yet.

**What you'll notice in this build:** you can walk up to a market counter and
stop at it, and crates and sacks push back. The counter face itself still looks
flat from four metres. Chapter 1's 86 s bar is met in five runs of five
(83.6, 83.4, 83.5, 83.6, 83.5 s, 15 touches each); the bar is a recorded project
bar, and the probe's own check allows twelve minutes. This build is a candidate,
not a certified release (see `godot/build/windows/11.32-market/BUILD.txt`).

## Build 11.22 — the draw-attribution hunt is retired with numbers

The 12.6 s veil has now been attacked twice by scheduling and once by resource
count. This pass spent its boxed hour trying to attribute it to a draw group and
could not: the cold runs span **12,594–17,418 ms (1.38×)**, and the two runs with
a group hidden printed no confirmation that the switch applied, so they prove
nothing either way. No group was attributed, and that is the result.

The one measurement that moved something was a run with a **warm AMD driver
cache**: veil 5,439 ms and a 14.68 ms worst frame, **zero over budget**, with no
`golden_bud` spike. That is not a cold start and is not a fix, but it is the
first time one lever moved both numbers, so the next pass controls that cache
deliberately instead of guessing at draws. The stall itself is still real and
still red: it appears in most cold runs at 137–148 ms.

**What you'll notice in this build:** nothing in play. It answers a measurement
question and retires a line of work: the cold start still puts a child behind a
near-black screen (`screenshots/veil.png`) for several seconds to seventeen
seconds, and the next attempt has to change how much the frame draws, not what
is drawn.

## Build 11.23 — the Meadow's props are shared; the wait is still long and now says so

A headless inventory found the Meadow owning **1,722 mesh instances and 1,589
separate mesh resources** — 530 spheres and 285 cylinders minted one at a time.
`Scenery` now shares primitives by parameter, so the count is **867**. Nothing
visibly changes; the spawn still before and after is identical apart from
particle phase.

It did **not** shorten the veil: 12,594 / 12,731 ms against 12,595 / 12,744 ms,
and press-to-control 34,732 / 34,863 ms against 34,765 / 34,927 ms — inside the
run-to-run spread. The measurement says the cost is per-frame draw work (1,722
draws per warm frame), not the number of mesh resources; draw-call merging is the
next lever, and it needs its own pass.

The gate now states what a child would accept — **2.5 s** of veil and **22 s** to
control — and therefore **fails both cold runs**. It is not to be raised to make
a run pass.

**What you'll notice in this build:** nothing in the look; the world is built
from shared props and uses less memory. The long wait before you can move is
unchanged, and this build says so instead of hiding it.


## Build 11.22b — the wait before play is shorter, and now it is gated

11.22 measured the cost nobody had measured: after the storybook cinematic the
child sat behind a near-black veil for **14.6 s**, and pressing Play reached
control at **36.7 s**. This pass cuts that to a **12.6 s** veil and **34.8 s** to
control, and makes both a failing check in the packaged probe.

What went: the 56-frame golden-bud orbit and pitch sweep (11.22 proved warming
that view does not move the stall it was written for), the crown and Star-Tree
warm frames, the particle-burst warm, and half the pose ring and path sweep.
Vsync is off for the covered warm and restored before control.

What was tried and rejected with numbers: warming into a 160×90 offscreen
viewport that shares the world measured **22.4 s**, worse than 14.6, because the
extra pass re-renders the whole scene and particle pipelines doubled. Cutting 206
awaited frames bought about 1 s: the cost is **per first draw**, not per frame.
The remaining 12.6 s is the Meadow's own GPU first-draw work; the lever is fewer,
merged meshes rather than scheduling. A warm shader cache already gives 9.6 s on
the second launch.

The probe now measures `warmup_ms` and `time_to_control_ms`, prints
`PERF control`, and gates them at **13,000 ms** and **35,000 ms** ceilings, with
the check folded into `performance_pass`.


## Build 11.22 — the lantern's payoff is fixed; the golden-bud frame is still red

11.22 closes the two source gaps from the opening audit and fixes the lit
payoff. The lantern’s lit materials are created when the Words area loads, not
on the frame the lantern wakes, and the Words plinth exists at boot, hidden in
Meadow, so the covered warmup draws the real object before arrival.

The payoff stall itself was measured rather than guessed: **583.8 ms of the
600 ms frame** was the zone change synthesizing a 19.2 s music loop (and a 7 s
ambience loop) in GDScript. Both are now built behind the first-view veil (after one frame, so the veil has
painted) and cached, so the reveal frames land in **17.95 ms** and **17.08 ms**,
with **4.5 ms** and **3.8 ms** of script. Only `wishing-lights` is prewarmed;
prewarming every opening zone would have cost ~2 s of hidden handoff.

The golden-bud frame is narrowed but not fixed. Hiding the 250-mesh Star Tree
model, the crown orb and the HUD all leave it at ~138 ms, script work on that
frame is under 2 ms, and the wait stays in draw submission at the first steep
look-up.

**11.30 dev stamp — the Meadow path lanterns, certified:**
`builds/2026-12-09_1025_11.30-lanterns-dev/` (**197,859,968** bytes, SHA-256
`8a44fa85b9636379f222c130f08dc5ac38ad203b6806bf321ed6d2b6114953bf`).
Seven wooden lantern posts line the Meadow trail toward the garden: three lit,
one leaning, one half buried, no marker. Suite **51/51**, chapter 1 **82.5 s**
(14 interactions, fun 9) idle, chapter 2 **32/0** on a fresh base twice, resume
**8/0**, route **39/0**, returns **44/0**. The lantern probe is gated in
`run_suite.sh`; it reports 7 posts, 3 lit, none floating or buried, 0.68 m
clearance against the child's walked positions.

**11.24 dev stamp — the Falls ledge and the pond bridge:**
`builds/2026-12-09_0650_11.26-walkable-dev/` (**197,795,864** bytes, SHA-256
`32c74e4ca57c733f22f9af6cf73d661042e4fae5d29239a9a4fbe9c22359a56d`).
Tallybrook Falls has a stone shelf by the trail. Press jump at the wall and
the hands catch on that frame; a running jump is caught on the way up. Then a
short hang and a pull-up onto the top, where a warm stone pays only from there.
Probe **15/0** (walk in 3.4 s, catch **10.4 ms**, engine 0.0), suite
**0 failures / 0 FAIL** (50 scripts, `ledge_grip` included), chapter 1
**84.9 s** (bar under 86), chapter 2 **32/0**, resume **8/0**, route **39/0**,
returns walk **44/0**. The five gates were last run on `5a3b7ae`, one commit
before this stamp (`d3098d9`); they were not re-run for the collider and rock
corridor changes.
### What you'll notice in this build

- **A stone bridge over the pond.** Walk the Meadow path to the water and the
  plank crossing is now an authored stone bridge: a humped deck, kerb stones,
  curved parapets, a timber rail and two lantern posts with warm panes, set on
  the path itself. It reads at four steps away; at eight it is still small.


- **A place only your hands can reach.** On the Falls trail, a cracked stone
  shelf stands taller than a jump. Press jump at the wall and you catch the lip
  at once; a run-up jump is caught on the way up. Then you pull yourself onto
  the top, where a warm stone waits.
- **You can see it from the path.** A pale warm lip, moss and flat stones
  leading in from the trail show where to go.
- **Nothing else changes in play.** Warm-up and control budgets are unchanged
  and still red; the golden-bud look-up is untouched.

**11.22 dev stamp — the opening performance gate still fails:**
`builds/2026-12-08_0645_11.22-dev/` (**197,089,096** bytes, SHA-256
`a54dcabbaac091f31c55f5ddc42a1117ca5867ee05af9fef4b22295be0e1826b`).
Cold first-five: **143.17 ms** and **127.11 ms**, two over-budget `golden_bud`
frames each, 46/46 checks, 0 failures, 0 soft locks; both runs report
`performance_pass: false`. Lit payoff: **17.95 ms** and **17.08 ms**, 23/23
checks, 0 failures. Full suite: **48/48 PASS, exit 0**.

The hidden warmup before control now prints its own cost: **13.9 s / 15.6 s** on
a cold start. It is unmeasured by the gate and is the next performance item.

### What you'll notice in this build

- **The lantern wakes without a freeze.** Its reveal used to hang for about
  two-thirds of a second on a cold start; it now lands in one frame.
- **Nothing else changes in play:** the opening, lantern, captions and hand-off
  look the same.
- **One hitch is still there.** The look-up at the golden bud can still drop a
  single frame on a cold start. That is the remaining red gate item, and this
  stamp is labelled a dev stamp because of it.

## Build 11.21 — both opening stalls are measured, and still red

11.21 is an evidence build, not a performance pass. Both repeatable stalls were
traced cold from fresh processes, the causes were narrowed to renderer-side
work, and the two harnesses now fail honestly instead of hiding a p95. No
gameplay, content, caption or opening-arc change ships in this build.

**11.21 build and evidence (known blocker, not a green release):**
`builds/2026-12-08_0625_11.21/` (**197,084,296** bytes, SHA-256
`5fcdd342c7a33cc06e6ae2a446a35b4040d42cd0771f410d9aa6e64c5bd30cc0`).
- Packaged first-five, two cold runs: **143.85 ms** and **136.70 ms**, two
  `golden_bud` frames over budget in each. The 143.85 ms spike reports
  **15.99 ms process**, **5.53 ms physics** and **329 draws**; the following
  sample reports a **365.53 ms deferred process** time. A separate GPU profile
  probe peaked at `mossy_vines`, not `golden_bud`, so the counters still do not
  agree on the exact stage of the cost. The stall is not GPU draw work and is
  not reproduced by script timings inside `_opening_complete`.
- Opening payoff probe, two cold runs: **578.25 ms** and **595.74 ms**, 23
  checks with the payoff-frame check failing. The targeted plinth/sky warmup
  lowered the first run from 602.29 ms; it did not remove the stall. The wait is
  not process time and only 121 ms is setup.
- The full suite passed **48/48, exit 0** in one uninterrupted run.
- The +5 s hand-off still now exists (`11.21-opening-handoff.png`) with the
  exact next-want caption visible, and all three hand-off assertions pass.

The unproven Starlight Lantern sky warmup was removed. Hub, star, GateBloom and
voice-playback warmup experiments did not remove either stall and are not in the
shipped tree. The full investigation is in
[`docs/iterations/97-renderer-stall-instrumentation-11.21.md`](docs/iterations/97-renderer-stall-instrumentation-11.21.md).

### What you'll notice in this build

- **Nothing changes in play.** The opening, its captions and the hand-off are
  the same as 11.20.
- **The hand-off now has a still:** the +5 s view after the lantern wakes is in
  the stamp for review.
- **The performance gate stays red:** reaching the Grove arch still costs two
  short stalls on a cold start, and the lit lantern still has one long stall.
  This build measures them; it does not claim to have fixed them.

## Build 11.20 — the lantern reads first, and the next want is visible

The opening composition now starts on the destination. The Starlight Lantern is
centred in the first frame and fully inside it, instead of sitting clipped at the
upper-left edge; the destination point is `(616,323)` in a 1280×720 frame whose
centre is `(640,360)`. The Grove and Words thirds still project it at `(362,97)`
and `(362,98)`. Only the initial gaze changes; movement is identical.

After the lantern wakes, Honey's next line is protected from ambient chatter,
and two smaller sleeping return lanterns are visible in the same sky from the
first view. At
payoff +5 s the opening harness reads the exact caption *“I wonder who lit the
other return lanterns. Let's go find them.”* and finds a next-want point inside
the player's camera: the next want is both stated in words and placed on
the camera.

![The lantern centred at spawn](docs/screenshots/11.20-after/spawn-lantern-centred.png)

**11.20 build and evidence (known blocker, not a green release):**
`builds/2026-12-08_2017_11.20/` (**197,083,992**
bytes, SHA-256 `f650844660677715c4a1e41cd2d0e677be69a09d1be8facdf2391bf334960ce2`).
The opening harness is **22 checks, with the payoff-frame check failing**: the
measured payoff frame is **728.0 ms** (9.0 ms process, 111 draws), so the
hand-off works but the reveal is not frame-clean. The route still reaches the
payoff in **88.4 s**, **14 interactions**, **9.5/min**, **0 teleports / 0 forced
control**; spawn and hand-off assertions pass. The full suite is **48/48 PASS, exit 0** in one uninterrupted
run. The packaged smoke exits 0 at **87.6 fps mean / p95 12.96 ms**, max 139.43 ms, 908 mean draws. The packaged first-five route has **46/46 content checks, 0
failures, 0 soft locks**, but **`performance_pass=False` / `beat_gate_pass=False`**:
two repeatable **`golden_bud`** frames measured **142.82 ms at 16.250 s** and
**133.33 ms at 16.621 s** (135.5 fps mean, p95 11.11 ms).

### Known issue in 11.20

The repeatable cold-start `golden_bud` stall remains at the same beat, and the
new cold payoff probe found a second repeatable render stall: **728.0 ms at the lit payoff** (9.0 ms process, 111 draws). It is
renderer-side and not fixed by prewarming the lit materials or the payoff ring;
that prewarm was removed rather than left as dead code, and the harness now
fails on it. The golden-bud stall was not moved or hidden: 11.19 measured **142.71 / 133.33 ms** on adjacent frames;
voice warm, script timing and high-pitch warm experiments did not remove it
(**147.7 / 0–1 ms / 135.52 ms**), and a cold run still hit **139.34 ms** while
warm-cache runs were 13.77–15.83 ms. The evidence points at cold first-view
renderer work on the Star Tree rather than prop allocation; a proper fix is an
engine-level change. The packaged gate now refuses the repeatable pair rather
than letting a p95 hide it. The full investigation is in
[`docs/iterations/96-opening-spawn-and-handoff-11.20.md`](docs/iterations/96-opening-spawn-and-handoff-11.20.md).

### What you'll notice in this build

- **The lantern is the first thing you see:** it is centred and whole at spawn,
  with its body, cage and long gold shaft all inside the frame.
- **The hand-off is visible:** two other sleeping lanterns hang in the same sky,
  and Honey names them in one line after the big one wakes.
- **Nothing else about the walk changed:** the 11.18 speed, jump, glide,
  first-minute density and 1280×720 caption fit are unchanged.

## Build 11.19 — a reason to walk

The first ten minutes now has a destination you can see from the moment you take
control: a dark sky lantern hanging over the Words glade, its long gold shaft
crossing the horizon. Honey asks you to find its little star wick in the Grove
storybook, and the ask changes as you get closer. Carry the wick to the Words
plinth and the lantern wakes with a chime, a burst of warm light and a permanent
change in the sky; Honey then points at the other sleeping lanterns. The trip is
measured by a cold-start harness, not a checklist.

**Verified 11.19 build:** `builds/2026-12-08_0221_11.19/` (197,081,448 bytes,
SHA-256 `b97c244c4bc26bb1bac3e2e8f3d2dff6eadd70e3a753f243dc95432931a61c32`).
The 1280×720 opening harness is **19/19 checks, 0 failures**: **89.4 s** to
the payoff, **12 interactions**, **8.1/min**, destination visible at spawn
`(354,86)`, Grove `(362,97)` and Words `(362,98)`, **0 teleports / 0 forced
control**. The full suite is **48/48 PASS, exit 0** in one uninterrupted run.
The packaged smoke exits 0 at 73.8 fps mean / p95 13.89 ms; the packaged
first-five route is **46/46** with `performance_pass=True`.

### What you will notice in this build

- **Something worth reaching:** the lantern and its shaft are visible at spawn
  and at both thirds of the opening walk, and they never stop being the thing
  on the horizon.
- **A friend asks, not a quest log:** Honey names one small thing to find, then
  changes what she says when you are carrying it and when you reach the glade.
- **The arrival changes the world:** the lantern lights for good, the music
  lifts, and Honey immediately wants the next sleeping lantern woken.
- **The learning has no worksheet voice:** opening stations demonstrate with a
  warm stone or a prop trail; no lesson prompt, objective card or “zap a sign”
  hint is shown in Grove, Meadow or Words.

**For the grown-up to read aloud:** “Honey says there is a little star wick
hiding in the Grove storybook. Let's find it, carry it to the Words glade, and
wake the big dark lantern.” The first thing to try is walking through the
Meadow arch toward the gold light; the thing he is trying to reach is the
lantern hanging over Words, and the thing he gets to keep is its light in the
sky.

## Build 11.18 — the fun pass

The opening stops behaving like a worksheet. The run is faster and reaches its
top speed in a seventh of a second, the jump has a real hang and a readable
apex, holding jump at the top glides you across a gap, and a quick turn makes
the camera lead and settle. Sparkles, pop pads, breakable pots, squeaky puffs,
clatter and a bonkable little moss puff sit along the walk through Meadow, Grove
and Words, with a sound, a particle pop and a small camera answer on every
touch. Two memory lessons now play as watch-then-walk, not watch-then-answer.
The scripted first minute finds **31 interactions per minute** (31 encounters
in 60.0 s, slowest gap 4.6 s); the packaged first-five route is **46 checks, 0
failures** on `godot-alpha.11.18`.

### What you'll notice in this build

- **The run feels like running:** quick steering, a jump with hang time, and a
  glide that carries you over the meadow instead of dropping you.
- **Something is always nearby:** sparkle trails, squashy landing pads and pots
  that burst, spaced every few seconds along the path, not saved for stations.
- **It makes noise and answers back:** pickups chime, puffs squeak, the stone
  stack clatters over, and the little moss puff wobbles when you bonk it.
- **Watch, then walk:** the Peaks lights and the Words animals now ask you to
  copy the order with your feet.

## Build 11.17 — Lantern Hollow becomes a final chapter

The last island was the thinnest: no lessons, one puzzle and two secrets. It now
has **four station lessons and three staged puzzles**, all physical: a three-
lantern pattern, a four-wish count, a moon word, a two-plus-one lantern count,
a low/middle/high bell choir and a moth word-stone. Two new finds — the Wishing
Starwell and the Moon Paper Boat — join the existing pair, and the Moon
Observatory has a spoken wonder line. Every new line is a baked Kokoro clip and
preloaded; the body verbs reuse `LessonStation` (carry stones, step pads,
sequence circuits), and the lantern rows, bell posts, moth, Starwell and Paper
Boat are authored code props rather than generic trophy icons. The three
festival bells now send the player to the lantern pattern as the last key: the
wish stays dark until that pattern is solved, so the new lesson is part of the
final chapter rather than a side stop.

**29 of 33 station lessons are physical and 4 remain**, all demonstrated memory
rows. **11 of 20 staged puzzles use a body verb; 15 are not answer rows**
(11 body verbs, 3 page performances, 1 rhythm performance); the five Falls rising-bridge
rows stay because their answer row raises the authored crossing. The honest
total is **9 quiz-shaped learning stops of 53** (4 station memories + 5 staged
Falls bridges).

The packaged EXE now has a second route that leaves the Meadow, walks through
the Grove and Peaks arches, earns both resident pages with real walking, mouse
aim and E, saves, reloads from disk and proves neither page pays twice. It keeps
the same JSON/TXT report convention as the first-five route.

### What you'll notice in this build

- **Lantern patterns:** three lantern stones wake in order; step moon, star,
  moth and the lanterns answer.
- **Wish counting:** four little wishes glow in the dark; carry the four stone
  to the wish hollow.
- **Moon words:** hear mmm-ooo-nnn, then step on the moon word.
- **Lantern counting:** two lanterns and one more; carry the three stone.
- **The Bell Choir:** step low, middle, high and a little door of moths opens.
- **The Moth Word:** carry the moth stone to the glowing hollow.
- **Two new finds:** a Wishing Starwell and a Moon Paper Boat, placed off the
  main lantern walk; proximity only, as before.
- **A new moon wonder:** the existing Moon Observatory now has one spoken line
  for a child who reaches it.

**Verification:** **41/41 suite scripts pass** (`hollow_chapter`, `old_save`,
`character_beats` and `lesson_conversion` are new; `lesson_budget` and
`moving_targets` are green), the parse gate is **152 scripts, 3 shaders, 0
broken**, the packaged Hollow finale is **39/39 checks, 0 failures, 0 soft
locks, 0 fallbacks**, the packaged Grove/Peaks route is **32/32 checks, 0
failures, 0 soft locks, 0 fallbacks**, and the packaged first-five gate is
**46/46 checks, 0 failures, 0 soft locks, 0 input fallbacks, 0 frames over 22.2
ms**: **146.0 fps mean, 6.85 ms mean, 10.00 ms p95, 13.03 ms max**. The content
routes report 111.9 fps (Hollow) and 118.7 fps (Grove/Peaks) with 14 and 20 load
frames over 22.2 ms; both are content evidence, not the frame gate. The stamped
Windows build is `builds/2026-12-07_0549_11.17-final/` (197,395,312 bytes,
SHA-256 `e2d397e7…8283f7`, `godot-alpha.11.17`). Evidence is
in `docs/qa/11.17/`.
**Automated evidence only; no human, child, controller or touch review.**

#### Grove — Bramble Puff's quiet dell

| Before: the resident's corner | After: the authored nap beat |
| --- | --- |
| <img src="docs/screenshots/11.16-character/grove-resident.png" width="470" alt="Bramble Puff's quiet corner before the beat"> | <img src="docs/screenshots/11.16-character/grove-beat.png" width="470" alt="Bramble Puff's authored nap beat with its board and page"> |

#### Peaks — Snow Puff's warm spot

| Before: the resident's corner | After: the authored warm spot |
| --- | --- |
| <img src="docs/screenshots/11.16-character/peaks-resident.png" width="470" alt="Snow Puff's corner before the beat"> | <img src="docs/screenshots/11.16-character/peaks-beat.png" width="470" alt="Snow Puff's authored hearth beat with steam"> |

#### Peaks — pattern row to carry

| Before: answer cards | After: loose shape stones and the same pattern card |
| --- | --- |
| <img src="docs/screenshots/11.16-character/peaks-pattern-before.png" width="470" alt="The old Peaks pattern answer cards"> | <img src="docs/screenshots/11.16-character/peaks-pattern-after.png" width="470" alt="The Peaks pattern carry lesson with loose stones"> |

#### Storysong Glade — letter row to step circuit

| Before: answer cards | After: letter step pads |
| --- | --- |
| <img src="docs/screenshots/11.16-character/words-letter-before.png" width="470" alt="The old Storysong letter answer cards"> | <img src="docs/screenshots/11.16-character/words-letter-after.png" width="470" alt="The Storysong letter step pads"> |

The Words still is a composition record from the station's right side; it
records the converted C pad and the fan, while `lesson_conversion` walks and
asserts all three C→A→T pads rather than inferring the circuit from the frame.

## Build 11.15 — Learning by doing in Tallybrook Falls and Pebblecount Cove

The sections below are retained as the previous checkpoint's before/after record.


This build lifts the two weakest whole areas instead of adding another island.
Ten answer-row stations in Tallybrook Falls and Pebblecount Cove now use the
same physical verbs as the Meadow and Grove: carry a loose stone to its hollow
or step the numbered pads in order. The teaching content, spoken prompt, sign,
reward and save id are unchanged. **The total is now 12 quiz-shaped stations
and 17 physical stations**; the one remaining answer-row station in these
zones is `cove-memory`, because its objective is remembering a demonstrated
sequence, and carrying stones would remove the demonstration. The three staged
puzzle rows (`falls-bridge`, `cove-pebbles`, `cove-tide`) are separate puzzle
apparatus and were not part of this station conversion; they remain open.

Each zone also earns a reason to return after its star. A test-flight gantry
appears in the Falls and a review booth in the Cove; Wick and Admiral Pinch move
there for the return visit, and one zap plays their staged character moment and
earns one Story page. The hero mill wheel and lighthouse were already authored
in 11.3, so these are second authored landmark/character anchors, not a second
replacement of the same hero prop. W-09 moves from 5/10 to **6/10** for the
repeated island portal arch, one of the recorded repeated-prop targets. The
Lantern Hollow moon observatory is a sixth authored landmark kind outside the
recorded ten, so it is a bonus improvement and is **not** counted. Four recorded
targets remain. Both props are pre-warmed; stills are in
`docs/screenshots/11.15-w09/`.

### What you'll notice in this build

- **Tallybrook Falls:** the three-card counting, addition, more and subtraction
  rows are now loose berry stones around a hollow; number order is four step
  pads. Wick has moved from the bench to his test flight on a return visit.
- **Pebblecount Cove:** counting, addition, take-away, matching and more are
  now shell, apple and fish stones at a tide hollow. The Admiral reviews the new
  stand on a return visit.
- **Lantern Hollow's moon:** the flat orange disc is now an authored low-poly
  glowing moon face, inside an authored stone observatory ring with a carved
  base, eight orbit piers and paired lanterns, while the code still owns the
  seven orbiters and light.
- **Every island arch:** the repeated portal is now a timber arch with a sun
  medallion keystone, leaf brackets, hanging lanterns and planters instead of
  the old procedural vault.
- **A visible post-star change:** the new prop is gated on the star already
  being in the save when the island loads, so it cannot pop in during the visit
  that earned the star. Leaving and returning is the point.
- **Nothing new to learn:** the same objectives, voice lines, rewards, ids and
  accessibility alternatives remain.

#### Falls — row to loose stones

| Before | After |
| --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/falls-row-before.png" width="470" alt="Three answer cards at the Falls counting station"> | <img src="docs/screenshots/11.15-zone-lift/falls-row-after.png" width="470" alt="Three loose stones around the Falls counting hollow"> |

#### Cove — row to loose stones

| Before | After |
| --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/cove-row-before.png" width="470" alt="Three answer cards at the Cove counting station"> | <img src="docs/screenshots/11.15-zone-lift/cove-row-after.png" width="470" alt="Three loose stones around the Cove counting hollow"> |

#### Falls — bench to return character beat

| Before: empty bench | After: Wick at the test flight |
| --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/falls-character-before.png" width="470" alt="Wick's empty bench before the return beat"> | <img src="docs/screenshots/11.15-zone-lift/falls-keepsake-after.png" width="470" alt="Wick beside the authored test-flight gantry"> |

#### Cove — bucket to return character beat

| Before: Admiral by the bucket | After: the review stand |
| --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/cove-character-before.png" width="470" alt="Admiral Pinch by his bucket before the return beat"> | <img src="docs/screenshots/11.15-zone-lift/cove-keepsake-after.png" width="470" alt="Admiral Pinch beside the authored review stand"> |

#### Hero landmarks, unchanged

| Falls before | Falls after | Cove before | Cove after |
| --- | --- | --- | --- |
| <img src="docs/screenshots/11.15-zone-lift/falls-landmark-before.png" width="230" alt="Falls mill wheel before"> | <img src="docs/screenshots/11.15-zone-lift/falls-landmark-after.png" width="230" alt="Falls mill wheel after"> | <img src="docs/screenshots/11.15-zone-lift/cove-landmark-before.png" width="230" alt="Cove lighthouse before"> | <img src="docs/screenshots/11.15-zone-lift/cove-landmark-after.png" width="230" alt="Cove lighthouse after"> |

#### W-09 bonus — moon landmark, before and after (not counted)

| Before: procedural ring and disc | After: authored observatory |
| --- | --- |
| <img src="docs/screenshots/11.15-w09/hollow-moon-before.png" width="470" alt="The old procedural moon ring in Lantern Hollow"> | <img src="docs/screenshots/11.15-w09/hollow-moon.png" width="470" alt="The authored moon observatory in Lantern Hollow"> |

#### W-09 — repeated portal arch, before and after

| Before: procedural vault | After: authored arch |
| --- | --- |
| <img src="docs/screenshots/11.15-w09/hollow-arch-before.png" width="470" alt="The old procedural stone portal vault"> | <img src="docs/screenshots/11.15-w09/meadow-arch.png" width="470" alt="The authored timber portal arch in Sunbeam Meadow"> |

**Verification for this pass:** the full headless suite is **37 scripts / 37
PASS / exit 0**; the parse gate is **144 scripts, 3 shaders, 0 broken**. The
stamped Windows build is `builds/2026-12-07_0938_11.15/` (196,345,400 bytes,
SHA-256 `ac8f8a60…7d355826`, `godot-alpha.11.15`). The W-09 smoke test is
**0 failures** and the W-09 capture is **3 checks, 0 failures**. The packaged
1920×1080 46-check route passed twice on this exact binary, both clean across
the frame budget: **0 frames over 22.2 ms**, mean **132.1 / 134.0 fps**, p95
**11.25 / 11.67 ms**, worst **16.59 / 14.10 ms**. This is automated evidence
only: no human, child, controller or touch review. Logs and all route JSONs
are in `docs/qa/11.15-w09/` and `docs/qa/11.15-zone-lift/`.

## Learning without a quiz show

| Subject | How it appears |
| --- | --- |
| Letters & phonics | Letter boards, sound matching, blending a word from its sounds |
| Words & sentences | Word building, rhymes, syllables, simple sentence reading |
| Counting & number | Counting pictured things, number order, quantities, compare |
| Addition & subtraction | Small sums with pictures and counters, then numerals |
| Memory & patterns | Watch-then-copy sequences and repeating picture patterns |
| Problem solving | Finding what a tool opens, what a shape fits, where a path leads |

Adaptive difficulty is **per subject**: the pause screen's grown-up corner shows
how many signs a child has met and how often the first answer landed, then offers
Auto, Gentle or Stretch for reading and for maths independently. Rewards never
change with the level, so being helped is never a punishment.

The curriculum map — phonics order, maths progression, and the activity families
planned to replace "zap one of three pads" — is in
[docs/CURRICULUM.md](docs/CURRICULUM.md).

**Still ahead:** local co-op, separate child profiles, a full parent dashboard,
and the first physical/child playtest. Time, money, measurement, place value and
letter formation now all have shipped world activities.

## Toys, tools and things to find

- **Starbolt** — a friendly blaster that wakes signs, rings bells and pops
  harmless creatures into giggles. Forgiving aim, no damage, no death.
- **Leafwhisk** — a vacuum that gathers leaf drifts and sips away curtains of
  sleepy ferns.
- **Scanning gaze** — look steadily at a listening stone and it tells you a small
  true fact.
- **Garden and Moon Arbor** — bring gathered bundles to Pip's garden; fill the bed,
  then wake the arbor; every wish after that carves the moon further.
- **Thirteen keepsakes** — two hidden finds on every island and three in the
  meadow, shown on the meadow shelf and in each island's cairn.
- **Star Tree Workshop** — find a star shard on each island, then hang ornaments.
- **Momo's Wisp Market** — spend sparkles on permanent gifts. No real money, ever.

## Controls

| Action | Keyboard & mouse | Touch | Gamepad |
| --- | --- | --- | --- |
| Walk | WASD / arrows | Thumb pad | Left stick |
| Look | Mouse | Drag to look | Right stick |
| Zap / hold tool | Click | Zap button | A / trigger |
| Switch tool | Q or right-click | Tool button | B |
| Jump | Space | Jump button | A |
| Repeat the nearby sign | R | Repeat button | Y |
| Pause | Esc | Pause button | Start |

## Grown-ups: safety and privacy

- **Offline.** The game runs from local files; the Windows app blocks network
  requests during play.
- **No accounts, no ads, no microtransactions, no loot boxes, no energy timers, no
  push notifications.**
- **Local saves only**, with a previous-checkpoint fallback.
- **Recorded voice clips** ship with the game and play offline; every line is
  also captioned. No system voice is required.
- **No personal data is collected.** Please leave children's personal information
  out of GitHub issues.

## Build from source

Node.js 22 and npm.

```bash
npm ci
npm run dev        # http://localhost:3000
npm test           # 115 tests
npm run build      # production bundle in dist/
```

```bash
npm run build:windows                                   # Windows ZIP (needs Windows/Wine)
npx cap sync android                                    # copy dist into the shell
cd android && ./gradlew assembleDebug                   # debug APK (JDK 21 + SDK 35)
```

| Part | Implementation |
| --- | --- |
| World and first-person play | Three.js and vanilla JavaScript modules |
| Development and web build | Vite 5 |
| Windows app | Electron, packaged with electron-builder |
| Android app | Capacitor 7 WebView shell, Android SDK 35, landscape immersive activity |
| Renderer budget | Static mesh batching, far-island detachment, adaptive resolution (`src/world/staticMerge.js`, `src/engine/renderQuality.js`) |
| Art and sound | Original procedural geometry, canvas-drawn signs, synthesised music and effects |
| Font and speech | Bundled Fredoka font; recorded offline voice clips with captions |
| Save data | Local storage with a previous-checkpoint fallback |

## Quality, testing and releases

| Document | What it covers |
| --- | --- |
| [docs/QUALITY_AUDIT.md](docs/QUALITY_AUDIT.md) | Evidence-based review, findings by severity |
| [docs/PERFORMANCE.md](docs/PERFORMANCE.md) | Budgets, measured baselines, how to measure |
| [docs/TEST_PLAN.md](docs/TEST_PLAN.md) | What CI proves, conventions, manual gates |
| [docs/PLAYTEST.md](docs/PLAYTEST.md) | Device matrix and child-observation protocol |
| [docs/RELEASE.md](docs/RELEASE.md) | Versioning, publishing, rollback, signing |
| [docs/ADR-001-engine.md](docs/ADR-001-engine.md) | Why the engine stays |
| [docs/ADR-002-voice.md](docs/ADR-002-voice.md) | Why runtime TTS is being replaced |
| [docs/BACKLOG.md](docs/BACKLOG.md) | Ordered, sized work queue |

Every green push to `main` runs the full test suite, the bundle budget and a real
browser boot test, then publishes a prerelease with a Windows ZIP, an Android
APK, `SHA256SUMS.txt` and generated notes. The pipeline re-downloads what it
published and verifies the hashes.

Three.js (MIT) and Fredoka (SIL Open Font License) are used under their
licenses; their texts ship with the Windows app.

## Licence

Starlight Hollow is released free, with no money made from it. The **code** is
under the MIT License; the full text is in [LICENSE](LICENSE). Copyright 2026
kidseib2.

The art, fonts, voice clips and engine that ship with the game are third-party
or project material. They are credited in
[docs/ASSET_CREDITS.md](docs/ASSET_CREDITS.md), and the export's own credits are
in [godot/ASSET_CREDITS.md](godot/ASSET_CREDITS.md). Some of those files carry
their own terms, and those terms apply to those files instead of the MIT
licence. Read the credits before you reuse an asset.


## Build 11.22 (later same day) — the wait is the shader cache; the Meadow gets a second ask

Cold/warm matrix on the packaged EXE: **cold 10,426 and 11,589 ms with a
137–141 ms spike; warm 5,200 and 5,214 ms with none.** The AMD pipeline cache
could not be cleared at all (the driver holds its files), so the lever is Godot's
own `shader_cache`: the 10–12 s is the price of building it, and a second launch
only looks fast because the first one paid. A first double-click cannot inherit
that cache — it is per GPU and driver and lives outside the app — so the next
attempt has to cut the number of distinct shader variants built during the veil.

Chapter 2 is in the Meadow: a small dark lantern by the spawn path, Honey's baked
ask, a hint at eleven seconds that names the button instead of repeating the ask,
and a payoff that lights the first sleeping return lantern in the sky. Chapter 1
re-measured cleanly (86.5 s, 13 interactions, 9.0/min, 14.22 ms payoff frame),
but the probe's walk back failed, so chapter 2 is built and voiced and **not yet
measured end to end**.

## Build 11.41 (the Meadow's way out) — a light you can walk toward, and a path that answers

Walking out of the Meadow now has a destination you can see, and a way to run
to it. A nine-and-a-half metre brass beacon with a breathing amber orb stands on
the Letterleaf Grove arch, on screen from the spawn gate at `(313, 236)` in
1280x720. Eighteen worn discs and one-sided edge stones draw a **59.1 m** path
that bends east of the pond and then to the arch, readable from the camera a
child actually has; the old straight line ran through the water and stopped on
the pond rim.

Every disc carries a dim gold ember. Nothing is pressed: running over a disc
wakes it with a rising note and a warm stone, and when the line is lit the beacon
answers with a ring up the post and a chord. Ten seconds later the line dims by
itself and a child can run it again. There is no count, no reward and no save
key. Reduced motion keeps the embers still and skips the ring.

The crest is now at `(-14,-1,-4)`, where 86 % of the forward view fan is open;
crossing it opens the lens from 70° to 76° for a moment, once per visit, and does
nothing under reduced motion. The route probe measures **19/19 path samples with
a clear sightline** to the beacon at eye height, **7 of the first 10 discs** in
the frame at spawn, the light swinging **0.90–1.40** over three seconds, the crest
frame **83 % open** past 20 m, a mid frame **58 % open**, four discs woken by feet
alone, a finished run with the beacon peaking at **2.58**, a line that resets
itself, a second run that wakes again, and a real-input walk from spawn to arch
in **21.2 s**: **29 checks, 0 failures**. Stills at spawn, mid-route, mid-run,
crest and the finished run.

The crest lens is armed only after chapter 1 is paid, so chapter 1 keeps the lens
its stills were taken with. Re-measured on this tree, chapter 1 reaches its
payoff in **84.5 s** with 13 interactions and 9.2/min, payoff frame
17.2 ms (its probe's chapter-2 tail still fails where the recorded benchmark
did, so the 86.5 s / 13 / 9.0 record stands beside this run), and chapter 2 is
**32/0** cold and **8/0** on the second boot. **Automated evidence only.**


## Build 11.22 (chapter 2 measured) — a second ask, on the record

Chapter 2 has its own numbers instead of a failed route. From a cold boot on the
Meadow spawn the ask shows at **11.9 s**, a hint that names the button at
**20.1 s**, and the payoff at **21.3–21.8 s** — 4 interactions at **11.0 per minute**,
payoff frame **19.4–20.8 ms across three runs, none over budget**. A returning child who already
finished chapter 1 gets the ask on arrival and the payoff at **16.5 s**. Chapter 1
stays at 86.5 s, 13 interactions, 9.0 per minute and 14.22 ms.

Before chapter 1 is done the lantern is scenery: no ask, no zap. After a reload
it is lit, silent and unzappable.

The veil's variant count is **22 distinct material keys for 1,018 mesh
instances** — a small, ordinary scene, so the 10–12 s is pipeline build cost,
not variant sprawl. No cut was attempted because none fell out of the count.

A second process now proves the reload: quitting after the little lantern and
coming back finds it lit, silent, with no second zap — `CHAPTER2_RESUME
paid=true asked=false target=true sky_awake=true`. That check found a real bug on
its first run: the lantern read its save before the scene had handed it a game,
so a returning child would have been asked and paid again.

**Chapter 2 does not use chapter 1's verb.** Chapter 1 is a tap: point, zap, done. Chapter 2
is a hold — point at the little lantern and keep the button down for about a second.
The ember climbs while you hold it, dull to white, and falls back if you let go. The
post does not simply light: a small flame lifts off the paper and travels the 80 metres
to the first sleeper, and the sleeper wakes where it lands. On the way in, the lantern
breathes and a spark circles it, so there is something to walk toward before Honey
says anything.

## Build 11.24 — all three opening zones answer when a child comes back

Each of the three opening zones now has one findable secret and one small
lantern that wakes with the Star Lantern:

| Zone | Secret | Lantern | Why walk back |
| --- | --- | --- | --- |
| Sunbeam Meadow | brass crate bell on the market row at `(11,-0.07,20.9)` | at `(-9,-2,11)`, a few steps off the trail | the bell rings for you; the lantern wakes when the big light does |
| Letterleaf Grove | paper star at `(3.2,26)` | at `(-2.4,24)` | somebody wished on the star; the lantern keeps the arch company |
| Words | smooth warm pebble at `(3.0,26.5)` | at `(-2.2,24.5)` | the pebble is still warm; the words glow on the lantern glass |

Every destination pays ten sparks once, leaves the world, and stays paid
after a reload. Each lantern is dark until the Star Lantern wakes, then lit
for good. Walk to one and it answers once per visit. No new HUD, no quest.

Proved by walking, not by placing the child: `qa_returns_walk.gd` starts at
the Meadow spawn, pays the bell, walks the arch to the Grove, pays the star,
walks home and on to the Words arch, pays the pebble, reads every caption off
the HUD label, wakes each lantern on the flag tick, and reloads once.
**44 checks, 0 failures, exit 0** (`qa/returns-walk`). The Meadow-only probe is
**14 checks, 0 failures** (`qa/meadow-return`).

The same build re-measured every gate: suite **PASSED, 0 FAIL** (2,574 PASS
lines); chapter 1 **85.4 s**, 13 interactions, **9.1/min**, payoff frame
**16.91 ms, 0 over** (3.6 s of an earlier 5.2 s gap were the return lantern's
debug print inside the payoff window; 1.6 s remains as run variance); chapter 2
**32/0**, resume **8/0**; route probe **39/0**. Details in
`docs/iterations/111-reading-returns-13.6.md`.

**What you'll notice in this build:** a tiny brass bell on the market stand;
a pale paper star at the Grove arrival; a smooth pebble by the Words gate; and
after the Star Lantern wakes, a small lit lantern near the path in each of the
three zones that answers when you step up to it. The Meadow's lamp is proved
dark-then-lit on the flag tick; the other two are proved lit and answering.

Part A of the same pass names the windowed walker's limit instead of hiding
it: trail points 37–39 at `(1.6, 0.4, -18.6)`, `(12.1, -0.4, -25.7)` and
`(20.5, 0.1, -33.3)` are not reached in 60 s, and the pond-hedge bend between
`(3.29, 0.05, 12.03)` and `(-5.45, -0.16, 4.65)` costs the 5.3 s gap.

## Build 11.29 — the Meadow path lanterns

The seven trail lanterns, the bridge frame owner and the honest lantern clearance (0.68 m measured against the child's walked positions).

**What you'll notice in this build:** seven wooden lantern posts along the Meadow trail toward the garden, with iron straps, warm glass on three of them, one leaning and one half buried — and no marker pointing at any of it.

**What you'll notice in this build:** the seven Meadow trail lanterns, three of them lit, one leaning, one half buried — and a gate harness that gives every chapter 2 run a fresh save.
