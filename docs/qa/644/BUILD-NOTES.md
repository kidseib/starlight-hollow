# Build notes - Starlight Hollow godot-alpha.11.113 (piece 644, export of the 644 gate)

Stamped folder notes. Full record: `docs/qa/644-build-11.113.md` in the main repo.

## Source
- Source commit (fix): `1328e3e99d5f3e59add9451ea18e6bdb3239e203` (644: warm the ending star under the dark cover and print the END643 marks off the action frames), branch `godot-development`, tree clean, pushed to origin.
- The gate (`644-gate`) ran at `1328e3e99d5f3e59add9451ea18e6bdb3239e203`, tree clean, in a fresh clone `build/starlight-build-11.113` with `core.autocrlf=false` (a fresh clone inherits `autocrlf=true` from the global config, checks the LF `.import` blobs out as CRLF, and the editor `--import` then rewrites 1027 `.import` files, which reads as a dirty tree; the 11.112 clone ran with `autocrlf=false`).
- Local stamp commit (not pushed): `08bee721679380ac6acad40690d0b7eb89ce8e17` = `1328e3e` + `godot/VERSION` = `godot-alpha.11.113` and `godot/project.godot` `config/version="godot-alpha.11.113"`. Two files only (`docs/qa/644/logs/stamp.diff`).
- Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.

## What changed since 11.112
- 644 star-frame fix (`godot/world/meadow.gd`): `story_star_warm` set when the ending night is built under the dark cover; `_light_story_tree()` skips `_update_tree()` and `apply_hour()` when warm (keeps `stop_eater()` + `effect("restore")`); `_story_ending_mark()` prints the `END643 mark=...` line 0.1 s after the mark; tree mark moved to arrival / veil down (before the 1.5 s wait). Ending lines, timing and save code unchanged.
- `godot/tools/qa/qa_644_ending_stills.gd` added (ending stills probe for the exported EXE); not a suite entry.
- Star frame in `qa_643_audit.gd` (3 windowed runs, 1280x720 D3D12): 24.70 / 25.59 / 25.59 ms before -> 17.38 / 17.43 / 17.38 ms after; star window max 18.51 / 19.27 / 18.55 ms; no frame over 22.2 ms outside the accepted travel-home rebuild (810-820 ms), trigger (28.72-33.85 ms) and card-open (22.11-23.61 ms) frames.

## Gate (run at `1328e3e`, 2026-12-28 09:52:45 - 10:38:57 UTC)
- `suite-summary.txt`: commit=1328e3e99d5f3e59add9451ea18e6bdb3239e203, tree=clean, entries=125, pass-lines=5158, fail-lines=0, exit=0, verdict=SUITE PASSED.
- Clone `git status --porcelain` before and after the gate: empty.
- Gate folder `build/qa/644-gate`: 125 entry logs named exactly as `run_suite.sh` lists (checked by the tightened `Assert-Gate`), no `-Fast`.

## Export
- `GATE OK gate=1328e3e99d5f3e59add9451ea18e6bdb3239e203 stamp=08bee721679380ac6acad40690d0b7eb89ce8e17 entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2256 allowlisted=2256 unexpected=0 missing=0 forbidden=0`
- EXE: 208,624,848 bytes, SHA-256 `a55faef70820f4eb8aad2c3255835b73a4550a9609e14652fc984596fad04e30`
- `BUILD.txt`: `godot-alpha.11.113 / StarlightHollow.exe / 208624848 bytes / 2026-12-28 10:39 UTC`
- Version stamp on the built EXE: the embedded project carries `godot-alpha.11.113`; the headless and windowed boots read `version=godot-alpha.11.113`.

## Boots (fresh copy and fresh data root for every run, Dummy audio)
- Headless: exit 0, 27 s, 37 checks / 0 failures, 0 ERROR / 0 SCRIPT ERROR, stderr 0 B.
- Windowed D3D12 1200x690: exit 0, 47 s, 38 checks / 0 failures, 9 land stills at 1200x690, 0 ERROR / 0 SCRIPT ERROR, stderr 0 B.
- GL fallback title boot (`opengl3`, `gl_compatibility`, `--qa-start294 --qa-tag=gl`, 1200x690): exit 0, 73 s, `START294 summary tag=gl first_frame_ms=59076 enter_ms=59642 control_ms=66779 veil_ms=3342 frames=591 mean_dt_ms=101.99 worst_dt_ms=48190.74`, 0 ERROR in the log, title stills `start-picture.png` and `control.png` saved. stderr 249 B: exit-time `WARNING: 4 ObjectDB instances were leaked at exit` and `ERROR: 2 resources still in use at exit` (same class as the 11.112 GL boot).

