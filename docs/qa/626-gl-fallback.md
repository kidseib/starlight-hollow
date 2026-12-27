# Piece 626 — the GL fallback boot ends early: cause, fix, evidence

27 December 2026. Worktree `C:\Users\error\freebuff\projects\StarlightHollow-626`,
branch `626-gl-fallback`, start `a43c515`. Main copy not touched; `godot/VERSION`
untouched (`godot-alpha.11.75`); no build, no Desktop folder, nothing pushed.

Engine: `.toolchain/Godot_v4.7.2-stable_win64_console.exe`
(`4.7.2.stable.official.ed1daf0bf`). Every run used `--audio-driver Dummy
--qa-no-focus-pause --qa-start294 --qa-tag=<t> --qa-out=<existing dir>
--data-root=<fresh dir>`, with `--windowed --rendering-driver <opengl3|d3d12>
--resolution 1200x690` unless the row says otherwise. Each stdout/stderr line
was stamped with ms since spawn; full logs are in
`%TEMP%\626runs\<run>\run.out|.err|.timeline|.meta.json` (machine-local, not
committed). Every number below is copied from a log line of these runs or from
the kept logs named. Another chat ran Godot jobs on the main copy during these
runs (CPU load 26-39 %); run-to-run spread on D3D12 shows that load moves a
stamp by ~1 s, not by 20 s.

## 1. Finding

**The early end is the fixed 45 s wall cap in the probe `world/qa_294_start.gd`.**
The GL fallback boot itself reaches control; it is slow to its first frame.

`qa_294_start.gd` ended a run when `now > 45000` (45 s after engine start),
whatever the renderer was doing. On the GL Compatibility renderer the first
drawn frame lands at 36-43 s (the renderer compiles its shader programs on the
first draw). After the first frame the child needs another 5.3-5.7 s to control:
the cold-open beat 3.8 s, then the veiled warm-up 1.4-1.8 s. So control lands at
first frame + 5.3-5.7 s = 41.9-49.0 s. A boot whose first frame lands after
~40 s is cut by the cap before `control_ms` is set: `control_ms=-1 veil_ms=-1`,
summary 2-3 s after the first frame.

- 11.109 kept log (`docs/qa/624c/logs/gl-fallback.log`): `first_frame_ms=42278
  enter_ms=42785 control_ms=-1 veil_ms=-1 frames=193` - cap at 45.0 s, 2.2 s
  after the first frame, 1.7 s before control (which lands at 49.0 s here).
- 11.108 kept log (`docs/qa/622/logs/gl-fallback.log`): `first_frame_ms=33371
  enter_ms=33845 control_ms=40199 veil_ms=2546 frames=538` - first frame under
  40 s, control under the cap. Nothing about the fallback changed; the first
  frame got slower.
- 618 (`docs/qa/618/logs/boots-console.log`): 6 of 7 tries stopped at 2 frames
  at 49-58 s (first frame late or never), try 7 first frame 25.2 s, 694 frames.

**Fixed: the probe cap now only bounds a boot that never draws a frame**
(§5). D3D12 behaviour is identical. The GL first-frame cost itself is a
Compatibility-renderer / AMD OpenGL driver cost on the hub's first draw and is
not fixed here (§4, §7).

## 2. Runs before the fix (probe at `a43c515`)

`first draw` = `first_frame_ms` - `START294 frame=1 ms`. Errors = `E` lines in
the stamped log.

