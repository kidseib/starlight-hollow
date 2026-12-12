# 223 — one material per look family: two ways tried, and the count barely moved

Piece 223, 12 December 2026. Branch `godot-development`, start
`2e7f59349118cf74a1d0d1acd4ac91a6fc9ef9d9` (HEAD = origin, tree clean). Piece 222
pointed this piece at "one material per look family" and said the count (850
unique materials in the Words zone) was the evidence. This piece built that and
measured it twice, in the two ways the engine allows. **Both made the first draw
worse, and the material count barely moved — because `Scenery.material()` is not
where most of the materials come from.** Nothing was kept; the tree is the same
source as `2e7f593`.

## The result in one paragraph

**The share of the 850 materials that comes from `Scenery.material()` through
`Scenery.place()` is about a tenth of the total: converting all of it, in both
possible ways, moved the unique-material count from 850 to 444 or 754 and moved
the Words compile share the wrong way — 2,325.7 ms before, 2,790.7 ms with an
instance-uniform `ShaderMaterial`, 2,858.0 ms with vertex colours baked into the
props.** The rest of the materials belong to imported GLB art, lesson stations,
creatures and the HUD, which this piece did not touch. **Nothing was kept**, the
first-entry numbers are re-confirmed (§1) and the next step is named with the
counts that now exist (§7).

## 1. The regression, settled first

222 measured the Words first entry at 7.5–7.6 s against 220's 6.5 s with no game
change kept. Re-measured on `2e7f593` before any edit, portal path, veil on,
1920×1050, fresh `--data-root`, two runs:

| run | stop | **moving picture** | longest frame |
| --- | --- | --- | --- |
| 1 | 4,421.9 ms | **7,729.1 ms** | 140.4 ms |
| 2 | 4,335.8 ms | **7,588.0 ms** | 135.0 ms |

Cache state and desktop load before the pair: AMD pipeline cache 5 files /
23,334,912 B, Godot shader cache as 221 left it, 265–270 processes, Freebuff and
the Radeon service the top CPU holders, nothing else running.

**The answer is 7.5–7.6 s, not 6.5 s.** 220's 6.5 s is not reproducible on this
machine now, and 221 and 222 both measured the higher number. The difference
between the two is not the cache: 221 and 222 changed nothing on the first-entry
path (a cached return is a different path entirely), and this piece's runs are on
222's exact source. The likeliest cause is machine state — 220's runs were the
first of that session, with a colder driver and an emptier disk cache — but that
is a guess and is recorded as one. **Every "before" number below is the
re-measured 7,588–7,729 ms, not 220's.**

## 2. The look baseline

`qa_look_play.gd` on the real GPU at 1920×1080, before any edit (the number the
probe prints per zone is "structure", the luminance spread of a 32×18 sample; the
second is the count of distinct 4-bit colours):

| view | structure | colours |
| --- | --- | --- |
| grove | 0.146 | 91 |
| falls | 0.142 | 120 |
| peaks | **0.141** | 98 |
| words | 0.144 | 86 |
| cove | 0.147 | 82 |

Seven checks, 0 failures, 103 s. Stills: `zone-grove.png`, `zone-falls.png`,
`zone-peaks.png`, `zone-words.png`, `zone-cove.png`, `falls-ground-close.png`,
`pond-rim-chase.png`. Since no change was kept, there is no after table to
compare: **the looks are untouched because the code is untouched.**

## 3. Approach A — a shared `ShaderMaterial` with a per-instance colour

**What it was.** `godot/world/prop_tint.gdshader`: one spatial shader with
`instance uniform vec4 tint` and `instance uniform float glow_energy`, written to
reproduce the values `Scenery.material()` used to set (albedo, roughness 0.90,
specular 0.06, rim 0.10 / tint 0.40, emission = colour × glow), with
`render_mode diffuse_lambert, specular_schlick_ggx` to match `BaseMaterial3D`'s
defaults. `Scenery.material(color, glow)` stayed a colour carrier; `Scenery.place()`
swapped every prop onto one of two shared materials and set the colour with
`set_instance_shader_parameter`.

**Why that shape:** colour travels in the prop's own data, the material list is
two entries, and every existing call site keeps its type.

| words | before | after |
| --- | --- | --- |
| unique materials | 850 | **444** |
| draw calls | 684 | 684 |
| primitives | 819,715 | 819,715 |
| **compile share** | **2,325.7 ms** | **2,790.7 ms** |
| pixel-count share | 1,594.9 ms | 1,773.7 ms |
| upload | ≈2 ms | ≈2 ms |

**Rejected: it made compile worse by 465 ms.** The Compatibility renderer
compiles a pipeline per instance for instance uniforms; sharing the material did
not share the work, and the change added a program of its own.

## 4. Approach B — colour baked into each prop's vertex colours

**What it was.** `Scenery.place()` copies the primitive into an `ArrayMesh` with a
`COLOR` array filled with the prop's colour, and every solid prop draws with one
shared `StandardMaterial3D` (`vertex_color_use_as_albedo = true`,
`vertex_color_is_srgb = true` so the sRGB→linear conversion matches what
`albedo_color` did). Glow props keep their own material, because emission needs
the colour and `StandardMaterial3D` cannot read emission from vertex colours.

| words | before | after |
| --- | --- | --- |
| unique materials | 850 | **754** |
| draw calls | 684 | 682 |
| primitives | 819,715 | 819,455 |
| **compile share** | **2,325.7 ms** | **2,858.0 ms** |
| pixel-count share | 1,594.9 ms | 1,761.3 ms |
| video memory | 147.5 MB | 156.0 MB |
| upload | ≈2 ms | ≈2 ms |

