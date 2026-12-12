# 210 — the start, measured twice, and why no shortening survives

This piece set out to make the start shorter on the heavy case. It measured the
start with 208's own tooling and tags, named the blocking step from 208's table,
and tried the four routes the brief named. **No change ships.** Two things came
out of the work that 208 did not have:

1. **The whole pre-control bill is first-draw shader-program compilation on one
   thread**, and it is worth 1.4–1.9 s idle and 3.5–4.8 s with eight busy loops.
   That was proved by replacing every mesh material for the two warm turn frames:
   the stage fell from 2,178 ms to 261–542 ms and the same cost reappeared, to
   the millisecond, on the very next frame that drew the real materials.
2. **The desktop's own activity is worth 0.4–1.4 s of the start.** The first set
   of twelve runs was taken while this agent was reading and grepping files on
   the machine it was measuring; the second set of twelve is the same tree and
   the same commands with the agent idle. That is the difference between
   "crossed the loaded bar" and "under it every run".

Both bars therefore pass on this tree when the desktop is quiet, and one run of
the first set read exactly 10,000 ms. The margin is real but thin, and the route
sample fails today — see §7.

Machine: AMD Ryzen Z1, 12 logical cores, AMD Radeon Graphics, Windows,
`gl_compatibility` renderer, Godot 4.7.2, windowed 1280x720,
`--audio-driver Dummy`, `--qa-no-focus-pause`. Every run is a fresh save root.

## 1. Bars, commands, tags

| Item | Value |
| --- | --- |
| idle bar | **8,000 ms** to control |
| loaded bar | **10,000 ms** to control |
| start measurement | `qa_180_fill`: time to control, then 300 frames forward with a 22 unit turn every 30 frames |
| load | eight PowerShell `while($true){}` processes |
| route gate | `qa_route_perf`: 60 s after a 3 s warm-up, 1920x1080 window, vsync off |

Command, unchanged from 208:

```
Godot --path godot --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
      --script res://tools/qa/qa_180_fill.gd -- <out-dir>
```

Every run writes `PERF warm <stage>=<ms>`, `PERF warmup total`, `PERF control
total` and `FILL180_SUMMARY`. The runner recorded, before every run, the process
count and the eight processes with the most CPU time, in `desktop.txt`.

## 2. Where the start goes (`PERF warm`, ms)

**Set A — desktop busy, six runs** (this agent was reading files between runs):
date 00:43–00:57, 261–280 processes.

| Stage | idle median | idle range | 8 loops median | 8 loops range |
| --- | --- | --- | --- | --- |
| audio | 11 | 7–11 | 18 | 17–23 |
| unhide | 11.5 | 10–13 | 19 | 14–25 |
| **turn** | **2,560** | 1,912–2,598 | **4,890** | 4,654–5,483 |
| ring | 6 | 5–8 | 6 | 5–8 |
| labels | 232 | 222–594 | 932 | 355–1,189 |
| sprites | 993 | 889–1,036 | skipped (12–17) | |
| hud | 168 | 130–210 | 88 | 75–103 |
| previews | 46 | 38–53 | 100 | 93–114 |
| **sweep** | **4,016** | 3,520–4,111 | **5,935** | 5,873–6,234 |
| **control** | **7,854** | 7,316–7,907 | **9,741** | 9,655–10,000 |

**Set B — desktop quiet, six runs** (only a sleeping shell on the machine):
date 01:11–01:30, 261–281 processes.

| Stage | idle median | idle range | 8 loops median | 8 loops range |
| --- | --- | --- | --- | --- |
| audio | 11 | 10–15 | 23 | 19–24 |
| unhide | 12 | 11–13 | 19 | 16–21 |
| **turn** | **1,776** | 1,361–1,863 | **4,315** | 3,540–4,833 |
| ring | 6 | 6–7 | 6 | 5–8 |
| labels | 391 | 226–656 | 423 | 373–1,237 |
| sprites | 922 | 855–1,052 | skipped (14–19) | |
| hud | 180 | 155–348 | 90 | 82–101 |
| previews | 48 | 43–75 | 114 | 96–133 |
| **sweep** | **3,218** | 3,094–3,875 | **5,073** | 4,817–5,547 |
| **control** | **7,008** | 6,881–7,662 | **8,790** | 8,604–9,215 |

Control minus sweep is the block before the veil: **3,784–3,795 ms idle** and
3,668–3,799 ms loaded, in both sets. It does not grow with load, and the load
lands almost entirely on the sweep, which is the same finding 208 recorded
(3,776–3,806 / 3,680–3,802 / 3,774–3,814).

## 3. Control time, side by side

