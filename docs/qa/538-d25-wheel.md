# Piece 538 — D25 fixed in source (the finished Falls counting wheel no longer swallows aim or clicks), `godot-alpha.11.90` built and delivered

Date: 22 December 2026. Branch `godot-development`, start HEAD `0e4191a` (pulled, tree clean). Code commit **`bdae34a`** (D25 fix + probe `qa_538_wheel_done` + `.uid`). Start 18:26 UTC.

## 1. What the finished wheel was covering

- The Falls counting-wheel quest (`island_quest.gd`, `kind == "wheel"`) builds its target on the wheel stand at (0, 18): `target_zap = ZapTarget.new(Vector3(2.2, 2.2, 1.3))` at (0, 1.15, 0), so its world box is x −1.1 … 1.1, z 17.35 … 18.65, y 0.28 … 2.48, on layer 2 with the `whisk` meta.
- When the quest completed, `_finish()` left that box on layer 2 (it only cleared the layer for `kind == "story"`), and `_on_target_zapped()` returns early when `complete`. So a finished wheel kept a live, whisk-tagged, **dead** box in front of the wheel.
- From behind the wheel (south, the side the child arrives from) that box was the **nearest** hit on the aim ray toward the sluice handle: probe on the old behaviour: 1.21 m at (−0.6, 19.2), 2.40 m at (−1.6, 19.8), 3.35 m at (−2.0, 20.4); aiming straight at the wheel from (−0.6, 19.2) picked it too. A Leafwhisk click there did nothing (probe old: sluice stayed shut, `is_open false`, gate false, blocker layer 1).

## 2. What changed (`godot/world/adventure/island_quest.gd`, `_finish()`)

- The `kind == "wheel"` branch now clears the finished wheel's target layer and still sprays water on a live completion:

```gdscript
elif kind == "wheel":
    # 538: the finished wheel leaves the clickable layer (D25) so the aim ray
    # passes through it to whatever is behind.
    target_zap.collision_layer = 0
    if not restored and (explorer == null or not explorer.reduced_motion):
        _spray_water()
```

- This runs on a live completion and on a restored save whose wheel quest is already complete (it sits before the `if restored: return`), so a loaded save with the finished wheel also has no dead box.
- Nothing else changed: the wheel stand, the wheel art, the puzzle (paddles, fitting, order, progress), the target's size and position, and what happens while the quest is running are untouched; no other click box was changed.

## 3. Probe `godot/tools/qa/qa_538_wheel_done.gd` (+ `.uid`)

Fixture: Falls, counting-wheel quest live, no paddles placed, gates empty. 25 checks in real 1200x690 d3d12 windows. Run: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --path godot --audio-driver Dummy --resolution 1200x690 --rendering-driver d3d12 --qa-no-focus-pause --data-root=<scratch> --script res://tools/qa/qa_538_wheel_done.gd -- <outdir>`.

- While the quest runs: the wheel target is on layer 2 and carries the whisk meta; aiming at the wheel from its front (0, 20.8) picks it (`locked=true`); Q brings out the Leafwhisk; a real Leafwhisk click on paddle 1 picks it up (`carrying falls-paddle-one`) and a real Leafwhisk click on the wheel fits it (1 placed); after 1 of 3 paddles the target is still on layer 2 and the quest is unfinished; paddles 2 and 3 fitted by real Leafwhisk clicks finish the wheel (`complete=true`, 3 placed).
- On completion: `wheel_target.collision_layer == 0` (was 2); the wheel node and the wheel target node stay in the world and visible.
- After completion, from behind the wheel: aiming straight at the wheel from (−0.6, 19.2) no longer picks the box (the ray now hits the wheel gantry body, a non-target, `locked=false`); from all 4 behind-wheel spots (−0.6, 19.2), (−1.6, 19.8), (0.6, 19.4), (−2.0, 20.4) the aim ray on the sluice handle picks the sluice target `MillSluice` (3.32–6.17 m, hit 3.26, 1.57–1.76, 17.14–17.23), never the wheel; 0 of 4 pick the wheel.
- A real Leafwhisk `E` click from behind the wheel at (−2.0, 20.4) pulls the handle and opens the crossing: `is_open true`, gate `falls-mill-sluice` saved, blocker layer 0.

