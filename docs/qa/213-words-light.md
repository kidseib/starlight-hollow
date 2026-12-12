# 213 — the Words zone's own light

212 put 84–187 pieces of ground furniture on the three bare stands and the
structure score moved 0.126 → 0.131, inside the probe's ~0.004 drift.

> **Corrections (piece 215, 12 December 2026).** The audit of 214 found five
> sentences here false or misleading, and 215 found the 456 ms frame was not a
> one-off. Each is corrected in place, with the false claim left visible. What
> was wrong:
>
> 1. **"inside the ~0.004 drift"** — 0.005 is outside 0.004; 212 §9 itself says
>    "above the drift, and barely".
> 2. **"The three trail lanterns and the gate lantern: 1.9 energy, 8.5 m"** —
>    three are; the gate lantern is **1.15 energy, 6.5 m**.
> 3. **"The measured difference is −0.25 ms"** — that is a difference of two
>    means inside a 0.9 ms per-pair spread, its control leaves the brighter
>    lanterns burning, and it measures the ambient only. Re-measured at
>    **+0.07 ms**: the honest sentence is "no measurable change", and the lantern
>    change was not measured at all.
> 4. **The attempts table row E** carries the final run's numbers, not attempt
>    `a5`'s (0.140/**86**, **−0.48 ms**).
> 5. **"raised the frame's mean brightness (0.299 → 0.360 at B)"** — 0.299 is
>    attempt **C**'s mean; the zone's baseline was 0.329.
> 6. **"Every stand rose, five of six by more than drift"** — all six rose by
>    more than 0.004.
> 7. **The 456 ms frame** repeated in **3 of 3** runs (214, then 215), so it was
>    never a one-off; piece 215 located and fixed it (`docs/qa/215-words-stall.md`).
>    *(Correction, piece 217: that attribution is wrong. The three runs were
>    **213's own** route run (455.9) and **214's** `route1` and `route2` (456.3,
>    454.8); 215 then found it in **three more** runs of its own. See
>    `docs/qa/216-audit-215.md` §5.1.)* The zone
still read dull because the furniture was never the problem. 189's island-wide
cool fill (ambient lerped 0.35 toward `#8fb6d8`, `SkyFill` at `#9fc4e8`, energy
0.22) lifted the shaded side of everything, and the Words zone is the one whose
authored hour is dusk, so it lost the most: 0.137 before the fill, 0.126 after.

This piece gives that zone its shadow side back, at dusk only, and leaves the
fill alone for the other four zones.

## The six before scores

`qa_look_play.gd`, 1920×1080 windowed, each zone at its own arrival view aimed
at its opening lamp, its own hour. Log: `godot/build/qa/213-before/ranking.log`.

| zone | structure | colours | mean |
| --- | --- | --- | --- |
| grove | 0.144 | 89 | 0.460 |
| falls | 0.143 | 121 | 0.471 |
| peaks | 0.139 | 99 | 0.387 |
| **words** (dusk arrival, at the lamp) | **0.131** | **89** | 0.329 |
| cove | 0.147 | 82 | 0.595 |
| **words** (level arrival, `qa_212_words_walk` stand A) | **0.142** | **100** | 0.362 |

Ranking before: `words=0.131/89 peaks=0.139/99 falls=0.143/121 grove=0.144/89
cove=0.147/82` — the Words zone was the weakest zone in the game.

## What was tried, and what each one cost

Every attempt is the same probe, the same stand, the same hour; only the zone's
light numbers change. Cost is `qa_213_words_light_cost.gd`: 120 frames shown,
120 with the zone's light off (the shared hour the other four zones get), three
pairs, control samples over 45 ms or 1.5× the shown sample thrown away. Floor
22.22 ms.