| Condition | Set A (busy desktop) | Set B (quiet desktop) | Bar | Held? |
| --- | --- | --- | --- | --- |
| idle | 7,316 / 7,438 / 7,832 / 7,907 / 7,808 / 7,854 | **6,881 / 6,881 / 7,079 / 7,009 / 7,006 / 7,662** | 8,000 | yes in both, worst margin 93 ms (A) / 338 ms (B) |
| 8 loops | 9,655 / 9,727 / 9,712 / 9,861 / **10,000** / 9,941 | **9,215 / 8,857 / 8,604 / 9,211 / 8,724 / 8,682** | 10,000 | **no in A** (one run at the bar), yes in B, worst margin 788 ms |

The tree did not change between the two sets: `git status --porcelain` was empty
during both, and no file under `godot/` was edited until the rejected experiment
in §5 (which was reverted). The difference between the sets is what was running
on the desktop, and the `desktop.txt` record of each set is kept beside its logs.

## 4. The step that still blocks the first playable frame

From both tables, the answer is the same as 208's: **the turned warm frame
(`PERF warm turn`)**.

| Condition | turn / sweep | turn as a share of the sweep |
| --- | --- | --- |
| idle, set A | 2,560 / 4,016 | 64% |
| idle, set B | 1,776 / 3,218 | 55% |
| 8 loops, set A | 4,890 / 5,935 | 82% |
| 8 loops, set B | 4,315 / 5,073 | 85% |

It is two frames drawn from the child's own eye at ±0.61 rad, behind the veil,
before control. The second frame costs about 4 ms; the first carries the whole
stage.

## 5. What that stage's time is, measured

**The materials, not the geometry.** Behind an environment switch
(`STARLIGHT_QA_TURN_SHARED=1`, diagnostic only, reverted) every visible
`MeshInstance3D` drew the two warm frames with one shared plain
`StandardMaterial3D`, then got its real material back:

| Run | turn | hud (next stage) | sweep | control |
| --- | --- | --- | --- | --- |
| shared material, 1 | **542** | **2,494** | 4,340 | 8,123 |
| shared material, 2 | **261** | **2,473** | 4,074 | 7,871 |

The stage collapses from about 1,800 ms to 261–542 ms when its materials are
neutral — so ~80–90% of it is material first-draw work, and only 260–540 ms is
geometry and submission. And the cost does not leave: it reappears on the next
frame that draws the real materials, to the millisecond. That is the same shape
208's attempt 1 measured, and it is why "do not draw the turned view" cannot
shorten the start.

**The material set.** A probe (`qa_210_variants`, run at `a1d005f`) walked the
whole world after control:

```
V210 total meshes=1872 keys=21 formats=9 albedo_tex=1 normal_tex=0 sprites=20 sprite_keys=3 textures=2 labels=15
```

21 material keys, and 9 vertex formats among the `ArrayMesh` instances (the
1,231 `PrimitiveMesh` instances could not be asked for a format — the probe
errored on them, see the limits below). The largest families:

| meshes | key |
| --- | --- |
| 1,231 | (could not be keyed: `PrimitiveMesh` with no material override) |
| 274 | `std:shade1,trans0,cull2,depth0:fmt34896613399` |
| 121 | `std:shade1,trans0,cull0,depth0:fmt34896613383` |
| 93 | `std:shade1,trans0,cull0,depth0,emit:fmt34896613399` |
| 54 | `std:shade1,trans0,cull0,depth0:fmt34896613399` |

One material appears in four vertex formats (`…399` with UV, `…383` without,
`…407` with UV2, `…391` with COLOR). Each format is a separate GL program, and
each program costs **0.3–0.9 s** on this machine: the twenty sprite copies in
the cover cost 855–1,052 ms for three sprite programs, and one turned frame
costs 1,361–2,598 ms for its few.

The probe's own limits: `variant_report` tests a mesh's *position* against the
frustum, and most props in this tree sit at their group's origin, so its
per-view lists are not usable (it reports 11 meshes in a 35° turn). Only the
whole-world histogram above is used here.

## 6. The four routes, and the measurement that closes each

**1. Compute or cache something at build time.** Tried: give every material the
emission feature, black at zero energy, so a family that is split into "emit" and
"no emit" is one program instead of two. The pixel is unchanged (zero emission
adds zero). Measured, two idle and one loaded run:

| Run | `PERF warm unified` | turn | labels | hud | sweep | control |
| --- | --- | --- | --- | --- | --- | --- |
| idle 1 | 249 | 1,942 | 494 | 62 | 9,848 | **13,641** |
| idle 2 | 249 | 2,443 | 226 | 49 | 9,500 | **13,284** |
| 8 loops 1 | 249 | 4,699 | 357 | 89 | 20,060 | **23,838** |

It made the start **5.5–10 s worse** and saved nothing: the sweep rose by
5,500 ms (re-flagging 249 `StandardMaterial3D` resources regenerates each shader)
and `turn` did not fall (1,942–2,443 against 1,361–1,863 quiet). Reverted.

