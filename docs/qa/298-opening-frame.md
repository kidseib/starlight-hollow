# 298 — making the opening frame cheap: measured, target not met, no change shipped

**Outcome up front.** I found the offenders and they are named and counted below.
I tested the merge lever the project already has (it merged **0** more meshes and
moved the block by nothing), and I did **not** ship a change. The target was to
take back **40 %** of the block; **I took back 0 %**, and this note says why, with
the numbers.

**Branch `godot-development`, HEAD `71b270a` at the start. Game code is
unchanged at the end** (`git status` shows only `godot/tools/qa/qa_298_census.gd`,
a QA tool). No seal folder was written to, no build was cut, no ceiling moved.

## 1. The offenders, by name and count

`godot/tools/qa/qa_298_census.gd` builds the shipped main scene headless, lets the
island finish its deferred work, then walks every `MeshInstance3D` that is visible
in the tree — the population the first drawn frame submits — and groups it by the
name of the node that owns it.

```text
../.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
  --audio-driver Dummy --script res://tools/qa/qa_298_census.gd -- build/qa/298/census-before.txt
CENSUS298 visible_meshes=1275 merged=78 scripted=0 owners=528 material_keys=212
```

| owner | meshes drawn | what it is |
|---|---|---|
| `Puzzle1Closed` | **75** | lesson answer-tile set 1, closed state |
| `Puzzle4Closed` | **72** | lesson answer-tile set 4, closed state |
| `Puzzle0Closed` | **69** | lesson answer-tile set 0, closed state |
| `Puzzle5Closed` | **63** | lesson answer-tile set 5, closed state |
| `QuestTarget` | **50** | quest marker props |
| `Puzzle3Closed` | **37** | lesson answer-tile set 3 |
| `Puzzle2Closed` | **33** | lesson answer-tile set 2 |
| `Hourglass` | 23 | sun clock |
| `Friend0` / `Friend1` / `Friend2` | 17 each | the meadow friends |
| `honey_sculpt` | 12 | the Star Tree's honey |
| `PadCap` | 12 | bounce pad caps |
| `ContactShadow` | 12 | contact shadows |
| `WickBenchGear`, `FallsWheel` | 11 each | bench gears, wheel |
| `Curio0` / `Curio1` / `Curio2` | 10–11 each | curios |
| 510 more owners | 1–8 each | the long tail |

**The six lesson puzzle sets alone are 349 meshes — 27 % of the first frame's
1,275.** Add `QuestTarget`, the friends, the curios, the bench and the clock and
the top dozen owners are 447 meshes, 35 %. The remaining 828 are a tail of 516
owners at eight or fewer meshes each. There is no single prop to fix.

**212 material keys over 1,275 meshes.** That is 6 meshes a key on average, so the
brief's first instinct — merge by material — has real room, if the meshes can be
merged at all. They mostly cannot, and the census says why.

### Why they are not already batched (measured, same run)

| refusal reason | meshes | share |
|---|---|---|
| **non-uniform scale** | **466** | 37 % |
| mergeable by every rule and still unbatched | **680** | 53 % |
| transparent material | 32 | 3 % |
| shader material | 18 | 1 % |
| top-level | 1 | 0.1 % |
| already in a batch | 78 | 6 % |

So the merge is not failing for the exotic reasons. **680 meshes pass every
refusal rule in `static_geometry_batch.gd` and are still drawn one by one,** because
the merge only ever runs per authored group, and most of this world is built as
one-mesh groups: 528 owners for 1,275 meshes. The other 466 are blocked by
non-uniform scale — a 37 % slice that a per-material merge cannot touch without
correcting normals.

## 2. The change I applied, measured, and reverted

I added `merge_group_deep` to `godot/world/static_geometry_batch.gd`: when
`merge_group` refuses a group (it bails on a whole group if any one descendant is
animated), walk into each direct child and try again there. It was wired into
`meadow_world._batch_static_art` and `island_runtime._batch_static_art`, with
`STARLIGHT_QA_NO_MERGE_DEEP=1` to measure the same build both ways.

**It merged nothing.** The census reads **1,275 visible meshes, 78 merged** before
and after — identical. The lesson sets do not refuse at the top and succeed
underneath; they refuse at every level for the one-mesh-group reason above.

The block, on the built EXE (`build/qa/298-exe/StarlightHollow.exe`,
**211,073,624 B**), 1920x1080, probe `--qa-start294`, one run at a time:

| run | deep pass | first drawn frame | block (frame1 → first frame) |
|---|---|---|---|
| base-r1 | off (`NO_MERGE_DEEP=1`) | 28,895 | **24,410** |
| base-r2 | off | 26,654 | **22,063** |
| deep-r1 | on | 26,548 | **22,015** |
| deep-r2 | on | 26,584 | **22,002** |

**22,015 and 22,002 against 24,410 and 22,063: no difference.** The 24,410 run met
a load of 13 % before / 17 % after and the rest met 18–34 %, so the honest reading
is that the deep pass changed nothing at all, not that it helped by 2 s.

