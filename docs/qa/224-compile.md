# 224 — one material for a whole island: the compile stays, the frame cost goes

Piece 224, 12 December 2026. Branch `godot-development`, start
`6e46d583038f60e8a45c5987632a7a861233cf15` (HEAD = origin, tree clean). Piece 223
tried two ways to share materials, and both made the first draw slower
(2,325.7 → 2,790.7 → 2,858.0 ms of compile with the material count halved both
times). This piece asks the blunt question instead: **with one material for the
whole island, does compile fall?** It does not fall much. Something else does.

## The result in one paragraph

**With a single plain material for the whole island — every surface overridden,
colour fixed, no glow, no vertex colour, no per-instance uniform — the compile
share falls only 21% on the Words (2,683.7 → 2,132.5 ms) and 50% on the Grove
(2,738.2 → 1,354.4 ms), while the other share, the one 222 could only describe as
"pixel-count dependent", **collapses by 87–90%** (Words 1,809.0 → 232.1 ms, Grove
2,356.3 → 225.3 ms). The first entry drops from 4,751.1 to 2,600.0 ms on the Words
and from 5,316.5 to 1,816.7 ms on the Grove. So the 2.3 s compile is **mostly not
our materials at all** — it is the engine's own program set for the scene, and it
survives an island with ten materials. What the material count really owns is
**the frame-time share**: per-material draw-state work that repeats on every
rebuild. 223's two approaches failed because they barely moved that: 444 and 754
materials, plus per-instance or per-mesh overhead of their own.

## 1. What the renderer is asked to build (before any change)

Counted by walking the built island in the exported game and by asking the engine,
Words and Grove, `1920×1050`, one first entry each:

| | words | grove |
| --- | --- | --- |
| meshes | 1,327 | 1,659 |
| MultiMesh instances | 71 | 77 |
| material slots | 1,332 | 1,665 |
| **unique materials** | **850** | **1,061** |
| — `StandardMaterial3D` | **831** | **1,045** |
| — `ShaderMaterial` (shader resources) | **19 (19)** | **16 (16)** |
| draw calls in the first frame | 684 | 1,006 |
| primitives in the first frame | 819,715 | 847,912 |
| objects in the first frame | 769 | 1,078 |
| video memory | 147.5 MB | 124.5 MB |
| texture memory | 104.3 MB | 80.4 MB |
| buffer memory (`RENDERING_INFO_BUFFER_MEM_USED`) | 45,306,696 B | 46,314,800 B |

The renderer is `gl_compatibility`. The project's shader-compiler settings, read at
run time: `rendering/shader_compiler/shader_cache/enabled=true`,
`.../compress=true`, `.../use_zstd_compression=true`, `.../strip_debug=false`
(`.release=true`), and `rendering/limits/opengl/max_renderable_lights=32`,
`max_lights_per_object=8`, `max_renderable_elements=65536`.

**`RenderingServer` exposes no pipeline count.** The counters that exist are the
memory and per-frame object/draw ones above; there is no "pipelines created" or
"programs compiled" counter in this build, and the Compatibility renderer prints
no `--verbose` pipeline lines. So the number of pipelines is **not** measured; what
is measured is the number of distinct materials (850 / 1,061) and how much the
first draw costs when they are gone.

## 2. Pass 1 — the blunt test: one material for the whole island

`--qa-one-mat` (or `STARLIGHT_QA_ONE_MAT=1`) overrides every `MeshInstance3D` and
`MultiMeshInstance3D` under the island with **one** shared, plain, untextured,
opaque `StandardMaterial3D` (albedo 0.72 grey, roughness 0.90, no glow, no
emission, no vertex colour). It looks wrong on purpose. The override lands after
the build and before the first draw, and the log line `ONE_MAT zone=… meshes=…
multimeshes=…` confirms it: **1,318 meshes + 58 multimeshes overridden in the
Words, 1,649 + 63 in the Grove, 10 unique materials left.** Draw calls do not
change (684 / 1,006): this is a material swap, not a merge.

