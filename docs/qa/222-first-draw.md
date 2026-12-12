# 222 — the first draw is two costs, and neither cut that is open here wins

Piece 222, 12 December 2026. Branch `godot-development`, start
`bc48cf190c08b48c6b8f8e34b33bfd20f01eb753` (HEAD = origin, tree clean). Piece 220
bracketed the first entry to "the new island's first draw" and piece 221 made the
return free. This piece opened the draw itself, timed it three ways in one
session, tried the two cuts the split allows, and measured both of them fail.

## The result in one paragraph

**The first draw is about 2.3 s of program and pipeline compilation and about
1.9 s of a cost that shrinks with the pixel count; upload is negligible (under
5 ms).** Both numbers are in the same place in the frame and neither is separable
from the other by any switch this piece could use. **Two cuts were tried on the
shipped EXE and both made the entry worse:** drawing the veil frame at a fifth of
the render scale raised the first entry's stop from **4,367.5 to 9,077.2 ms**
(the scale change rebuilds the render targets twice), and piece 220's layer
slicing had already cost **15,263.9 ms against 8,122.1**. Warming the programs
earlier cannot fit: the compile is **2.3 s** and the idle start bar has only
**582 ms** of headroom (measured 7,418 ms against 8,000). **No game code was
kept from this piece.** The split, the counts and the exact next step are the
result.

## 1. Method — three passes in one session

`godot/world/qa_219_entry.gd --qa-split` and `meadow`'s new `--qa-no-cache`
command-line switch, which makes every entry a rebuild. One exported EXE, one
process, 1920×1050, fresh `--data-root`:

| pass | what it draws | what it pays |
| --- | --- | --- |
| 1 `cold` | the zone for the first time in this process | programs compile + upload + fill + build |
| 2 `warm` | the same zone, rebuilt (`--qa-no-cache`) | upload + fill + build, **no compile** |
| 3 `small` | rebuilt again at 320×180 | upload + build + a 36th of the fill |
| 4 `full2`, 5 `full3` | rebuilt again at 1920×1050 | the same as pass 2, to show whether the full-size cost repeats |

`compile = cold − warm`; `fill = warm − small`; `upload = small − build` (the
build time the probe already reports).

## 2. The split, in ms

| zone | cold | warm (no compile) | small 320×180 | **compile** | **fill** | upload | full-size rebuild again |
| --- | --- | --- | --- | --- | --- | --- | --- |
| words | 4,200.4 | 1,874.7 | 279.8 | **2,325.7** | **1,594.9** | ≈2 (build 277.6) | 1,890.6 / 1,895.1 |
| falls | 4,418.9 | 2,024.1 | 383.4 | **2,394.8** | **1,640.7** | ≈0 (build 383.4) | 2,125.6 / 2,141.6 |
| grove | 4,112.2 | 2,095.4 | 254.4 | **2,016.8** | **1,841.0** | ≈0 (build 254.4) | 2,108.1 / 2,083.2 |

**Compilation dominates: 54–58% of the first draw.** Fill is 38–45% and scales
with pixels — the same frame at 320×180 costs 254–383 ms, which is the build
itself, so the drawn frame there is ~0–10 ms. **Upload is not measurable**: the
small pass uploads every mesh and texture the full pass does and costs nothing
above its build, and the zone's materials carry **no albedo textures at all**
(counted below), so there is no texture upload to speak of.

**What the fourth and fifth passes prove:** the full-size cost is **not** a
one-time first-use cost. Rebuilding the same zone a second and third time at full
size still costs 1,890.6 / 1,895.1 ms (words), 2,125.6 / 2,141.6 (falls),
2,108.1 / 2,083.2 (grove) — so it is paid by every rebuild, and it is
pixel-count dependent. That is why a warm cannot be free: it pays the same 1.9 s
somewhere else.

## 3. What the zone draws

Counted by walking the built island in the exported game, the frame that draws it,
and the renderer's own counters:

