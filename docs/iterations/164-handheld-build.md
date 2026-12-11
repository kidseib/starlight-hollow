# 164 — a build a child can hold

The two new ways to move were built and measured, but nobody had run them
outside the editor. This piece turns them into one folder for the ROG Ally.

## What changed in the source

One file, and no gameplay: `godot/world/qa_move_toys.gd` with a single
`--qa-move-toys` branch in `meadow.gd`. The export preset excludes `tools/*` and
`tests/*`, so a packaged route has to live under `world/` — the same rule the
Meadow, Grove, Hollow and campaign routes already follow. The driver enters play,
waits for real control, travels to the Falls, prints the live input map, shows
the three pads and the column, measures one launch and one climb, and saves a
still of each. No movement value, look or child-facing behaviour moved.

## What the audit corrected

An independent pass read the build, the preset and the probes before anything was
stamped. It found the packaged proof red for three separate reasons, in this
order:

1. The wind still was taken 3.2 s into the ride, after she had topped out, so
   `in_wind` was false by design. Now the still is taken inside the column at
   1.6 s and the whole rest of the hold is sampled to prove the cap.
2. A windowed boot finishes the cold open behind its cover, so the pad never
   fired (`launches=0`) and the pad still was the cover itself. Now the driver
   waits for control (60 s guard) before it measures or shoots.
3. The pad still framed the open field. It now uses a fixed camera 3.8 m east and
   3.2 m south of the pad.

It also found that `qa.ps1 -Fast` no longer recognises the slow entries, because
the guard in `run_suite.sh` is now quoted and the parser looks for the unquoted
text. Full runs are unaffected. Recorded in `docs/qa/164-build.md`, not fixed
here.

## Verified on the exported EXE

- Headless boot exit 0 and a real window boot exit 0, 14 checks and 0 failures
  in each, all from `--qa-move-toys` inside the exported binary.
- Pad rise **4.84 m** (0.38 -> 5.22), one launch. Wind climb **2.66 m in 1.6 s**,
  peak **6.80 m** against the **6.99 m** cap, one catch, one release.
- The Falls is built from the shipped pack in **914 ms** (window) / **818 ms**
  (headless).
- Input map read from the running binary: jump Space + pad 0, view V + pad 10,
  zap E + mouse1 + pad 2, tool Q + mouse2 + pad 1, pause Escape + pad 6.
- Two stills, 1920x1050, `docs/qa/164-build/`.
- Suite on the same commit: **62 entries, 62 ok, 0 fail, 2,908 PASS lines,
  SUITE PASSED, exit 0**.

## Not verified

Nobody has played it. No hands, no child, no pad, no touch screen. One window run
on one AMD machine, not the Ally. The suite is editor-side because the pack
excludes the tests; the packaged run is the EXE evidence. No frame pacing was
taken on this build.

## Files

- Build: `godot/build/windows-11.41-toys/` (eight flat files), EXE 207,655,024 B,
  SHA-256 `2a4a94f4…f96b8`.
- Zip: `godot/build/StarlightHollow-ally-11.41.zip`, 131,650,989 B,
  SHA-256 `22107831…3387c`.
- Notes: `docs/qa/164-build.md`. Stills: `docs/qa/164-build/`.
- 11.40's folder and zip are untouched.
