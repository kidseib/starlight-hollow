# 400 — tidy pass: small stale and wrong things fixed

Date: 18 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `b5563f5` (399 audit record), tree clean, version
`godot-alpha.11.72`.  
Commits: `492ef92` (items 1–4 and 6 comments/docs), `e950bb1` (item 7 harness
guards), then this record commit on top.

No new feature, no gameplay, story or speech change, no version bump, no export,
no seal or zip change. `godot/VERSION` is still `godot-alpha.11.72`; the 11.72
seal `godot/build/windows-11.72-final/` and `godot/build/StarlightHollow-ally-11.72.zip`
were only read (the sealed EXE was run once for item 7 with `--qa-out` and
`--data-root` outside the seal). No builder was run and no built asset changed.

## What changed

| # | File | Change | Evidence |
| --- | --- | --- | --- |
| 1 | `godot/world/meadow.gd` | Comment only: the 386 hint comment now says the badge was drawn **672 ms**, not 646 ms. No code line changed. | `docs/qa/386-ten-minute-flow.md` §3 Fix 2 and `docs/qa/387-audit.md` §5 both record the old log value as 672 ms. |
| 2 | `godot/world/adventure/found_secret.gd` | Comment only: the `bind()` doc now says the meadow passes `_find_hands_owned` (true while a travel veil is up; 386), not "its own opening test"; an island still passes nothing. | `meadow.gd:3122–3164` passes `_find_hands_owned`; `island_runtime.gd:4654` calls `find.bind(player)` with no gate. |
| 3 | `docs/qa/315-guard-holes.md` | Docs only: added a "Status at piece 400" note marking the note as history of 315 (the guard was not replaced; 332 commit `984c9f7` extended it), and corrected the two stale "What is still not stopped" bullets. | Read `godot/tools/qa/windows/build.ps1` `Assert-Gate`: counts `*.log` vs `entries=`, sums `^PASS` and requires `pass-lines=` to equal it and be `> 0` (since 332), reads `version_stamp.log` `^FAIL` count and last `Version stamp smoke: N failure(s)` line = 0 (since 315, `8610b8b`), reads `git status --porcelain -- godot/`. Undercounted things today: each log's `^FAIL`/exit/identity and `fail-lines=` are still trusted from the summary; a copied full folder with matching `pass-lines=` can pass. |
| 4 | `tools/blender/build_meadow_sun_gate.py` | Docstring only: "an **arched** pale stone beam" → "**a straight** pale stone beam". The beam is `box("Beam", (6.79, 0.56, 0.72), ...)`. The base comment in this file says "sunk 0.10 m" and its geometry (`Base` r 0.33, depth 0.52 at y 0.16) has bottom **−0.10 m**; that comment is correct and unchanged. | Code read; builder not run; `godot/assets/models/*.glb` untouched. |
| 4b | `tools/blender/build_market_lantern.py` | Comment only: the "sunk **0.12 m**" builder comment is here, not in the sun-gate builder. Changed to **0.14 m**; `Base` depth 0.66 at y 0.19 has bottom 0.19 − 0.33 = **−0.14 m**, and this file's docstring already says "bottom 0.14 m below origin". | Code read; builder not run; asset untouched. |
| 5 | `godot/build/qa/386/tools/run_flow386.ps1` (gitignored) | Added the `-Project` tree switch (default main `godot`) like `run_flow381/383/387`, and a clean-tree check: `git rev-parse --show-toplevel`/`HEAD`, refuse (`exit 2`) when `git status --porcelain` is non-empty, record `project= commit= tree=clean` in `launch.txt`, pass `--path $Project`. The file lives in gitignored `godot/build/`, so this edit is not in any commit. | PowerShell parser OK. Ran on clean `e950bb1`: `launch.txt` reads `project=…\godot commit=e950bb127f6de6862f7d70cf06e91ba0a773611a tree=clean`; probe ran 106 s. `qa_386_flow` 25 checks / 1 failure: the puff hint badge drawn **1499 ms** against the 1500 ms check (host pace, 1 ms short; this piece changed no runtime line); log `godot/build/qa/386/flow-400/flow.log`. |
| 6 | `godot/world/adventure/found_secret.gd` | Other tiny comment mismatches fixed in the same file: rule paragraph `REACH` → `TOUCH` (prompt at `REACH`, 316); "Two materials" → "Three materials" and "twelve programs" → "eighteen programs" (`_stone`, `_cream`, `_warm`); `_build` "two shared surfaces" → "three shared surfaces"; "Each cover is two to five primitives" → "one to five primitives" (`ledge` builds one ring). | Code read against the declarations and `_cover()`/`_match_find()`. |
| 7 | `godot/world/qa_first_five.gd` | Harness guards only: `_seed_stage_meshes` skips a cached mesh that is `not mesh.is_inside_tree()` (after the reload, stale cached meshes caused **710** `ERROR: Condition "!is_inside_tree()" is true. Returning: Transform3D()` lines in stderr); `_report_fresh_geometry` reads `surface_get_format(0)` only on an `ArrayMesh` (same guard as piece 355). No check, threshold or route changed. | See item 7 measurements below. |

