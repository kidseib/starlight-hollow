# 423 — Restore the lost `grove-letter-s` rescue check

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `c9d6fde698675fa15e498da21aef711da5a33270`
Version: `godot-alpha.11.74`
Code commit: `52f02841d9446b4e7c62f38e3b57ad5d42d1e788` (`godot/tools/qa/qa_playthrough_a.gd` only, +2/−1, sha256 `043b86d0cc5b17ba3b8df46c1c22a2424ed396e9f2caf232a614d72523602274`; start sha256 `826468e913edd231899930a0cdcc197ba64c6d22da507e9aeb04d89891de7ce4`)
Not changed: any runtime or game script, content, `.github/workflows/godot-playtest.yml`, guard, Assert-Gate, export presets, allowlist, `VERSION`, `project.godot`, seals or zips. No new build.

## 1. Defect

The 422 audit (`docs/qa/422-audit.md`) found that piece 419's code commit `f5c0d41` moved this check in `_finish_chapter()` from 2 tabs to 3 tabs, inside the `else:` branch:

```gdscript
_check(quest.carrying == id and entry.done, "Rescued and carried " + id)
```

Before `f5c0d41`, the check was at line 171 with 2 tabs and ran for all three letters (`grove-letter-s`, `grove-letter-u`, `grove-letter-n`); the pre-419 log line 136 has `PASS: Rescued and carried grove-letter-s`. The `else:` branch handles the `grove-letter-u` treadle walk and the `grove-letter-n` spring jump; `grove-letter-s` is handled by the `if` branch above it (Leafwhisk aim and zap). After `f5c0d41` the check ran only for u and n, so a wrong `carrying` or false `entry.done` for s alone would not fail this check. The 422 audit already corrected the 419 record; that record and the 422 audit were not rewritten here.

## 2. Change

In `godot/tools/qa/qa_playthrough_a.gd`, the same check was moved back to 2 tabs after the `if`/`else` branch, now at line 197:

```gdscript
		# 423: check every letter, including grove-letter-s, after the branch.
		_check(quest.carrying == id and entry.done, "Rescued and carried " + id)
```

The expression is unchanged. The bounded spring wait is kept inside `if spring:`: it still waits up to 240 physics frames for `quest.carrying == id` after `await _jump()`, then falls through to the common check. The check now runs for s after its zap and for u and n after their controls. `git diff --check` is clean; the commit changes only this probe file (+2/−1).

## 3. The check is still real

`_check(result, message)` in `godot/tools/qa/qa_base.gd` (line 552) increments `checks`; when the condition is false it increments `errors` and calls `push_error("FAIL: " + message)`. `_run()` exits with `quit(1 if errors else 0)`. The restored check still requires both `quest.carrying == id` and `entry.done`.

Negative proof with six scratch copies of the probe under gitignored `godot/build/qa/423-work/neg/` (one at a time, for each of `grove-letter-s`, `grove-letter-u`, `grove-letter-n`):

- Inject `quest.carrying = "wrong-letter"` just before the restored check: exit 1 and `ERROR: FAIL: Rescued and carried grove-letter-<id>` for that letter.
- Inject `entry.done = false` just before the restored check with `quest.carrying == id`: exit 1 and `ERROR: FAIL: Rescued and carried grove-letter-<id>` for that letter.

Each run printed PASS for earlier letters (when present) and the FAIL line for the targeted letter: s failed on the first check; u after PASS s; n after PASS s and PASS u, for both injected fields. These were scratch copies, not committed tests; the scratch folder was removed after recording.

## 4. Local runs

Command (exact CI flags, same as workflow line 140):

```
.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tools/qa/qa_complete_campaign.gd
```

