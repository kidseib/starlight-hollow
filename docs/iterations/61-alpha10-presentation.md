# Iteration 61 — Alpha 10 presentation: on-hardware production pass

4 December 2026. Godot native track, branch `godot-development`.

## What this pass set out to do

Take the Alpha 10 presentation work from a cloud/software-rendered checkpoint
onto the owner's actual machine (ASUS ROG Ally Z1, Windows 11, AMD Radeon
integrated), clear the carried terrain and art defects at their real causes, and
leave a reusable Windows build/QA path that does not disturb Linux CI.

## Environment (new, this pass)

Nothing was installed system-wide. Everything is portable and local:

| Tool | Version | Location |
| --- | --- | --- |
| Godot editor/player | 4.7.2 stable | `.toolchain/Godot_v4.7.2-stable_win64*.exe` (gitignored) |
| Windows export templates | 4.7.2 stable | `%APPDATA%\Godot\export_templates\4.7.2.stable` |
| Blender | 4.5.3 LTS | `.toolchain/blender-4.5.3-windows-x64` (gitignored) |

`.toolchain/` is added to `.gitignore`. The repo previously had no Windows
toolchain at all; every earlier capture in `godot/docs/qa/` came from Linux
llvmpipe.

## Defects fixed at the root cause

### QA-020 — pale stone discs on every island

`StorybookScenery._build_rocks()` loaded a rounded rock GLB, rotated it -90° on
X and scaled it 100×. That laid the rock flat: a pale, perfectly round disc, the
same tone and size on all seven islands. Ground stone is now an authored
low-poly boulder (`Scenery.boulder_mesh()`) with a mossy crown, a buried skirt,
two-tone vertex colour, varied non-uniform scale and a small random tilt, plus a
separate pebble pass. Collision radii follow the new sizes.

### QA-008 — grey plates at the Falls rim

The plates were never island terrain. They are decorative meshes inside
`falls-puzzles.glb`: each mechanism ships wide, thin discs (the widest 6.8 m
across, 0.58 m tall) stacked on each other with cold blue-grey albedo. Hiding
`Mesh`/`Mesh2` could never remove them.

`world/adventure/stage_dressing.gd` (new) is called from `_attach_stage()` for
both the closed and open group of every attached mechanism. It warms the
imported materials into the island palette and replaces each wide, thin plate
with an authored chamfered stone slab (darker foot, ring of bedded stones) as a
child of the same group, so `_stage_state()` still owns visibility.

### QA-011 — washed horizon band and the ground wedges

The terrain shader rebuilt island ground from luminance only, discarding the
hue the island was painted with. That turned the baked pale-tan rim into a grey
band and amplified small colour swings into wide radial wedges across the
ground. The ridge ring added a second pale band by fading its crowns fully to
the very light sky-bottom colour.

The shader now compresses the baked brightness field, keeps 26% of the painted
hue, and applies an island-centre/radius rim treatment that darkens the outer
ring into warm stone. The ridge fades toward a computed haze colour on a `k*k`
curve. A sun-off pass and an unshaded pass proved the banding was albedo, not
lighting or faceted normals (the terrain mesh has 0.51 vertices per triangle, so
its normals are shared and smooth).

### Windows portability of the storage test

`tests/storage_paths_smoke.gd` simulated a read-only install with
`OS.execute("chmod", ...)`, which does not exist on Windows, so the suite was red
on the primary delivery platform. It now puts a *file* where the `data` folder
belongs, which fails every write on every OS. The assertions are unchanged in
meaning and count.

## Windows build and QA tooling (new)

| Script | Purpose |
| --- | --- |
| `godot/tools/qa/windows/build.ps1` | Import, export the Windows x64 player with the embedded pack, write `BUILD.txt` |
| `godot/tools/qa/windows/qa.ps1` | Windows-native suite runner that *parses* `run_suite.sh`, so the two can never drift; `-Fast`, `-Scenario` |
| `godot/tools/qa/windows/smoke.ps1` | Launches the packaged EXE with `--qa-benchmark` on the real GPU, prints pacing and memory |
| `godot/tools/qa/windows/shot-resize.ps1`, `shot-crop.ps1` | Dependency-free capture inspection |

New harness support:

- `--data-root=<path>`: a packaged build can be pointed at a throwaway data root,
  so QA never reads or writes a player's saves.
- `--qa-benchmark [--qa-benchmark-seconds=N]`: the shipped game leaves the title
  screen, renders the opening view for real, and writes
  `data/logs/benchmark.json` with frame pacing, draw calls, primitives, video
  memory and node count. `world/qa_benchmark.gd`.
- `qa_base._capture()` gained `STARLIGHT_QA_GRABBER=0` (skip the X-grabber wait
  on Windows) and `_ensure_playing()`, which resumes after the game pauses itself
  on focus loss. Linux CI behaviour is unchanged.

## Measured performance (packaged EXE, AMD Radeon integrated, hardware)

| Run | FPS mean | frame ms mean | median | p95 | max | draw calls |
| --- | --- | --- | --- | --- | --- | --- |
| 1920×1080, 15 s | 75.6 | 13.23 | 12.96 | 15.17 | 137.8 | 743 mean / 910 max |
| 1280×720, 15 s | 76.1 | 13.14 | 12.96 | 15.02 | 138.5 | 740 mean / 910 max |

Primitives ≈ 940k, video memory 120 MB. The 60 FPS target holds with roughly
4 ms of headroom at p95 in both modes. The single ~138 ms maximum is a
first-seconds hitch, not a repeating stall. Draw calls are the remaining
headroom item: 740 mean is higher than this art style needs, and it does not
change between 720p and 1080p, so it is scene complexity rather than fill rate.

`Performance.MEMORY_STATIC` reports 0 in the exported build, so main-memory
usage is **not** measured yet; only video memory is trustworthy.

## Evidence

- `godot/build/qa/alpha10/` — Falls wheel, rim, ground and horizon captures on
  the AMD Radeon at 1280×720.
- `godot/build/qa/probe-layers/` — the layer isolation that identified stage art
  as the plate owner.
- `godot/build/qa/probe-terrain/` — sun-off and unshaded passes.
- `godot/build/qa/windows/benchmark-1920x1080.json`, `benchmark-1280x720.json`.

## What was verified

- Full headless suite on Windows (result recorded in `ALPHA9_PROGRESS.md`).
- Windows x64 export from the portable 4.7.2 toolchain, 183.6 MB with the
  embedded pack.
- The packaged EXE boots, reaches gameplay and completes a timed render run on
  hardware (exit 0, report written).
- The changed Falls area inspected by eye in fresh 1280×720 captures.

## Known remainder

One small stack of pale plates still reads as stone slabs beside a Falls
delegation sign (visible at the right of `falls-wheel.png`). The plates there are
outside the attached mechanism groups and were not converted; the large plates
(up to 6.8 m) and every ground disc are gone. A wider sweep of the island layer
was tried and reverted: it caught a backdrop mesh and laid a giant plinth across
the island, which is why the sweep is now limited to the puzzle layer with a
9 m width cap and a roundness filter.

## What was not verified

- No human playtest, no child session, no gamepad or touch hardware test in this
  pass.
- No listening pass on any audio.
- 1080p numbers come from a 15 s idle view at the Meadow/Falls opening, not from
  the busiest moment of the campaign.
- Draw-call reduction is identified, not done.
