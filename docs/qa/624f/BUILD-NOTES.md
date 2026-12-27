# Build notes - Starlight Hollow godot-alpha.11.110 (piece 624f)

Stamped folder notes. Full record: `docs/qa/build-11.110.md` in the main repo.

## Source
- Source commit: `66783dfb364453d8dd8bbbe9965476c30445f122` (piece 624e, bridge-crossing chase camera fix; branch `godot-development`, tree clean, level with origin).
- Fresh local clone: `C:\Users\error\freebuff\build\starlight-build-11.110`, `core.autocrlf=false`, `core.eol=lf` set in the clone config, at `66783df`; clean tree before and after the gate. Main repo `godot/VERSION` stays `godot-alpha.11.75`; nothing was pushed from the clone.
- Local stamp commit (not pushed): `c59f39d313d196da474cf3b301e2fbc447a852dc` = `66783df` + `godot/VERSION` = `godot-alpha.11.110` and `godot/project.godot` `config/version="godot-alpha.11.110"`. Two files, two lines.

## Gates
- Full suite in the clone on the stamped tree (`logs/suite-summary.txt`): 124 entries, 5,074 pass lines, 0 fail lines, `tree=clean`, exit 0, SUITE PASSED (run 2026-12-27 14:33:19 UTC).
- `git status --porcelain` in the clone before and after the gate: empty (0 bytes).
- `bridge_cross` in the gate: 8 checks / 0 failures, `cam_jump=0.04` (was red 0.73 m in 624d, fixed in 624e).
- Gate ERROR logs: 19 logs with ERROR lines, 15 exit-time leak logs, 23 ObjectDB-warning logs (11.109: 16 / 12 / 19). Same known classes, 0 failures.

## Export
- `GATE OK  commit=c59f39d313d196da474cf3b301e2fbc447a852dc entries=124 pass-lines=5074 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0`
- EXE: 208,882,224 bytes, SHA-256 `67399e1bfd4bde0e6403eb870ef1cba1279ba02c8e248a1f266391f9f84e79a1`
- `BUILD.txt`: `godot-alpha.11.110 / StarlightHollow.exe / 208882224 bytes / 2026-12-27 14:34 UTC`

## Boots (fresh copy and fresh cache for every run, Dummy audio)
- Headless: exit 0, 25 s, 37 checks / 0 failures, 0 ERROR / 0 SCRIPT ERROR, stderr 0 B, `cache_before=absent` / `cache_after=present`.
- Windowed D3D12 1200x690: exit 0, 44 s, 38 checks / 0 failures, 9 stills at 1200x690, 0 ERROR / 0 SCRIPT ERROR, stderr 0 B, `cache_before=absent` / `cache_after=present`.
- GL fallback (`opengl3`, `gl_compatibility`, `--qa-start294 --qa-tag=gl`, 1200x690): try 1 (harness: `--qa-out` folder not created first) exit 0, 69 s, 0 ERROR in log, stderr 342 B (2 PNG-save ERROR lines from the missing folder); re-run fresh with the folder created: exit 0, 38 s, 0 ERROR / 0 SCRIPT ERROR, stderr 133 B (exit-time WARNING 6 ObjectDB leaked), `cache_before=absent` / `cache_after=present`; `START294 summary tag=gl first_frame_ms=24082 enter_ms=24155 control_ms=29015 veil_ms=1055 frames=1210 mean_dt_ms=25.62 worst_dt_ms=18982.76 lum_frames=0 near_black=0 first_lum_ms=-1 first_lit_ms=-1 first_lit_mean=-1.00`, `START294 end`.

## What went in since 11.109
1. The chase camera no longer shows the inside of the market lantern spire, the bridge gate posts or the Cove arch. It also clears the Falls ledge pull-up.
2. The child can no longer walk into the market spire, the arch leg bases or the four bridge posts.
3. The camera no longer sits inside a lesson station's own sign in any zone.
4. The camera stays behind the child when a thin post passes the head.
5. Walking starts in 83 ms instead of 117, a short jump tap no longer floats higher than a full hold, and the stop is 67 ms over 0.16 m instead of 117 ms over 0.32 m.
6. The hit and miss sounds are softer.
7. Bridge-crossing chase camera fix (624e): at the far pond-bridge gate the camera no longer drops over the crown (0.73 m one-tick drop fixed; gate `cam_jump=0.04`).
