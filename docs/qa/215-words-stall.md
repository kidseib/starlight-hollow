# 215 — the Words route's 450 ms frame

Piece 215, 12 December 2026. Branch `godot-development`, start `2e159eb`
(HEAD = origin). No build, no export, no pack folder touched.

The 456 ms frame that 213 reported and 214 found again in two more runs is
real, it is the game's, and it was first-draw work for one view of the glade.
It is paid once per zone load now, where the child cannot see it, and the walk
has no frame over 204 ms in three runs.

> **Corrections (piece 217, 12 December 2026).** The audit of this note
> (`docs/qa/216-audit-215.md`) found six sentences here false or misleading, and
> one in `docs/qa/213-words-light.md` that this piece also corrects. Each is
> corrected in place, with the false sentence left visible. What was wrong:
>
> 1. **§2 "Two switches, both probe-side"** — the probe carries **five**:
>    `QA_215_TRACE`, `QA_215_PREWARM`, `QA_215_NO_LANTERN`, `QA_215_HIDE` and
>    `QA_215_VARIANTS`. §4 of this same note uses `QA_215_HIDE`.
> 2. **§3 "the frames either side of it are 6–20 ms and the frame after it is
>    8.6 ms"** — the frame immediately after the stall is 8.6 ms, but the one
>    after that is **103.7 ms** in this note's own log (`W215_AROUND t=15.894`),
>    and 133.2 ms in 216's re-run. "Either side" picked one of the two.
> 3. **§7 "It did in 4 of the 6 other before runs"** — the logs read **6 of 6**.
> 4. **§8 "the trip from the island swap to control takes 7,934 ms"** — that
>    number is not a trip to control. It runs **1.8 s past control** and holds
>    **3.4 s of the probe's own fixed waits** (1.6 s + 1.8 s inside `_go`). It
>    cannot be used as a load time. The entry it was meant to price is
>    **5,282 ms** without the warm and **5,860 ms** with it.
> 5. **§8 "paid once"** — the warm runs on **every** build of the Words island,
>    because `_load_island` frees the old one and builds a new one. A re-entry
>    log holds **two** `WORDS_FARWARM` lines, and a second entry read 2,339 ms
>    with the warm against 2,344 without. Only the wall-clock is a first-entry
>    cost.
> 6. **§10 "First-draw frames of 140–204 ms remain … (t 5.2, 8.2, 18.3 and
>    38.5 s)"** — the frames at t 5.2 and 8.2 are the probe's own **`yield=1`**
>    frames, which this note says are never read as the game's cost. The only
>    non-yield frames near 200 ms are run 1's 204.1 (t 38.5) and run 2's 200.5
>    (t 18.3).
>
> **The cost in one sentence:** the warm adds **0.46–0.66 s to the first Words
> entry (5,282 → 5,860 ms over three runs)** and it runs again on **every**
> Words rebuild, with wall-clock paid only on the first entry.

## 1. The claim this piece had to settle

| source | what it said |
| --- | --- |
| 213 `words-route` | `ms_max=455.9`, `fps_min=2.2`, one slow second |
| 214 `route1`, `route2` | `ms_max=456.3` and `454.8`, one slow second each |
| the brief | "one single enormous frame … must be explained and removed" |

Three runs, three frames of 454.8–456.3 ms, unattributed. The older route
probes (`qa_route_perf`, the Meadow) reach 141–143 ms, so this was new to the
Words zone or to this probe.

## 2. The instrumented probe

`godot/tools/qa/qa_215_words_route.gd` — the same walk as 213's probe, line for
line: same start (0, 31), same aim at (0, 1, 12), same 1.5 s view sweep, same
steer back toward the middle at 34 m, same 3 s warm-up and 60 s sample, and the
same `WORDS_ROUTE` summary line with the same fields, so the numbers can be read
beside 213's and 214's.

Two things are added:

- **a per-frame table**, sized once before the walk (16,000 rows), so no frame
  allocates to record itself: the frame's own time, its wall-clock offset, how
  far the child has walked, the zone, the position, draw calls, primitives, node
  count and process time. The log then holds the frames around the worst one,
  not only the worst one.
- **a `yield` flag.** This probe yields eight physics frames inside its loop when
  the child creeps, and the next measured frame carries the whole yield in its
  delta. Those frames are marked `yield=1` and are never read as the game's cost.
  Frames of 128–141 ms appear this way in every run.

Two switches, both probe-side, both removed with the probe:
`QA_215_TRACE=0` drops the extra columns; `QA_215_PREWARM=1` draws the far view
once before the sample.

