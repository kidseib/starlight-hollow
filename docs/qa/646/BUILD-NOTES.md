# Build notes - Starlight Hollow godot-alpha.11.114 (piece 646, export of the 646 gate)

Stamped folder notes. Full record: `docs/qa/646-build-11.114.md` in the main repo.

## Source
- Source commit: `432ceb2cde703465a44257df30d48bdf3be3803e` (645: closing card re-fits to its words and is centred on screen), branch `godot-development`, tree clean, pushed to origin.
- The gate (`646-gate`) ran at `432ceb2cde703465a44257df30d48bdf3be3803e`, tree clean, in a fresh clone `build/starlight-build-11.114` with `core.autocrlf=false`.
- Local stamp commit (not pushed): `ac2177b6ffbabc99f3326e9a8586ec4c12fb9753` = `432ceb2` + `godot/VERSION` = `godot-alpha.11.114` and `godot/project.godot` `config/version="godot-alpha.11.114"`. Two files only (`docs/qa/646/logs/stamp.diff`).
- Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.

## What changed since 11.113
- One game code fix (645, `godot/ui/hud.gd`): `show_ending_card()` gives the two autowrapped labels their real width (`custom_minimum_size.x = card_width`) before the panel's first `reset_size()`, and `_refit_ending_card()` (deferred, one `process_frame` later) calls `reset_size()` + `_center_modal()` again. Before: panel 460 x 2471 at y -904.5 (1200x690) with the words above the top edge; after: panel 460 x 194, centred, words and button on screen.
- Probe `godot/tools/qa/qa_644_ending_stills.gd`: real on-screen rect check (panel, 3 labels, button wholly inside `root.get_visible_rect()`), prints `END645_CARD ...`; 12 checks.
- Nothing else: no movement, camera, look, ending lines, timing or save change.

## Gate (run at `432ceb2`, 2026-12-28 11:25:06 - 12:15:58 UTC)
- `suite-summary.txt`: commit=432ceb2cde703465a44257df30d48bdf3be3803e, tree=clean, entries=125, pass-lines=5158, fail-lines=0, exit=0, verdict=SUITE PASSED.
- Clone `git status --porcelain` before and after the gate: empty. Gate folder `build/qa/646-gate`: 125 entry logs named exactly as `run_suite.sh` lists, no `-Fast`.

## Export
- `GATE OK gate=432ceb2cde703465a44257df30d48bdf3be3803e stamp=ac2177b6ffbabc99f3326e9a8586ec4c12fb9753 entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2256 allowlisted=2256 unexpected=0 missing=0 forbidden=0`
- EXE: 208,625,168 bytes, SHA-256 `8746a7ad1b8754eae8ec3b043dca4686f1440f54801605278c99ab8388bd39bf`
- `BUILD.txt`: `godot-alpha.11.114 / StarlightHollow.exe / 208625168 bytes / 2026-12-28 12:17 UTC`
- Version stamp on the built EXE: the embedded project carries `godot-alpha.11.114`; the headless and windowed boots read `version=godot-alpha.11.114`.

## Boots (fresh copy and fresh data root for every run, Dummy audio)
- Headless: exit 0, 26 s, 37 checks / 0 failures, 0 ERROR / 0 SCRIPT ERROR, stderr 0 B, `version=godot-alpha.11.114`.
- Windowed D3D12 1200x690: exit 0, 47 s, 38 checks / 0 failures, 9 land stills at 1200x690, 0 ERROR / 0 SCRIPT ERROR, stderr 0 B, `version=godot-alpha.11.114`, adapter AMD Radeon Graphics.
- GL fallback title boot (`opengl3`, `gl_compatibility`, `--qa-start294 --qa-tag=gl`, 1200x690): exit 0, 73 s, stderr 249 B (exit-time `4 ObjectDB instances were leaked at exit` / `2 resources still in use at exit`, same class as 11.112 and 11.113).

## Closing card from inside the sealed EXE (probe `qa_644_ending_stills.gd`, `mode=main-pack`, pack sha256 `8746a7ad...`)
- 1200x690: exit 0, 61 s, 12 checks / 0 failures. Viewport `P(0, 0) S(1152, 662)`. Panel `P(346, 234) S(460, 194)`; labels `P(368, 247) S(416, 43)`, `P(368, 301) S(416, 31)`, `P(368, 343) S(416, 24)`; button `P(368, 378) S(416, 37)`; all `inside=true`. Stills: `stills/644-ending-card.png` (and star, moss, title) copied from `docs/qa/646-build/stills/1200x690/`.
- 1280x720: exit 0, 67 s, 12 checks / 0 failures. Viewport `P(0, 0) S(1152, 648)`. Panel `P(346, 227) S(460, 194)`; labels `P(368, 240) S(416, 43)`, `P(368, 294) S(416, 31)`, `P(368, 336) S(416, 24)`; button `P(368, 371) S(416, 37)`; all `inside=true`. Stills from `docs/qa/646-build/stills/1280x720/`.
- Before (11.113 EXE, 1200x690): panel `P(346, -904.5) S(460, 2471)`, labels and button at y -891.5 .. -723.5, 6 failures. Before at 1280x720 (editor build, 11.113 card code): panel `P(346, -911.5) S(460, 2471)`.

## Sealed-EXE probes
- Full sealed windowed probe list at 1200x690 and `qa_opening_loop` at 1280x720: results in `docs/qa/646-build-11.114.md` (logs `docs/qa/646/logs/probes/` and `docs/qa/646/logs/probes-1280/`).

## Not proven
- No human play, no real pad or finger on a device, no ROG Ally / handheld run, no handheld frame rate.
- Frame times come from `qa_643_audit.gd` on the editor-build tree (1280x720 D3D12), not from the exported EXE.
- `qa_opening_loop` at 1200x690 reads the two destination checks `visible=false` (screen (333,663) and (333,665) of 690); its destination checks were not changed. At 1280x720 it runs as written.
- GL fallback boot leaves an exit-time stderr warning and ERROR (4 ObjectDB instances leaked, 2 resources still in use at exit); the log itself has 0 ERROR.