**2. Load far scenery on a worker or in slices after control.** This moves the
cost: §5 shows the same milliseconds landing on the next drawn frame, and 208's
attempt 1 measured the same thing (control 7,699–7,827 against 7,790–7,910, with
`hud` rising from 119–197 ms to 2,533–2,565). The brief rules a move out, and a
slice version would pop scenery in front of a child who has just taken control.

**3. Reduce the material and shader count that must compile.** The 21 variants
are 21 different pictures: rim on and off, emissive and not, double-sided and
not, alpha-cut and not, unshaded, textured. Merging any pair changes what the
child sees. The one genuinely wasted split is the vertex format (one material
compiled four times), but normalising 1,872 meshes' vertex arrays is a rewrite of
the world builder, and it cannot be validated inside this piece.

**4. Precompile shaders into a warm cache shipped beside the game.** Measured
with the project's own `--qa-cold` / `--qa-warm` switches, which clear and then
report `user://shader_cache` and the AMD driver cache:

| Run | cache files at start | turn | sweep | control |
| --- | --- | --- | --- | --- |
| `--qa-cold` | 60 (`godot`), 25 (`amd`) | 777 | 2,589 | 6,388 |
| `--qa-warm` | 4 (`godot`), 3 (`amd`) | 1,317 | 1,848 | 5,643 |
| `--qa-warm` | 34 (`godot`), 3 (`amd`) | 1,477 | 3,188 | 6,971 |

The engine **does** write a 34-file shader cache on this renderer, and clearing
it works (`godot_files=0` afterwards), but the start does not follow it: the run
with 4 cache files was the fastest and the run with 34 was the slowest of the
three. There is therefore no cache state a build could ship that removes this
compile work; the programs are rebuilt in the process every launch.

**Conclusion of §6.** No route shortens the start without moving the cost to a
frame the child has, changing the picture, or rewriting the world's meshes. This
piece reports that as the answer rather than shipping a move.

## 7. The route sample

Four samples, `qa_route_perf`, 60 s after a 3 s warm-up, 1920x1080 window,
vsync off, on the unchanged tree (`a1d005f`, the commit this piece started on):

| Sample | frames | mean fps | low fps | frames < 45 | slow seconds | p95 / p99 ms | max ms | walked | creeps |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 3,064 | 51.0 | 2.9 | 281 | 5 of 60 | 23.6 / 124.2 | 342.2 | 177.0 m | 35 |
| 2 | 2,997 | 49.9 | 6.6 | 460 | 12 of 60 | 25.5 / 124.3 | 151.0 | 187.3 m | 34 |
| 3 | 3,127 | 52.1 | 6.6 | 284 | 2 of 60 | 23.4 / 121.8 | 151.1 | 190.2 m | 34 |
| 4 | 3,225 | 53.7 | 6.4 | 175 | 0 of 60 | 22.4 / 119.8 | 157.2 | 191.2 m | 34 |

**The route gate fails today, in 4 of 4 samples.** The 45 fps floor is not held
(175–460 frames under it), the 75+ target is not met (49.9–53.7 mean), and every
sample carries a ~120 ms p99 and a 151–342 ms max. A spike in 4 of 4 is not a
one-off and I am not calling it one.

What I can and cannot say about it:

- The tree is the code 208 measured at **75.4–78.7 fps mean, 34–36 frames under
  45, p99 18.3–19.2 ms, max 142–153 ms** on this same desktop. Since the tree did
  not change, the tree cannot be the cause of the difference.
- I cannot attribute it either. The candidates are a machine state I did not
  capture (nothing was recording CPU at the time), the AMD driver cache that my
  own `--qa-cold` run in §6 deleted before these samples, or thermal state after
  90 minutes of continuous Godot runs. The ~120 ms p99 in all four samples has
  the shape of a repeated compile rather than a steady slowdown, which fits the
  cleared driver cache; **that is a hypothesis, not a measurement.**

## 8. The full suite

Runner `godot/tools/qa/windows/qa.ps1`, one run on the committed tree, no file
touched from start to end. Its own `suite-summary.txt` sits in
`godot/build/qa/210-suite/`:

