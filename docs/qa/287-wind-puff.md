# 287 — the wind puff (the second mechanic)

Date: 14 December 2026. Version stays `godot-alpha.11.57`. No build was cut and
no version was bumped.

## What it is

The leaf gun's second action: a short cone of moving air. It damages nothing and
it never touches the child.

- **Cone:** 6.0 m of reach, 0.55 rad (about 31°) either side of the aim, plus a
  1.6 m ball around the muzzle so a puff at her own feet still answers. The rule
  is `WindPuff.in_reach()`, a static function, so the suite reads the same rule
  the game runs.
- **Lift:** in the air, once per air time, `velocity.y = max(velocity.y, 5.6)`.
  The jump is 7.4 m/s, so a puff after a jump tops about a metre above the jump
  apex — enough for a low wall, well under the glide, which stays the
  long-distance tool. `Explorer.puff_lift_allowed(airborne, used, gliding)` is
  the whole rule, and the flag is cleared by the floor and by nothing else.
- **Aiming:** the direction is the same head-facing ray the aim uses
  (`rotation.y` + `look_pitch`), with the same `LOOK_PITCH_LIMIT`. The aim ray,
  its 0.50 rad guard, the look clamp, the glide numbers, the 1.03 s jump and
  every route check are untouched.

## Buttons

| Where | Puff | Why it cannot clash |
|---|---|---|
| Keyboard | `F` | jump `Space`, zap `E`/click, tool `Q`/right click, view `V`, replay `R`, codex `C`, pause `Esc` — all taken, `F` is free |
| Pad | D-pad up (button 11) | `A` hop, `X` use, `B` tool, `Y` listen, `LB` codex, `RB` view, `Start` pause — D-up is unbound |
| Touch | its own round button, `✧`, at `frame - (168, 178)` | the nearest other spot is the hop at (182, 66); the hit circles do not overlap |
| Prompt | the HUD's own badge and legend | `✧  Puff the wind here` shows once, the first time she is within 6 m of an authored use; the legend gains `✧  F` (keyboard) and `D↑  Puff` (pad) |

The touch glyph is `✧`, which is already in the warm glyph set, so it rasterizes
no new atlas entry on the first frame it is drawn.

## Feel

- A real gust: two new clips in `AdventureSound` — `gust` (0.62 s of soft noise,
  quieter than a landing) and `lift` (three rising notes), the lift played
  0.09 s after the gust so the child hears the push and then hears herself rise.
- A visible curl: 26 soft motes and one expanding paper ring, both built once.
- A small lens push (`fov_kick = 1.8`, settles in about 0.3 s), never a camera
  reposition.
- Leaves that move: every authored prop stirs while the child is near it, so the
  use shows itself without text.

## The three authored uses

| Zone | Prop | What moves | Anchor (from the zone's own data) |
|---|---|---|---|
| Meadow | pinwheel + bramble gate | a puff spins the pinwheel and swings the gate leaf 1.35 rad open | first sunbeam `+ (5, 0, 3)`, ground-snapped |
| Falls | chain-hung log between two stone posts | a puff nudges the log aside (weight 0.35, so it reads heavy) | first lesson stop `+ (3.6, 0, 2.6)` |
| Words | paper bird under its perch | a puff lifts the bird 1.05 m back onto the perch | first lesson stop `+ (3.6, 0, 2.6)` |

Each use also carries six loose props (leaves, pennants, a small pinwheel) that
flutter when she is near and kick when she puffs. `FunPass` answers every puff
too: pickups bounce, pots rock, the squeak puffs squish, the stone stack topples.
Nothing is taken or broken by wind, so a puff is never a cheaper zap.

## Stills (opened and checked)

All six are in `godot/build/qa/287/stills/` and came from one windowed run
(`qa_287_puff_stills.gd`, 14 checks, 0 failures, 51 s, 1280x720).

| Still | Bytes | What it shows |
|---|---|---|
| `287-meadow-pinwheel-before.png` | 721,701 | the child facing the shut green gate leaf, the hint badge and the `✧ F` legend |
| `287-meadow-pinwheel-after.png` | 734,550 | the gate swung open (leaf edge-on), leaves fluttering, the puff dust at her feet |
| `287-falls-log-before.png` | 551,047 | the log hanging in the gap between the two posts, `✧ Puff the wind here` up |
| `287-falls-log-after.png` | 545,036 | the gap clear, the log swung up under its beam |
| `287-words-bird-before.png` | 592,730 | the paper bird on the ground beside the perch |
| `287-words-bird-after.png` | 591,011 | the bird up at perch height, wings flapping |

Weakness seen in the pictures: the Falls and Words uses sit beside a lesson
station, so the frame is busier than it should be. The props read, but a future
piece should move them a few metres off the lesson footprint.

## Cost measured

`qa_287_puff_cost.gd`, headless, 20 loose leaves, 600 frames of `advance()` and
30 blasts:

```
PUFF287_COST props=20 frames=600 advance_mean_us=13.1 advance_worst_us=217
              blast_calls=30 blast_mean_us=30.1 blast_worst_us=117 hits=480
```

13 µs a frame for 20 moving props and 30 µs for one blast. This is script time,
not a windowed frame capture: the stills run is the only windowed run of this
piece and it was not a frame trace. Nothing here changes the 45 fps floor, the
75 fps target, or the two ~1,000 ms stalls at ~35 s and ~40 s, which stay closed
and were not chased.

## Suite

`godot/tests/wind_puff_smoke.gd` (new entry `wind_puff` in `run_suite.sh`):
a light prop moves, a heavy prop does not, a prop behind or out of reach is
missed, a solved prop never counts twice, the lift truth table (air only, once,
never on the sail, below the jump), an empty blast returns 0, both clips exist
and the gust plays. Measured alone: 24 checks, 0 failures, exit 0.

**Full suite** (`powershell -File tools/qa/windows/qa.ps1 -Out build/qa/287-suite`)
on commit `8035ae1`: **entries=72, pass-lines=3,277, fail-lines=0, exit=0,
verdict=SUITE PASSED**. 72 because `wind_puff` is new; 3,277 because it adds 24
`PASS:` lines to 283's 3,253. The summary records `tree=dirty` only because the
`HANDOFF.md` entry for this piece was written while the suite ran; the game code
it tested is exactly `8035ae1`.

**`qa_third_person`:** 55 checks, 0 failures, `AIM283 gap=0.21794 rad
view_pitch=1.0939 ray_pitch=1.2087` — the shipped aim ray and its guard are
unchanged. That run (`build/qa/287-third`) overlapped the suite for its last
two minutes; 286's suite-side count was 53.