## Item 7 — `qa_first_five` in detail

The brief said `qa_first_five` fails 12 of its own checks. **That did not
reproduce.** Every fresh run on the current tree gives 47 checks and 0 failures.
The only red is the separate performance gate (mean fps and beat gate), which is
not a check count and was not weakened.

| Run | Tree / binary | Result | stderr |
| --- | --- | --- | --- |
| Before (editor, 1920×1050) | `b5563f5` | 47 checks, **0 failures**, `route_complete=true`, exit 1: `performance_pass=false`, `fps_mean=66.97`, `beat_gate_pass=false`, `frames_over_budget=12` (`beat…=12`), warmup 688 ms, control 4488 ms, fallbacks 0, teleports 0, soft_locks 0 | 318,330 B, **710** `!is_inside_tree()` errors (`qa_first_five.gd:929`) |
| Sealed 11.72 EXE (1920×1080) | `windows-11.72-final/StarlightHollow.exe`, temp data root | 47 checks, **0 failures**, `route_complete=true`, `performance_pass=false`, `fps_mean=67.65`, `beat_gate_pass=false`, `frames_over_budget=6`, warmup 657 ms, control 4455 ms, window 1920×1050 | 90,880 B, same **710** `!is_inside_tree()` errors |
| After (editor, 1920×1050) | `e950bb1` + this file's edit | 47 checks, **0 failures**, `route_complete=true`, exit 1: `performance_pass=false`, `fps_mean=58.82`, `beat_gate_pass=false`, `frames_over_budget=119` (`beat…=35`), warmup 823 ms, control 4601 ms, fallbacks 0, teleports 0, soft_locks 0, `play_pressed=true` | **0 B** (710 errors gone; no `SCRIPT ERROR`) |

Logs: `godot/build/qa/400/first-five-before/`, `first-five-sealed/`,
`first-five-after/`, and `godot/build/qa/400/checks/qa_first_five.log`.

**Left, and why.**

- The red exit is the performance gate (`fps_mean >= 75`, `beat_gate_pass`,
  handoff ceilings 2500/22000 ms). The measured host runs at 59–68 fps with beat
  spikes. Raising the ceiling or dropping the gate would be weakening the test;
  no game performance change belongs in a tidy pass.
- `godot/tools/qa/windows/first_five.ps1` (the wrapper, not `qa_first_five.gd`)
  is stale and would refuse this green report: it declares `$expectedChecks = 46`
  against 47 actual results; its required manifest still names two retired
  checks (`The packaged cold open plays its two authored lines`, `The packaged
  tree snore and leaf cue fire`) and misses the three current names
  (`The packaged opening plays its two authored lines before control`, `The
  packaged opening fires every cue it authors`, and the dynamic
  `Handoff: veil N ms (ceiling 2500), press to control N ms (ceiling 22000)`);
  and it still loops for retired `cold_open_lines` ids `opening-cold-open-ahem` /
  `opening-cold-open-sunbeams` and cues `snore` / `leaf`, while the current
  report has those lists empty (175/256 retired that beat). Fixing it is not a
  small change inside `qa_first_five.gd`: it needs a manifest update including a
  prefix match for the dynamic handoff name, so it was left per the brief and is
  written down here.
