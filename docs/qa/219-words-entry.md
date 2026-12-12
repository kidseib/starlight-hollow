# 219 — what a first Words entry costs, and what was done about it

Piece 219, 12 December 2026. Branch `godot-development`, start
`c9a63dcbd9e69e222be4630c92682d14e95daf6f` (HEAD = origin, tree clean).
Piece 215 added `_warm_words_far_view()`; piece 217 cut build 11.52 with it; piece
218 audited the pack and found the one number it could not explain:
`WORDS_FARWARM ms=2325` in the shipped window log, against the 0.46–0.66 s the
editor probe had reported. This piece measures that number on the EXE and acts on
what it finds.

**The result in one paragraph.** The warm is **not** the cost. A Words entry
stops the picture for about **4.1 s on the first entry of a session** and about
**1.8 s on every entry after it**, and the stop is the same size with the warm on
and with it switched off — the warm's draw shares its programs and uploads with
the arrival's own first draw, so its 2,325–3,078 ms sits *inside* work the
arrival pays anyway. What is left is the zone's build and its first draw, which
no warm can split below one frame on this renderer. So the stop was put behind
the dark veil the boot warm-up already uses: the child now sees a held dark beat
and then the glade, whole and moving, instead of a frozen Meadow followed by a
frozen half-drawn glade. **The time did not go down and no frame came under
100 ms.** The measurements, and why the cheaper options are not cheaper, are
below.

## 0. How it was measured, and the machine

A new exported probe, `godot/world/qa_219_entry.gd`, launched from the EXE with
`--qa-219-entry`. It skips the cold open, takes control in the Meadow, waits
2 s, then makes one entry — the call a portal makes — and with
`STARLIGHT_QA_ENTRY_LOG=1` writes **every frame's own delta, its wall-clock
offset from the travel call, its draw calls and whether the child had control**
to `entry-<tag>-r<N>.csv`. It repeats the entry a second time (home to the Meadow
and back) so a cold entry can be read beside a re-entry.

The frame table is the point: **the engine's own delta cannot see this stop.** A
blocked main loop runs no `_process`, so the block lands in the *gap between two
rows' wall-clock offsets*, not in any row's `dt_ms`. Every number below is the
wall clock of the gap or the offset of the first row, and the note says which.

Runs, all on the measurement EXE, windowed 1920×1050, vsync on, from a fresh
`--data-root` each time, with the run folder's own cache and process record:

| set | path | runs |
| --- | --- | --- |
| before, warm on | direct `_travel` (11.52 code, no veil) | 2 (single entry) + 2 (two entries) |
| before, warm off (`STARLIGHT_QA_NO_FAR_WARM=1`) | direct `_travel` | 2 (single entry) + 2 (two entries) |
| after, veil on | portal `_request_travel` | 2 (two entries each) |
| after, veil off (`STARLIGHT_QA_NO_TRAVEL_VEIL=1`) | portal `_request_travel` | 2 (two entries each) |

**State before the first run:** AMD pipeline cache
`%LOCALAPPDATA%\AMD\OglCache` **4 files, 19,140,608 B**; Godot shader cache
**40 files, 13,160,620 B**; **268** processes, top CPU Freebuff 28,266 s,
Freebuff 12,949 s, RadeonSoftware 10,832 s, bun 1,850 s, syncthing 1,648 s. After
the entry sets the AMD cache read **5 files, 21,237,760 B** and the Godot cache
**40 files, 13,207,564 B** — both caches grew during the runs, which is why the
first entry of each run is called *cold* and the second *warm*, on top of the one
unavoidable difference: a fresh EXE process per run.

## 1. What a player feels on the way in — the numbers

**Before, 11.52 code, warm on, first entry of the session:**

| run | build (the `_travel` call) | first frame after it | longest frame gap after that | frames over 45 ms | worst engine delta |
| --- | --- | --- | --- | --- | --- |
| 1 | 804.9 ms | **5,552.6 ms** | **2,028.7 ms** | 3 | 138.8 ms |
| 2 | 809.4 ms | **4,162.3 ms** | **1,863.1 ms** | 3 | 132.5 ms |

**Before, warm off, first entry:**

| run | build | first frame | longest gap | over 45 ms | worst delta |
| --- | --- | --- | --- | --- | --- |
| 1 | 806.2 ms | **4,152.1 ms** | **1,928.8 ms** | 3 | 135.0 ms |
| 2 | 874.1 ms | **4,227.2 ms** | **1,853.5 ms** | 3 | 128.1 ms |

**Re-entry, warm on:** first frame **1,804.2 ms**, then a **1,895.5 ms** gap, then
3 frames of 135/126/105 ms and normal frames. A third entry read **1,803.3 ms**
to its first frame and did not get cheaper. **Re-entry, warm off:** 1,818.1 ms
then 1,874.3 ms; 3 frames over 45 ms.

So a child's entry is:

- **first entry of a session:** ~0.8 s build, then **3.3–4.7 s with no frame at
  all**, then one **1.9–2.0 s** frame, then three frames of 103–146 ms, then
  normal 16–22 ms frames. **Total to a moving picture: about 6.2–6.5 s.**
