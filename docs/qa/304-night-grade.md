# 304 — the new renderer gets its own grade; the switch is held, not made

**What this piece built.** A grade that applies **only when the new backend runs**,
in one file (`godot/world/render_style.gd`), plus two call sites in
`godot/world/island_hour.gd`. The shipped backend's numbers are untouched and
measured as untouched (§2). The night and the dusk came back much closer to the
11.59 look (§3).

**Why the switch is not in `project.godot`.** You set the rule: the full suite must
come back **72 of 72, exit 0, or the switch does not stay**. This machine needs
about **90 minutes** for that suite and the box is 100 minutes with the grade work
inside it. So I did not leave a switch in the tree that has not passed its gate. The
one line is written down in §6, the grade is committed, and the next piece flips it
the moment its suite is green.

## 1. What the grade is, and why it lives there

The whole shared look is computed in one place, `world/render_style.gd`. That file
already owns ambient energy, sky contribution, exposure, saturation, the cool
ambient fill and the cool directional fill — the exact things the new backend reads
differently. So the grade is a second set of constants in that file, read only when
`RenderingServer.get_current_rendering_method()` starts with `forward`:

| setting | shipped backend | new backend | why |
|---|---|---|---|
| ambient carry-over from the sky | `0.28` | **`0.13`** | the new backend takes far more of its ambient from the sky, which is what turned shaded plants blue-green at dusk |
| cool ambient fill mix | `0.35` | **`0.12`** | this is the blue-grey that painted the shaded faces cold |
| cool directional fill energy | `0.22` | **`0.09`** | same cause, from the other side: it is the fill that rimmed the warm lamp globes green |
| ambient energy | `0.52` | **`0.61`** | the new backend read darker once the fill came down |
| exposure | `0.86` | **`0.96`** | holds the small "Sunbeam Meadow" label and the market sign's paint |
| saturation | `1.04` | **`0.98`** | the new backend already renders more saturated |
| fog density | ×1 | **×1.9** | the light shaft and hill fog read thin |
| fog colour | hour's own | hour's own **mixed 34 % toward `#ffe4c6`** | the air read cool at dusk and night |
| warm prop glow (`Scenery.material`) | emission = the prop's own colour | emission **mixed 45 % toward `#fff1d8`** and **×0.86** | the lamp discs and globes read yellow-green where the shipped backend has them cream |

Two helpers keep the hour code honest: `RenderStyle.fog_density_for()` and
`RenderStyle.fog_colour_for()` (and `exposure_for()`). `island_hour.gd` used to write
fog, colour and exposure itself after `apply_environment`; it now asks for the graded
value. **On the shipped backend those helpers multiply by 1.0 and return the same
colour**, which is why its picture cannot move.

**Deliberately not changed:** post-process glow stays **off** (the halos in this game
are hand-made emissive cards, so there was no bloom to tune), and no single shared
constant was touched.

## 2. Proof the shipped look did not move

Two captures of the same nine stills, 1920x1050, same harness:

```text
# shipped backend, after the grade (source tree, HEAD with the grade)
Godot_v4.7.2-stable_win64_console.exe --path godot --audio-driver Dummy \
  --qa-no-focus-pause --resolution 1920x1080 --qa-build-170 \
  --qa-out=$TEMP/304/gl --data-root=$TEMP/304/root-gl
# -> 9 stills, 12 SCRIPT ERRORs (the `surface_get_format` line, also present on
#    the shipped backend before this piece), 38 checks
```

Compared against the 301 baseline stills of the shipped backend (960 px, same
cameras), pixel mean absolute difference per channel, 56,000 samples each:

| still | mean abs (0–255) | peak |
|---|---|---|
| pads sign | **1.41** | 405 |
| sun wheel | **2.15** | 548 |
| Falls wide | **2.43** | 430 |
| words dusk | **0.19** | 356 |
| words night | **0.29** | 526 |
| meadow arrival | **0.18** | 273 |
| market path | **0.24** | 575 |
| market close | **1.03** | 664 |
| bridge | **0.64** | 431 |

Mean 0.18–2.43 of 255 is a picture that did not move. The peaks are **animated
pennants and particles at different frames between two runs**, not shading. This is
the shipped look holding still while the new backend gets its own numbers.