**Rejected too: compile rose 532 ms and video memory rose 8.5 MB**, because each
prop now owns a mesh instead of sharing a primitive, and the remaining materials
still had to compile.

## 5. What the two counts actually say

Both attempts convert exactly one path: the props that pass a colour carrier into
`Scenery.place()` — every `Scenery.box/orb/column/ring` call.

- **Approach A converted all of them**: 850 unique materials became **444**, so
  that path owns **406 of the 850 (48%)**, and two shared materials really do
  cover them.
- **Approach B converted only the glow-free ones**: 850 became **754**, so of those
  406, only **96 carry no glow** and **~310 carry a glow** (`Scenery.material()`
  is called with a non-zero glow far more often than the §§222 counts suggested —
  lanterns, sparkles, signs, pads, keepsakes and hundreds of status lights all ask
  for one). B re-minted a per-colour material for every glow prop, which is why its
  count barely moved.

**So the split is now known for the first time:** about **half** the zone's unique
materials come from `Scenery.material()` — not "all of them", as 222's note
implied — and **three quarters of those carry emission**. The other half belongs
to imported GLB surfaces and the station, creature and HUD code, which neither
attempt touched.

## 6. Route, start, cache, veil and suite

All of these run on `2e7f593`, the tree this piece ends on (no change kept).

**Route.** `qa_215_words_route.gd`, 1920×1080, vsync off, `QA_QUALITY=low`, three
runs:

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 76.8 | 20.0 ms | 139.3 ms | 11 | **0 of 60** | 356.3 m |
| 2 | 76.0 | 19.8 ms | 212.8 ms | 9 | **0 of 60** | 355.3 m |
| 3 | 75.8 | 20.2 ms | 145.4 ms | 12 | **0 of 60** | 355.8 m |

No slow second, no frame near 456 ms.

**Start.** `qa_180_fill`, windowed 1280×720, `PERF control total`. **Idle bar
8,000 ms; loaded bar 10,000 ms.**

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle | **7,806 ms** | **8,065 ms** | 8,000 | **no** — run 2 is **65 ms over** |
| 8 busy loops | **9,259 ms** | **9,137 ms** | 10,000 | **yes**, both |

**This is a red line, reported as it is: the idle start crossed its bar once, on
code that this piece did not change.** 222 measured 7,927 / 7,836 and 221 measured
7,418 / 7,631 on the same path, so the idle start moves by roughly ±230 ms between
runs of identical code and sits within 200 ms of the bar. The bar has not been
moved and nothing has been claimed for it.

**Cached returns** (Words, three visits): **34.7 / 35.7 ms** to the first frame,
worst frames 31.3 / 30.1 ms, zero frames over 100 ms.

**Veil comparison**, same EXE, portal entry, one run each: **with the veil the
first frame is at 898.6 ms** (the dark beat is on screen), **without it at
5,327.6 ms** (a frozen picture of the Meadow). The veil still does its job and
stays.

**Suite.** `build/qa/223-suite` on `2e7f593`:

```
suite run 2026-12-12 18:15:50 UTC
commit=2e7f59349118cf74a1d0d1acd4ac91a6fc9ef9d9
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**What was kept: nothing.** The tree at the end of this piece is
`2e7f593` byte for byte; both attempts were reverted with `git checkout` and the
shader file was deleted. The look probe has no "after" run to compare because
there is no after.
## 7. What is still not proven, and the next step

The first entry is unchanged at **7,588–7,729 ms** for the Words (re-measured,
§1); the other four zones were measured on this same source in 222 at 6,460–7,468
ms to a moving picture and nothing in this piece altered them. **The 4 s target
was not reached, and no frame was over 250 ms (135.0–148.1 ms).**

- **Where the 850 materials actually come from** is inferred, not counted: the
  probe counts unique materials by instance id, not by origin. Counting them by
  source (imported surface vs code-built `material_override`) is the first step
  of the next piece and is a small change to `--qa-split`.
- **Whether unifying imported GLB materials is safe** is unknown; the same
  equality probe the game already uses for looks would have to run on every zone.
- **The cheap wins that remain** are untested: a cache in `Scenery.material()`
  keyed by colour would collapse exact duplicates only (1,332 slots, 850 unique —
  at most 36%), and it was not measured because the payoff is small.
- **The first entry is 7.5–7.6 s**, not 220's 6.5 s; that correction should be
  read by every later piece.

### Next step

1. **One shared glow material that reads both colour and energy from the mesh.**
   Half the zone's materials, and three quarters of the `Scenery` ones, are glow
   props. `StandardMaterial3D` cannot take emission from a vertex colour, but a
   small spatial shader can: bake `COLOR = vec4(colour, min(glow / 3.0, 1.0))` into
   the prop's mesh and write `ALBEDO = COLOR.rgb; EMISSION = COLOR.rgb * COLOR.a * 3.0;`
   with the same roughness, specular and rim values. One program, no instance
   uniforms, so it avoids the defect that made approach A worse. Measure with
   `--qa-split` and the look probe.
2. **Then the other half**: imported GLB surfaces. Teach `--qa-split` to count
   unique materials by origin (`mesh.surface_get_material()` for art against
   `material_override` for code) so the next piece starts from a number, and if
   art dominates, unify at import with the same look probe before and after.
3. **Do not repeat approach A** (a shared `ShaderMaterial` with instance uniforms):
   the Compatibility renderer compiled a pipeline per instance and the Words
   compile share rose 465 ms.
4. **Do not assume a shared material is cheaper without measuring `compile`.**
   Both attempts here had fewer materials and a *higher* compile share; the probe
   is the only thing that showed it.