- **every entry after it:** ~0.2 s build, then **1.6 s with no frame**, then one
  **1.9 s** frame, then three slow frames. **Total: about 3.8 s.**

What is on screen during the stops is the last frame that was drawn: the Meadow
view the child was walking in, held, then the glade held on its second frame.

`WORDS_FARWARM` on those runs read **3,078 / 2,885 ms** cold and **1,175 / 1,178
ms** on a re-entry.

## 2. Where the 2,325 ms goes

The shipped window log's `ms=2325` is the wall clock from the deferred warm's
first line to the frame after it draws — so **it is not the warm's own work, it
is the frame the warm draws in**, and that frame is the arrival's first draw too.
The measurements separate the parts:

| part | size | how it is known |
| --- | --- | --- |
| the zone build (`IslandRuntime` for `words`, inside `_travel`) | **805 / 809 ms** | printed as `build_ms` around the call; warm off reads 806 / 874 ms, so the build is not the warm's |
| the arrival's first draw, in the same frame as the warm | **~3.3 s cold** | the gap between the build and the first frame; the same gap exists with the warm off (4,152 / 4,227 ms first frame against 4,162 / 5,553 with it on) |
| the warm's own increment | **not measurable, and not additive** | warm on vs off changes the first frame by less than the run-to-run spread (4,162 vs 4,152 on the closest pair) and cannot be separated from noise |
| one more long frame after that | **1.85–2.03 s** | the largest gap in every run, warm on and off |
| three frames of 103–146 ms | **~0.37 s** | `dt_ms` above 45 in the table |

**The warm rides inside the arrival's first draw.** Evidence, not argument:

1. The first frame comes at the same time with the warm on and off, on the same
   EXE and the same save shape (4,162 vs 4,152 ms; 4,095 vs 4,275 ms on the
   direct runs; the 5,552 ms run is a single outlier and is shown as such).
2. On a **re-entry** the warm reports 1,175 ms and the block is **1.9 s** — the
   block is bigger than the warm and its size does not follow the warm's.
3. Frame 1 of a warm run draws **1,300** calls where a warm-off run draws
   **933**: the far view is 367 extra draws inside a frame that is already
   stopping the loop, and the stop does not grow by their cost.

So piece 218's question is answered: **the 2,325 ms is the arrival's first-draw
frame with the far view in it, not half a second of warm plus a hidden second.**
The audit was right that 11.52's number is not a load time; the reason the entry
is long is not the warm.

## 3. The four options in the brief, priced

| option | what it would do | measured price or reason to reject |
| --- | --- | --- |
| **split the warm across frames** (several passes, or smaller first) | could only split the warm's own draw | **No gain.** The warm's draw is not additive (§2): the arrival's first frame costs the same with the warm off. Splitting it adds frames without moving the arrival's 3.3 s |
| **warm earlier, in the previous zone** | draw the far view before the transition | **Not possible as stated.** The far view needs the Words island's nodes; they do not exist until `_load_island` builds them. "Warm earlier" therefore means *build the zone early*, which moves the same 4.1 s into the Meadow walk, in view |
| **drop the warm** | no entry-side warm at all | **Costs the walk, saves nothing.** The entry is unchanged (4,152 vs 4,162 ms first frame; 1,880 vs 1,896 ms re-entry block) and 215's 450–457 ms walk frame returns, because that is the far view's first draw happening under the child's feet |
| **a cheaper far view** (smaller mesh, merged material, lower detail) | shrink the thing that is drawn first | **Not attempted.** The far view is the geometry the child sees; a lower-detail variant for it would show, and "do not cut anything the child can see" rules it out |
| **a held beat or fade over the work** (option three in the brief) | let the stop read as intentional | **Kept.** It cannot shorten the stop, but it changes what is on screen during it (below) |

## 4. What was kept: the travel veil

`godot/world/meadow.gd`: the portal's `_request_travel` now raises the same dark
`ColorRect` the boot warm-up already uses (`#111321`, full rect, `z_index` 1000,
on the HUD), lets one frame paint it, runs `_travel(id)` behind it, and holds it
until **two consecutive frames at or under 45 ms** — the picture is moving again.
`_travel` itself is still synchronous and unchanged, so every probe and test that
calls it directly behaves exactly as before. `STARLIGHT_QA_NO_TRAVEL_VEIL=1`
skips the veil so the cost can be measured against a body that does not pay it.

**Before and after, on one EXE, twice each, veil on and veil off by switch:**

| run | veil | first entry: first frame / longest gap | re-entry: first frame / longest gap | frames over 45 ms | veil held |
| --- | --- | --- | --- | --- | --- |
| 1 | off | 4,937.1 ms / 1,867.2 ms | 1,896.7 ms / 1,854.7 ms | 3 | — |
| 2 | off | 4,754.7 ms / 1,877.1 ms | 1,964.1 ms / 1,902.6 ms | 3 | — |
| 1 | **on** | 833.8 ms / **3,822.6 ms** | 204.8 ms / **1,935.3 ms** | 3 | 5 frames |
| 2 | **on** | 833.2 ms / **3,869.7 ms** | 211.9 ms / **1,845.3 ms** | 3 | 5 frames |