> **Correction (217):** the probe carries **five** switches, not two —
> `QA_215_TRACE`, `QA_215_PREWARM`, `QA_215_NO_LANTERN`, `QA_215_HIDE` and
> `QA_215_VARIANTS`. The first two are the ones that change what is measured;
> the other three switch their own ruled-out runs, and §4 of this note uses
> `QA_215_HIDE=sprites`.

## 3. Where it happens, in every run

Three runs, `godot/build/qa/215-trace1/`, trace on. The worst frame of each:

| run | t (s) | walked | place | zone | frame ms | draws before → at | primitives at | nodes | process ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 15.782 | 69.4 m | (16.0, −30.3) | words | **450.1** | 117 → 814 | 867,726 | 4,589 | 11.2 |
| 2 | 15.819 | 69.4 m | (16.0, −30.3) | words | **476.0** | 117 → 814 | 867,726 | 4,589 | 9.9 |
| 3 | 15.774 | 69.4 m | (16.0, −30.3) | words | **449.4** | 117 → 814 | 867,726 | 4,589 | 13.0 |

**Same place to the metre, same zone, same distance walked, same wall-clock
offset to 0.05 s, same 814 draws and the same 867,726 primitives.** The frames
either side of it are 6–20 ms and the frame after it is 8.6 ms. This is not a
desktop spike that landed somewhere: it is one view of the glade, drawn once.

> **Correction (217):** the frame immediately after the stall is 8.6 ms, and the
> frame after **that** is **103.7 ms** — `W215_AROUND t=15.894` in this note's own
> run 1 log, and 133.2 ms in 216's re-run. The stall is one first draw followed
> by a smaller one, not one frame between two clean ones.

The place is where the probe's own steer fires: the child is at 34.0 m from the
middle, the aim turns back toward (0, 1, 12), and the frame that follows is the
first to hold the whole glade down the way the arrival never looked.

**It is the game, not the probe's bookkeeping.** The same walk with the trace
switched off (`QA_215_TRACE=0`, no extra columns, no per-second light census):
`ms_max=466.7`, same place, same slow second. The probe's optional work is not
the cause.

## 4. What it is not — each one measured, not argued