| # | ambient ×| warmth | key light | lantern pools | words | cost |
| --- | --- | --- | --- | --- | --- | --- |
| — | 1.00 | 0.00 | shared sun only | 0.95 / 5.5 m | 0.131/89 | — |
| A | 0.62 | 0.55 | 0.30, −14°, sun yaw +18° | 0.95 / 5.5 m | 0.134/93 | +0.76 ms |
| B | 0.40 | 0.85 | 0.55, −24°, sun yaw +55° | 1.35 / 7.0 m | 0.129/97 | +0.62 ms |
| C | 0.40 | 0.85 | none | 1.35 / 7.0 m | 0.140/83 | −0.26 ms |
| D | 0.50 | 0.85 | 0.15, −24°, sun yaw +55° | 1.90 / 8.5 m | 0.134/91 | +0.20 ms |
| **E** | **0.40** | **0.85** | **none** | **1.90 / 8.5 m** | **0.140/85** | **−0.25 ms** |

> **Correction (215):** attempt `a5` itself read `0.140/**86**` and **−0.48 ms**
> (14.74 / 15.22). This row carries the *final* run's numbers, not the attempt's.

The finding that decided it: **a directional key light makes this zone flatter,
not deeper.** At 0.30 it gave 0.134, at 0.55 it gave 0.129, at 0.15 it gave
0.134 — every one below the 0.140 the zone reaches with no key at all. A
directional light lifts every face that points at it, so it fills the shaded
side it was meant to contrast with. It also raised the frame's mean brightness
(0.299 → 0.360 at B) while lowering its spread, which is exactly the "one flat
field" look the zone was being criticised for.

> **Correction (215):** 0.299 is attempt **C**'s mean. The zone's unmodified
> baseline mean was **0.329**, so B moved 0.329 → 0.360 and C moved it to 0.299.

What does work is the opposite: take the ambient down and let the light that is
already local — the four lanterns the zone builds through
`paper_lantern.gd` — carry the warm side. Warm pools against a cool, darker
ambient is the contrast; a warm wash over everything is not.

The key-light path is still in `ZONE_LIGHT` with `key_energy = 0.0`. It is a
table entry, not dead code to be re-derived: the numbers above are why the value
is zero, and one number turns it back on if a later pass wants to re-test it.

## What changed

`godot/world/adventure/island_runtime.gd`:

- `ZONE_LIGHT` — one table, keyed by zone id, holding the zone's own numbers.
- `apply_zone_light(environment, sun, hour_ambient)` — called at the end of
  `IslandHour.apply_hour`, so it runs on every entry and every hourglass turn and
  cannot leak: the next zone's `apply_hour` resets the ambient from its own hour
  spec before anything else.
- `set_zone_light(on)` — the cost probe's control.
- The three trail lanterns and the gate lantern: 1.9 energy, 8.5 m range (was
  0.95 / 5.5 and 0.85 / 5.0). Same four lights, no new light, no new draw.

  > **Correction (215):** that is the three **trail** lanterns
  > (`island_runtime.gd:2565-2566`). The **gate** lantern is **1.15 energy,
  > 6.5 m** (was 0.85 / 5.0, `:2663-2664`). Four lights, two sets of numbers.

`godot/world/island_hour.gd`: the one call to `host.apply_zone_light(...)`.

The override is gated to `hours: ["dusk"]`. A child can turn the hourglass, and
dawn or noon should keep the shared light every other zone gets; this exists to
give dusk back what the fill took from it.

No global fill, ambient, sun or exposure value was touched. No beat, no story
text, no collider, no walk.

Shadows in this game are the unlit side of a surface, not cast shadow maps —
`RenderStyle.apply_sun` keeps `shadow_enabled = false` project-wide. So "shadows
come back" here means the ambient that decides how dark that side goes, which is
why the lever is ambient energy and warmth, not a shadow-casting light.

## The six after scores

Same probe, same viewpoints. Log: `godot/build/qa/213-final/ranking.log`.

| zone | before | after | move | outside drift? |
| --- | --- | --- | --- | --- |
| grove | 0.144/89 | 0.143/88 | −0.001 | no |
| falls | 0.143/121 | 0.143/121 | 0.000 | no |
| peaks | 0.139/99 | 0.139/99 | 0.000 | no |
| **words** (dusk arrival) | 0.131/89 | **0.140/85** | **+0.009** | **yes** |
| cove | 0.147/82 | 0.147/82 | 0.000 | no |
| **words** (level arrival) | 0.142/100 | **0.154/103** | **+0.012** | **yes** |

