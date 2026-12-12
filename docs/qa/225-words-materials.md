# 225 — the one-material Words island: built, measured, and it did not hold

Piece 225, 12 December 2026. Branch `godot-development`, start
`971c4fb3498072169549d18b75f13a294c9858c6` (HEAD = origin, tree clean).

**It did not hold. Both halves failed, and I reverted the whole thing.** The
shared shader cut the Words material count from 850 to **361** and the draw calls
from 684 to 676, and then **raised the first entry from about 4.75 s to 7.23 s**
and **moved the Words look** (structure 0.144 → 0.134, colours 86 → 79). The tree
is `971c4fb` byte for byte; no game code changed.

## 1. What was built

- `godot/world/prop_shade.gdshader`: one spatial shader, no instance uniform —
  `ALBEDO = COLOR.rgb; EMISSION = COLOR.rgb * COLOR.a * glow_range;` with the
  values `Scenery.material()` used (roughness 0.90, metallic 0.0, specular 0.06,
  rim 0.10 / tint 0.40). Glow energy is stored in the mesh's alpha as
  `glow / 4.0` (the game's brightest glow is 2.5, so 4.0 leaves headroom and one
  8-bit step is 16 ms of energy), and the shader multiplies back by 4.0.
- `Scenery.bake_props(island)`: walks every `MeshInstance3D` of the zone, reads the
  colour the prop asked for (recorded by `Scenery.material()`), writes it into the
  mesh's vertex colours once per (mesh, colour, glow), and points the prop at the
  one shared material. Imported `StandardMaterial3D` surfaces are adopted **only
  when they already shade exactly like ours** (no texture, opaque, roughness 0.90,
  metallic 0, specular 0.06, rim 0.10/0.40); anything textured or differently lit
  is left alone and counted.
- `SOLID_FAMILY_ZONES := ["words"]`, called from `meadow._enter_island` before the
  first frame, so the other four zones were untouched and could act as controls.

**Counts, Words:**

| | before | after |
| --- | --- | --- |
| meshes in the zone | 1,318 | 1,318 |
| **baked onto the shared shader** | — | **894** |
| kept, different shading (imported art) | — | **423** |
| kept, textured | — | **0** |
| MultiMesh instances kept | 58 | 58 |
| unique materials | **850** | **361** |
| — `StandardMaterial3D` | 831 | 341 |
| — `ShaderMaterial` (shader resources) | 19 (19) | 20 (20) |
| draw calls, first frame | 684 | 676 |
| primitives, first frame | 819,715 | 814,223 |
| video memory | 147.5 MB | 138.5 MB |

No material in the Words zone carries an albedo texture, so **the whole 423-prop
remainder is kept for shading, not for textures**: imported art whose roughness,
metallic or rim differ from the prop family. That is the honest residue.

## 2. The split — it went the wrong way

Same method as 222/223/224: cold draw, rebuild with programs warm, rebuild at
320×180, two more full-size rebuilds. Times in ms.

| words | cold | rebuild, programs warm | at 320×180 | **compile** | **frame share** |
| --- | --- | --- | --- | --- | --- |
| shipped (223 / 224) | 4,751.1 | 2,067.3 | 258.4 | **2,683.7** | **1,809.0** |
| **shared shader, 894 props baked** | **7,234.8** | **2,629.6** | 294.3 | **4,605.2** | **2,335.3** |
| 224's one-material floor (look removed) | 2,600.0 | 467.5 | 235.4 | 2,132.5 | 232.1 |

**Compile rose by 1,921.5 ms and the frame share by 526.3 ms, with 489 fewer
materials.** A custom `ShaderMaterial` in `gl_compatibility` costs far more to
build than the 850 `StandardMaterial3D`s it replaced, exactly as 223's approach A
hinted (that time +465 ms with instance uniforms; this time +1,922 ms without
them). The instance uniform was not the problem. **The engine's own
`StandardMaterial3D` program is the cheap one on this renderer**, and a
hand-written shader takes its place in the compile queue.

## 3. The look — it moved, and only on Words

