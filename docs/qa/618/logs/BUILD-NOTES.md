# Build notes - Starlight Hollow godot-alpha.11.106 (piece 618)

Stamped folder notes. Full record: `docs/qa/618-build-11.106.md` in the main repo.

## Source
- Source commit: `f9f6daf4d54c51c90badbdaf7a6be165f072181e` (branch `godot-development`, tree clean, level with origin; 617 look nits on top of the 616 puzzle-row work, pieces 614 and 615 records). Carries 603, 605 and 606 from 11.104 and the 611 WindPerch rebuild from 11.105 unchanged.
- Fresh local clone: `C:\Users\error\freebuff\build\starlight-build-11.106`, `core.autocrlf=false`, `core.eol=lf`, at `f9f6daf`; clean tree before and after the gate. Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.
- Local stamp commit (not pushed): `e5fc58a221329694e60b5e772c188302418bebce` = `f9f6daf` + `godot/VERSION` = `godot-alpha.11.106` and `godot/project.godot` `config/version="godot-alpha.11.106"`. Two files, two lines. Version stamp smoke: 9 PASS, 0 failures.

## Gates
- Full suite in the clone on the stamped tree (`logs/suite-summary.txt`): 124 entries, 5,074 pass lines, 0 fail lines, `tree=clean`, exit 0, SUITE PASSED (run 2026-12-26 16:20:43 UTC). Includes `windperch611` (40 checks, 0 failures), `exit_audio` (3 checks, 0 failures; 12 runs, 0 leaks) and `audit606_look` (9 checks, 0 failures).
- `git status --porcelain` in the clone before and after the gate: empty (0 bytes).
- Five known reds, run windowed 1280x720 on the same clean clone after the gate: `qa_first_fifteen` 21/7, `qa_opening_loop` 7/2, `qa_331_perf` 7/1, `qa_331_stills` 24/1, `qa_356_cove_check` 90/1. Clone status after: empty.

## Export
- `GATE OK commit=e5fc58a221329694e60b5e772c188302418bebce entries=124 pass-lines=5074 fail-lines=0 exit=0 tree=clean`
- `PACK OK entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0`
- EXE: 208,696,048 bytes, SHA-256 `59d3f769dec97f09f071f047df517d97bdfbdced972d4efee2fc71359715c9db`
- `BUILD.txt`: `godot-alpha.11.106 / StarlightHollow.exe / 208696048 bytes / 2026-12-26 16:27 UTC`

## Boots
- Headless: exit 0, 37 checks / 0 failures, stderr 0 B.
- Windowed D3D12 1920x1050: exit 0, 38 checks / 0 failures, 9 stills, stderr 0 B.
- GL fallback: see `logs/gl-fallback.log` and the 618 record (503-style hard stop at frame 2 on the early tries).

## What went in since 11.105
- Six-zone puzzle stage art (`src/world/puzzleArt.js`, five rebuilt GLBs: cove, grove, hollow, peaks, words; `falls-puzzles.glb` byte-identical): crossing faces removed (Grove/Hollow capstone seated, Humming Lift and Sound Arch tiles/caps/lintel/bridge, Cove Great Shell lintel/coral arms/ridges/pebble stems, Words Word Tree/Rhythm Glade/Story Tree/Library crowns), and the Hollow Word Tree crown is now bright-green leaf rosettes instead of bare rock-like lumps.
- `godot/world/adventure/stage_dressing.gd`: round-plate test now reads the mesh's own ground-plane vertex spread, so diagonal planks are no longer replaced by round slabs.
- `godot/tests/island_hours_smoke.gd`: Cove authored-mesh count pins re-baselined for the 12 removed coral arms (616 block five).
- No save, rule, prompt, perf bar or tolerance moved; `pack_allowlist.txt` unchanged (2,250 rows); suite still 124 entries.

## Not proven
- No hand play on this build; all proof is the gate, boots, sealed probes and frame runs with injected input.
- Stills (9 boot stills and the 617 look stills) were viewed by the agent only (downscaled); no person has seen them.
- `qa_541_cam_occluders` pre-existing debt (cove camera 0.048 m against the 0.05 m limit, known at 616's start HEAD `8b7ff1b`).
- No real window close with a real audio device on this build.
- No real gamepad, touch screen or ROG Ally hardware; the son's Ally play test is still needed.
- Frame rate above 60 Hz vsync is not a stable measurement (ambient host cap).
- Android back is unhandled (`NOTIFICATION_WM_GO_BACK_REQUEST`).