Ranking after: `peaks=0.139/99 words=0.140/85 falls=0.143/121 grove=0.143/88
cove=0.147/82`. The Words zone is no longer the weakest zone in the game; the
peaks are, by 0.001, which is inside drift — the honest statement is that the
Words zone now sits level with the rest instead of below them.

The other four zones are unchanged. Grove moved −0.001 and −1 colour, inside the
~0.004 drift; falls, peaks and cove are identical to the digit. That is the
expected result: the override is keyed to `words` and gated to dusk, and every
other zone's `apply_hour` resets the ambient from its own spec.

The one number that went the wrong way is the Words zone's colour count at the
dusk arrival, 89 → 85: the frame is darker (mean 0.329 → 0.300), so it holds
fewer distinct 4-bit colours. At the level arrival, where the child actually
stands, colours went 100 → 103. Attempt D bought 6 colours back at the cost of
0.006 structure; E was kept because structure is what the zone was losing and
because the stills read better with the deeper shade.

### The six walked stands

`qa_212_words_walk.gd`, tag `final`. Log: `godot/build/qa/213-final/walk.log`.

| stand | before | after |
| --- | --- | --- |
| A arrival | 0.142/100 | 0.154/103 |
| B north | 0.146/73 | 0.157/78 |
| C west | 0.151/81 | 0.158/85 |
| D east | 0.116/67 | 0.128/73 |
| E far | 0.133/80 | 0.147/75 |
| F northeast | 0.119/62 | 0.135/58 |
| mean | 0.135/77.2 | **0.147/78.7** |

Every stand rose, five of six by more than drift.

> **Correction (215):** **all six** rose by more than the ~0.004 drift; C rose
> +0.007, which is above it too. One too few, not one too many.

The two far stands (E, F) lost
4 colours each: they look into the dark end of the zone, which is now darker.
D-east, the flattest stand in 212 at 0.116, is still the flattest at 0.128.

## Cost

`qa_213_words_light_cost.gd`, 1920×1080 windowed, chase camera, at the level
arrival. Log: `godot/build/qa/213-final/cost.log`.

```
L213 pairs_kept=3 pairs_thrown=0 on_ms=15.10 on_fps=66.2 off_ms=15.35 off_fps=65.1 cost_ms=-0.25 floor_ms=22.22
```

The zone sits at 15.10 ms with its own light against a 22.22 ms floor — 7.1 ms of
headroom, 32% of the budget. The measured difference is −0.25 ms, i.e. noise:
no light was added, only four existing omnis made brighter and longer-ranged, and
the ambient change is a uniform multiply. Nothing here casts a shadow map, so
nothing here adds a shadow pass.

> **Correction (215).** Two false statements above, and one thing the probe
> cannot see at all.
>
> - **"−0.25 ms" is a difference of two means, not a gain.** The three pairs it
>   comes from are +0.02, **−0.86** and +0.10 ms (log: 15.05 / 15.03, 15.15 /
>   16.01, 15.12 / 15.02), so one pair says the zone's light cost 0.86 ms. The
>   per-pair spread is about 0.9 ms. The same probe on the same tree read
>   **+0.07 ms** in 214 (pairs +0.05, +0.11, +0.07).
> - **The control does not switch off the lanterns it names.**
>   `set_zone_light(false)` re-applies the hour and nothing else; the four dress
>   lights still read 1.15 / 6.5 and 1.90 / 8.5 with the zone light off. The
>   on/off difference therefore measures **the ambient multiply alone**.
> - **The lantern brightening is not measured by this probe at all.** Only 212's
>   dress-hiding probe touches it, at +0.48 ms for the whole dress.
>
> Honest sentence: no measurable change (within ±0.9 ms); the lantern change was
> not measured here.

## The route sample

212's route walked the Meadow and never entered this zone, so it proved nothing
about it. `qa_213_words_route.gd` travels to the glade, stands where the child
lands, and walks the zone for 60 s after a 3 s warm-up, turning to sweep the view
and steering back toward the middle at 34 m. Vsync off, `QA_QUALITY=low`,
1920×1080. Log: `godot/build/qa/213-route/213-route.log`.

