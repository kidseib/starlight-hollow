# 306 — the two checks learn both grades, and the switch passes the gate

14 December 2026, `godot-development`, start HEAD `2acf55d`, switch commit
`7906b05`. The switch is **IN**: the full suite is **72 logs, 3,277 PASS, 0 FAIL,
exit 0** on a clean tree at `7906b05`.

## 1. What changed, and why

Piece 305's suite caught two checks pinning the GL numbers while the second
backend ran a second grade: 7 × "uses the shared exposure baseline" and 2 × "keeps
fog light". The owner ruled on both: the exposure check must ask
`RenderStyle.exposure_for()`, and the 0.0010 fog ceiling is a ceiling for the GL
grade, not for every backend.

Three files, **26 insertions and 4 deletions**. No check was removed; no other
threshold moved; no game, material or environment value changed.

**`godot/world/render_style.gd`** — the fog ceiling now has one exact value per
grade, read through a function, the same way exposure already was:

```gdscript
const FOG_CEILING := 0.0010        # the shipped GL grade, unchanged
const FP_FOG_CEILING := 0.0016     # 0.0008 island x FP_FOG_SCALE 1.9 = 0.00152, plus a margin

static func fog_ceiling_for() -> float:
        return FP_FOG_CEILING if is_forward_plus() else FOG_CEILING
```

A comment above them names piece 306, the two backends, the arithmetic and the
owner's accepted look. `exposure_for()` already existed from 304.

**`godot/tests/art_style_smoke.gd`** — the two checks now ask those functions,
with a comment naming 304, 305, 306 and the reason:

```gdscript
_check(environment.fog_density <= RenderStyle.fog_ceiling_for(), zone + " keeps fog light")
_check(is_equal_approx(environment.tonemap_exposure, RenderStyle.exposure_for()),
        zone + " uses the shared exposure baseline")
```

The third look check in that file, "The shared exposure stays near neutral"
(`RenderStyle.EXPOSURE <= 1.05`), is untouched, as are the bloom, screen-space and
contact-shadow checks.

**`godot/project.godot`** — the switch, in the form the owner accepted:

```text
renderer/rendering_method="forward_plus"
renderer/rendering_method.mobile="forward_plus"
rendering_device/driver.windows="d3d12"
```

**Proof the check is now exact on both grades, three runs of the same script:**

| backend | how it was started | result |
|---|---|---|
| dummy (headless) | `--headless` | `Art style smoke: 0 failure(s)` |
| D3D12 Forward+ | default, windowed | `Art style smoke: 0 failure(s)`, first line `D3D12 12_0 - Forward+` |
| GL compatibility | `--rendering-method gl_compatibility --rendering-driver opengl3` | `Art style smoke: 0 failure(s)`, first line `OpenGL API 3.3.0 Core Profile` |

So the GL ceiling really is still 0.0010 and the GL exposure still 0.86.

## 2. Windowed smoke on the switched tree (`7906b05`)

**Plain windowed boot**, no probe, 900 frames, 1920x1080:

```
D3D12 12_0 - Forward+ ; exit 0 ; ERROR=0 ; SCRIPT ERROR=0
world built and running (GROUP265 zone=falls, STORY_NIGHT zone=falls)
```

**Stills probe** (the one the seal uses), outputs in temp:

```
BUILD170_EXPORT ok=true checks=38 failures=0
window=(1920, 1050)          # 1050, not 1080 — the engine's own line
nine stills, 0 ERROR
12 SCRIPT ERROR — all one line, all from the QA probe file, not the game:
  SCRIPT ERROR: Invalid call. Nonexistent function 'surface_get_format' in base 'CylinderMesh'.
     at: _variant_key (res://world/qa_draw_groups.gd:79)
```

Those 12 are the same 12 piece 290 recorded on the shipped backend; they are a bug
in a QA probe, not in the game, and they are not in the suite. Not fixed here.

**First playable picture opened:** `170-06-meadow-arrival` at 960 px — the child
on the meadow path, the Star Tree, the stalls, the friends, the warm lamps under
the dusk sky. This is the arrival beat, not a loading screen.

## 3. The suite, on the real command, from a clean tree

```bash
powershell -NoProfile -ExecutionPolicy Bypass \
  -File godot/tools/qa/windows/qa.ps1 -Out build/qa/306-suite
```

The runner's own `godot/build/qa/306-suite/suite-summary.txt`:

```
suite run 2026-12-14 21:12:50 UTC
commit=7906b05f74b3314ae2013fda8a64dfa85e1807e9
tree=clean
entries=72
pass-lines=3277
fail-lines=0
exit=0
verdict=SUITE PASSED
```

My own recount over the 72 files agrees: `grep -h '^PASS'` = 3,277, `grep -h '^FAIL'` = 0.
`art_style.log` prints `Art style smoke: 0 failure(s)`.

## 4. The four stills nobody had opened on the new backend

Not re-shot: these are the files the smoke run above wrote, on the tree under
test. One line each.

- **`170-01-meadow-pads-sign` (pads sign)** — holds. "Sunbeam Meadow" reads on the
  arch, the pads and their number stones read, the greens are warm; the label is
  still the faintest thing in the frame, so it is legible but not strong.
- **`170-02-meadow-sun-wheel-air` (sun wheel)** — holds. The child is whole in the
  air over the pad, the wheel and the cream stone forms read cream, no lavender
  and no green cast anywhere in the frame.
- **`170-03-falls-wide` (Falls wide)** — holds. The mill wheel is warm brown at the
  right, the pond and the green are warm-green, the apple sign and the grey friend
  read; no cold cast.
- **`170-06-meadow-arrival` (day meadow)** — holds. Warm greens, cream lamps, the
  dusk-pink sky, the Star Tree and the stalls all read.

One frame each, judged by eye at 900 px. That is an eye check, not a measurement.

## 5. `gl_compatibility` is the fallback

**Its measured numbers** (from 296/300/301/302/304 — not re-measured this piece):
first-draw block **24,455–32,218 ms** on every launch, **29.8–39.6 s** from launch
to the first picture, and the engine's own shader cache **stays at 48 directories**
because this renderer stores nothing.

**The new backend's numbers** (same sources): **26.6 s** to the first picture on a
clean machine, while it writes its program cache, then **6.5 s** on the second and
later opens. **The gain starts on the second open**, not the first.

**How a player falls back if the new backend fails to start:** run the game with
the shipped backend named on the command line —

```text
StarlightHollow.exe --rendering-method gl_compatibility --rendering-driver opengl3
```

Measured on this tree this piece: that pair starts `OpenGL API 3.3.0 Core
Profile` and `art_style` reads 0 failures. **Not proved on a packed EXE**, because
no build was cut in this piece; the flags are the engine's own and are read before
the project settings, but that is a claim to check at the next build.

## 6. What is not proved

- No playtest, no hardware frame rate, no child, no controller, no touch, no audio
  listening. A green suite is not a playtest.
- The four stills above are one frame each, opened by eye.
- The fallback command on a packed EXE (see §5).
- The cache numbers are quoted from earlier pieces, not re-measured here.
- The lavender band on the market panel is **still there**; the owner said not to
  fix it in this piece, and it was not touched.

## 7. What was not touched

No build was cut or sealed. No material, environment value, perf ceiling, check
family, cinematic cover, wind puff, stall work or aim ray was changed. The only
game-side files in this piece are `godot/project.godot`,
`godot/world/render_style.gd` and `godot/tests/art_style_smoke.gd`.
