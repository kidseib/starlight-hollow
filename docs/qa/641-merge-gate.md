# Piece 641 — merges of `636-onboarding` and `models-art`, and the 124-entry gate

27 December 2026 UTC. Branch `godot-development`, main tree. No export, no
`docs/qa/build-11.112.md` build record (the gate did not pass), no fix applied,
no red rerun. `godot/VERSION` stays `godot-alpha.11.75` on both branches and in
the main tree.

## 1. Merges (into `godot-development`, in order)

| merge | branch tip | merge commit |
|---|---|---|
| 1 | `636-onboarding` `883db1f9581ed3dbe6b6d52fb857c4b4a0a1fc72` | **`324e235`** |
| 2 | `models-art` `72af23ce8942679f49c64e7baf64c6509b49d61d` | **`37595adb9a8aa20b19a2de82d3e52dc979a1e925`** |

No conflicts (`git merge-tree --write-tree` exit 0 for both). No file changed
by `636-onboarding` was changed on `godot-development` since the merge base
`4a8b82be`. `godot/VERSION` = `godot-alpha.11.75` at both tips and after both
merges. History was not rebased or rewritten. The branches were not edited.

What the merge brought in:

- **`636-onboarding`** (pieces 636 and 637): tickle reach measured from the
  child at 5.0 m (was 5.8 m from the camera) and the reach ring at 5.0 m; the
  opening prompt `Q  Take out the Leafwhisk` only while the whisk is stowed; the
  plainer guide line; the first-sign "You did it!" praise; the Words sky-lantern
  payoff point and plinth moved inside the playable rim (`starlight_lantern.gd`
  `DEST` `(-38, -38)` → `(-34, -27)`, 2.83 m inside the rim; the sky lantern
  stays at `(-38, 34, -38)`); ask/hint captions kept through a parked story
  line; payoff audio and lit-line prewarm; the ring tween built paused and
  played on the payoff; the park print taken off the payoff frame; the deferred
  payoff save (chapter 1 and chapter 2); pad, keyboard and touch zap holds that
  each work while the touch controls are up; `touch_mode` and the device words
  following the last real input; `Press Q` mapped to `Press B` / `Press ↻` on
  pad and touch. Game files changed by the merge: `godot/player/explorer.gd`,
  `godot/ui/hud.gd`, `godot/world/adventure/meadow_lantern.gd`,
  `godot/world/adventure/opening_quest.gd`,
  `godot/world/adventure/starlight_lantern.gd`, `godot/world/meadow.gd`.
  Probes updated or added: `qa_636_first_fifteen`, `qa_636_words_walk`,
  `qa_637_pad_touch_hold`, `qa_637_scan`, `qa_637_still`, `qa_637_words_rim`,
  `qa_chapter_two`, `qa_first_fifteen`, `qa_opening_loop`,
  `qa_495_first_guide`.
- **`models-art`** (piece 639): new `godot/assets/models/player.glb` (with
  `player_player448_atlas.png` and its `.import`), new
  `godot/assets/models/star_tree_alpha8.glb`, builders
  `godot/tools/build_player_639.py` and `godot/tools/build_star_tree_639.py`,
  and `godot/ASSET_CREDITS.md` (+26 lines).

Merge commit reported: **`37595adb9a8aa20b19a2de82d3e52dc979a1e925`** (second
merge; first merge `324e235`). Pushed with the evidence commit **`2e585c8`**
(`docs/qa/641`); HEAD == origin == `2e585c8b0f9c05c2d62af01836f02ea4df3a0cf7`.

## 2. New models confirmed at the merged HEAD

`docs/qa/641/scripts/glbcount.js`, `docs/qa/641/logs/glbcount.log` (GLB JSON
and index accessor counts):

| file | mesh nodes | triangles | notes |
|---|---|---|---|
| `player.glb` | 1 (`PlayerBody`) | **14,284** | 24 nodes, 1 mesh, 1 material |
| `star_tree_alpha8.glb` | **2** (`trunk` 328 + `canopy` 9,216) | **9,544** | 2 nodes, 2 meshes, 7 materials |

## 3. Headless boot at the merged HEAD (main tree)

`--headless --audio-driver Dummy --path godot --data-root=<fresh> -- --qa-build-170 --qa-no-focus-pause`
(`docs/qa/641/logs/headless-merged.log`), exit 0, 23:07:21–23:07:52 UTC:

- `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.75 renderer=forward_plus adapter= window=(0, 0)`
- `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`
- **0 ERROR lines, 0 SCRIPT ERROR lines, 0 WARNING lines**
- `STATIC263 … kept=star_tree_alpha8,…` (the tree is still kept out of the
  static merge).