The 222-style split, same method as 222 and 223 — cold draw, rebuild with the
programs warm, rebuild at 320×180, two more rebuilds at full size. Times in ms.

| zone | materials | cold | rebuild, programs warm | at 320×180 | **compile** | **"pixel" share** | full-size rebuild again |
| --- | --- | --- | --- | --- | --- | --- | --- |
| words | 850 (as shipped) | 4,751.1 | 2,067.3 | 258.4 | **2,683.7** | **1,809.0** | 2,096.5 / 2,142.9 |
| words | **10 (one material)** | **2,600.0** | **467.5** | 235.4 | **2,132.5** | **232.1** | 465.9 / 446.3 |
| grove | 1,061 (as shipped) | 5,316.5 | 2,578.3 | 222.0 | **2,738.2** | **2,356.3** | 2,676.1 / 2,929.9 |
| grove | **11 (one material)** | **1,816.7** | **462.3** | 237.0 | **1,354.4** | **225.3** | 466.6 / 456.1 |

**The answer to the one question this pass exists for: compile does fall, but only
a little — 551.2 ms on the Words (−21%) and 1,383.8 ms on the Grove (−50%). It is
not the 2.0–2.4 s.** Roughly half of the Words' 850 materials and half of the
Grove's 1,061 are worth about half a second to 1.4 s of compile; the other
1.35–2.13 s is compiled even when the island asks for ten materials.

**What collapses instead is the share 222 called "pixel-count".** At full size the
warm rebuild costs 2,067.3 / 2,578.3 ms with the shipped materials and **467.5 /
462.3 ms with one material** — 87–90% of it is per-material draw-state work, and
its earlier 6× drop at 320×180 was the same work being cheaper per pixel, not fill.
That is the honest correction to 222 and 223: the number to attack is the material
count **in the frame**, and the reward for it is up to 1.6–2.4 s per entry.

**The floor this sets:** with one material the first entry is still **2,600.0 ms
(Words)** and **1,816.7 ms (Grove)** cold. No look-preserving version can beat that
with today's engine settings, because 1.35–2.13 s of it is the engine's own base
programs and 0.23 s is the frame.

## 3. Pass 2 — the cheap opposite: settings and per-zone cost

- **Threaded/asynchronous pipeline compilation: not available.** The only
  `rendering/shader_compiler/*` settings in this build are the disk shader cache
  (enabled, compressed, zstd, debug stripped in release). There is no
  `async`/`threaded` compile switch, and the Compatibility renderer compiles on the
  drawing thread. Nothing was changed here.
- **Is the cost paid on the first zone or on every surface?** Both. The first draw
  of a zone inside one session is expensive *after* its programs exist (2,067 /
  2,578 ms warm rebuilds), so it is not a one-time process cost; and the blunt test
  shows it is not a per-surface cost either, since 1,318 meshes on one material
  cost 467 ms. It is a per-material cost paid once per material per frame that has
  not drawn that material before.

## 4. What this rules in and out

- **Rules out** "one material per prop mints one program, and that program's
  compilation is the 2.3 s". Halving the material count twice (223) and cutting it
  to ten (224) moves compile by 0.5–1.4 s at most; a single material still compiles
  2.1 s of Words.
- **Rules out** the plan in 223's note ("a shared glow shader will fix the first
  draw") as the main lever: it can only touch the small share.
- **Rules in** the material count as the owner of the **frame-time** share, which
  is the larger of the two: 1.6–2.4 s of every first entry.
- **Leaves open** what the remaining 1.35–2.13 s of compile is made of. Candidates
  are the sky, the terrain shader, the particle and canvas items, and the lighting
  program variants (`max_renderable_lights=32`, `max_lights_per_object=8`), but
  none is isolated here.

## 5. The recommended lever

**Cut the number of materials in the frame to a handful, without instance uniforms
and without a custom shader per family if it can be avoided.** The measured reward
is large and the crude version of it is now measured: one material takes the Words
first entry from 4,751.1 to 2,600.0 ms and the Grove from 5,316.5 to 1,816.7 ms.
The look-preserving version has to carry colour per prop, and 223 showed the two
ways that failed *as measured there*: a `ShaderMaterial` with instance uniforms
(per-instance pipeline work) and per-prop meshes with vertex colours that left
every glow prop on its own material.