| Run | Behaviour | Result | Log |
| --- | --- | --- | --- |
| Old (`island_quest.gd` at `bdae34a^`, stashed and restored) | finished wheel stays on layer 2 | **25 checks, 10 failures, 26 s, exit 1** — layer 2 after completion; aiming at the wheel picks the box; 3 of 4 behind-wheel spots pick the wheel box (the 4th, (0.6, 19.4), already passed the box to the right); click from (−2.0, 20.4) picks the wheel box and does nothing (is_open false, gate false, blocker layer 1) | `docs/qa/538/probe-old.log` |
| New (`bdae34a`) | finished wheel on layer 0 | **25 checks, 0 failures, 25 s, exit 0** | `godot/build/qa/538/guard/qa_538_wheel_done.log` |

Regression: `qa_537_sluice_aim.gd` re-run on the new tree — **26 checks, 0 failures, 24 s, exit 0** (D24 unchanged). Its two behind-the-wheel print notes in the loaded-save fixture now read target `MillSluice` at 4.38 m and 5.54 m (the restored finished wheel no longer picks its own box), where 537 reported the wheel's `QuestTarget`.

## 4. Full suite on a clean tree

@One full 98-entry suite run on a clean tree, in the stamped clone (`starlight-build-11.90`, local clone with `core.autocrlf=false` set before the first checkout) at the stamp commit `d747c4ff2779d7756bf3d4c90e3a17de1a481da3` (`= bdae34a` + `godot/VERSION` and `godot/project.godot` = `godot-alpha.11.90`, 2 lines):

