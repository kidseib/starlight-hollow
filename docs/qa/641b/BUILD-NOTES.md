# Build notes - Starlight Hollow godot-alpha.11.112 (piece 641b, export of the 641d gate green)

Stamped folder notes. Full record: `docs/qa/build-11.112.md` in the main repo.

## Source
- Source commit: `24507d960204dc485e7066f7eaa64be605999769` (piece 641b corrections on top of the 641 Star Tree placement; branch `godot-development`, tree clean, level with origin).
- The gate (`641d`) ran at `24507d960204dc485e7066f7eaa64be605999769`, tree clean.
- Local stamp commit (not pushed): `daa6b929fa785f1126b350c81ce92fdbb512b4cf` = `24507d9` + `godot/VERSION` = `godot-alpha.11.112` and `godot/project.godot` `config/version="godot-alpha.11.112"`. Two files only (`docs/qa/641b/logs/export-d/stamp.diff`).
- Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.
- `build.ps1` `Assert-Gate` was changed in `24507d9`: it accepts the stamp commit when the gate commit is its parent and the only diff is `godot/VERSION` plus `godot/project.godot`; any other diff still refuses. It prints `GATE OK gate=<gate> stamp=<stamp>`.

## Gate (run at `24507d9`, 2026-12-28 03:53:28 - 04:40:03 UTC)
- `suite-summary.txt`: entries=124, pass-lines=5077, fail-lines=0, tree=clean, exit=0, verdict=SUITE PASSED, commit=24507d960204dc485e7066f7eaa64be605999769.
- Clone `git status --porcelain` before and after the gate: empty.

## What changed since 11.111
- 641 Star Tree moved off the hub axis to (-8, -5) (record `docs/qa/641b-placement.md`).
- 641b corrections (`24507d9`): old-tree probe stands re-pinned (`qa_553_d29`, `qa_opening_loop`, `qa_first_fifteen`), `qa_331_perf` holds the lantern with a real E key event, fun-pass pad2 moved to the west shoulder of its trail point (it was hidden behind the market spire from the PATH5 arrival camera), `qa_372` arrival hidden list re-measured as `[]`, `build.ps1` stamp rule.

## Export
- `GATE OK gate=24507d960204dc485e7066f7eaa64be605999769 stamp=daa6b929fa785f1126b350c81ce92fdbb512b4cf entries=124 pass-lines=5077 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0`
- EXE: 208,507,968 bytes, SHA-256 `ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f`
- `BUILD.txt`: `godot-alpha.11.112 / StarlightHollow.exe / 208507968 bytes / 2026-12-28 04:41 UTC`
- Version stamp on the built EXE: the embedded project carries `godot-alpha.11.112`; the headless and windowed boots read `version=godot-alpha.11.112`.

## Boots (fresh copy and fresh cache for every run, Dummy audio)
- Headless: exit 0, 27 s, 37 checks / 0 failures, 0 ERROR / 0 SCRIPT ERROR, stderr 0 B, `cache_before=absent` / `cache_after=present`.
- Windowed D3D12 1200x690: exit 0, 39 s, 38 checks / 0 failures, 9 land stills at 1200x690, 0 ERROR / 0 SCRIPT ERROR, stderr 0 B, `cache_before=absent` / `cache_after=present`.
- GL fallback title boot (`opengl3`, `gl_compatibility`, `--qa-start294 --qa-tag=gl`, 1200x690): exit 0, 64 s, `START294 summary tag=gl first_frame_ms=49631 ... frames=844 mean_dt_ms=60.74 worst_dt_ms=39222.94`, 0 ERROR in the log, title stills `start-picture.png` and `control.png` saved. stderr 249 B: `WARNING: 4 ObjectDB instances were leaked at exit` and `ERROR: 2 resources still in use at exit` (exit-time, not in the 04:03 GL boot of the first 11.112 export, which had stderr 0 B).

## Sealed-EXE probes (fresh copy, `mode=main-pack`, pack sha256 `ed7ee48d...`, `docs/qa/641b/probes-d/probe-runs.txt`)
- Green: `qa_490_hub_guard` 39/0, `qa_553_d29_star_seed` 19/0, `qa_bridge_cross` 8/0 x2, `qa_611_windperch` 42/0, `qa_372_market_check` 94/0, `qa_623d_pickups` 1/0, `qa_feel` 13/0, `qa_579_aim_quest_objects` 21/0, `qa_579_vines_pointer` 12/0, `qa_599_closing_card` 23/0, `qa_599_desktop_menus` 23/0, `qa_574_a5_seed_aim_redirect` 11/0, `qa_541_cam_occluders` 11/0, `qa_534_whisk_clicks` 59/0, `qa_327_reach` 128/0, `qa_first_fifteen` 20/0, `qa_637_pad_touch_hold` 30/0, `qa_637_words_rim` 13/0, `qa_third_person` 54/0, `island_hours_smoke` 0 failures (first attempt exit 1 is the runner path slip: the script lives in `godot/tests/`, the rerun reads 0 failures).
- Reds, all declared: `qa_356_cove_check` 90/1 (`CoveJetty adds no collision body`), `qa_331_stills` 24/1 (`the probe reached its own end`), `qa_331_perf` 7/1 (`the probe reached its own end`; the lantern now catches at frame 53, hold 1.00), `qa_opening_loop` 37/1 (`The lit payoff has no frame over budget (max 37.5 ms)`: `PAYOFF_FRAME max=37.52 over_budget=20 samples=474`; 637 quiet-host reference was max 22.99, over_budget 2 against the 22.2 ms bar). Its destination projections now read visible=true (359,645) and (358,647) at 1280x720.

## Not proven
- No human play, no real pad or finger on a device, no ROG Ally / handheld run, no handheld frame rate.
- The deeper ring/base-frame split for the payoff frame stays deferred; today's payoff frames read higher (max 37.52 ms, 20 frames over the 22.2 ms bar) than the 637 quiet-host reference (max 22.99 ms, 2 frames).
- The GL fallback boot left an exit-time stderr warning and ERROR (4 ObjectDB instances leaked, 2 resources still in use at exit); the log itself has 0 ERROR.
- `qa_opening_loop` Words-arrival worksheet caption check passed on the sealed EXE but failed once in the editor-build tree run (`Find the three missing pages...` shown as the Words arrival objective at +1 s); the caption depends on voice/caption timing.