## 4. Full 124-entry gate in a fresh clean clone at `2e585c8` — RED

- Clone `C:\Users\error\freebuff\build\starlight-build-11.112`
  (`git -c core.autocrlf=false -c core.eol=lf clone --shared -b
  godot-development`, `core.autocrlf=false`, `core.eol=lf` set in the clone),
  HEAD **`2e585c8b0f9c05c2d62af01836f02ea4df3a0cf7`**, `git status --porcelain`
  empty before and after the gate (12 untracked `.uid` files from the
  pre-import removed and `*.uid` added to the clone's `.git/info/exclude`;
  `docs/qa/641/logs/clone*.txt`, `gate-status-before.txt`,
  `gate-status-after.txt`).
- One run: `qa.ps1 -Godot <main toolchain 4.7.2 console> -Out
  build/qa/641-gate` in the clone, 23:12:18–23:59:32 UTC (47 min 14 s;
  `docs/qa/641/logs/gate-start-utc.txt`, `gate-end-utc.txt`,
  `gate-console.log`, `gate-exit.txt` = `1`). 124 per-test logs + summary in
  `docs/qa/641/gate/` (125 files). The clone is kept with its gate folder.

```
suite run 2026-12-27 23:59:32 UTC
commit=2e585c8b0f9c05c2d62af01836f02ea4df3a0cf7
tree=clean
entries=124
pass-lines=5075
fail-lines=0
exit=1
verdict=SUITE FAILED: 3 script(s)
```

`pass-lines=5075` equals the 637 green gate (5,075), `fail-lines=0`; the three
failures print `ERROR: FAIL:` / `HUBGUARD FAIL` / `FLOWGUARD FAIL` lines and
exit non-zero instead of `^FAIL` lines.

### 4.1 The three failing entries (not on the declared-red list)

| entry (script) | checks / failures | failing check and measured value | 637 gate (b17c561) |
|---|---|---|---|
| **`glide`** (`qa_237_glide.gd`) | 53 / **2** | `A plain jump carries 0.00 m past its apex`; `The sail carries 0.00 m past the apex against 0.00 m (0.00 m more)`. `APEX237 glide=false apex_y=1.26 start_y=-0.49 rise=1.75 from_apex=0.00 m frames=60 end_y=-0.32`; `APEX237 glide=true apex_y=1.42 start_y=-0.32 rise=1.75 from_apex=0.00 m frames=112 end_y=-0.29`; `EXTRA237 plain=0.00 m glide=0.00 m extra=0.00 m` | 53 / 0; `from_apex=4.06 m` and `10.89 m`, `extra=6.84 m` |
| **`hub_clarity`** (`qa_490_hub_guard.gd`) | 39 / **1** | `Tallybrook Falls sightline from load-in eye is clear (ray 72.0 m, clear=false)`; `HUBGUARD ARCH to=falls … ray=HIT 23.2 m at /root/SunbeamMeadow/@Node3D@78/star_tree_alpha8/@StaticBody3D@296` | 39 / 0; `ray=clear` |
| **`zone_flow`** (`qa_493_zone_flow.gd`) | 7 / **1** | `meadow spawn -> activity line has no blocker (26.6 m, 54 samples)`; `FLOWGUARD zone=meadow line=30.0 m checked=26.6 m samples=54 blocked=2 first=23.1 m at /root/SunbeamMeadow/@Node3D@78/star_tree_alpha8/@StaticBody3D@296` | 7 / 0; `blocked=0` |

No other entry failed. Per the brief the run was not repeated and no red was
rerun into a pass.

### 4.2 Diagnosis (from source and GLB dumps; not fixed, not rerun)

All three failures point at the **Star Tree collider**
(`star_tree_alpha8/@StaticBody3D@296`, built by `_add_tree_collision(star_tree,
1.45, 5.0)` in `godot/world/meadow_world.gd:580`):

- The old `star_tree_alpha8.glb` trunk mesh is centred on its own origin:
  local AABB y **−1.110 .. 1.110**, node translation
  `(0.014, 1.101, −5.217)` (`docs/qa/641/logs/tree-old-trunk.txt`).
- The new `star_tree_alpha8.glb` trunk starts at its base: local AABB y
  **0 .. 2.039**, node translation 0 (`docs/qa/641/logs/tree-new.txt`).
- `_rebase_tree_parts` (`meadow_world.gd:735–760`) seats the tree node so the
  trunk AABB bottom sits at `height_at(0, 5.4) + 0.02`. With the old centred
  trunk that put the **tree node origin** about `1.110 × 4.6 = 5.106 m` above
  the hub floor; with the new base-at-origin trunk it sits at the floor.
