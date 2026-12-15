# 311b — the first-open cover, route A, tried once: **dropped at bar 1**

**Verdict: the cover is dropped.** It was built the way 311 §7 said — its own high
`CanvasLayer`, the handover timed to the cinematic's first drawn frame, and only
the world scene threaded, on one thread, at 20 fps — and it **is** visible from
~0.7 s with a real still to prove it. It still costs **+325 ms to control** on the
cleanest adjacent A/B pair, against the **+250 ms** the owner allowed, so it comes
out under the owner's own rule. The tree is back at `4c23f48` with **no change
under `godot/`**. Nothing was exported, sealed or bumped.

Every number below is `Time.get_ticks_msec()`, which counts from engine start, on
the **warm dev tree**, 1920x1080, one windowed run at a time, with
`--qa-start294` — the same clock and the same switch as the 311 baseline.

## 1. The four bars, scored

| bar | what it asked | what I measured | result |
|---|---|---|---|
| 1. control ≤ **11,956 ms** | the old 11,706 + 250 ms | best cover run **11,980 ms**; median of three clean cover runs **12,067**; old path today **11,655–12,343**, median **11,711** | **not met** — best run is **+24 ms** over the bar, and the cover's own cost is **+325 ms** |
| 2. a real still of the cover | not a black frame | `docs/qa/311b/cover-still.png`, 1,452 ms, the picture with the title and the line "The stars are waking up." | **met** |
| 3. clean handover | no flash, no black frame, no second wait, veil no worse | cover draws at **0.69–0.87 s**, lifts at **7.24–7.50 s** on the cinematic's first drawn frame; veil **960 / 982 ms** against **947–1,024 ms** old; first picture **6,961 / 7,012** against **6,852 / 7,468** | **met**, with one defect named in §4 |
| 4. nothing else changes | no grade, fog, exposure, pin, renderer, `rendering_method.mobile`, scene structure | diff was `project.godot`'s `run/main_scene` line and two new files; `art_style` **44 / 0 / 0 ERROR** | **met** |

## 2. What was built (and is out again)

- `world/boot_cover.tscn` + `world/boot_cover.gd`, as `run/main_scene`:
  - **its own `CanvasLayer` at layer 130**, above the HUD, above the handover
    veil and above the intro cinematic's layer 0 — the fix for 311 §4.2;
  - the same `assets/start_picture.png` the splash and the veil already show, a
    `TextureRect` (`STRETCH_KEEP_ASPECT_COVERED`), nine honey specks drawn as
    circles in a `_draw` (no texture, no shader, no particles), one line in
    Nunito — 26 px, `#fff3dc`;
  - `ResourceLoader.load_threaded_request("res://world/meadow.tscn", "", false)`:
    **the scene and its scripts only, one thread, no sub-threads**, so the props
    and the island keep loading on the main thread exactly as they do today;
  - **20 fps** (`Engine.max_fps`), restored before the cover frees itself;
  - the world is added **beside** the cover with `root.add_child` (not
    `change_scene_to_node`, which would free the node holding the cover), and the
    cover lifts on the **first frame drawn after `cinematic.playing` is true**;
  - `STARLIGHT_QA_NO_BOOT_COVER=1` took the old path on the same build, and
    headless takes the old path always, so no suite behaviour moves.

## 3. The numbers, run by run

**Old path** (`run/main_scene = res://world/meadow.tscn`, nothing else different):

| run | first picture | `ready_ms` | control |
|---|---|---|---|
| old1 | 6,932 | — | **11,735** |
| old2 | 6,853 | — | **11,688** |
| o3 | 6,852 | 5,357 | **11,655** |
| o4 | 7,468 | 5,958 | **12,343** |

