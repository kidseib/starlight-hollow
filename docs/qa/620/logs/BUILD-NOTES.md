# Build notes - Starlight Hollow godot-alpha.11.107 (piece 620)

Stamped folder notes. Full record: `docs/qa/620-build-11.107.md` in the main repo.

## Source
- Source commit: `fe33e3e38e40be0e1d7679907073bb4e8c5203a7` (piece 619, branch `godot-development`, tree clean, level with origin; 619 sits on the 618 record commit `64d1b8f` and `726eaac`). Carries 611 WindPerch, 603, 605, 606, 613–619 unchanged.
- Fresh local clone: `C:\Users\error\freebuff\build\starlight-build-11.107`, `core.autocrlf=false`, `core.eol=lf`, at `fe33e3e`; clean tree before and after the gate. Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.
- Local stamp commit (not pushed): `d339a671ec720366379f70eee5d9283c6bc1ca40` = `fe33e3e` + `godot/VERSION` = `godot-alpha.11.107` and `godot/project.godot` `config/version="godot-alpha.11.107"`. Two files, two lines. Version stamp smoke: 9 PASS, 0 failures.

## Gates
- Full suite in the clone on the stamped tree (`logs/suite-summary.txt`): 124 entries, 5,074 pass lines, 0 fail lines, `tree=clean`, exit 0, SUITE PASSED (run 2026-12-26 20:01:15 UTC). Includes `windperch611` (40 checks, 0 failures), `exit_audio` (3 checks, 0 failures, 92 s) and `qa_606_pad_touch_look` (9 checks, 0 failures).
- `git status --porcelain` in the clone before and after the gate: empty (0 bytes).
- Five known reds, run windowed 1280x720 on the same clean clone after the gate: `qa_first_fifteen` 21/7, `qa_opening_loop` 7/2, `qa_331_perf` 7/1, `qa_331_stills` 24/1, `qa_356_cove_check` 90/1. Clone status after: empty.

## Export
- `GATE OK commit=d339a671ec720366379f70eee5d9283c6bc1ca40 entries=124 pass-lines=5074 fail-lines=0 exit=0 tree=clean`
- `PACK OK entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0`
- EXE: 208,763,888 bytes, SHA-256 `7a2721e67eaf33b96faeeeec791f34f11b43c31fce486d45e1b921d0875fb466`
- `BUILD.txt`: `godot-alpha.11.107 / StarlightHollow.exe / 208763888 bytes / 2026-12-26 20:05 UTC`

## Boots (fresh cache for every run)
- Headless: exit 0, 37 checks / 0 failures, stderr 0 B, `cache_before=absent` / `cache_after=present`.
- Windowed D3D12 1920x1050: exit 0, 38 checks / 0 failures, 9 stills, stderr 0 B, `cache_before=absent` / `cache_after=present`.
- GL fallback: try 1, exit 0, stderr 0 B, `cache_before=absent` / `cache_after=present`; `first_frame_ms=28311 enter_ms=28401 control_ms=33697 veil_ms=1470 frames=669 mean_dt_ms=51.66 worst_dt_ms=22526.80`.

## What went in since 11.106
- Cove arch name plate moved 3.0 m along its worn path (meadow portal `cove` (-26, -1.501198120117, 2) -> (-29, -1.42284805297852, 2.23); one `PATHS` point `Vector2(-29, 2.23)` in `godot/world/meadow_world.gd`), so it no longer covers the Letterleaf Grove plate.
- Cove Great Shell ridge arcs: the last 0.69 rad at each end bends back 0.62 m in z into the valve shell (same 140 triangles per arc).
- Hollow Word Tree crown rebuilt as rounded leaf clumps (13 icosahedron leaves x 20 tris = 260 per clump, 1,300 total vs 480).
- GLB changes: `cove-puzzles.glb` 1,375,364 -> 1,375,984 B (+620 B), `words-puzzles.glb` 2,498,052 -> 2,656,132 B (+158,080 B); no other GLB changed.
- No save, rule, prompt, perf bar or tolerance moved; `pack_allowlist.txt` unchanged (2,250 rows); suite still 124 entries.

## Known open item (not fixed)
- In the exact `170-09` bridge-deck view the Letterleaf Grove plate is still crossed by the bridge gate's crossbar, two hanging bars and the gate post (the bridge gate in front of it, not the Cove sign). From the player's path near the lantern both signs read in full.

## Not proven
- No hand play on this build; all proof is the gate, boots, sealed probes and frame runs with injected input.
- No real ROG Ally run; no real gamepad or touch screen used by a person.
- Dummy audio only; no real window close with a real audio device.
- No frame run above 60 Hz vsync; one frame run per land on one machine.
- No person has viewed the stills; the agent viewed them only.
