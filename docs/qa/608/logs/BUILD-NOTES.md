# Build notes - Starlight Hollow godot-alpha.11.104 (piece 608)

Stamped folder notes. Full record: `docs/qa/608-build-11.104.md` in the main repo.

## Source
- Source commit: `4649d125f311b5de7431994e4418596f01278d4b` (branch `godot-development`, tree clean, level with origin; 607 audit record on top of `79c4701`, the 606 record, which is the code head the 607 audit said GO for). Three landed fixes: 603 (Grove speech probe fix), 605 (exit wait on all quit paths plus the `qa_605_exit_audio_leak` guard, alias `exit_audio`), 606 (pad look 2.100 rad/s and touch 0.0045 rad per injected px, mouse unchanged at 0.2785 deg/px).
- Fresh local clone: `C:\Users\error\freebuff\build\starlight-build-11.104`, `core.autocrlf=false`, `core.eol=lf`, at `4649d12`, clean tree after pre-import and `git reset --hard HEAD`. Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.
- Local stamp commit (not pushed): `85da7e7523d2dd5f3639be2cc439bbc1c93456d6` = `4649d12` + `godot/VERSION` = `godot-alpha.11.104` and `godot/project.godot` `config/version="godot-alpha.11.104"`. Two files, two lines. Version stamp smoke: 9 PASS, 0 failures.

## Gates
- Full suite in the clone on the stamped tree (`logs/suite-summary.txt`): 123 entries, 5,034 pass lines, 0 fail lines, `tree=clean`, exit 0, SUITE PASSED (run 2026-12-26 04:41:05 UTC). Includes `exit_audio` and `audit606_look`, both `ok`.
- `git status --porcelain` in the clone at gate time: empty.

## Export
- `GATE OK commit=85da7e7... entries=123 pass-lines=5034 fail-lines=0 exit=0 tree=clean`
- `PACK OK entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0`
- EXE: 208,674,496 bytes, SHA-256 `ead221ca4dd064c6163b43e293f639e615427f4cc631706eafcbc2a967433d2f`
- `BUILD.txt`: `godot-alpha.11.104 / StarlightHollow.exe / 208674496 bytes / 2026-12-26 04:42 UTC`

## Boots
- Headless: exit 0, 37 checks / 0 failures, stderr 0 B.
- Windowed D3D12 1920x1050: exit 0, 38 checks / 0 failures, 9 stills, stderr 0 B.
- GL fallback: attempt logs in the 608 record (hard stop at frame 2, as in 11.97-11.103).

## Not proven
- No real window close with a real audio device; the 605 exit wait was tested with the Dummy audio driver only.
- No real gamepad, touch screen or ROG Ally hardware.
- Frame rate above 60 Hz vsync is not measurable under the 60 Hz cap.
- Android back is unhandled (`NOTIFICATION_WM_GO_BACK_REQUEST`).