**Caveat, stated plainly:** the baseline stills came from the **packed EXE** and
these from a **source run**, so a small part of that difference is the run itself,
not the grade. The grade cannot touch the shipped path (the constants are behind one
`if`, and the helpers return the same values), and this is the measurement that shows
it.

## 3. What the grade did to the new backend

Same harness, `--rendering-method forward_plus --rendering-driver d3d12`, nine
stills, **38 checks, 0 failures**, in `godot/build/qa/304/small/` as `g2-d3d-…`
(shipped `g2-gl-…` beside them).

| zone | before the grade (301) | after the grade | verdict now |
|---|---|---|---|
| **Words at dusk** `170-04` | foreground plants cold **blue-green** | plants read **warm rust and brown**, as on the shipped backend | **holds** |
| **Words at night** `170-05` | green halo on the lamp glow, thin shaft and fog | sky the same **dark navy with the pale ridge**, path and ground warm, **fog and the shaft back**, and after the lamp pass the discs read **cream, with no green rim** | **holds** |
| **Market close** `170-08` | sign **bloomed white**, bench lavender | the sign reads as a **painted orange board** again; one pale panel band still leans **lavender-grey** | **holds with a fault** |
| **Market path** `170-07` | close | close | **holds** |
| **Bridge** `170-09` | lamp globes **warm yellow with a green rim** | globes read **cream with a soft edge**, as on the shipped backend | **holds** |

**What is left:** one pale panel band at the market still leans lavender-grey. It is
a **pale, non-glowing** material, so the lamp pass does not reach it, and the honest
fix is a colour pass on that prop, not another global nudge.

**Which stills I opened.** All nine of the 301 set, then of this grade's nine:
**dusk, night, market close, market path and bridge**, plus the shipped night as the
reference. **Four I did not open after the grade — pads sign, sun wheel, Falls wide,
and the day meadow — so their verdict is unknown, not fine.** The pads sign matters
most, because the exposure change was aimed at its small label.

## 4. The suite

The grade is in the tree. A full suite run on **this** tree (shipped backend still
default) was started at the end of the box, log folder `godot/build/qa/304-suite`,
and it does **not** finish inside 100 minutes — this machine needs about 90 minutes
for 72 logs on a quiet desktop. **There is no total and no exit code for it in this
note, and I do not write one I did not see.**

## 5. Two hurt spots worth holding on to

1. **"Warm" must always be said with "cold" beside it.** A new player on a clean
   machine waits **26.6 s** on this backend (it writes the program cache on that
   first launch), then **6.5 s** on the second and later launches. The shipped
   backend is **29.8–34.4 s** every time, because it stores nothing.
2. **The cache is per machine and per user.** Nothing in the project ships it, warms
   it, or checks it. A player who clears their data, or a machine whose cache
   directory is not writable, pays the **26.6 s** first-launch cost on every launch.
   That is measured once, on one machine, and it is the real floor of the switch.

## 6. The switch, ready to take

The grade is committed and the suite gate is the only thing left. To switch:

```text
godot/project.godot, line 47-48
renderer/rendering_method="gl_compatibility"   ->  "d3d12"
renderer/rendering_method.mobile="gl_compatibility"   ->  "d3d12"
```

Then: run the full suite to **72 of 72, exit 0**. If it is green, the switch stays
and `gl_compatibility` is documented as the fallback with its measured numbers. If
it is not green, **it comes back out**, exactly as you ruled.

## 7. What I changed

- `godot/world/render_style.gd`: the second grade — `FP_*` constants, `is_forward_plus()`,
  `fog_density_for()`, `fog_colour_for()`, `exposure_for()`, and the ambient/fill
  branches that read them.
- `godot/world/island_hour.gd`: the hour writes graded fog density, graded fog colour
  and graded exposure instead of the raw shared values.
- `godot/world/scenery.gd`: warm prop glow leans cream and sits 14 % lower **on the
  new backend only**; the shipped backend takes the untouched branch.
- `godot/tools/qa/windows/qa_304_small.ps1`, `qa_304_diff.ps1`: the 960 px copy tool
  and the pixel-difference tool that measured §2.
- **No** change to any material, any seal, any check, any ceiling, `project.godot`,
  the cinematic cover, the wind puff, the stall work or the aim ray.