- `_add_tree_collision` (`meadow_world.gd:2604–2617`) adds the 1.45 m radius,
  5.0 m tall `StaticBody3D` at the tree node origin. Old world span: about
  5.13 m to 10.13 m above the floor (above the load-in eye line, so the old
  rays and the jump passed under it). New world span: about 0.02 m to 5.02 m
  above the floor — a ground-level 1.45 m cylinder at `(0, ·, 5.4)` on the hub
  axis.
- That cylinder `(0, ·, 5.4)` is where the load-in ray at eye `(0, 0, 30)`
  toward Tallybrook Falls meets it (23.15 m, log 23.2 m) and where the meadow
  spawn→activity line shape is stopped (log 23.1 m, `blocked=2`). The glide
  jump measure reads 0.00 m past the apex in both runs (same 60 / 112 frames,
  same 1.75 m rise as 637); the likely cause is the same wall, but that link
  is **not proven** (no position is logged by the glide probe).

A fix was not attempted and no probe was rerun. One candidate area: the tree
collider's height/offset relative to the new trunk origin (the collider body
is a child of the tree node, so it moved with the mesh base), or the old
trunk's centred origin.

## 5. Declared reds (sealed-EXE probes — not gate entries, not run this turn)

- `qa_first_fifteen` 21 / 7
- `qa_opening_loop`: at the bar, not headroom. Last quiet-host run on
  `5bed0a1` (`docs/qa/637/logs/opening_loop-quiet-afterjobs-run5.log`):
  `PAYOFF_FRAME max=22.99 over_budget=2 over=[23.0, 22.8] samples=631`
  (payoff frame 22.99 ms at game clock 86.55; second lit frame 22.76 ms at
  87.14) against the 22.2 ms bar, with ordinary frames in the same run at
  22.68 and 23.68 ms. Lead's call: at-bar, not headroom; the ring/base-frame
  split is deferred. Its two projection lines and any budget line stay red.
- `qa_331_perf` 7 / 1
- `qa_331_stills` 24 / 1
- `qa_356_cove_check` 90 / 1

Not run: `scripts/probes.sh` and any sealed probe (no 11.112 EXE exists).

## 6. Pad and touch hold probe (from 637, not rerun this turn)

`qa_637_pad_touch_hold` (windowed, D3D12 1200x690, Dummy audio;
`docs/qa/637/logs/pad_touch_hold-run1.log`, 22:57:47 UTC): **30 checks,
0 failures, 16 s**. Pad X, a touch on the drawn zap control, and key E each
set the shared zap input, keep the hold climbing to 1.00, pay the chapter-2
lantern, write `meadow-return-lit` and reach the disk checkpoint; the words
follow the device (`hold X`, `hold ✦`, `hold E`); one key press after a touch
returns keyboard and mouse words. The events were **injected input** — no real
controller and no real finger. The host reports `touchscreen=false`
(`HOLD637_BOOT touch_mode=false touchscreen=false mobile=false`), so the
touchscreen-host boot was **simulated** by setting `touch_mode = true`, not
observed on touch hardware. `qa_637_pad_touch_hold` is not a gate entry.

## 7. Not done / not proven

- No export, PACK check, boots of a built EXE, stills, seal, ally zip or
  Desktop change. No `docs/qa/build-11.112.md` build record: the gate did not
  pass and the build comes after the gate passes.
- No fix for the three reds and no gate rerun.
- No human play, no real controller or touch, no ROG Ally run, fps not
  measured on the handheld, the frame split deferred.
- The `glide` link to the tree collider is a diagnosis, not a measured proof.
- 640 audit's must-fix list beyond the pad/touch holds (chapter-2 payoff sync
  save, sticky device words after touch, the two `Press Q` captions) is not
  addressed in this turn; two of them (chapter-2 save defer, device words,
  `Press Q`) are in `636-onboarding` (`5bed0a1`), the frame item is deferred.
- The main tree still holds the 4 old untracked `.uid` probe files and the
  new untracked `.uid` files generated by the headless import (left alone);
  their 6 tracked `.import` files are unchanged in content (`git diff` empty;
  only CRLF worktree line endings).

## 8. State

- Main repo `godot-development`: HEAD == origin == `2e585c8` (merges
  `324e235`, `37595ad`; evidence `2e585c8`) plus this record commit, pushed.
- Clone `C:\Users\error\freebuff\build\starlight-build-11.112` kept at
  `2e585c8` clean with `godot/build/qa/641-gate` (125 files).
- **Next:** decide on the three reds (Star Tree collider from the new trunk
  origin); fix, then a fresh clean clone and the full gate again; build only
  after the gate passes.
