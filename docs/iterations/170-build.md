# 170 — the 11.42 build

A Windows build that carries every pass landed since 11.41, proven from inside
the shipped pack, and stamped only after an independent audit.

## What went in

| Piece | What it is | Commit |
|---|---|---|
| 165 | The two shelf pads solve their own throw: 11.2 m/s, 3.92 m of rise, and a no-input launch comes down on the 3.19 m top | `d1d72e6`, merged `c1fbc45` |
| 168 | `pad-shelf-north` moves off the trail walk line to (7.0, 20.2); the south pad stays at (7.0, 24.0) | `45e25ec` |
| 169 | The Falls dress reads each pad's bed off the live pad instead of a typed-in spot, and `_add_move_toys()` runs before the dress | `a2369e6` |
| 165/166/167 | Three look passes: Falls 0.130 structure / 106 colours, Peaks 0.141 / 88, Words 0.139 / 79 | `6c25aa0` … `40fc3f6` |
| 169 | The north walk probe gets its missing control wait | `bfd12c1` |

No movement number, pad launch, look colour or dress layout changed in this
piece. The only new source is a packaged QA route; the only edits are that route,
one flag branch in `meadow.gd`, two CHANGELOG bullets and one wrong total in an
older doc.

## The build path is the same one

`godot/tools/qa/windows/build.ps1 -Out build/windows-11.42-pads`, preset
"Windows Desktop", `export_filter="all_resources"`,
`binary_format/embed_pck=true`. `git diff 23de9ce..HEAD -- godot/export_presets.cfg
godot/project.godot` is empty (checked, 0 lines), so the preset and every
rendering setting are byte-identical to the ones that made 11.41. Credits and
the three licence texts are byte-identical too (`791969d6…`, `7a083b13…`,
`5c9e7eee…`, `580df76c…`). `windows-11.41-toys/` and the 11.41 zip were not
touched.

## The proof route

`godot/world/qa_170_build.gd`, flag `--qa-build-170`, one branch in
`meadow.gd`. It lives under `world/` because the export preset excludes
`tools/*` and `tests/*`. It enters play, travels to the Falls in the shipped
pack, and then:

1. reads both shelf pads' spots, their aim and the trail pad's missing aim;
2. checks the pads are in the tree before the dress node, which is the
   169 scene-order change, in the pack and not just in the editor;
3. stands the child on each shelf pad and touches nothing: one launch, rise,
   landing height, distance from the top's centre, grabs, descent rate;
4. rides the wind for 1.6 s and samples the rest of the hold against the cap;
5. counts every dress vertex inside 1.6 m of every pad bed;
6. saves four stills through the game's own viewport.

**The bed number is spent in a window only.** A headless run's dummy renderer
keeps no readable instance transforms, so every piece reads at the origin and a
bed distance taken there is a number about nothing. The first headless run of
this route printed a green "closest 21.378 m" for exactly that reason; the check
is now gated on `DisplayServer.get_name() != "headless"` and the log says
`beds unmeasured reason=headless`.

**The bed number is measured on vertices.** A first attempt used each instance's
bounding-box corners, which leaned five grass clumps into the trail pad's bed by
their boxes. Their blades are what a child meets: measured on the meshes' own
vertices, 0 stand inside 1.6 m, the closest 1.672 m out.

**Soft landing uses the game's own line.** The first draft passed at `> -8.0
m/s`; the explorer's hard-land branch is `fall_speed < -7.0`, so the check now
uses -7.0. The measured descent is 5.22 m/s.

## The audit, before the stamp

One independent pass read the tree, the EXE, the logs and the pictures and
found ten things. What it changed:

- The build was exported from a **dirty tree** (an untracked route file), so no
  commit produced the binary. The route and the flag branch were committed
  (`095d7d7`), then the tree was checked clean, then the EXE was rebuilt from it.
  A second route fix (`f80a4d3`) was committed and the EXE rebuilt again, so the
  stamped binary comes from a commit that exists.
- A CHANGELOG sentence said the dress "costs no new draws or steps". It is 7
  draws in the Falls and 8 in the Words; the sentence now says that and says
  nothing about the Peaks, whose draw count is not recorded anywhere.
- The ride still did not show the pad it was a ride from, and every still
  carried an unrelated lesson caption. The HUD is now hidden for the captures
  and the ride camera is a side view that holds her and the leaf bed in one
  frame.
- The Falls dress total in `docs/qa/165-falls-look.md` said 467. Its own parts
  always summed to 478, and the shipped dress counts **478** instances in 7 draws.
  Corrected.
- A background-copy error in `meadow.gd` (the new branch pasted twice) was caught
  by reading the file back before the build.

What it recorded and this pass did not change:

- **`north_walk` is not deterministic.** It was red once in the first suite run
  (3 failures, walk in from the north), and the auditor reproduced a red under
  CPU load twice, once with **a pad firing on the walk in** (`1 launches`,
  closest 1.01 m) because the dodge loop swept her round the shelf into the south
  pad's trigger. On a quiet machine it passes: 16/0 alone twice, 16/0 in the
  suite. So "the pull-up still runs" is true of the intended line, not of every
  run, and the probe's final leg is fragile under load. The probe was not
  changed in this piece; a build should not tune a test to pass.
- `qa_169_pad_bed` is window-only and still has no entry in `run_suite.sh`. It was
  run on this tree for the build (6 checks, 0 failures, 0 vertices near a bed) and
  is quoted in the build note.
- `VERSION` still reads `godot-alpha.11.22`, as 11.41's `BUILD.txt` did. The build
  is called 11.42 by its folder and zip; the string is recorded in `STAMP.md` so
  nobody has to guess which build a `godot-alpha.11.22` binary is.
- No frame timing was taken on this build.
