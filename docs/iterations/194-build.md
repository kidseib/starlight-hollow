# 194 — build 11.49

Build 11.49 is the first Windows build a person can test for the work after 11.48:
the market move, the far-bank paper lantern with its save flag, the market bell,
the shared lantern builder and the 12 m market fix. None of that was in 11.48.

## What was done

- Version `godot-alpha.11.49` in `godot/VERSION` and `godot/project.godot`
  (`application/config/version`); `CHANGELOG.md` gained four player-facing lines.
- `godot/world/qa_170_build.gd` gained three still blocks, so the shipped pack
  photographs the market from the path, the market at 5 m, and the far-bank
  lantern lit. It is a QA harness, not world art; no gameplay, lighting, layout
  or save file changed in this piece.
- Export `godot/tools/qa/windows/build.ps1 -Out build/windows-11.49-turn`, into
  `godot/build/windows-11.49-turn/`. `windows-11.48-turn/` and
  `windows-11.47-turn/` were not touched.

## Two exports were thrown away

The first export shipped a harness line that did not compile
(`var lantern := hub.find_child(...)` cannot infer a type), so the pack booted
into a script error and printed `rp_child is null`. The second export compiled but
the harness looked for the lantern on the island node instead of the game root,
so its own check failed (`FAIL the shipped pack carries the far-bank lantern`,
ok=false, 37 checks, 1 failure). Both were deleted and rebuilt; only the third
export is recorded anywhere. The fourth build re-cut the same tree with a dusk
still in place of the daylight Words still, so the pack matches the brief's nine
stills.

## Numbers

See `docs/qa/194-build.md` and `BUILD.txt` inside the stamped folder. In short:
EXE **208,417,768 B**, sha256 `6f449baa…`, zip **142,412,722 B**, sha256
`409aa77f…`, headless **exit 0 / 37 checks / 0 failures**, window at 1920x1050
**exit 0 / 38 checks / 0 failures**, nine stills, suite **SUITE PASSED / 66
entries / exit 0**.

## One fault found and left

`docs/iterations/193-market-finish.md` records the market pool light at
`(7.4, 5.2)`. The code has `MARKET_LAMP := Vector3(6.9, 0.0, 4.4)`, and the shipped
build prints `PLACES191 market_lamp=(6.9, 0.0, 4.4)`. The 193 note is wrong by one
move that was reverted during that piece; the light position itself is fine and
was not changed here. Reported, not fixed, as this piece's rules require.

## Not proven

Nobody has played this build. No frame timing was measured on the EXE. The bell
was not listened to. The market sightline was judged on stills, not at a desk with
a child. The still of the square at 12 m uses the harness's own rotation-only
camera, so it is close to, but not identical with, the 193 probe's framing.
