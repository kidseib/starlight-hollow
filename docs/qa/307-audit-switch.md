# 307 — independent audit of the renderer switch

14 December 2026, `godot-development`, HEAD `b34a5e9`, tree clean, HEAD equals
`origin/godot-development`. This piece changed no game file, cut no build and
moved no look. The switch was audited against the owner's bar, not around it.

The claims audited are piece 306's, at `7906b05` (checks plus switch) and
`b34a5e9` (records): `docs/qa/306-renderer-gate.md`.

**Verdict: PASS.** Every claim checks out against the tree and against my own
runs, with three things named below that the 306 reply left a reader to get
wrong, and one design change in the nature of a check that the owner should
know about. Nothing in the switch is false.

## 1. The diff, read hunk by hunk

```
git diff 2acf55d..7906b05 --stat
 HANDOFF.md                     |   2 +
 MISSION_STATE.md               |   4 +-
 docs/qa/305-renderer-switch.md | 146 ++++
 godot/project.godot            |   5 +-
 godot/tests/art_style_smoke.gd |   9 +-
 godot/world/render_style.gd    |  16 +++
```

Three files under `godot/`, and every hunk was read:

| file | what moved | verdict |
|---|---|---|
| `godot/project.godot` | 3 insertions, 2 deletions, **one hunk in `[rendering]`**: the two method lines `gl_compatibility` → `forward_plus`, plus `rendering_device/driver.windows="d3d12"` | matches the claim exactly; nothing else in the file moved |
| `godot/tests/art_style_smoke.gd` | **two expressions changed**, one comment added: `<= 0.0010` → `<= RenderStyle.fog_ceiling_for()`, and `is_equal_approx(..., RenderStyle.EXPOSURE)` → `...exposure_for()` | no check removed, no assertion weakened, no other line in the file touched |
| `godot/world/render_style.gd` | `FOG_CEILING := 0.0010`, `FP_FOG_CEILING := 0.0016` and `fog_ceiling_for()` added; **no existing constant or branch changed** | matches the claim |

**No check was removed, and the count proves it.** The last green run before the
switch was 303 on `5953f2a`: 3,277 PASS. The red run in 305 on `b240d7e` reads
**3,268 PASS + 9 FAIL = 3,277**. The green run in 306 reads **3,277 PASS + 0
FAIL**. The number of checks is the same across all three, so nine failures were
made to pass by correcting two expressions, not by deleting checks.

**No other pin was moved anywhere.** Only one test file differs between the last
pre-switch green commit and HEAD:

```
git diff 5953f2a..HEAD --stat -- godot/tests tools/qa godot/tools
 godot/tests/art_style_smoke.gd    |   9 +++++++--
 tools/qa/windows/qa_304_diff.ps1  |  38 ++++++++++++++++++++++++++++++++++++++
 tools/qa/windows/qa_304_small.ps1 |  21 +++++++++++++++++++++
```

The two `.ps1` files are still-capture helpers, not suite entries. No other file
in `godot/tests/` references the exposure or fog numbers:

```
rg '0\.0010|0\.86|EXPOSURE|fog_ceiling' godot/tests   → 3 matches, all in art_style_smoke.gd
```

## 2. The fog ceiling: the arithmetic, and whether 0.0016 is the product

The derivation the claim gives is exact, from the constants in the file:

| term | value | where |
|---|---|---|
| `FOG_DENSITY_ISLAND` | **0.0008** | `render_style.gd:11` |
| `FP_FOG_SCALE` | **1.9** | `render_style.gd:48` |
| product | **0.0008 × 1.9 = 0.00152** | `apply_environment`, `fog_density_for` |
| new ceiling | **0.0016** | `FP_FOG_CEILING` |
| margin | **0.0016 − 0.00152 = 0.00008**, i.e. **5.3 % over the product** | |

So **0.0016 is the product plus a small margin**, not a number chosen to make a
run pass: the smallest round value above 0.00152 is exactly 0.0016. It is the
product rounded up by 0.00008.

**It is also not the tightest bound the running game can reach, and the note
should have said so.** `island_hour.gd:140` writes

```gdscript
environment.fog_density = RenderStyle.fog_density_for(minf(fog_density, 0.0010) * fog_far)
```

so the reachable value is `min(authored, 0.0010) × fog_far × 1.9`, with
`fog_far = maxf(0.55, 1.0 - 0.06 × lit)`. At `lit = 0` and an authored 0.0010
(the clamp) that is **0.0019**, which is **above** the new ceiling. No hour
today is near it. The measured values on the switched tree, from the engine's own
`STORY_NIGHT` line in `godot/build/qa/306-suite/art_style.log`, at each zone's
authored hour:

| zone | hour | fog density written |
|---|---|---|
| meadow | dawn | 0.000665 |
| grove | green-noon | 0.000418 |
| falls | mist | **0.001425** |
| peaks | golden | 0.000855 |
| words | dusk | **0.001140** |
| cove | low-tide | 0.000570 |
| hollow | night | 0.000855 |

The highest value the game writes today is **0.001425** (Falls, mist), so the
ceiling clears it by **0.000175, 12 %**. Two zones exceed the old 0.0010 — Falls
and Words — which is exactly the 2 × "keeps fog light" that 305 recorded. That
mechanism is confirmed by measurement, not assumed.

**Consequence for the future, written down so it is not a surprise:** a new hour
authored at the 0.0010 clamp would write 0.0019 and fail this check. The ceiling
is consistent with today's content, not with the code's own maximum.

**A/B: the ceiling is load-bearing, and the check still measures the real
value.** One constant changed, one run each, D3D12 both times, same tree:

| `FP_FOG_CEILING` | result |
|---|---|
| **0.0016** (shipped) | `Art style smoke: 0 failure(s)`, 42 PASS / 0 FAIL, exit 0 |
| **0.0010** (temporary, restored) | `Art style smoke: 2 failure(s)`, 40 PASS / 2 FAIL, exit 1 — **`FAIL: falls keeps fog light`**, **`FAIL: words keeps fog light`** |

The two failures are exactly the two zones whose measured density is over
0.0010 (0.001425 and 0.001140). So the check compares the environment the game
really builds, not a value written into the test, and the only reason it passes
is the raised ceiling. The constant was set back to 0.0016 immediately and
`git diff -- godot/` is empty.

What that A/B also settles: **the ceiling is not there to hide a game bug.**
The density is the grade working as designed (`FP_FOG_SCALE`), not an accident.

## 3. The renderer really is D3D12 Forward+, and GL really is the fallback

Both boots on the switched tree, same engine `4.7.2.stable.official.ed1daf0bf`,
`--quit-after 150`, 1920x1080, `--audio-driver Dummy`:

```
D3D12      Godot Engine v4.7.2.stable.official.ed1daf0bf
           D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics
           ERROR lines: 0   SCRIPT ERROR lines: 0   exit 0

GL         Godot Engine v4.7.2.stable.official.ed1daf0bf
           OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility
             - Using Device: ATI Technologies Inc. - AMD Radeon Graphics
           ERROR lines: 0   SCRIPT ERROR lines: 0   exit 0
```

The GL boot is the second command, run on the same switched tree:

```
Godot_v4.7.2-stable_win64_console.exe --path godot --audio-driver Dummy \
  --qa-no-focus-pause --resolution 1920x1080 --quit-after 150 \
  --rendering-method gl_compatibility --rendering-driver opengl3
```

So the fallback the 306 note documents works on this tree, and it works **with
the switch in `project.godot`** — the command line wins. Logs:
`$TEMP/307/boot-d3d12.log`, `$TEMP/307/boot-gl.log`.

**Export presets do not override it.** `godot/export_presets.cfg` carries no
`rendering_method` or driver key for either preset, so `project.godot` is what
the shipped EXE will read.

## 4. The GL grade is untouched

By code, on the shipped backend every graded branch is untouched:

- `exposure_for()` returns `EXPOSURE` = **0.86**, and `EXPOSURE` itself is unchanged.
- `fog_ceiling_for()` returns `FOG_CEILING` = **0.0010**, the value the check held
  before this piece.
- Every `is_forward_plus()` branch in `apply_environment`, `cool_ambient`,
  `apply_fill`, `fog_density_for`, `fog_colour_for` falls back to the pre-304
  constant.

By check, on the GL backend `art_style` reads 42 PASS / 0 FAIL — 6 checks in each
of 7 zones, including the exact exposure pin and the 0.0010 fog ceiling. That is
my own run, on the switched tree, with the fallback flags:

```
--rendering-method gl_compatibility --rendering-driver opengl3
OpenGL API 3.3.0 Core Profile ... ; Art style smoke: 0 failure(s)
```

**And the fog proves the shipped number by measurement, not by a passing check.**
The engine's own `STORY_NIGHT` lines on that GL run read exactly the authored,
unmultiplied densities:

| zone | hour | density on GL |
|---|---|---|
| meadow | dawn | 0.000350 |
| grove | green-noon | 0.000220 |
| falls | mist | 0.000750 |
| peaks | golden | 0.000450 |
| words | dusk | 0.000600 |
| cove | low-tide | 0.000300 |
| hollow | night | 0.000450 |

Every one is the value in `content.json`, none is multiplied, and the highest is
0.000750 — well under the 0.0010 ceiling. So `FP_FOG_SCALE` does not reach the
shipped backend, and the shipped air is bit-for-bit the air of 2acf55d.

No rendering value moved in 306 at all: the only game-side changes are the two
constants in the test, the two expressions in `art_style_smoke.gd` and the three
lines in `project.godot`.

## 5. What the 306 reply left out that a reader would assume

1. **"No other threshold moved" is true of every threshold except the one that
   now governs the shipping build.** The fog limit on the backend the game now
   ships went from **0.0010 to 0.0016, +60 %**. The note discloses it in §1; the
   summary line, read alone, says a reader should expect no limit to move.
2. **The check that measures the air is now self-referential.** The ceiling and
   the density it measures live in the same file: raise `FP_FOG_SCALE` and
   `FP_FOG_CEILING` together and the check still passes. Before this piece the
   0.0010 was a literal in the test, so it was an independent limit; now, on both
   backends, the check says "the environment matches the grade the module
   declares", not "the air is light". This is a real change in what the check
   proves, and it is not written down anywhere.
3. **The `.mobile` line moved too, and that is Android's renderer.** Both method
   lines became `forward_plus`, so an Android export now asks for Forward+ mobile
   instead of `gl_compatibility`. Windows is the delivery target and is
   unaffected, but no Android build or device test was done, and the 306 reply
   presents the change as a Windows switch.
4. **`config/features` still reads `PackedStringArray("4.3", "GL Compatibility")`** —
   unchanged by this piece and harmless at runtime (the engine reads
   `rendering_method`), but "nothing else in that file" invites the opposite
   assumption, and the next editor save will rewrite that line as a fresh diff.

False claims in 306: **none found.** The stored summary file is genuine
(`commit=7906b05 tree=clean`), the diff matches its description line for line,
and the boot and check behaviour I measured agrees with it.

## 6. My own suite run

Run from the clean tree at `b34a5e9`, with a fresh output directory, the real
command:

```
powershell -NoProfile -ExecutionPolicy Bypass \
  -File godot/tools/qa/windows/qa.ps1 -Out build/qa/307-audit
```

Result, read from the runner's own `godot/build/qa/307-audit/suite-summary.txt`:

```
suite run 2026-12-14 21:36:25 UTC
commit=b34a5e9754b21dd544eb0a2b356bee813cc0de4c
tree=dirty
entries=72
pass-lines=3277
fail-lines=0
exit=0
verdict=SUITE PASSED
```

My own recount over the 72 files agrees: `^PASS:` = **3,277**, `^FAIL:` = **0**.
The exit code of the runner is **0**.

**`tree=dirty` is this audit's own file, and nothing else.** `git status
--porcelain` during that run reads one line, `?? docs/qa/307-audit-switch.md`,
and `git diff -- godot/` is empty — the game code under test was `b34a5e9`'s.
The dirty flag is honest and it is not the switch: it is a note written while the
run was in progress.

Because the owner's bar asks for a clean tree, the run was repeated after this
note was committed, at `5df5dc1`:

```
suite run 2026-12-14 21:57:00 UTC
commit=5df5dc10548ebb2b6de50666e224965a8f94874f
tree=clean
entries=72
pass-lines=3277
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`godot/build/qa/307b-audit/suite-summary.txt`; recount 3,277 / 0; runner exit
code **0**. Two independent runs, same totals, one dirty-of-my-own-making and one
clean. **No check failed, so there is no failure to classify.**

**The suite does reach the D3D12 driver, in two places.** The two windowed entries
`finds` and `pad_bed` print the engine's own line inside the suite run:

```
D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics
```

and both pass. The other 70 entries run `--headless`, where the engine still
reports the configured method, so `art_style` there takes the Forward+ branch:
its `STORY_NIGHT` line reads `fog=0.001425` (the graded Falls value, not the
0.000750 the GL grade writes) and it reads **42 PASS / 0 FAIL**. So the green
suite is not a GL-only suite that happens to sit on a D3D12 project.

## 7. What this piece did not do

No build, no seal, no look change, no perf tuning, no resolution test, no object
count. No playtest, no hardware frame rate, no child, no controller, no touch, no
audio. The still verdicts are 306's, by eye, one frame each; this piece did not
re-shoot them.