## Ending stills from inside the sealed EXE (`docs/qa/644-build/stills/`, probe `qa_644_ending_stills.gd`, `mode=main-pack`, 1200x690, pack sha256 `a55faef7...`)
- `qa_644_ending_stills`: exit 0, 60 s, 5 checks / 0 failures. `START_WINDOW skipped=qa window=1200x690 vsync=1`.
- `644-ending-star.png`: the Meadow on the ending night with the Star Tree lit (ring and sparks), the child at the tree, before the closing lines.
- `644-ending-moss.png`: Moss's line "I came. You kept a light on for me." on the caption.
- `644-ending-title.png`: the restored title card ("Starlight Hollow / Play") over the meadow.
- `644-ending-card.png`: the closing card panel is open but shows only an empty dark column. Measured rects: panel `(346, -904.5)` size `(460, 2471)`, VBox `(368, -891.5)` size `(416, 2445)`, three labels and the button at y -891.5 .. -723.5, all above the top edge. Same at 1280x720 in the editor build (panel `(346, -911.5)` size `(460, 2471)`). The card's words are in the nodes (`qa_643_ending` reads them and passes) but they are off-screen. **Open defect, new finding (643 card code, not changed in 644; see the record).**

## Sealed-EXE windowed probes (1200x690, `mode=main-pack`, pack sha256 `a55faef7...`, `docs/qa/644/logs/probes/probe-runs.txt`)
- 20 windowed probes ran; every one logged `START_WINDOW skipped=qa window=1200x690 vsync=1`.
- Green (16): `qa_bridge_cross` 8/0, `qa_611_windperch` 42/0, `qa_372_market_check` 94/0, `qa_623d_pickups` 1/0, `qa_feel` 13/0, `qa_579_aim_quest_objects` 21/0, `qa_579_vines_pointer` 12/0, `qa_599_closing_card` 23/0, `qa_599_desktop_menus` 23/0, `qa_574_a5_seed_aim_redirect` 11/0, `qa_541_cam_occluders` 11/0, `qa_534_whisk_clicks` 59/0, `qa_first_fifteen` 20/0, `qa_637_pad_touch_hold` 30/0, `qa_637_words_rim` 13/0, `qa_643_ending` 69/0 (the ending on the sealed EXE).
- Reds (4): `qa_356_cove_check` 90/1 (same single failure as 11.112), `qa_331_stills` 24/1 (same as 11.112), `qa_331_perf` 7/1 (same as 11.112), `qa_opening_loop` 37/5 (`PAYOFF_FRAME max=38.15 over_budget=19`; destination projections read `visible=false` at 1200x690, screen (333,663)/(333,665) of 690 - they read visible=true at 1280x720 in 11.112; and two caption checks that passed at 11.112 did not print PASS here). At 11.112 sealed qa_opening_loop was 37/1.

## Not proven / open
- No human play, no real pad or finger on a device, no ROG Ally / handheld run, no handheld frame rate.
- The closing card text is off-screen (panel 460x2471, labels at y -891..-723) at 1200x690 and at 1280x720: the card shows an empty dark column for its ~6 s and the title returns. Needs a `hud.gd` card re-fit fix (e.g. re-run `reset_size()` + centre after the wrapped labels settle) and a new gate + export.
- Frame times come from `qa_643_audit.gd` on the editor-build tree (1280x720 D3D12), not from the exported EXE.
- Accepted by ruling and not fixed: travel-home Meadow rebuild (810-820 ms, 7 frames over 22.2 ms), trigger frame (28.7-33.9 ms), card-open frame (22.1-23.6 ms).
- GL fallback boot leaves an exit-time stderr warning and ERROR (4 ObjectDB instances leaked, 2 resources still in use at exit); the log itself has 0 ERROR.
- The 20 windowed probes ran at 1200x690 as fixed in piece 643; `qa_opening_loop`'s destination-visibility checks are pinned to 1280x720 and read visible=false at 1200x690.