| run | args | first draw | first_frame_ms | enter_ms | control_ms | veil_ms | frames | exit | errors | boot->exit ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|
| gl1 | plain, out dir missing | 30.0 s | 40784 | 40874 | -1 | -1 | 315 | 0 | 1 ERROR: PNG save (my setup, out dir did not exist) | 45682 |
| gl2 | plain | 28.2 s | 36554 | 36641 | 42042 | 1599 | 464 | 0 | 0 | 45664 |
| gl4 | `--qa-hide=hud` (helper error, nothing hidden) | 28.6 s | 36532 | 36627 | 42019 | 1592 | 472 | 0 | 1 SCRIPT ERROR + trace (helper cast, §4) | 45638 |
| gl9 | `--qa-hide=hud` (helper hud fix; nodes=1) | 33.6 s | 42713 | 42784 | -1 | -1 | 137 | 0 | 0 | 45671 |
| gl10 | `--resolution 320x180`, plain | 32.0 s | 41388 | 41468 | -1 | -1 | 402 | 0 | 0 | 45557 |
| gl3 | hide primitives,props,labels,emitters,sprites,hud (old helper: nodes=0) | 14.3 s | 22458 | 22525 | 32258 | 5933 | 742 | 0 | 1 SCRIPT ERROR + trace (helper cast) | 35107 |
| gl7 | same as gl3 | 13.7 s | 21788 | 21852 | 31299 | 5641 | 769 | 0 | 1 SCRIPT ERROR + trace (helper cast) | 34425 |
| gl5 | hide primitives,props,labels,emitters,sprites (nodes=2296) | 13.1 s | 20634 | 20704 | 29932 | 5433 | 803 | 0 | 0 | 33196 |
| gl8 | hide all six incl. hud (nodes=2297) | 17.0 s | 25994 | 26056 | 36395 | 6359 | 622 | 0 | 0 in run; 2 at exit (ObjectDB leaked / 2 resources in use) | 38586 |
| gl11 | all six + MultiMeshInstance3D in props (nodes=2314) | 0.30 s | 8423 | 8475 | -1 | -1 | 453 | 0 | 0 | 28452 |
| gl6 | `--qa-one-mat` (ONE_MAT zone=meadow meshes=569 multimeshes=2) | 25.9 s | 33864 | 33950 | 39323 | 1574 | 727 | 0 | 0 | 45599 |
| angle1 | `--rendering-driver opengl3_angle` | 51.2 s | 59027 | -1 | -1 | -1 | 2 | 0 | 0 | 59726 |
| d3d1 | `--rendering-driver d3d12`, plain | 0.15 s | 7868 | 8390 | 12904 | 787 | 703 | 0 | 0 | 20417 |

GL runs that reached control without the fix (gl2, gl4, gl6, gl3, gl7, gl5,
gl8) all have `control_ms` = first frame + 5.5-5.7 s (mesh-hiding runs: 9.3-10.4 s,
the veiled warm-up there took 5.4-6.4 s). GL runs whose first frame landed at
40.8-42.7 s (gl1, gl9, gl10) show `control_ms=-1 veil_ms=-1`: they were cut
1.7-4.2 s before control. gl11 was also cut, but its first frame was at 8.4 s
and why control did not arrive within 45 s there was not pursued (all draw
groups hidden is not a normal boot).

## 3. What the numbers mean, and the like-for-like D3D12 boot

- `first_frame_ms`: launch to the first picture in the window. GL 36.4-43.3 s
  (fixed-probe runs); D3D12 7.9-8.8 s. In every GL run the window shows the
  engine boot splash for that whole time.
- `enter_ms`: launch to the probe pressing Play on frame 4 - 0.07-0.10 s after
  the first frame on GL, 0.1-0.6 s on D3D12.
- `veil_ms`: the warm-up veil between Play and the first playable frame -
  1.4-1.8 s on GL, 0.8 s on D3D12. (Headless: `-1`, the warm-up is skipped.)
- `control_ms`: launch to the frame the child can first move. GL 41.9-49.0 s;
  D3D12 12.9-13.9 s. Control = first frame + 5.3-5.7 s on GL and + 5.0-5.2 s on
  D3D12: the same 3.8 s cold-open beat (Dummy audio) plus the veil.

Plain terms: before the fix, the runs that ended with `control_ms=-1` **stopped
before the player had control** - the probe ended the run, not the game. Given
time, the game reached control on GL in every windowed run (glF1-3, §5).

**Headless** (post-fix probe; the fix does not change these): `--headless
--rendering-driver opengl3` runs on the headless display driver with the dummy
rasterizer - no OpenGL context is created (the log has no `OpenGL API` line),
`frame_post_draw` never fires, `first_frame_ms=-1`, the warm-up is skipped and
the run ends on the 45 s cap as it always did.