```
suite run 2026-12-22 19:20:23 UTC
commit=d747c4ff2779d7756bf3d4c90e3a17de1a481da3
tree=clean
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Runner `qa.ps1 -Godot <main toolchain console> -Out build/qa/538-gate` in the clone, 18:47:44 -> 19:20:23 UTC; 98 logs, `FAIL` lines 0; `version_stamp` 0 failures (the export's gate check read it).
- **Not done as planned:** the same suite was also started in the main repo on `bdae34a` at 18:33:18 UTC, and was stopped after 26 of 98 logs (18:47 UTC, 0 `FAIL` lines at that point) to leave the clock for the build when the first run's rate showed both suites would not fit before the hard stop. So the main-repo `bdae34a` suite has no final counts; the tree that was gated and shipped is the stamped clone above, identical to `bdae34a` except the two version lines.
- This is the only full suite run for 538. No red tree was built on: the gate reads `exit=0`, `fail-lines=0`, `tree=clean` and the export's own `GATE OK` line agrees (see section 5).

## 5. `godot-alpha.11.90` build and Desktop delivery

@- Clone: `C:\Users\error\freebuff\projects\starlight-build-11.90` (local clone of the main repo, `core.autocrlf=false` set before the first checkout), at `bdae34a`, clean tree. The main repo was not built; main `godot/VERSION` stays `godot-alpha.11.75`.
- Stamp commit (clone only, not pushed, deleted): `d747c4ff2779d7756bf3d4c90e3a17de1a481da3` = `bdae34a` + `godot/VERSION` and `godot/project.godot` (`config/version`) = `godot-alpha.11.90` (2 files, 2 lines).
- Allowlist check (`git diff --name-status 0e4191a..bdae34a`): `M godot/world/adventure/island_quest.gd`; `A godot/tools/qa/qa_538_wheel_done.gd` (+ `.uid`, tools, excluded by the preset); docs excluded. No packed `res://` file added, renamed or removed; `pack_allowlist.txt` stays 2,250 rows.
- Export (`build.ps1 -Godot <main toolchain console> -Gate build/qa/538-gate -Out build/windows-11.90-final -Transcript build/qa/538/export.log`, 19:20:30-19:21:10 UTC, exit 0): `GATE OK  commit=d747c4ff... entries=98 pass-lines=4624 fail-lines=0 exit=0 tree=clean`; `entries=2250 allowlist=2250 unexpected=0 missing=0 forbidden=0`; `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0` (pack guard **2,250/2,250**); `Built ...StarlightHollow.exe (208,646,688 bytes) godot-alpha.11.90`; `SHA256SUMS 11 line(s), all verified`.
- **EXE:** 208,646,688 bytes, SHA-256 `6a1f16426604b0066dff426977a9b843339c5892c893d37f52b3d8610f5b9335`. `BUILD.txt`: `godot-alpha.11.90` / `StarlightHollow.exe` / `208646688 bytes` / `2026-12-22 19:21 UTC` (**stamp time 19:21 UTC**).
- Boots of the stamped EXE (fresh scratch data root each, stderr 0 bytes each): headless exit 0, `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.90 renderer=forward_plus`, `ok=true checks=37 failures=0`, log 11,566 bytes, 0 ERROR / 0 WARNING lines; windowed D3D12 1920x1050 exit 0, `ok=true checks=38 failures=0`, 9 stills `170-01` .. `170-09`, log 14,087 bytes, 0 ERROR / 0 WARNING lines; GL fallback (`--qa-start294 --qa-tag=gl`, gl_compatibility/opengl3) exit 0, `START294 summary tag=gl first_frame_ms=31757 enter_ms=32087 control_ms=38109 veil_ms=2204 frames=649 mean_dt_ms=59.09`, `START294 end`, log 3,589 bytes, 0 ERROR / 0 WARNING lines (a software-fallback boot figure, not a frame rate claim).
- Packed-build probes of the sealed EXE (main toolchain console with `--main-pack <stamp>\StarlightHollow.exe`, local copies of the probes that differ only in the `extends` line, fresh scratch data root each, stderr 0 bytes each, all exit 0): `qa_523_packed` 67 checks / 0 failures (57 s); `qa_526_packed` 81 / 0 (135 s); **`qa_536_packed` (D23 lantern-pattern stones) 36 / 0 (49 s)**; **`qa_537_packed` (D24 boiler box and sluice handle) 26 / 0 (28 s)**; **`qa_538_packed` (D25 finished wheel) 25 / 0 (30 s)** - log lines `G538 DONEQUEST complete=true placed=3 layer=0`, `G538 CLICK after is_open=true gate=true blocker_layer=0`, `G538 DONE checks=25 failures=0`. So inside the 11.90 EXE: the lantern stones pass the 536 probe, the boiler's box no longer covers the handle and the sluice opens from the wheel side against the 537 probe, and the finished wheel no longer takes the aim ray from behind it while its quest still runs and fits the three paddles by Leafwhisk clicks against the 538 probe. These are probe captures and checks, not a hand walk.
- Seal (`windows-11.90-final`): **63 files, 270,182,668 bytes**. Top level 9; `licenses/` 7; `logs/` 10 (`build.log`, `headless.log`, `window.log`, `gl-fallback.log`, `suite-summary.txt`, `packed-523.log`, `packed-526.log`, `packed-536.log`, `packed-537.log`, `packed-538.log`); `stills/` 37 (9 boot 1920x1050, 25 packed clarity 1280x720, 3 packed D23/D24/D25 1200x690: `536-lantern-stones-front.png`, `probe-537-sluice-open.png`, `probe-538-sluice-open-behind-wheel.png`).
- `SHA256SUMS`: 62 lines; `sha256sum -c SHA256SUMS` exit 0, **62/62 OK**. Seal check (`seal_check.ps1 -Seal`): exit 0, `SEAL LOGS OK: headless, windowed, fallback, build console and the gate summary are all present` (**seal 0**).
- **Ally zip:** `StarlightHollow-ally-11.90.zip`, **193,872,019 bytes**, SHA-256 **`f3e1fab7d08e957f24118290d8d1a00d638e8c6a6e74f062319905fc205e62c4`**, **entries 63, backslashes 0, dirs 0, size mismatches 0**.
- **Desktop:** `C:\Users\error\Desktop\StarlightHollow-11.90-2026-12-22` - **63 files, 270,182,668 bytes** (equal to the stamp); `sha256sum -c SHA256SUMS` exit 0, **62/62 OK**; EXE SHA-256 `6a1f1642...` equals the stamp; `BUILD.txt` as above; seal check exit 0. Desktop zip `C:\Users\error\Desktop\StarlightHollow-ally-11.90.zip`: SHA-256 equals the clone copy's (`f3e1fab7...`).
- After 11.90 verified, deleted `StarlightHollow-11.89-2026-12-22` and `StarlightHollow-ally-11.89.zip` from the Desktop. The Desktop now holds one playable build: `StarlightHollow-11.90-2026-12-22` plus its zip. Nothing else on the Desktop was touched. Deleted the clone `starlight-build-11.90` (export folder, probe copies, gate logs, zip) after delivery.
- Differences from the 11.89 stamp layout: 11.89 carried the 517/520 camera and resume-look probes (4 logs, 4 stills) with fixtures kept only in the spent clone; 11.90 does not carry those four probe runs and instead carries the three D23/D24/D25 packed probes (3 logs, 3 stills). The file count (63) and `SHA256SUMS` line count (62) are the same as 11.89.