Cache state and desktop load, recorded before the run as 211 did:

```
213_ROUTE cache_before amd_pipeline_cache exists=yes files=3 bytes=17043456
213_ROUTE cache_before godot_shader_cache exists=yes files=40 bytes=13160620
213_ROUTE desktop_processes=260 top_cpu=Freebuff=24984s Freebuff=11445s RadeonSoftware=9574s bun=1615s syncthing=1461s
```

Both caches were warm before the run and unchanged after it (3 files / 17.0 MB,
40 files / 13.2 MB), so no shader compile is inside these numbers.

```
WORDS_ROUTE zone=words window=1920x1080 viewport=1152x648 frames=4494 seconds=60.0
  fps_min=2.2 fps_mean=74.9 below45=13 slow_seconds=1 of=60
  ms_p95=17.0 ms_p99=19.9 ms_max=455.9 moved=360.3 creeps=5
```

The zone's own mean is **74.9 fps** with **1 slow second out of 60**. That one
second is a single 456 ms frame — 13 frames of 4,494 are under 45 fps and the
p99 is 19.9 ms, so the sample is otherwise clean. The spike is not attributed:
it is one frame, it did not repeat in the cost probe, and this machine had
Freebuff and Radeon Software running. It is reported rather than explained away.

> **Correction (215):** it was **not** a one-off. The same frame came back in
> **3 of 3** runs at 455.9 / 456.3 / 454.8 ms (214, `route1`, `route2`), each the
> run's only slow second.
>
> *(Correction, 217: the same misattribution as item 7 above. 455.9 is **213's own**
> route run; 456.3 and 454.8 are **214's** `route1` and `route2`. 215's before set
> then found it in three more runs.)* Piece 215 found it: the first draw of the glade's
> south-east view, paid once, at walk 69.4 m. It is now warmed where the zone
> loads (`docs/qa/215-words-stall.md`). The cost probe never could have caught it
> — it stands still at the level arrival.

## Stills

`docs/qa/213-words-light/`, each after beside its before, same viewpoint, same
probe:

| file | what it is |
| --- | --- |
| `ranking-words-before.png` / `-after.png` | the ranking frame: dusk arrival aimed at the opening lamp |
| `arrival-before.png` / `-after.png` | level arrival, stand A, where the child lands |
| `east-before.png` / `-after.png` | stand D-east, the flattest stand in the zone |

## Suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/213-suite`, on a clean tree at
`fe1a90d`. `godot/build/qa/213-suite/suite-summary.txt`:

```
commit=fe1a90d7f0e51f733911b9371b7cf9a0c5c56cec
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

No bar was moved and no ceiling raised: the suite is the same 68 entries and the
same 3,094 pass-lines as 212's run.

## What is still not proven

- **The colour count at the dusk arrival went down, 89 → 85.** The zone is
  darker there. I judged that a fair trade for +0.009 structure and kept it, but
  it is a real loss and a child standing at the lamp sees a darker frame than
  before.
- **The 456 ms frame in the route sample is unexplained.** One frame, once. It
  could be the desktop, a first draw, or the light; the cost probe did not
  reproduce it.

  *(Correction, 215: it was not one frame, once — it repeated in 3 of 3 runs and
  is now attributed to the first draw of the south-east view, and warmed at zone
  load. See `docs/qa/215-words-stall.md`.)*
- **Only dusk is measured.** The override is gated to dusk, so dawn, noon and
  night in this zone are exactly what they were — but no probe scores them, so
  "unchanged" is an argument from the code path, not a measurement.
- **The far stands E and F lost colours** (80 → 75, 62 → 58). They look into the
  darker end of the zone. The structure score rose on both, but the loss is real.
- **The measure is a luminance-spread score, not a child's eye.** It says the
  frame has more dark and more light in it. It cannot say the zone now reads as a
  place. That is what the stills are for.
- **Nothing here was checked on the handheld.** The 15.10 ms is this desktop's
  AMD Radeon Graphics; the floor is the handheld's budget, not a measurement of
  it.