`qa_look_play.gd`, 1920×1080, same cameras and same probe as 223 (the run before
this piece's change, `2e7f593`, and the run with the baked shader):

| view | before (structure / colours) | after | drift |
| --- | --- | --- | --- |
| **words** | **0.144 / 86** | **0.134 / 79** | **−0.010 / −7** |
| grove | 0.146 / 91 | 0.146 / 91 | none |
| falls | 0.142 / 120 | 0.141 / 120 | −0.001 / 0 |
| peaks | 0.141 / 98 | 0.141 / 98 | none |
| cove | 0.147 / 82 | 0.147 / 82 | none |

Seven checks, 0 failures in both runs. The four zones that were not admitted are
identical, which is the control the piece needed. **Words moved**: 7% less
structure and 7 fewer distinct colours. The stills are `zone-words.png` from each
run; the drift is a real shading difference between the shared shader and
`StandardMaterial3D` — most likely the rim and specular terms, which a
hand-written shader reproduces only approximately. **The look did not hold, so
there is nothing to show side by side that would excuse it.**

## 4. First entry, before and after

Portal path, veil on, 1920×1050, one run of the split per state (the probe's own
first pass, which is the entry the child makes):

| words first entry | first frame | **moving picture** | longest frame |
| --- | --- | --- | --- |
| shipped (223: 7,588–7,729 ms over two runs) | ~4,750 | **7,588 / 7,729** | 135–140 |
| shared shader, 894 props baked | **7,234.8** | **11,554.7 total** | 139.7 |
| 224's one-material floor (no colour at all) | 2,600.0 | — | 132.3 |

**The baked version is slower on the first entry than what ships**, so there is no
number to claim. It was never a candidate to keep: it lost on time and on look.

## 5. What this settles

- **A shared custom shader is not the way to cut materials on this renderer.** It
  costs more compile than the materials it removes (+1.9 s) and it cannot be made
  to shade identically by hand.
- **`StandardMaterial3D` is the only cheap material here.** Its colour lives in the
  material (`albedo_color`) or in vertex colours (`vertex_color_use_as_albedo`,
  which works but **cannot carry emission**), so a per-prop colour with a per-prop
  glow **must** be a per-prop material, or a custom shader.
- **The 224 floor of 2.6 s is not reachable with the look intact.** That floor was
  measured by deleting the colours: one grey material. The colour and the glow are
  what makes 850 materials, and keeping them costs either 850 cheap materials or
  one expensive shader.

## 6. Should this go to the other four zones?

**No.** There is nothing to send: the code is reverted, and the measurement says a
look-preserving collapse on this renderer is slower than what ships today.

The honest recommendation for the next piece is **not another material attempt**:

1. **The 1.6–2.4 s frame share is real and material-driven** (224), but the only
   cheap material cannot carry glow, and the only material that can is expensive.
   That is an engine property on `gl_compatibility`, not a code defect.
2. If the stop must come down, the levers left are bigger than a patch: warming
   the material set in a *previous* frame (224 shows the warm build is 2.6 s, so it
   cannot hide behind the 5-frame veil), a renderer with an asynchronous pipeline
   cache (`Forward+`/Vulkan — an ADR-level change, `docs/ADR-001-engine.md`), or
   accepting the stop and shortening the perceived wait.
3. **What is worth keeping from 222–225** is the measurement rig: `--qa-split`,
   `--qa-no-cache`, `--qa-one-mat` and the look probe now answer "what does a
   material change cost" in three runs.

## 7. Route, start, cache, veil and suite

All of these run on the reverted tree, `971c4fb`, which is the same source as
`2e7f593` for everything a player sees.

**Route.** `qa_215_words_route.gd`, 1920×1080, vsync off, `QA_QUALITY=low`, three
runs:

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 75.0 | 20.1 ms | 143.8 ms | 9 | **0 of 60** | 355.9 m |
| 2 | 75.3 | 20.5 ms | 141.7 ms | 19 | **0 of 60** | 355.3 m |
| 3 | 75.2 | 20.2 ms | 140.3 ms | 16 | **0 of 60** | 356.1 m |

No slow second, no frame near 456 ms.

**Start.** `qa_180_fill`, windowed 1280×720, `PERF control total`. **Idle bar
8,000 ms; loaded bar 10,000 ms.**

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle | **7,876 ms** | **7,903 ms** | 8,000 | **yes**, both |
| 8 busy loops | **9,121 ms** | **9,188 ms** | 10,000 | **yes**, both |

Both bars held. The idle start is 97–124 ms under its bar, as close as 223's
8,065 showed it can get. The bar was not moved.

**Cached return** (Words, second visit): **49.2 ms** to the first frame, worst
frame 43.6 ms, no frame over 45 ms.

**Veil comparison**, one portal entry each: **1,058.9 ms** to the first frame with
the veil (the dark beat), **6,332.1 ms** without it (a frozen picture of the
Meadow). The veil stays.

**Suite.** `build/qa/225-suite` on `971c4fb`, the committed tree:

```
suite run 2026-12-12 19:20:05 UTC
commit=971c4fb3498072169549d18b75f13a294c9858c6
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

## 8. What is still not proven

- **Whether a renderer change would pay.** `Forward+` has a threaded pipeline
  compiler and a disk pipeline cache; whether it compiles this scene's 850
  materials faster, and what it costs elsewhere, is untested and out of scope here.
- **Whether the look could be matched exactly by a hand-written shader.** The drift
  is small but real (−0.010 structure); matching `StandardMaterial3D`'s rim and
  specular to the pixel was not achieved and is not worth chasing at +1.9 s.
- **Why the custom shader costs 1.9 s to compile.** No pipeline counter exists in
  this build (224), so this is measured as a difference, not as a cause.
- **One machine, one adapter, one window size**; single runs of the split move by
  ±350 ms, so only differences of half a second or more are trusted.