- **Single run:** exit 0, wall 62 s, internal 59 s, 110 PASS / 0 FAIL, 0 engine `ERROR:` / `WARNING:` / `SCRIPT ERROR` lines. Log lines include `PASS: Rescued and carried grove-letter-s` (line 136), `PASS: Rescued and carried grove-letter-u` (line 144), `PASS: Rescued and carried grove-letter-n` (line 153), and `QA qa_complete_campaign: 110 check(s), 0 failure(s), 59 s`.
- **Four parallel runs** (same command, four processes): wall 105 s; all four exit 0, 110 PASS / 0 FAIL each, 100 s internal each, 0 engine `ERROR:` / `WARNING:` / `SCRIPT ERROR` lines each. Every run printed all three `Rescued and carried` PASS lines, including the spring letter `grove-letter-n`.
- The run before the fix in the 422 audit was 109 checks / 0 failures and had no s check. The restored check adds the 110th check.

Unchanged hashes after the change: workflow `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`, `godot/VERSION` `b9ff73b91244c85e4ca4e2c497de6ad9aed77d2dafc9c59156db6f2ea8063a9d`, `godot/project.godot` `ce9baa9a0cec7facfc2c6231cb2aa631c84ccd48199beef354734f08183844ab`.

## 5. GitHub run

Run `50400316560`: event `push`, head `52f02841d9446b4e7c62f38e3b57ad5d42d1e788`, attempt 1, created 2026-12-18 22:19:04 UTC, completed 22:25:49 UTC, conclusion `success`.

- `Read Godot version`: success 22:19:12–22:19:29 UTC.
- `windows-preview`: success 22:19:35–22:25:48 UTC, all steps success:
  - `Import, smoke test and export` 22:20:04–22:25:07 UTC: `PASS: Rescued and carried grove-letter-s` at 22:24:08.5803875 UTC (log line 10660), u at 22:24:08.9978517 UTC, n at 22:24:09.6342197 UTC; `QA qa_complete_campaign: 110 check(s), 0 failure(s), 32 s` at 22:24:36.3107193 UTC (log line 11309).
  - `Guard the exported pack against stray and QA files` 22:25:07–22:25:08 UTC: `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0` and `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0`.
  - `Package credits, licences and SHA256SUMS beside the EXE` 22:25:08–22:25:09 UTC: credits, licences and `StarlightHollow.exe: OK`; `SHA256SUMS` 970 B, EXE 211,760,904 B.
  - `Cinematic skip and completion` 22:25:09–22:25:40 UTC: 19 PASS / 0 FAIL, including `PASS: Player is active after a skip` and `PASS: Player is active after automatic completion`.
  - `Run actions/upload-artifact@v4` 22:25:40–22:25:46 UTC: 12 files uploaded; artifact `Starlight-Hollow-Godot-Windows-x64`, id `17273032248`, 136,686,680 B, created 2026-12-18T22:25:46Z, not expired; uploaded zip SHA256 `c6c07375e675229506e8309828ad00c7290fc8cea1ab027514b1944cad8b5b3b`.
- `android-preview` skipped; `adventure-alpha-release` skipped (ordinary push, no `[release]`, no release dispatch).
- Run log: 1,325 PASS lines across `Import, smoke test and export` and `Cinematic skip and completion`; 0 `ERROR: FAIL`, 0 `SCRIPT ERROR`, 0 `##[error]` lines. The cinematic step still shows the expected Vulkan-unavailable fallback to OpenGL on the Linux runner.

## 6. What is not proven

- No local Linux run was done; the Linux CI log is the Linux evidence.
- The post-fix sample is one single run plus four parallel runs locally, and one CI run; this is not a statistical flake rate.
- The negative fail tests used scratch copies under gitignored `godot/build/qa/423-work/neg/`, not a new committed test; the scratch folder was deleted.
- No full 76-entry suite rerun, no local export, and no new build, seal or zip were made in this piece.
- The downloaded artifact was not boot-checked; the release path has not run since 419.
- No human, child, controller or hardware playtest was done.

## 7. Next item before the January freeze

Dispatch the release path (a `[release]` push or manual dispatch of `adventure-alpha-release`) from the green tree and boot-check the downloaded Windows artifact before the freeze. Then continue the mission roadmap.
