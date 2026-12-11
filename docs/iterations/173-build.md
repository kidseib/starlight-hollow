# 173 — the 11.43 build

A Windows build with every pass that landed after 11.42, proven from inside the
shipped pack, stamped after an independent audit. No movement number, pad
launch, look colour or dress layout was changed in this piece.

## What is in it, and what it cost

11.42 was cut from `1a809c0`. Since then two commits landed:

| Commit | Piece | What it did |
|---|---|---|
| `f94359a` | 171 | a worn flag apron either side of the Falls' way in: 54 slabs, one batch, one draw. Falls structure 0.130 → 0.135 with 112 colours held, dress 7 → 8 draws and 478 → 532 pieces |
| `adb8830` | 172 | test hygiene: `VERSION` and `project.godot` both `godot-alpha.11.42`; `qa_169_pad_bed` in `run_suite.sh` as a window entry; `north_walk` walking a fixed route in physics frames |

This piece adds no gameplay. It bumps the version, cuts the build, proves it, and
stamps it.

## The version

`godot/VERSION` and `godot/project.godot` (`application/config/version`) both read
`godot-alpha.11.43`. Those are the only two live copies of the `godot-alpha.N`
string: the release workflow reads `VERSION` for the tag, the engine and every
packaged build report `project.godot`'s copy, `package.json` carries the archived
web track's own scheme (`0.1.5-beta.48`), `export_presets.cfg` has no version key,
and the old worktree `.worktrees/165-pad/` holds a stale `godot-alpha.11.22` that
this build never reads.

## The order this piece followed

1. Commit the source, so the EXE comes from a commit and never from a dirty tree
   (`38d9bb6` version and CHANGELOG, `918625e` the stills probe). The first export
   in this piece was started while the tree was clean and the probe was written
   during it, so the build was **remade** from `918625e` rather than defended.
2. Export to a new folder, `godot/build/windows-11.43-falls/`.
3. Boot the exported EXE headless and windowed, and read the pack's own print.
4. Take the four stills from this tree.
5. Run the suite twice, on the engine and game code of the build commit; the only
   test-side change after run 1 was the stills probe, which no suite entry loads.
6. Audit, fix, then stamp.
7. Zip, hash, commit, push.

## The stills, and two framings that did not work

The Falls pair is the 171 probe's own stands, so the arrival frame and the play
frame are the same two views 171 measured its score on.

The north pad took three tries and the first two are worth recording:

- **Chase camera at (9.9, 17.9)** (the 11.42 route's framing): the pad sits under
  her boots at the bottom of the frame, and the frame reads as "a child on a
  path", not as "a leaf pad".
- **Chase camera 1.9 m from the pad**: the camera was pushed up and out by the
  nearby rock, so the shot showed the zone from above with a pale wall at the left
  edge and no pad in the middle.
- **A fixed camera 3.8 m away at 1.45 m over the ground, fov 62, looking at the
  leaf bed**: the pad fills the middle with its leaf bed and gold glow, the mill
  wheel and kerb behind. That is the still that ships.

The probe keeps the fixed camera for that one shot and says so in its header.

## The suite, and the red run

| Run | Result |
|---|---|
| `build/qa/173-suite1` | **64 entries, 64 ok, 0 fail, 2,945 PASS lines, 0 FAIL, SUITE PASSED** |
| `build/qa/173-suite2` | **64 entries, 63 ok, 1 fail** — `north_walk`, 6 failed checks, 2,939 PASS lines, **SUITE FAILED: 1 script(s)** |

The runner's own pass/fail lines are quoted, not a shell exit status: both suite
commands were piped through `tail`, so the recorded exit code was `tail`'s, not
the suite's. The boot exit codes in `docs/qa/173-build.md` were read directly and
are real.

`north_walk` alone, immediately after, twice on the quiet machine: **16 checks,
0 failures, 6 s each**, both printing
`NORTH_WALK line_end_z=22.43 trail_gap=2.80 round=true seat=true launches=0 min_gap=2.77 pos=(4.0, 0.0, 26.0)`.

The failing run printed
`launches=1 min_gap=1.01 pos=(4.0, 2.0, 25.0)` and then failed on the grab stand,
the jump and the top: the south shelf pad fired on the walk in, because in that
run her route came within **1.01 m** of the pad centre, inside the pad's
**1.02 m** trigger. The pad did exactly what it is built to do, so the red is in
the probe's corridor, not the game. **Why the corridor moves is not diagnosed**:
on the same machine, alone, the probe's closest approach is 2.77 m, and only
inside that suite run did it fall to 1.01 m.

It is recorded here and in `STAMP.md`, not tuned away, and it is left as the
owner's call: the fix is a test-route change (walk the corridor wider than
1.02 m), and 172's brief reserved test changes to the owner.

## What is not proven

- **Nobody has played it.** No hands, no child, no pad, no touch screen.
- **One window boot**, on this machine and its AMD adapter. Not the ROG Ally.
- **The suite is editor-side**, because the preset excludes `tests/*` and
  `tools/*`. The EXE proof covers the pack's pads, both landings, the wind, the
  Falls and Words dress counts, the bed clearance and the version string — not
  the whole game.
- **The suite is green once, not twice.** See the red run above.
- **The look score is 171's**, measured windowed on the 171 tree; this build did
  not re-run `qa_look_play`. **No frame timing** was taken on this EXE.
