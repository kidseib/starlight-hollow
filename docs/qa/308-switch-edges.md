# 308 — the four switch edges closed, and the market band reads painted timber

14 December 2026, `godot-development`, start HEAD `8b4dc9d`, tree clean. This
piece closes the four edges the 307 audit of the switch named, then fixes the one
look fault that survived 301, 302 and 304. No build, no seal, and **no full suite
— that is piece 309** by the owner's order.

## 1. The fog ceiling is now the measured maximum plus a margin

`FP_FOG_CEILING` **0.0016 → 0.0015**. The ceiling is no longer derived from the
graded product; it is set from what the game really writes:

| term | value | where |
|---|---|---|
| highest density the game writes | **0.001425** | Falls, mist hour; engine's own `STORY_NIGHT` line, measured in the 307 audit |
| new ceiling | **0.0015** | `render_style.gd` `FP_FOG_CEILING` |
| margin over the measured maximum | **0.000075**, i.e. **5.3 %** | |
| graded product `0.0008 × 1.9` | 0.00152 | the ceiling now sits **under** it on purpose |

The comment in `render_style.gd` states the measured maximum, its source (Falls
mist, piece 307) and the margin. The GL ceiling stays **0.0010** and its value did
not move. With 0.0015 in place, `art_style` still reads **44 PASS / 0 FAIL** on
both backends, so no real density sits between 0.001425 and 0.0015.

## 2. The self-reference is gone: the test owns the limit

Before this piece the check compared the environment against
`RenderStyle.fog_ceiling_for()`, and the ceiling, the fog scale and the density
all lived in `render_style.gd`. One edit could raise both sides.

`art_style_smoke.gd` now carries absolute pins of its own, with a comment saying
they are a look limit and not a copy of the game's constant:

```gdscript
const LOOK_EXPOSURE_GL := 0.86
const LOOK_EXPOSURE_FORWARD := 0.96
const LOOK_FOG_GL := 0.0010
const LOOK_FOG_FORWARD := 0.0015
```

- The per-zone checks compare the environment against the pins, not the module.
- **Two new checks** run once after the seven zones:
  `RenderStyle.fog_ceiling_for()` against the pin and `RenderStyle.exposure_for()`
  against the pin. If a future edit moves the module, these fail with a diff in
  this file. Check count **42 → 44** (7 zones × 6, plus the 2 pins).

**The exposure function had the same hole, and it is closed the same way.**
`exposure_for()` returned `FP_EXPOSURE` (0.96) or `EXPOSURE` (0.86) from the same
module the check read, so raising the module's exposure and keeping
`is_equal_approx(..., exposure_for())` would have passed. It now compares against
`LOOK_EXPOSURE_FORWARD` / `LOOK_EXPOSURE_GL` and against the module's answer.

## 3. The Android line is back on the old path

`rendering_method.mobile` went to `forward_plus` with the switch in 306 and no
Android build or device has ever run. It is **`gl_compatibility`** again, with a
comment saying Android is untested and stays on the old path until it is tested.
The two Windows lines are unchanged: `rendering_method="forward_plus"` plus
`rendering_device/driver.windows="d3d12"`.

## 4. `config/features`: generated, and made to say what runs

Measured, not guessed:

1. **An editor open does not rewrite `project.godot`.** `--headless --editor
   --quit` on this tree left the file byte-identical (`md5 77d6e6be…` before and
   after, `git diff` empty).
2. **Saving project settings does rewrite it.** On a throwaway project,
   `ProjectSettings.save()` changed `config/features` from
   `("4.3", "GL Compatibility")` to **`("4.7", "GL Compatibility")`** — the
   engine stamped its own branch version and kept the renderer label.
3. **The label is the engine's own tag for the running renderer.** In the engine
   source (`core/config/project_settings.cpp`, `_get_supported_features`) it is
   appended as `"Forward Plus"` when Forward+ is compiled in, `"GL Compatibility"`
   for the compatibility renderer. Several public `project.godot` files carry
   `PackedStringArray("4.x", "Forward Plus")` for a `forward_plus` project.

So the string is engine metadata, not a runtime setting: no game line reads it.
It was **edited** here to `PackedStringArray("4.7", "Forward Plus")`, with a
comment above it, because the project file should not claim a renderer the game
does not run. The next settings save writes the same version stamp and its own
label, so the edit does not fight the engine.

## 5. The market band: what made it, and the fix

**What it is.** `meadow_world.gd`'s `_market_read` dresses the three square stalls
with a cloth face over the counter: an apron box in `#b8805a`, a cream rail
`#f1e6c8`, and **eleven strips** (six vertical stripes and five hanging tabs)
drawn from one MultiMesh with a per-instance colour — the stall's own cloth or the
cream. On the pavilion the strips took its cloth, **`#3a3f8f` indigo**, and that
paint over the pale band is what read lavender-grey.