| candidate | test | result |
| --- | --- | --- |
| the probe's per-frame work | `QA_215_TRACE=0` | stall stays: 466.7 ms, same place |
| the billboard sprite program (182's cause for the first turn) | `QA_215_HIDE=sprites` hides all **75** `Sprite3D` nodes | stall stays: **464.2 ms**, same place, draws 794 |
| a spawn or a load mid-walk | `OBJECT_NODE_COUNT` every frame | 4,589 before, during and after; `MEMORY_STATIC` 199.3 → 199.4 MB across the whole run |
| the zone's dusk ambient override engaging on entry | `ZONE_LIGHT zone=words ambient=0.160 warmth=0.85 key=0` in the log | printed at zone build, **before** the walk starts (`W215_START` follows it); no such line near 15.8 s |
| a shadow map or a light pool first appearing | visible light census, once per second | `lights=10` at every second of the run, including 15.1 s and 16.1 s; 214 counted 0 shadow-casting lights in the zone and `key_energy` is 0.0, so `zone_key` is never built |
| a garbage collection pause | — | Godot 4 has no tracing garbage collector, and `MEMORY_STATIC` is flat to 0.1 MB through the frame |
| the save being written | the log, the node count and the frame's own reproducibility | no line was spoken and no discovery, shard or sparkle fired in the whole run; the node count and static memory do not move. A save is a small JSON write, and it cannot repeat to within 26 ms at the same metre in three runs |
| script time | `TIME_PROCESS` on the stall frame | 11.2 ms (run 1), 9.9 (run 2), 13.0 (run 3) — an ordinary frame. (181 found this monitor unstable: readings of 445 ms appear on the *next* row and are not credible; it gives the same 445 twice in one run and 11 in another for the same frame.) |
| a new material key | `QaDrawGroups.variant_report` at the arrival | **20 distinct keys** already drawn at the arrival, before the walk. The corner's own report was taken at 32 m, before the steer, and saw 7 keys / 69 meshes — it does not answer the question, and is not claimed to |

So none of the named causes holds. What is left is one-time draw work for a
view, which is the brief's own first suspect.

## 5. What it is — proved by paying it elsewhere

`QA_215_PREWARM=1` draws the far view once before the timed walk (six frames
from (16.0, −30.3) aimed at (0, 1, 12), then the child is put back):

```
W215_PREWARM corner_ms=519 draw=877 prim=877450
WORDS_ROUTE frames=4906 fps_min=4.9 fps_mean=81.8 below45=8 slow_seconds=0 ms_max=203.2 moved=355.2
```

The 450 ms frame is gone from the walk and 519 ms appeared where the view was
drawn on purpose, once. That is the definition of first-draw work, and it is the
proof that the cause is the view and not the moment.

## 6. The fix

`godot/world/adventure/island_runtime.gd`, new `_warm_words_far_view()`, called
deferred from the end of the Words zone's `_ready`, when every node the far view
draws already exists.

It draws that view **once, in a 320×180 `SubViewport` that shares the island's
`World3D` and is never shown**, with a camera at (16.0, −30.3) 1.45 m up, aimed
at (0, 1, 12). Then the viewport's update mode is disabled and it is freed. The
child's camera is never taken, no node is unhidden or moved, and nothing is
rendered to the screen: the cost is paid where the zone is built, not under a
walking child's feet.

`STARLIGHT_QA_NO_FAR_WARM=1` skips the warm, so the cost can be measured against
a run that does not pay it. The headless suite returns before the warm, so no
headless test renders a viewport it does not need.

## 7. Three runs before, three after

Same probe, same walk, same machine, same windowed 1920×1080, vsync off,
`QA_QUALITY=low`. Before is `godot/build/qa/215-trace1/`, after is
`godot/build/qa/215-fixed1/`.

| run | ms_max before | fps_min | fps_mean | below 45 | slow seconds | p99 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | **450.1** | 2.2 | 76.6 | 12 | 0 | 19.7 |
| 2 | **476.0** | 2.1 | 75.2 | 13 | 1 | 20.0 |
| 3 | **449.4** | 2.2 | 75.7 | 14 | 1 | 19.9 |

| run | ms_max after | fps_min | fps_mean | below 45 | slow seconds | p99 | moved | creeps |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | **204.1** | 4.9 | 76.2 | 17 | 0 | 20.1 | 354.0 | 5 |
| 2 | **200.5** | 5.0 | 76.2 | 11 | 0 | 19.7 | 356.2 | 5 |
| 3 | **141.1** | 7.1 | 76.0 | 13 | 0 | 19.7 | 355.7 | 5 |

A fourth run of the fixed tree (`215-warm-cost`) read `ms_max=140.4`,
`fps_min=7.1`, `slow_seconds=0`.

**Every bar holds:** no run has a whole second under 45; no run has a frame near
456 ms (the worst is 204 ms, 2.2× smaller); the mean is 76.0–76.2 fps and the
p99 19.7–20.1 ms, unchanged from before.

The before set needs one honest note: whether a single 450 ms frame produces a
"slow second" depends on where the one-second bucket boundary falls. It did in
2 of the 3 before runs (`slow_seconds=1`) and in 4 of the 6 other before runs
(no-trace, sprite-hide, variants, 213's and 214's three). In the run that shows
`slow_seconds=0` the same 450 ms frame is still in `ms_max`.

> **Correction (217):** it did in **6 of the 6 other before runs**, not 4 —
> `215-notrace` 1, `215-hide-sprites` 1, `215-variants` 1, `213-route` 1, and
> 214's `route1` and `route2` 1 each. With the three before runs of §7 that is
> **9 of 9** before runs holding a whole slow second.

### State before measuring (211's method)

Recorded by the runner before and after every run: AMD pipeline cache
`exists=yes files=3 bytes=17043456`, Godot shader cache
`exists=yes files=40 bytes=13160620` — **identical before and after all of
them**, so no cache was cold-then-warm between runs. Desktop at 04:10:05:
**266** processes, top CPU Freebuff 25,842 s, Freebuff 11,821 s, RadeonSoftware
10,012 s, bun 1,701 s, syncthing 1,523 s; **270** at 04:11:48 and **267** at
04:13:33. What else ran: this chat's own process, Radeon Software, bun and
syncthing, plus this piece's own runs back to back. No other heavy job ran
during the before or after sets, and those two caches are the same size in both,
so the after numbers are not a quieter machine's.

## 8. What the fix costs

The warm frame also draws the arrival, which the arrival frame would pay anyway.
Its own report, `WORDS_FARWARM ms`, reads **3,269 / 3,334 / 3,305 ms** on the
fixed tree — the whole frame, not the warm's increment.

The increment is measured against the switch, on the same tree, same probe:
`STARLIGHT_QA_NO_FAR_WARM=1` in `godot/build/qa/215-no-warm2/`:

```
WORDS_FARWARM skipped
W215_TRAVEL lost_island_to_control_ms=7934
WORDS_ROUTE ... fps_min=2.2 fps_mean=74.3 below45=15 slow_seconds=1 ms_max=457.8
W215_WORST1 t=15.819 walk=69.4 zone=words pos=(16.1,-30.3) ms=457.8 draw=814
```

**Two things in one run:** with the warm skipped the 457.8 ms frame comes back
at the same metre and the same 814 draws, so the warm is what removes it; and
the trip from the island swap to control takes **7,934 ms** without the warm
the walk against **8,429 / 8,500 ms** with it.

> **Correction (217):** `W215_TRAVEL lost_island_to_control_ms` is **not** a trip
> to control, and it cannot be used as a load time. The probe prints it after
> `_seconds(1.8)`, so it runs **1.8 s past control**, and `_go` holds **3.4 s of
> the probe's own fixed waits** (1.6 s + 1.8 s) inside it. The entry it was meant
> to price, measured by 216's `qa_216_zone_entry` from the `game._travel("words")`
> call to the new island being in control, is **5,282 ms without the warm** and
> **5,860 ms with it** (three runs each: 5,312 / 5,235 / 5,299 against 5,927 /
> 5,898 / 5,754). The **+0.5 s** delta survives; the label does not.

Read plainly: the zone load is **about half a second longer**, paid once, behind
the load the child already waits through — in exchange for a 450 ms freeze that
otherwise lands under her feet at walk 69 m. That is the honest trade, and it is
the one the brief asks for.

> **Correction (217):** "paid once" is true of the wall-clock on the first entry
> only, and the sentence does not say which. `_load_island` frees the old
> `IslandRuntime` and builds a new one, so `_warm_words_far_view()` runs on
> **every** Words build: 216's re-entry probe holds **two** `WORDS_FARWARM` lines
> (4,173 ms and 1,440 ms). In wall-clock terms later entries do not pay it — the
> second entry read **2,339 ms with the warm against 2,344 without**, because by
> then the arrival's own first draw is the only thing moved and it lands inside
> the same load.
>
> **The real cost, in one sentence: the warm adds 0.46–0.66 s to the first Words
> entry (5,282 → 5,860 ms) and it runs again on each Words rebuild, with the
> wall-clock paid only on the first.**

## 9. Suite

`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Out build/qa/215-suite`, on this tree, committed and clean at `7532081`.
`godot/build/qa/215-suite/suite-summary.txt`, written by the runner itself:

```
suite run 2026-12-12 12:36:47 UTC
commit=7532081824bb10157817c7b89006497e2edd0450
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The same 68 entries and the same 3,094 pass-lines as 212's and 213's green runs:
no entry was skipped and no check was weakened. The new probe is not in the suite
(the same as 212's walk probe), so this is a regression gate, not a proof of this
piece.

## 10. What is still not proven

- **First-draw frames of 140–204 ms remain** at other views on the walk (t 5.2,
  8.2, 18.3 and 38.5 s in the fixed runs, at different places each time, and
  141 ms of that is the probe's own yield). They are not whole slow seconds and
  they are not near 456 ms, so the bar holds — but a child walking this zone
  still gets a fifth of a second now and then, and this piece did not remove it.

  > **Correction (217):** two of those four frames are not the game's. The
  > **t 5.17** and **t 8.19** frames are marked **`yield=1`** in this note's own
  > logs — the probe's eight-frame yield, which the section above says is never
  > read as the game's cost. The only non-yield frames near 200 ms are run 1's
  > **204.1 ms at t 38.5** and run 2's **200.5 ms at t 18.3**; run 3's next is
  > 58.5. In 216's three runs on a slower machine the largest non-yield frame was
  > **31.4 ms**.
- **The exact resource is not named.** The measurements rule out script time, a
  spawn, a load, a light, a shadow map, a save, a GC pause and the sprite program
  for this frame. They do not say whether the cost is a pipeline being built or a
  mesh's vertex data being uploaded the first time; that needs a driver-level
  profiler. The fix does not depend on which it is.
- **One machine, one GPU, windowed.** AMD Radeon Graphics, this desktop, caches
  warm. No handheld, no pad, no touch.
- **Nobody has played it.** No child, no hands. The zone was never walked in a
  build; the fix is measured by a probe on this tree.
- **The warm draws one view.** The glade can be seen from many places; this warms
  the one the route reaches. Other views warm themselves when they are first
  drawn, as the 140–204 ms frames above show.
- **No build was cut** and no pack folder was touched, so nothing here is proven
  in a shipped build.