| run | flags | first_frame_ms | enter_ms | control_ms | veil_ms | frames | exit | errors | boot->exit ms |
|---|---|---:|---:|---:|---:|---:|---:|---|---:|
| glH1 | `--headless --rendering-driver opengl3` | -1 | 7054 | 7054 | -1 | 5504 | 0 | 0 | 45229 |
| glH2 | same | -1 | 5807 | 5807 | -1 | 5607 | 0 | 0 | 45317 |
| glH3 | same | -1 | 8932 | 8932 | -1 | 5156 | 0 | 0 | 45363 |
| d3dH1 | `--headless --rendering-driver d3d12` | -1 | 9050 | 9050 | -1 | 5214 | 0 | 0 | 45285 |

So the headless arm is fine and identical on both drivers (control at
5.8-9.1 s, exit 0, stderr 0 B). The early end is a windowed-path issue only,
and the kept 11.109 log with `first_frame_ms=42278` is a windowed log.

## 4. Where the GL time before control goes

`--qa-hide=<groups>` (via `meadow.gd` -> `world/qa_draw_groups.gd`) and
`--qa-one-mat` take draw groups out of the boot. Both are measurement switches;
neither is used by the gate suite (no `--qa-hide` / `--qa-one-mat` under
`godot/tools/qa/`).

| measurement (GL, windowed) | first draw |
|---|---:|
| bare project: Node3D + Camera3D + BoxMesh, 400x300 (`%TEMP%\626bare`, same engine) | 0.83 s (ready 954 -> frame 1779); D3D12 same scene: 0.11 s |
| hub, all six groups + MultiMeshInstance3D hidden (gl11) | 0.30 s |
| hub, all six groups incl. hud hidden, MultiMeshes still drawn (gl8) | 17.0 s |
| hub, three groups of props/labels/emitters/sprites hidden only (gl5) | 13.1 s |
| hub, normal, 1200x690 (gl2, gl4, glF2, glF3) | 28.2-29.2 s |
| hub, normal, 320x180 (gl10) | 32.0 s |
| hub, `--qa-one-mat` (gl6) | 25.9 s |
| hub, ANGLE `opengl3_angle` (angle1) | 51.2 s |
| hub, D3D12 (d3d1, d3dF1) | 0.15 s / 0.13 s |

- The engine and the AMD OpenGL driver are not slow by themselves: a trivial
  scene draws its first frame in 0.83 s on GL.
- The hub's first draw builds its shader programs. With every drawn node
  hidden it is 0.30 s. With only the normal meshes hidden the MultiMesh nodes
  are still drawn (gl8) and take 17.0 s - the `MultiMeshInstance3D` nodes
  (meadow `Grass` 16,000 instances, `Flowers`, tree leaves/stars, pennants,
  market lanterns, ...) are ~16.7 s of the first draw. The other 2,296
  mesh/label/emitter/sprite hidden in gl8 go with the remaining 11-16 s
  (gl5 13.1 s, gl8 17.0 s, normal 28-34 s).
- Not fill rate or resolution: 320x180 costs the same 32.0 s as 1200x690.
- Not one material: flattening the island to one grey material (`--qa-one-mat`,
  569 meshes + 2 multimeshes) still takes 25.9 s.
- Not a hang or a failed query: the clean runs have 0 ERROR / SCRIPT lines,
  exit 0; frames after the first come at mean dt 53-74 ms on GL (17 ms on
  D3D12); the whole cost is paid once, on the first frame.
- Not cured by a second run or the caches: the runs were consecutive on a warm
  machine with `%LOCALAPPDATA%\AMD\OglCache` present.
- ANGLE (OpenGL ES on D3D11) is slower: 59.0 s to the first frame, 2 frames
  drawn, Play never pressed.

This matches pieces 222-225 (`docs/qa/222-first-draw.md` ...
`225-words-materials.md`): on this machine Godot's Compatibility renderer
compiles its GL programs on the AMD driver slowly, and that is an engine/driver
property, not a game-code defect. 626 adds the boot share: ~28-34 s to the
hub's first frame here.