**With the cover** (cover's own first frame in brackets):

| run | cover draws | world first frame | `ready_ms` | control |
|---|---|---|---|---|
| on | **703** | 7,197 | 5,765 | **12,256** |
| c3 | **796** | 6,961 | 5,613 | **11,980** |
| c4 | **692** | 7,012 | 5,700 | **12,067** |

**The pair that decides it** is c3 against o3, run back to back on one machine
state: control **11,655 → 11,980 = +325 ms**. The c4/o4 pair reads **−276 ms**
because o4 was itself a slow run (its first picture was 7,468 ms), which is why
one pair is not enough: **four old-path runs span 688 ms**, so a single pair can
show either sign. Taking the medians — old **11,711**, cover **12,067** — the
cover costs **+356 ms** and the best clean cover run is still **24 ms over the
absolute bar**.

**Two contended runs are left out of the medians and kept on file** (`cover1`
**17,621**, `cover2` **17,594**): in both, the threaded load finished at **4.5 s**
instead of 2.6 s. They are the evidence that this design is load-sensitive, not a
number to quote as its cost.

## 4. What the child actually sees, and the one defect

- **0.69–0.87 s:** the cover, with the splash picture, the specks and the line.
- **2.56–2.65 s:** the scene is loaded; the world is added and its `_ready` runs
  on the main thread, so **the cover stops moving for about 4.7 s** while the
  build and the first 3D draw run. It drew **44–47 frames in 6.4 s**: motion for
  the ~1.9 s the load takes, then a held picture.
- **6.96–7.20 s:** the world's first drawn frame, under the cover.
- **7.24–7.50 s:** the cinematic's first drawn frame; the cover lifts on it. The
  cut is the one today's splash already makes — picture to the game's own
  black-and-one-star beat — so there is no flash, no black gap and no second wait.

**The defect: the freeze.** The wait it hides is in the build and the first 3D
draw, on the main thread, and nothing can move on the main thread during either.
This design buys motion for 1.9 s and then holds the same picture the splash
already holds. That is better than a still for 7 s, and it is not "alive".

## 5. The still

`docs/qa/311b/cover-still.png` — **a real still of the cover**, captured from
outside the engine with `godot/tools/qa/windows/qa_295_capture.ps1`
(`-Exe ../.toolchain/Godot_v4.7.2-stable_win64.exe -Out build/qa/311b/still
-Ms 3400 -Interval 100 -GameArgs "--path godot --resolution 1920x1080"`), frame
`f-01452.png` at 1,452 ms. Nine frames, all within the cover's window; the frame
rows are in `docs/qa/311b/capture-frames.csv` and the engine's own log in
`docs/qa/311b/capture-run.log` (`COVER311 begin ms=743`, `first_frame_ms=776`,
`load_done ms=2681`).

It shows the picture with its title and **the line "The stars are waking up."**
on it. **The nine specks are too small to tell from the picture's own lamps in
this still**, so the still proves the cover is on screen and in the game's voice;
it does **not** prove the drift.

**Not cold.** This is a warm-hold still: caches warm, taken during the load
window. **No cold still exists**; cold with the cover was never photographed.

## 6. Checks (on the cover tree, before it was pulled out)

| check | result |
|---|---|
| `tests/art_style_smoke.gd` | **44 PASS, 0 FAIL, 0 ERROR**, exit 0 — the grade did not move |
| `tests/version_stamp_smoke.gd` | **9 PASS, 0 FAIL**, exit 0 |
| `tests/opening_smoke.gd` | **48 PASS, 0 FAIL**, exit 0 |
| `tests/warmup_targets_smoke.gd` | **0 failure(s)**, exit 0 |
| `tests/arrival_view_smoke.gd` | **18 PASS, 0 FAIL**, exit 0 (1 `ERROR` line: `2 resources still in use at exit`, a shutdown notice) |
| boot / start smoke, windowed `--qa-start294`, 8 runs | **0 `ERROR`** in every run; **44 `SCRIPT ERROR`** in every run, cover and old path alike — all `qa_draw_groups.gd:79`, the known probe line |

**The full 72-log suite was not run**: the owner's order is that the next piece
cuts a build and gates it, and this piece changes nothing that ships.

## 7. Why it was dropped, and what it would have needed

The owner's rule: a cover that is not under bar 1 with a real still **at this
point** comes out, and gets no second attempt. The best clean measurement is
**+325 ms** on the adjacent pair and **+356 ms** on the medians, against the
**+250 ms** allowed, and **11,980 ms** best-case against **11,956 ms**. The still
exists, so bar 2 is met; bar 1 is not, so the cover goes.

**What it would have needed, in one line:** a way to load and build the world
without stopping the cover and without the loader thread competing with the
renderer — the threaded load's own contention is the +325 ms — or the world build
to yield frames at its subsystem boundaries, which route B refused.

**Not proven, and must not be read as done:** motion during the build (it is
frozen, §4), a cold still, anything on a packed EXE (no export was made), and any
frame cost of the drift on a machine under load.

## 8. Files

- Measurements: `$TEMP/311b/` — `old1`, `old2`, `o3`, `o4`, `on`, `c3`, `c4`,
  `cover1`, `cover2` (each a `.log` plus its `--qa-out` folder), `checks/`.
- Still: `docs/qa/311b/cover-still.png`, `capture-frames.csv`, `capture-run.log`.
- **The tree is `4c23f48` plus this record: `git diff 4c23f48 -- godot/` is
  empty.** `world/boot_cover.tscn` and `world/boot_cover.gd` were removed and
  `project.godot`'s `run/main_scene` is `res://world/meadow.tscn` again.