| zone | meshes | material slots | unique materials | albedo textures on them | draw calls | primitives | video memory | texture memory |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| words | 1,327 | 1,332 | **850** | **0** | 684 | 819,715 | 147.5 MB | 104.3 MB |
| falls | 2,386 | 2,392 | **1,749** | 0 | — | — | — | — |
| grove | 1,659 | 1,665 | **1,061** | 0 | — | — | — | — |

Two things matter here. **Every visual in these zones is an untextured,
flat-coloured `StandardMaterial3D`** — there is no texture upload to remove — and
**there are 850–1,749 of them**, one per prop, made by `Scenery.material(color,
glow)`, which mints a new material on every call. The 104.3 MB of texture memory
belongs to the sky, the HUD and the other loaded zones, not to the island's props.

A per-material cost list is not available: the Compatibility renderer does not
report per-program compile times, and no GPU-level profiler is installed on this
machine. The count is the evidence, and the count says **one material per prop is
the shape of the problem**.

## 4. The cuts, and what each cost

| cut | what it was | measured |
| --- | --- | --- |
| **draw the veil frame at a fifth of the scale** | `get_viewport().scaling_3d_scale = 0.2` before the build, restored two frames later, all behind the 219 veil; `STARLIGHT_QA_NO_ENTRY_SCALE=1` skipped it | **rejected — worse**: first entry stop **9,077.2 ms against 4,367.5**, moving picture **12,932.1 against 7,561.2 ms**. The scale switch recreates the render targets, and the fill it saved was smaller than the switch cost. The code was reverted |
| **layer slicing** (piece 220) | one render layer a frame behind the veil | already measured: **15,263.9 ms against 8,122.1**. Not retried |
| **warm the programs at boot** | compile every zone's materials behind the boot's dark screen | **cannot fit, and would not help**: the compile is 2,326 ms (words) to 2,395 ms (falls) per zone, and the idle start bar is 8,000 ms against a measured 7,418 ms — **582 ms of headroom** for a 2.3 s job. Five zones would add ~11 s and break both bars. Warming after the menu instead moves the same 2.3 s into a hitch the child is standing in |
| **warm only the zone the child heads for** | compile on approach | not a cut: the 1.9 s fill share is paid again anyway on the first full-size frame, and the approach is exactly when the child is looking |
| **share one material per look family** | collapse the 850–1,749 per-prop materials into a handful and move colour into vertex colours | **not attempted in this piece.** It is the only option the numbers favour, and it is a change to every prop in five zones — too large to land safely inside this piece. Handoff below |

**Nothing was kept from the attempts.** The render-scale code was reverted; the
only code that survives is the probe's `--qa-split` mode and `--qa-no-cache`.

## 5. The first entry, before and after, per zone

Portal path, veil on, 1920×1050, fresh `--data-root`, two runs per zone, on the
EXE. "Stop" is the longest gap between frames' wall clocks; "moving" is the wall
clock at the first frame that begins three consecutive frames at or under 45 ms.

| zone | 220 (before): moving | 222 (after): stop / **moving** / worst | did it improve? |
| --- | --- | --- | --- |
| words | 6,528.5 / 6,597.2 | 4,355.4 / **7,610.3** / 136.0 · 4,335.5 / **7,529.5** / 144.3 | **no** |
| falls | 6,296.6 / 6,299.1 | 3,835.3 / **7,096.0** / 142.5 · 3,893.2 / **7,190.1** / 141.3 | **no** |
| grove | 7,155.8 / 6,658.9 | 3,345.5 / **7,440.3** / 147.9 · 3,276.9 / **7,468.4** / 143.1 | **no** |
| peaks | 5,849.4 / 5,776.7 | 3,448.4 / **6,748.6** / 139.1 · 3,289.2 / **6,460.0** / 141.5 | **no** |
| cove | 6,888.8 / 6,573.8 | 3,283.8 / **7,218.7** / 142.2 · 3,238.1 / **7,171.9** / 148.1 | **no** |

These were taken on the tree that is committed as `3b1d35d` — the same source as
`bc48cf1` except the probe's split mode and the `--qa-no-cache` switch, neither of
which runs in a normal entry.