**Helper bugs found at HEAD while measuring** (`world/qa_draw_groups.gd`, only
active with `--qa-hide=`):
1. `hud` was hidden with `(hud as CanvasLayer).visible = false`, but
   `$Screen/HUD` is a `Control`: script error
   `Invalid assignment of property or key 'visible' ... on a base object of type 'Nil'`
   at `qa_draw_groups.gd:46`, `nodes=0`, nothing hidden (gl3, gl4, gl7). Fixed
   in this branch to `CanvasItem`.
2. `props` hid `MeshInstance3D` only and left every `MultiMeshInstance3D`
   drawn. `props` now hides `MultiMeshInstance3D` too (gl11); that is what
   isolated the MultiMesh share.

## 5. Fix (`godot/world/qa_294_start.gd`)

```gdscript
# before
	if now > 45000:
		_finish()
# after
	if first_frame_ms < 0 and now > 45000:
		_finish()
```
(with a comment giving the reason). Stop rules now:

- No frame drawn yet (`first_frame_ms < 0`): ends at 45 s, as before - this
  covers the headless dummy rasterizer and a boot that hangs before its first
  frame.
- Frame drawn: the existing watch rule `now > 9000 and now > first_frame_ms +
  12000` ends the run 12 s after the first frame, as before.
- D3D12: first frame 7.9-8.8 s, watch rule fires at 19.9-20.8 s; the 45 s cap
  was never the trigger, so D3D12 is identical (d3d1 pre-fix 20.4 s, control
  12.9 s, 703 frames; d3dF1 post-fix 21.3 s, control 13.9 s, 711 frames - the
  1 s spread is the other chat's load, §3).
- GL: first frame 36-43 s, watch rule fires 12 s later; control is measured
  instead of cut.

This is not "raising a timeout to pass": no stamp or frame is changed and the
reported numbers mean the same. The evidence that the cap, not the game, was
the cut is §2: control lands at first frame + 5.3-5.7 s in every run that was
not cut, and the cut runs were each stopped 1.7-4.2 s before that point. The GL
boot is still slow (42-49 s to control against 13-14 s on D3D12); the fix makes
the probe report that truth instead of `-1`.

### Post-fix windowed runs (same args as d3d1)

| run | driver | first draw | first_frame_ms | enter_ms | control_ms | veil_ms | frames | exit | errors | boot->exit ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|
| glF1 | opengl3 | 33.7 s | 43301 | 43404 | 49032 | 1836 | 622 | 0 | 0 | 55960 |
| glF2 | opengl3 | 29.2 s | 37332 | 37417 | 42657 | 1433 | 762 | 0 | 0 | 49968 |
| glF3 | opengl3 | 28.3 s | 36397 | 36481 | 41856 | 1579 | 757 | 0 | 0 | 49004 |
| d3dF1 | d3d12 | 0.13 s | 8767 | 9336 | 13944 | 827 | 711 | 0 | 0 | 21282 |

All four: stderr 0 B, exit 0; `start-picture.png`, `control.png` and
`<tag>-dt.csv` written to the out dir. Repeatable: 3 of 3 GL windowed runs
reach control with the fix; before the fix, 8 of 12 windowed GL runs reached
control and 4 were cut, 3 of those with a first frame at 40.8-42.7 s.

## 6. Smoke

Logs under `%TEMP%\626smoke\` (windowed scenarios via
`godot/tools/qa/windows/qa.ps1 -Godot <console> -Out %TEMP%\626smoke -Scenario <script>`).

| check | result | reds |
|---|---|---|
| `qa_541_cam_occluders` | `QA qa_541_cam_occluders: 11 check(s), 0 failure(s), 116 s`, runner `ok`, exit 0 | none |
| `qa_327_reach` | `QA qa_327_reach: 128 check(s), 0 failure(s), 270 s`, runner `ok`, exit 0 | none |
| `qa_372_market_check` | `QA qa_372_market_check: 94 check(s), 1 failure(s), 16 s`, exit 1 | 1 red, **HEAD**: `ERROR: FAIL: MarketLanternSpire adds no collider, Area3D, ZapTarget, light or script` (the known 624c gate red; this branch touches no market code) |
| plain D3D12 windowed boot, `--qa-build-170`, Dummy audio, fresh data root | exit 0, `BUILD170_EXPORT ok=true checks=38 failures=0`, stderr 0 B, 9 stills written | none |

Import dirt from the runner: `qa.ps1` runs `--import` first; it rewrote
`.import` files (line endings) and created `qa_617_stills.gd.uid`,
`qa_623_stills.gd.uid`, `qa_623d_pickups.gd.uid`. Restored with
`git checkout -- godot/assets godot/docs` and removed the three uid files;
`git status` at commit shows only the three files this piece changes.

## 7. What to try next (owner decision needed)

- The GL fallback works and is slow to the first frame (28-34 s first draw,
  42-49 s to control on this machine). Whether 45-50 s is acceptable on the
  ROG Ally is the owner's call; it has not been measured on the Ally (§8).
- If GL startup itself must get faster, it is not a small change. Levers and
  their status:
  - MultiMesh on GL: the grass/flowers/leaves/lanterns MultiMeshes are ~16.7 s
    of the first draw (17 nodes, ~1 s each). Converting the meadow scatter to
    static batched meshes on the GL path would cut part of it, but it changes
    the look/batching and needs owner sign-off; not done.
  - A lighter first hub frame on GL (title without the scatter, full hub added
    behind the veil) pays the same compile once: it would move the stall from
    "boot splash" to "veil" rather than remove it; not done.
  - ANGLE: measured slower (59.0 s first frame); not a fix.
  - Upstream: Compatibility compile speed is Godot's; 4.7.2 is the engine here.
    Pieces 222-225 reached the same conclusion.
- Measure on the Ally after merge: `StarlightHollow.exe --rendering-driver
  opengl3 --audio-driver Dummy --qa-no-focus-pause --qa-start294 --qa-out=<dir>`
  and read `first_frame_ms` / `control_ms` from the summary line.

## 8. Not proven

- Not measured on the ROG Ally or any second machine; all numbers are this
  desktop, this AMD driver (`OpenGL API 3.3.0 Core Profile Context
  26.20.15.14.261022`, AMD Radeon Graphics).
- "Per-program compile" is inferred, not timed per program: the engine has no
  per-program timer for the Compatibility renderer and `--verbose` was not run.
  Evidence: the §4 table (0.30 s with everything hidden, 0.83 s bare,
  resolution-independent, one time only, no error).
- Which specific MultiMesh/shader programs make up the 16.7 s and the 11-16 s
  of mesh nodes was not listed: a diagnostic print added for that failed to
  compile in the probe script (`Identifier "QaDrawGroups" not declared`), the
  hung run was killed by the command timeout, no file was changed. Not retried.
- Why gl11 (everything, incl. MultiMesh, hidden) did not reach control within
  45 s while gl8 did was not pursued; all nodes hidden is not a normal boot.
- Run stamps were taken with another chat's Godot jobs on the main copy; D3D12
  first frame varied 7.87-8.77 s between runs.
- 11.106-11.109 numbers are quoted from the kept logs in `docs/qa/618`, `622`,
  `624c`, not re-run (shipped builds untouched).
- `gl8`'s exit-time note (`WARNING: 4 ObjectDB instances were leaked at exit`,
  `ERROR: 2 resources still in use at exit`) appears once, on the run with
  every group hidden; cause not investigated (gl5, gl6, gl9, gl11, headless
  glH1-3 and all fixed runs have stderr 0 B).

## Files changed in this branch

- `godot/world/qa_294_start.gd` - stop rule: the 45 s cap applies only while
  no frame has been drawn.
- `godot/world/qa_draw_groups.gd` - `hud` hidden as `CanvasItem` (was a
  `CanvasLayer` cast on a `Control`); `props` also hides `MultiMeshInstance3D`.
- `docs/qa/626-gl-fallback.md` - this record.
