# 201 — build 11.50

Build 11.50 is the first Windows build a person can test for the two changes after
11.49: the grown-ups puzzle help as four rows a pad or a thumb can use (piece 197),
and the "Change keyboard keys" screen that B cancels out of and closes (piece 199).
Piece 200 changed probe files only, so no game code from it is in this build.

Nothing about how the game plays was changed here. This piece packs.

## What was done

- Version `godot-alpha.11.50` in `godot/VERSION` and `godot/project.godot`
  (`application/config/version`). A search of the tree for `11.49` finds only
  `CHANGELOG.md` and the notes of earlier pieces; the exported EXE holds one
  `alpha.11.50` string and zero `alpha.11.49`.
- `CHANGELOG.md` gained two player-facing lines and one "first build" line.
- New probe `godot/tools/qa/qa_201_stills.gd` (no suite entry) photographs the two
  new screens and checks the four rows, the focus outline, the waiting key row and
  the B line. It is a probe, not game code: the export preset excludes `tools/*`.
- Export `godot/tools/qa/windows/build.ps1 -Out build/windows-11.50-turn`, into
  `godot/build/windows-11.50-turn/`. `windows-11.49-turn/`, `windows-11.48-turn/`
  and `windows-11.47-turn/`, and the 11.49, 11.48 and 11.47 ally zips, were not
  touched.

## Numbers

See `docs/qa/201-build.md` and `BUILD.txt` inside the stamped folder. In short:
EXE **208,418,504 B**, sha256 `72189705…cce2ec8`; `SHA256SUMS` 1,540 B covering
**17 files**, `sha256sum -c` **17 of 17 OK**; zip **142,414,686 B**, sha256
`e6d51c7e…521835c3`, **18 entries**, **17 of 17 OK** in the unzipped copy;
headless boot **`ok=true` / 37 checks / 0 failures**; window at 1920x1050
**`ok=true` / 38 checks / 0 failures**, nine stills (neither run log writes an exit
code, so none is quoted); suite `build/qa/201-suite2` **SUITE PASSED / 68 entries /
3,093 pass-lines / 0 fail-lines / tree=clean / exit 0**.

## Two faults found and left

1. **`ledge_grip` is not deterministic on this machine.** The first full suite run
   (`build/qa/201-suite`, commit `4d91df0`) was red on it: 15 checks, 3 failures.
   Its log (`build/qa/201-suite/ledge_grip.log`) says the walk in ended **2 m up at
   `(4.0, 2.0, 25.0)`**, and the walk-in time in that log is **10.5 s**
   (`ms=10476`), so the timed jump started 2 m high, peaked at **4.96 m** against a
   **3.19 m** top, and the ledge stone paid without the pull-up. Run alone again on
   the committed tree: **two red** runs with the same walk end and the same peak,
   and **one green** run with a 2.10 m peak and no failures. Those runs kept
   no log, so this note quotes no time and no failure count for them; the green
   numbers match the saved green suite logs
   (`build/qa/200-suite/ledge_grip.log` `ms=8836`, `build/qa/201-suite2/ledge_grip.log`
   `ms=8837`, both `peak=2.10`, `paid=false`). Not diagnosed and not fixed here: this
   piece changes no movement, and a fix would be a change to the probe or to the game.
   The second full run, on the committed tree, was green.
2. **The first full run also said `tree=dirty`.** The dirt was this piece's own new
   `.uid` sidecar, which Godot wrote at the start of that run. It is committed now,
   and the green run reads `tree=clean`.

## Not proven

Nobody has played this build. No frame timing was measured on the EXE. The two new
screens were not photographed from the EXE: their stills come from a windowed run of
the same source tree at 1920x1050. `ledge_grip` was red more than once today and green
once more, so a green suite does not mean that entry is stable.