The shape that has not yet been tried, and that this piece's numbers support:

1. **Bake colour into vertex colours** for every prop (as 223 B did) **and keep the
   glow family on vertex colours too**, using one small shader with
   `ALBEDO = COLOR.rgb; EMISSION = COLOR.rgb * COLOR.a * 3.0;` and the same
   roughness/specular/rim values — a plain shader with **no instance uniforms**,
   which is exactly what made 223 A slow. Two or three materials in total.
2. **Measure it with this probe**: `--qa-split` on Words and Grove. The target to
   beat is not 223's rows, it is this piece's one-material rows: compile near
   2.1 / 1.35 s and the warm rebuild near 467 ms. A look-preserving version that
   lands near those numbers takes the first entry to about **2.6–3 s**, under the
   4 s bar, with the longest frame unchanged.
3. **Then the remaining compile.** Only after materials are out of the way is it
   worth asking what the 1.35–2.13 s of base compile is: the same probe with the
   island hidden (`STARLIGHT_QA_SKIP_DRAW`) on a fresh process would separate the
   scene's own programs from the engine's.

**If a later piece finds the base compile unavoidable, say so and stop:** the entry
stop can be brought to about **2.6 s on the Words and 1.8 s on the Grove** (the
one-material floor) and no further without changing the renderer's program set.

## 6. Start, route and suite

**Start.** `qa_180_fill`, windowed 1280×720, `PERF control total`. **Idle bar
8,000 ms; loaded bar 10,000 ms.** 223 left an idle reading of **8,065 ms against
the 8,000 bar** on unchanged code, which was reported as a red line. Re-run on
this piece's tree:

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle | **7,743 ms** | **7,884 ms** | 8,000 | **yes**, both |
| 8 busy loops | **9,276 ms** | **9,707 ms** | 10,000 | **yes**, both |

**This piece did not change the start bar and does not claim it.** What it shows
is that 223's 8,065 was run-to-run movement, not a regression: the same path reads
7,743–7,884 here. The idle start sits 116–257 ms under the bar on this machine and
will cross it again by chance. The bar is not moved.

**Route.** Not re-run in this piece: the only code it adds is the default-off
`--qa-one-mat` switch and two extra probe print lines, neither of which runs in
`qa_215_words_route.gd`. 223 measured three runs on this same source at
**0 / 0 / 0 slow seconds** and `ms_max` 139.3 / 212.8 / 145.4 ms.

**Suite.** `build/qa/224-suite` on `593f92e`, the committed tree:

```
suite run 2026-12-12 18:45:55 UTC
commit=593f92eedb020c2bab1d83c139275fa51d375d74
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**What was kept:** the `--qa-one-mat` switch (default off), the probe's extra
counts (`SPLIT224`), and this note. No look or game code changed; the picture in
normal play is the same code as `6e46d58`.

## 7. What is still not proven

- **What the remaining 1.35–2.13 s of compile is.** Not isolated: sky, terrain,
  particles, canvas items and lighting variants are all candidates.
- **How many pipelines the first draw creates.** The engine exposes no counter for
  it in this build and `--verbose` prints none; the material count is a proxy.
- **Whether a shader without instance uniforms is cheap.** 223 A's custom shader
  was expensive, but it used instance uniforms; 224's blunt test used
  `StandardMaterial3D` only. A plain vertex-colour shader is untested here.
- **The look cost of a one- or two-material island** is not measured: the blunt
  test is deliberately wrong-looking, and the look probe ran on unchanged code in
  223 (grove 0.146/91, falls 0.142/120, peaks 0.141/98, words 0.144/86, cove
  0.147/82).
- **One machine, one adapter, one window size.** The compile shares move by
  ±350 ms between runs of identical code (this piece measured the Words baseline
  at 2,683.7 where 222 measured 2,325.7), so single runs are not comparable at the
  100 ms level; every conclusion above rests on differences of 0.5 s or more.