Read it as two different questions:

- **Time: unchanged.** The same work happens in the same order. The first frame
  with the veil on is the veil's own frame (833 / 833 ms, which is the build plus
  one painted frame); the longest gap is the arrival's first draw, now spent with
  the veil on screen. To a moving picture it is **~6.6 s cold and ~3.9 s on a
  re-entry**, which is what it was before.
- **What the child sees: different.** Before, the stop held a frozen Meadow for
  3.3–4.7 s and then a frozen glade for 1.9 s. Now the stop holds a dark frame,
  the glade appears once after the veil lifts, and the three 103–146 ms frames and
  the second block all happen behind it. No half-drawn frame and no frozen glade
  is ever shown.

**This does not meet the brief's numeric goal.** No frame on the way into the
Words zone came near 100 ms, and the stop is not shorter. It could not be made
shorter by any of the four options, for the measured reasons in §3. What this
piece delivers is the truthful size, the named cause, and a stop that no longer
shows a stopped picture.

**The cost of the change itself:** one painted frame (13–17 ms on these runs),
a `ColorRect` for the length of a transition, and no new node, save key, line or
sound. The veil is skipped headless.

## 5. The route and the start, after the change

**Route.** `qa_215_words_route.gd`, same walk as 215 and 216, 1920×1080, vsync
off, `QA_QUALITY=low`, three runs in `godot/build/qa/215-219-route/`:

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 76.2 | 19.2 ms | 138.3 ms | 8 | **0 of 60** | 355.2 m |
| 2 | 75.5 | 20.1 ms | 199.8 ms | 12 | **0 of 60** | 354.5 m |
| 3 | 75.4 | 20.6 ms | 144.8 ms | 17 | **0 of 60** | 355.2 m |

No slow second in any run and no frame near 456 ms: the 45 floor still holds and
215's fix still works. Caches before run 1: AMD **5 files, 21,237,760 B**, Godot
**40 files, 13,207,564 B**; unchanged after run 3 apart from the Godot cache,
which the run itself grew.

**Start.** `qa_180_fill`, windowed 1280×720, `PERF control total` — the same
measure 208, 210, 211 and 216 used. **Idle bar 8,000 ms; loaded bar 10,000 ms**
(8 busy loops).

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle | **7,572 ms** | **7,397 ms** | 8,000 | **yes**, both |
| 8 busy loops | **8,761 ms** | **8,651 ms** | 10,000 | **yes**, both |

Neither bar moved and neither was crossed. The veil is not in the boot path: the
boot's own veil is a different object and this change adds nothing to it.

## 6. Suite

`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Out build/qa/219-suite`, run once, on the committed and clean tree at
`723656f`, with the veil in it. Its own `suite-summary.txt`:

```
suite run 2026-12-12 14:42:53 UTC
commit=723656f7d5a3fe634c2d6815b6891700be7eed24
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The same 68 entries and the same 3,094 pass-lines as 212's, 213's, 215's and
217's green runs: no entry was skipped and no check was weakened. The new probe
has no suite entry, the same as 212's, 213's and 215's, because it needs a real
window and a fresh process per entry.

## 7. What is still not proven

- **The goal was not reached.** Frames of 1.8–4.2 s still stop the loop on the
  way into the Words zone. They are hidden, not removed, and on this renderer no
  warm can split them.
- **The second long frame is unnamed.** Every entry has one 1.85–2.03 s block
  *after* the arrival's first frame. It is the same size with the warm on and
  off, cold and warm. This piece did not find out what it draws.
- **The veil was never photographed during the stop.** The loop is blocked while
  it is up, so no capture can be taken inside it; what is proven is that the veil
  exists, is on the HUD at `z_index` 1000 full-rect, and is freed 5 frames after
  the travel against 5 frames of slow work. Whether a child reads a ~6.6 s dark
  beat as "loading" or as "broken" is a playtest question, and **nobody has played
  it**.
- **One machine, one adapter, one window size, one cache state.** AMD Radeon
  Graphics, this desktop, windowed. No handheld, no console, no second GPU.
- **Both entries are synthetic.** The probe stands still in the Meadow and calls
  the travel; the child walks to the arch with the stick in her hands, so the
  frame she loses is not the same frame the probe measures.
- **The build's own bars are not re-measured on a shipped pack.** The
  measurements come from a scratch export in `godot/build/219-turn/`, not from
  the sealed 11.52 pack, which was not touched and was not rebuilt.
- **The probe ships.** `qa_219_entry.gd` is in `world/` so the EXE can run it; it
  does nothing unless the game is launched with `--qa-219-entry`, and it has no
  suite entry, the same as 212's, 213's and 215's probes.
- **The 103–146 ms frames after the blocks are still there.** They are behind the
  veil now; nothing about them changed.