- The only 12-failure report on disk is the old ignored
  `godot/build/qa/248-ff-data/first_five.json` (40 checks / 12 failures). Those
  were piece 248's pre-256 route faults (2 retired beat checks, 8 route faults,
  handoff veil), fixed in 256 and 259; that file is history and was not changed.

## Checks run after the edits (all on `e950bb1` unless noted)

- `opening_smoke`: 48 PASS / 0 FAIL, exit 0 (stderr 250 B, exit-time leak
  warning/error only).
- `narration_lifecycle_smoke`: 15 PASS / 0 FAIL, exit 0, stderr 0 B.
- `island_hours_smoke`: 288 PASS / 0 FAIL, exit 0 (stderr 1,168 B: existing
  `LandmarkArt` push_error lines for `KINDS.book`, missing `StagePennantMissing`
  and no rest angle; exit 0).
- `qa_396_story_vs_story.gd`: 23 PASS / 0 FAIL, exit 0, stderr 0 B.
- `qa_380_flow.gd` (1920×1050): 12 PASS / 0 FAIL, exit 0, stderr 0 B, 52 s.
- `qa_first_five`: table above.
- `run_flow386.ps1 -Project godot`: 25 checks / 1 failure (1499 ms puff hint vs
  1500 ms), exit 0 from the PowerShell call, `launch.txt` commit `e950bb1`,
  tree clean.
- Logs in `godot/build/qa/400/checks/` and `godot/build/qa/386/flow-400/`.

## Full suite on the committed clean tree

Ran `powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/400` on clean `e950bb1`; summary
`2026-12-18 03:44:04 UTC`; runner exit 0. Output
`godot/build/qa/400/` (76 test `*.log` files), console
`godot/build/qa/400-console.log`.

```text
suite run 2026-12-18 03:44:04 UTC
commit=e950bb127f6de6862f7d70cf06e91ba0a773611a
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recount of the 76 logs: **76 logs, 3,461 `^PASS`, 0 `^FAIL`**; console 76 `ok`
and 0 runner `FAIL`. Key logs: `version_stamp` 9/0
(`Version stamp smoke: 0 failure(s)`, all three roads `godot-alpha.11.72`),
`game_feel` 43/0, `reachability` 128/0 (`REACH327 summary: 126/126 taken, 0
failures`, 214 s), `voice_channel` 8/0 (17 s), `bridge_cross` 8/0,
`ground_sites` 50/0, `art_style` 44/0, `island_hours` 288/0.

`git status --short` was empty before and after the suite; no tracked `.uid`
file changed, and `godot/.godot/` is gitignored with no tracked files in it.

## 11.72 seal and zip hashes (before → after)

| File | sha256 (recorded before the edits and again after) | Match |
| --- | --- | --- |
| `godot/build/windows-11.72-final/SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | same |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | same |
| `godot/build/windows-11.72-final/BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` | same |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | same |

After: `sha256sum -c SHA256SUMS` in the seal folder = 19/19 OK, exit 0; seal
still 20 files; zip hash unchanged.

## Could not prove / left

- No child or human playtest; Dummy audio only; no controller, touch or ROG
  Ally run.
- No export, version bump or packed build was made; the 11.72 EXE still carries
  its pre-400 `qa_first_five.gdc` (the two harness guards apply to the next
  export; the sealed binary was only run read-only).
- No builder was run for the comment/docstring changes, so the built GLBs are
  unchanged by design and were not rebuilt or re-verified.
- `first_five.ps1` manifest left stale (details in item 7); the 47/0 report was
  checked directly against the JSON, not through that wrapper.
- `qa_386_flow` puff-hint check measured 1499 ms against its 1500 ms bar in the
  one run_flow386.ps1 test; not a required check for this piece and not a
  runtime change of 400.
- `docs/HANDOFF.md` does not exist; the repository's root `HANDOFF.md` was
  updated with the 400 checkpoint. `MISSION_STATE.md` was updated too.
