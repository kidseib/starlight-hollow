# Build notes - Starlight Hollow godot-alpha.11.105 (piece 613)

Stamped folder notes. Full record: `docs/qa/613-build-11.105.md` in the main repo.

## Source
- Source commit: `2e76671f5972e83d0e7e4af4a742ef40eda80c31` (branch `godot-development`, tree clean, level with origin; 612 GO audit record on top of `34ac6f7`, the 611 record finish; 611 code at `c9f0c1b`). Carries the piece 611 WindPerch rebuild: the coplanar crossing gone, bands and cornice respaced, the Falls section-5 puzzle row fixed, the plaza cleared of four props, the cairn stack fixed, and the six corrected stale comments. Also carries 603, 605 and 606 from 11.104.
- Fresh local clone: `C:\Users\error\freebuff\build\starlight-build-11.105`, `core.autocrlf=false`, `core.eol=lf`, at `2e76671`, clean tree after pre-import and `git reset --hard HEAD`. Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.
- Local stamp commit (not pushed): `9947a97fc59df40ccd7c66f0b0987e89a8259ead` = `2e76671` + `godot/VERSION` = `godot-alpha.11.105` and `godot/project.godot` `config/version="godot-alpha.11.105"`. Two files, two lines. Version stamp smoke: 9 PASS, 0 failures.

## Gates
- Full suite in the clone on the stamped tree (`logs/suite-summary.txt`): 124 entries, 5,074 pass lines, 0 fail lines, `tree=clean`, exit 0, SUITE PASSED (run 2026-12-26 09:42:26 UTC). Includes `windperch611` (40 checks, 0 failures), `exit_audio` (3 checks, 0 failures; 12 runs, 0 leaks) and `audit606_look` (9 checks, 0 failures).
- `git status --porcelain` in the clone at gate time: empty.

## Export
- `GATE OK commit=9947a97fc59df40ccd7c66f0b0987e89a8259ead entries=124 pass-lines=5074 fail-lines=0 exit=0 tree=clean`
- `PACK OK entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0`
- EXE: 208,674,736 bytes, SHA-256 `db19cb88b50bca24b573f959aef13d05610eca87775b6f1f6d1beb697ca51ef0`
- `BUILD.txt`: `godot-alpha.11.105 / StarlightHollow.exe / 208674736 bytes / 2026-12-26 09:43 UTC`

## Boots
- Headless: exit 0, 37 checks / 0 failures, stderr 0 B.
- Windowed D3D12 1920x1050: exit 0, 38 checks / 0 failures, 9 stills, stderr 0 B.
- GL fallback: see `logs/gl-fallback.log` and the 613 record (503-style hard stop at frame 2 on the early tries).

## Not proven
- No real window close with a real audio device on this build (the 605 exit fix is covered by the Dummy-audio guards and boots).
- No real gamepad, touch screen or ROG Ally hardware; the son's Ally play test is still needed.
- Frame rate above 60 Hz vsync is not a stable measurement (ambient host cap).
- Android back is unhandled (`NOTIFICATION_WM_GO_BACK_REQUEST`).