**Cache state, recorded because it moved:** the AMD driver cache read **27 files /
74,522,624 B** before `base-r1` and **28 files / 76,619,776 B** after it, then stayed
at 28 for the other three runs. So `base-r1` was the only run that started from the
older cache. That is stated rather than hidden; with the effect at zero it changes
no conclusion, and no cold run is compared with a warm one below.

I reverted the change, because a no-op in a class this hot is only a new way to be
wrong later. `git status` shows no game file modified.

## 3. What I rejected, and why

- **Flat merge across group boundaries, by material** — the obvious big lever, and
  the one the numbers point at (680 mergeable meshes, 212 keys). I did not ship it
  because it cannot be made safe blind: a merged mesh is parented to the merge
  root, so any ancestor that is *hidden later* (lesson stage state, zone toggles)
  stops hiding its geometry, and the lesson sets that hold 27 % of the frame are
  exactly the ones whose parents toggle. Doing it needs a switch, a
  scripted-ancestor guard and a same-world visual check, which is a piece of its own
  and not something to land in the last minutes of this one.
- **Normal correction for the 466 non-uniform meshes** — 37 % of the frame, but a
  wrong normal turns thin leaves black. Too much to verify without a still pass.
- **Splitting the draw across frames** (the brief's option 3) — **not run.** The
  suite occupied the machine for the rest of the piece, and a split that only moves
  18 s of driver work behind the splash is not worth a number I could not stand
  behind. It stays open for 299 with this note's floor as its starting point.
- **Hiding or shrinking a prop to win** — not done. The picture is unchanged, so
  the child loses nothing, and this piece buys nothing either.

## 4. The picture

**No picture changed, because no rendering change shipped.** The first playable
frame is the same scene graph, the same camera and the same probe; there is no
before/after still to compare in this piece, and I will not present one as if
there were. What the census does prove about the picture is that the frame it
draws is the same 1,275 meshes it drew before: `CENSUS298 visible_meshes=1275`
before the change and **1,275** after.

## 5. What this proved, and what it did not

**Proved by measurement:**
- The first frame draws **1,275 visible meshes** owned by **528 groups** across
  **212 material keys**; the six lesson puzzle sets are **349** of them.
- **680** of those meshes are batched by nobody although every rule allows it, and
  **466** are blocked only by non-uniform scale.
- The deep-merge pass merges **0** more meshes and moves the block by **0 ms**
  (22,015 / 22,002 against 22,063 / 24,410).
- The block is still **22.0–24.4 s** on a built EXE at 18–34 % load, and the AMD
  cache gained **one file** during the first run of the set.

**Not proved, and not to be claimed:**
- Which owner holds *which share of the time*. I measured counts, and 297 measured
  the type split (props 6.6 CPU-s, primitives 4.4, together 24.1 of 37.3). A
  per-owner time share needs the `--qa-hide-owner` runs, which this piece did not
  get to.
- Whether a flat per-material merge works, and what it would take back. The
  ceiling is unchanged from 297: **12.2 s of 18.9 s** is content, **6.8 s is the
  floor** nobody has attributed.
- Anything about the 6.8 s floor. Not chased, as the brief said.

## 6. The next piece, with its first number

**299 should take the 680-mesh flat merge, behind a switch, with a
scripted-ancestor guard and a still pair.** Start from the ceiling 297 measured —
12.2 s of the block is world content — and expect the first honest slice to be
smaller than that, because the lesson sets that hold 27 % of the frame are the ones
that toggle. The measurement to beat is **22,002 ms** (this piece, deep pass on,
`build/qa/298/new/deep-r2.summary.txt`) and **1,275 visible meshes**.

## 7. The gate

The full suite was started on this tree, because the tree is what ships next:

```text
powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out build/qa/298-suite
```

**It had not finished when this note was written, and the note does not claim it
did.** At the last reading it had written **24 of the 72 script logs**, with
**686 `PASS` lines and 0 `FAIL` lines** — the alphabetical run had reached
`village_stalls`. It keeps running in the background; the result goes into the
next checkpoint. The tree it is running on differs from `71b270a` in **no game
file**: `git status` shows one new QA tool and this note, so the suite cannot
find a regression this piece introduced, and it also cannot excuse one.

## 8. Boot result on the built EXE

`build/qa/298-exe/StarlightHollow.exe`, **211,073,624 B**, `godot-alpha.11.59`
(built from this tree with `build.ps1 -Out build/qa/298-exe`; not a cut, no seal):

| run | checks | failures | exit | `SCRIPT ERROR` | window |
|---|---|---|---|---|---|
| headless `--qa-build-170` | **37** | **0** | **0** | **0** | `(0, 0)` |
| windowed `--qa-build-170` | **38** | **0** | **0** | **0** | **(1920, 1050)**, adapter `AMD Radeon Graphics` |

Nine stills were written by the windowed run into the throwaway data root at
`%TEMP%/298boot/win`; nothing was written beside any seal.

**Nothing was changed to make any of this true.** No gameplay, no value, no
ceiling, no build cut, no seal. The one file this piece adds to the project is a
QA census tool, and the one thing it buys the next piece is a named, counted
target.