**The target was not reached.** Every zone still takes **6.46–7.61 s** to a moving
picture on a first entry, against the 2 s bar, with the longest frame at
136.0–148.1 ms (under the 250 ms bar, as before). The measured range is slightly
worse than 220's 5.78–7.16 s; nothing was kept, so the honest reading is
"unchanged within run-to-run spread", not a regression and not an improvement.
Piece 221's cache does not touch the first entry.

Cache state and desktop load before the sweep: AMD pipeline cache **5 files,
23,334,912 B**; Godot shader cache as 220 left it; 265–270 processes, Freebuff and
the Radeon service the top CPU holders. One run at a time, no other heavy job.

## 6. Cache and veil

- **Cache:** unchanged from 221. Two zones alive, `ZONE_CACHE_SAFE` still
  `["meadow", "words", "falls", "peaks"]`, cached returns still 14–45 ms.
- **Veil:** kept. It still turns a 3.3–4.4 s frozen picture into a held dark beat
  and it costs no measured time. The one change this piece tried behind it (the
  render scale) made the entry worse and was removed.

## 7. Route, start and suite

**Route.** `qa_215_words_route.gd`, the same walk as 215–221, 1920×1080, vsync
off, `QA_QUALITY=low`, three runs:

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 77.9 | 19.6 ms | 139.2 ms | 8 | **0 of 60** | 355.7 m |
| 2 | 77.4 | 19.5 ms | 135.8 ms | 12 | **0 of 60** | 355.7 m |
| 3 | 75.6 | 20.2 ms | 142.7 ms | 17 | **0 of 60** | 355.3 m |

No slow second in any run and no frame near 456 ms.

**Start.** `qa_180_fill`, windowed 1280×720, `PERF control total`. **Idle bar
8,000 ms; loaded bar 10,000 ms.**

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle | **7,927 ms** | **7,836 ms** | 8,000 | **yes**, both (73 / 164 ms of headroom) |
| 8 busy loops | **9,420 ms** | **9,127 ms** | 10,000 | **yes**, both |

Neither bar moved. The idle run is closer to its bar than in 221 (7,418 / 7,631),
which is why no warm was added to boot: a 2.3 s compile job would cross it.

**Suite.** `build/qa/222-suite` on `3b1d35d`, the committed tree:

```
suite run 2026-12-12 17:38:09 UTC
commit=3b1d35d4e9ad88aafae2aa76f34facb8a0599791
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**Cached returns still hold.** The same EXE, Words, three visits: returns at
**35.8 / 35.1 ms** to the first frame, worst frames **31.3 / 30.3 ms**, **zero
frames over 100 ms**, against 1,849 / 1,914 ms on the rebuild path. Piece 221's
cache is untouched by this piece.

## 8. What is still not proven, and the next step

- **What the 1.9 s fill actually is.** It repeats on every full-size rebuild, it
  shrinks 6× when the pixels shrink 36×, and it is not upload. Candidate passes
  (bloom, the glow mip chain, the sky, transparency sorting) were not isolated;
  no GPU profiler is installed, and the Compatibility renderer reports no
  per-program times.
- **The per-material compile cost is not available.** The count (850–1,749
  materials, one per prop) is the evidence; a top-ten list needs a profiler.
- **Nothing was cut.** The first entry is where it was.

### Next step, with the numbers this piece adds

1. **One material per look family, colour in the vertex attribute.** The zones
   carry 850 (words), 1,061 (grove) and 1,749 (falls) untextured
   `StandardMaterial3D` instances, one per prop, all with the same feature set and
   different colours. Move the colour into the mesh's `COLOR` array and draw each
   family with one material. Godot's Compatibility renderer caches a pipeline per
   material, so the expected effect is that the compile share (2.0–2.4 s) falls
   with the material count, and draw calls fall from 684.
2. **Prove it with this piece's probe**, not by eye: `--qa-split` prints compile,
   fill and upload in one session, and the material/mesh counts come out of the
   same run. Photograph the same view before and after, because a shared material
   is a look change until it is shown not to be.
3. **Do not retry:** layer slicing (+7.1 s) or a render-scale switch during the
   veil (+4.7 s stop).