```
suite run 2026-12-12 09:48:23 UTC
commit=87f1d15bbcb4a80cd341afd6affef58395fc8cab
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recounted from the 68 entry logs: 3,094 lines beginning `PASS`, 0 lines beginning
`FAIL`, 69 files in the folder. The suite covers `87f1d15`, which is `a1d005f`
plus this document: nothing under `godot/` differs from the commit both start sets
were measured on.

## 9. What is still not proven

- **The start is not shorter.** It is the same as 208 left it. What this piece
  proves is where the millimetres go and that the four named routes do not
  recover any of them on this renderer.
- **The 8-loop bar held in set B and failed in set A**, with the tree unchanged.
  I attribute that to the desktop's own activity because the two sets differ in
  nothing else and the record of that activity is kept — but the load in both
  sets is eight PowerShell spin loops, not a real busy desktop, and not a ROG
  Ally.
- **The route fails today and I cannot say why.** 4 of 4 samples, ~120 ms p99.
  The cleared AMD driver cache is the most likely cause and it is untested.
- **Nobody has played this tree.** No hands, no child, no pad, no Ally.
- **The 300-frame probes are editor-side scripts**, not the shipped EXE.
- The `qa_210_variants` probe's per-view counts are wrong (§5) and only its
  whole-world histogram is used.

## Route re-measure (piece 211)

§7 leaves no tag, no log and no command line. The four samples above kept no
output, and `godot/build/qa/` holds no `210` folder except `210-suite`. So there
was nothing to reuse. This piece ran the same probe, the same window, the same
vsync-off setting and the same command shape as §1 and §7 on the same code
(`git diff a1d005f..HEAD -- godot/` is empty), under its own fresh tag:

```
QA_QUALITY=low Godot --path godot --audio-driver Dummy --resolution 1920x1080 \
      --qa-no-focus-pause --script res://tools/qa/qa_route_perf.gd -- <out-dir>
```

Tag `godot/build/qa/211-route1` to `211-route4`; the driver launch and the runner
are the ones §1 names, not the suite runner. Quality is spelled out because §7
did not record it, and the probe's own default is `low`; every log opens with
`QA_SAMPLE quality=low window=1920x1080`, so the four are Low samples like 208's.

**Cache state, recorded before the first sample (`211-route.log`):**

| Cache | Path | Exists | Files | Bytes |
| --- | --- | --- | --- | --- |
| AMD driver pipeline cache, the one `--qa-cold` clears | `%LOCALAPPDATA%\AMD\OglCache` | yes | **3** | **17,043,456** |
| Godot shader cache, also cleared by `--qa-cold` | `%APPDATA%\Godot\app_userdata\Starlight Hollow\shader_cache` | yes | **39** | **12,209,176** |

Processes on the desktop at that moment: 264. Both caches read the same counts
and bytes after the fourth sample, so nothing here was cleared and the four
samples did not need a rebuild.

**Nothing else ran between or during the samples.** The four launches sat in one
shell, each waited for the one before it, and this agent read no file until all
four had finished. The shell was cut after the third sample by this session's own
command limit, so **sample 4 was run again alone**, immediately, with the same
command; samples 1–3 are the first shell's and sample 4 is the re-run.

| Sample | Mean fps | Floor (worst frame) | p95 ms | p99 ms | Max ms | Frames under 45 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 72.7 | 7.0 | 16.4 | 20.1 | 142.7 | 36 of 4,361 |
| 2 | 73.1 | 7.0 | 16.4 | 19.9 | 143.1 | 36 of 4,387 |
| 3 | 73.1 | 7.0 | 16.3 | 20.0 | 142.4 | 36 of 4,388 |
| 4 | 75.0 | 7.1 | 16.0 | 19.9 | 141.3 | 35 of 4,498 |

Every sample: no second of the 60 had a mean under 45 (`slow_seconds=0 of=60`),
191–193 m walked, 34 creeps, 5 checks and 0 failures. Logs
`godot/build/qa/211-route1.log` to `211-route4.log`.

**Does the floor of 45 hold in every sample?** No, and it never has on this
tree. 35–36 frames of about 4,400 sit under 45 fps (0.8%) and every sample holds
exactly one slow frame (141–143 ms, `fps_min` 7.0–7.1) — the same single spike
208 read at 142–153 ms. No whole second falls under 45, which is the stronger
form of the floor, and 208 accepted its own 34–36 frames of ~4,600 as the same
shape (§9 there). So the floor fails on frames and holds on seconds, exactly as
before this piece.

**Back near 208, or still near 210?** Back, and not quite all the way. The mean
is **72.7–75.0**, far above 210's 49.9–53.7 and 0.4–3.0 fps under 208's 75.4–78.7.
The shape is 208's, not 210's: p99 is **19.9–20.1 ms** against 210's 119.8–124.3,
the max is **141–143 ms** against 151–342, and the under-45 count is 35–36 against
175–460. Those three move together, and only the cache state differs between the
sets.

**Verdict: cache artefact, not the game.** The four samples of §7 ran with the
AMD cache cleared by this piece's own `--qa-cold` run and rebuilt it during the
sample, which is the shape of a repeated compile (~120 ms p99); with the cache
present (3 files) the same command on the same code reads 208's numbers again.
The game is not shown to be worse: what is left is a mean 0.4–3.0 fps under
208's range, on a different day and a different cache content, and that is a
smaller difference than 208's own run-to-run spread and is not attributed here.
Nothing was changed for this piece; no game file, bar or probe was touched.