**The light is not the cause.** The same band read lavender on the shipped GL
grade in 301, 302 and 304 and on Forward+ now, so it is the paint, not the 304
grade. The band faces away from the sun and takes the cool fill (`FILL_COLOR`
`#9fc4e8`, energy 0.09 on Forward+) and the sky's ambient share (0.13), which
pulls a dark indigo further toward violet — but a warm paint in the same light
stays warm, and the red and amber stalls prove it.

**The fix, one surface and what feeds it.** A cool cloth no longer paints the
band:

```gdscript
const BAND_PAINT := Color("#d6a878")   # the apron timber lifted toward the cream rail

var band: Color = BAND_PAINT if cloth.b > cloth.r else cloth
```

The pavilion's indigo stays on its awning and its banner, where it belongs. The
red and amber stalls take `cloth` exactly as before, so their bands are unchanged.

**Pixel evidence, same camera, same resolution (1280x720), 288's still against
this piece's:**

| point | 288 (shipped) | 308 |
|---|---|---|
| (872, 500) inside the band | **(72, 61, 102)** blue-violet | **(255, 199, 129)** pale warm |
| (900, 520) inside the band | **(72, 61, 102)** | **(255, 197, 129)** |
| (980, 540) inside the band | **(71, 60, 101)** | **(255, 195, 129)** |
| (940, 500) a cream strip beside it | (255, 204, 142) | (255, 226, 163) |
| (900, 430) the stall wall above | (203, 114, 63) | (217, 120, 63) |

The wall moves by about 14 levels; the band moves from violet to the same pale
warm family as the cream strip beside it. **The frame as a whole is warmer and
brighter than 288's because 304's Forward+ grade is in it** — 288 was shot on the
GL grade, before the switch — so this comparison is about the band, not the
exposure. Judged by eye at a 3× crop: the band now reads as pale painted timber
with a low-contrast warm pattern, beside two neighbours that read the same.

## 6. Verification, in the order asked

| check | result |
|---|---|
| `art_style`, headless | **44 PASS / 0 FAIL** (`Art style smoke: 0 failure(s)`), exit 0 |
| `art_style`, **D3D12** windowed | **44 / 0**, first line `D3D12 12_0 - Forward+ - Using Device #0: AMD Radeon Graphics` |
| `art_style`, **GL** (`--rendering-method gl_compatibility --rendering-driver opengl3`) | **44 / 0**, `OpenGL API 3.3.0 Core Profile Context …` |
| plain windowed boot, 1920x1050, 900 frames | **exit 0, 0 ERROR, 0 SCRIPT ERROR**, `D3D12 12_0 - Forward+`, world built (`GROUP265 … zone=falls`) |
| windowed stills, `qa.ps1 -Scenario tools/qa/qa_288_stills.gd -Out build/qa/308/stills` | `ok qa_288_stills`, **SCENARIOS PASSED**; `170-08-market-close` **1280x720, 780,037 B**, `fov=66`, cam `(5, 2, 9)` |

**Repeated on the committed tree, `8d3ef76`, after the code and these records
were committed and the tree was clean:** `art_style` headless **44 PASS / 0
FAIL**, exit 0; the plain windowed boot **exit 0, 0 ERROR, 0 SCRIPT ERROR**,
`D3D12 12_0 - Forward+`; the stills scenario **`ok qa_288_stills`, SCENARIOS
PASSED**, `170-08-market-close` **1280x720, 779,817 B** (first run 780,037 B, the
same frame within the animated grass). That still is kept as
`docs/qa/308/170-08-market-close.png`, beside 288's, so the band can be compared
directly.

The windowed script runs still print the known QA-probe errors from
`world/qa_draw_groups.gd:79` (`surface_get_format` on a `CylinderMesh`): **33
lines** in each `art_style` script run, unchanged by this piece. They are not game
lines, they do not appear in the plain windowed boot (0), and they are not in the
suite. Not fixed here.

## 7. What is not proved

- **No full suite and no build** — the owner's order; both are piece 309.
- No playtest, no hardware frame rate, no child, no controller, no touch.
- The band verdict is **one frame, by eye at 3×**, not a measurement of the
  neighbouring stalls across every hour.
- The Android line is back to `gl_compatibility`, but **no Android build was run**;
  it is untested either way.
- The `config/features` label is consistent with the engine's own tag and several
  public projects, but this engine build was not made to rewrite it by picking
  Forward+ in the editor UI.

## 8. Files

- `godot/world/render_style.gd` — `FP_FOG_CEILING` 0.0015 and its reason.
- `godot/tests/art_style_smoke.gd` — four pins, two checks, the zone checks read
  the pins.
- `godot/project.godot` — `.mobile` back to `gl_compatibility`, features line,
  two comments.
- `godot/world/meadow_world.gd` — `BAND_PAINT` and the one line that uses it.
- New read-only tools, kept for the next reader: `godot/tools/qa/qa_308_surfaces.gd`
  (surface names, albedos and bounds of the two stall models),
  `godot/tools/qa/qa_308_scene.gd` (the built Meadow's stall meshes surface by
  surface), `tools/qa/windows/qa_308_crop.ps1` and `qa_308_pixels.ps1`.
- Logs and the new still: `godot/build/qa/308/` (gitignored).