## 6. What changed since 11.89

- 536 (`73f301a`): D23 fixed — the lantern-pattern step-stone orbs stay live and turn behind the word cards (`lesson_station.gd`).
- 537 (`5297fd2`): D24 fixed — the Falls boiler oddity's click box shrunk from 2.0 × 2.2 × 1.6 at (0, 0.9, 0) to 1.16 × 1.46 × 1.28 at (0, 0.73, 0) (`island_oddities.gd`).
- 538 (`bdae34a`): D25 fixed — the finished counting wheel's target leaves the clickable layer (`island_quest.gd`).
- These are the only game changes since 11.89 (`git diff --name-status 9c8341f..bdae34a`: `island_oddities.gd`, `island_quest.gd`, `lesson_station.gd` under `godot/world/`; the probes under `godot/tools/qa/` are excluded from the pack). No packed `res://` file added, renamed or removed; `pack_allowlist.txt` stays 2,250 rows. No art, scene, data or perf bar changed. D18, D8/D9, the water notes, the answer order and the wishes were not touched.

## 7. What is proven and what is not proven

@Proven (machine runs, 22 December 2026): probe `qa_538_wheel_done` 25/0 on the new code and 10 failures on the old (and `qa_537_sluice_aim` 26/0 unchanged); the full suite in the stamped clone (98 entries, 4,624 pass lines, 0 fail lines, `tree=clean`, exit 0); the pack guard 2,250/2,250; the three boots of the stamped EXE (37/0 headless, 38/0 windowed, GL fallback exit 0; 0 ERROR / 0 WARNING lines; stderr 0 bytes); the five packed probes on the sealed EXE (67/0, 81/0, 36/0 D23, 26/0 D24, 25/0 D25); the stamp and Desktop hashes 62/62 OK; the seal check exit 0; the zip 63 entries, 0 backslashes, 0 size mismatches.

Not proven: no pad and no touch test; nothing heard by ear (audio driver Dummy in every run); no new frame rate measurement; the 7-inch screen was not tested; no hand walk of 11.90 yet; the sluice click has not yet been clicked by hand in 11.90 (the earlier 537 hand run did not reach the click; D24 and D25 are proven in 11.90 by the packed probes only); no human clicked the fixed places in 11.90 with a mouse.

## 8. Commits and state at the end of piece 538

@- Main repo, pushed to `godot-development`: **`bdae34a`** (D25 fix in `godot/world/adventure/island_quest.gd` + probe `godot/tools/qa/qa_538_wheel_done.gd` + `.uid`), then this record (`docs/qa/538-d25-wheel.md`, logs `docs/qa/538/probe-new.log` and `probe-old.log`) and the 538 HANDOFF / MISSION_STATE entries.
- Clone only (not pushed, deleted): `d747c4ff2779d7756bf3d4c90e3a17de1a481da3` (stamp).
- Desktop: `StarlightHollow-11.90-2026-12-22\` (63 files, 270,182,668 bytes) and `StarlightHollow-ally-11.90.zip` (193,872,019 bytes); 11.89 deleted.
- `godot/VERSION` in the main repo is untouched: `godot-alpha.11.75`. Tree clean. No other click box changed; no other blocking click box found beyond D25.
