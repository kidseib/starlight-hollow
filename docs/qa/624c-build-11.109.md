# Piece 624c — `godot-alpha.11.109` built, sealed and delivered

27 December 2026. Branch `godot-development`, start HEAD
`79b8189a8715e5f641713d2869072d7b4d5a028f` (piece 624b, the three red fixes),
tree clean and level with origin. `godot/VERSION` in the main repo stayed
`godot-alpha.11.75` before and after (the stamp exists only in the export clone;
nothing was pushed from the clone). No game code, test, pin, tolerance, ceiling,
save or allowlist was changed in this piece.

**STATUS: DELIVERED.** `godot-alpha.11.109` is on the Desktop as
`C:\Users\error\Desktop\StarlightHollow-11.109-2026-12-26` (30 files,
216,140,520 bytes, `SHA256SUMS` 29/29 OK, seal check exit 0) with
`StarlightHollow-ally-11.109.zip` beside it. `StarlightHollow-11.108-2026-12-26`
was moved off the Desktop (kept at
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-11.108-2026-12-26`,
not deleted). Ally zips 11.94–11.109 stay on the Desktop. Gate suite
**124 / 5,074 / 0, exit 0, SUITE PASSED** on `tree=clean` at the stamped commit
`c1491fea0a6a16e53fd2cb70f2eeee8b8834a255`.

## 1. Clone, stamp and pre-import

- Fresh local clone `C:\Users\error\freebuff\build\starlight-build-11.109`,
  `git -c core.autocrlf=false -c core.eol=lf clone --shared`, branch
  `godot-development`, HEAD **`79b8189a8715e5f641713d2869072d7b4d5a028f`**,
  `godot/VERSION` = `godot-alpha.11.75`, status empty
  (`docs/qa/624c/logs/clone.log`, `clone-head.txt`, `clone-state-before.txt`).
  Harness note: a first clone attempt (05:45 UTC) did not pass
  `core.autocrlf=false` to `clone`; the checkout came out CRLF, the whole-file
  line-ending diff showed in the stamp commit, and the `sed` version edit did
  not match. Nothing ran from it: the clone was deleted (`rm -rf`) and re-made
  with the flags above before any gate entry started (gate start 05:51:35 UTC).
- Local stamp commit (not pushed):
  **`c1491fea0a6a16e53fd2cb70f2eeee8b8834a255`** (`logs/stamp-sha.txt`) =
  `79b8189` + `godot/VERSION` = `godot-alpha.11.109` and `godot/project.godot`
  `config/version="godot-alpha.11.109"`. Two files, two lines
  (`logs/stamp-stat.txt`, `logs/stamp.diff`: 2 files changed, 2 insertions(+),
  2 deletions(-)).
- Pre-import `--headless --path godot --import` in the clone, exit 0
  (`logs/preimport.log`), then `git reset --hard HEAD`.
- **Three untracked import artifacts** were generated:
  `godot/tools/qa/qa_617_stills.gd.uid`, `godot/tools/qa/qa_623_stills.gd.uid`,
  `godot/tools/qa/qa_623d_pickups.gd.uid` (`logs/clone-untracked.txt`). Removed
  and added to the clone's local `.git/info/exclude`.
  `git status --porcelain` in the clone: **empty before the gate**
  (`logs/gate-status-before.txt`) and **empty after the gate**
  (`logs/gate-status-after.txt`).

## 2. Gate suite (stamped tree `c1491fea`)

One run, `qa.ps1 -Godot <main toolchain 4.7.2 console> -Out build/qa/624c-gate`
in the clone (`logs/gate-start-utc.txt` 05:51:35 UTC, includes the runner's
import; `logs/gate-end-utc.txt` 06:37:18 UTC — 45 min 43 s; console
`logs/gate-console.log`). All 124 per-test logs + summary kept in
`docs/qa/624c/gate/` (125 files):

```
suite run 2026-12-27 06:37:18 UTC
commit=c1491fea0a6a16e53fd2cb70f2eeee8b8834a255
tree=clean
entries=124
pass-lines=5074
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**Counts recounted from the 124 kept logs:** 124 `*.log` files, **5,074 `^PASS`
lines**, **0 `^FAIL` lines** (11.108 gate: 5,074 / 0 / exit 0). `git status
--porcelain` in the clone: empty (0 B) before and after the gate.

**ERROR lines:** 16 of the 124 kept gate logs hold `^ERROR` lines; 12 of
those hold the exit-time `resources still in use at exit` message (`collision`,
`collision_audit`, `facing`, `hollow_chapter`, `honey_personality`,
`input_remap`, `lesson_conversion`, `loading_splash`, `movement`,
`movement_feel`, `opening_quiet`, `parent_gate`), and 19 of the 124 hold the
`ObjectDB instances were leaked at exit` WARNING (the same 12 plus 7 others).
These are gate test logs that print those messages at exit; there is no
separate leak log in the repo. 11.108 gate: 15 / 11 / 17. Same known classes as
11.108: `guard_fixture` (deliberate; the only log with a SCRIPT ERROR line),
`island_hours` (deliberate `LandmarkArt: KINDS.book must declare rotor_rest`
red checks), `storage_paths` (planned read-only `Could not create directory`),
`meadow_route` (`Condition "p.d == 0" is true`). 0 failures, exit 0.

**The three 624 reds are green on this tree:**

| entry | 624 gate (`55f8d7f`) | 624c gate (`c1491fe`) | reading |
|---|---|---|---|
| `first_sixty` | 22 PASS, 1 fail (6.0/min) | exit 0, **23 PASS, 0 failures** | `FIRST_SIXTY: seconds=60.00 frames=3600 reached=39/40 interactions=33 per_minute=33.0 max_gap=4.4` |
| `third_person` | 52 PASS, 1 fail | exit 0, **53 checks, 0 failures** | `STEEP up look=1.2509 hit=@StaticBody3D@2051 target=@StaticBody3D@2051 stand=(0.0, -0.58939, 10.4) at=(0.0, 15.95241, 5.4)` |
| `quest_campaign` | 31 PASS, 5 fail, SCRIPT ERROR abort | exit 0, **214 PASS, 0 failures** | `PASS: Planting the Grove Seed opens the next region`, `PASS: The adventure earns the campaign star for grove`, `PASS: Arch to falls is awake`, `PASS: Normal arch travel reaches falls`, `PASS: Quest is present after normal travel to falls`, `Quest campaign smoke: 0 failure(s)` |

Other gate readings: `version_stamp` 9 PASS / 0 failures (`godot/VERSION reads
and is not empty (godot-alpha.11.109)`, `VERSION and project.godot agree`,
`VERSION and the running engine agree`); `island_hours` 290 PASS / 0 failures;
`windperch611` 40/0; `exit_audio` 3/0.

## 3. Export, PACK guard, EXE, BUILD.txt

`build.ps1 -Godot <main toolchain console> -Gate build/qa/624c-gate -Out
build/windows-11.109-final -Transcript <clone>\godot\build\qa\624c\export.log`,
exit 0 (`logs/export-start.txt` 06:37:31 UTC, `logs/export-end.txt` 06:38:23
UTC). Full console `logs/export-console.log`; transcript `logs/export.log`
(= `logs/build.log` in the seal):

- `GATE OK  commit=c1491fea0a6a16e53fd2cb70f2eeee8b8834a255 entries=124 pass-lines=5074 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0` (2,250 / 2,250 / 0 / 0 / 0)
- `Built ...\StarlightHollow.exe (208,858,480 bytes) godot-alpha.11.109`
- **EXE: 208,858,480 bytes**, SHA-256
  **`ded96ed2856fe0e527c5c994073dd1773eb4b9ca741094b45cb449a56b7b708a`**
  (11.108: 208,856,144 bytes, `0b459208…774e98`; **+2,336 bytes**, different hash).
- **`BUILD.txt`:** `godot-alpha.11.109` / `StarlightHollow.exe` /
  `208858480 bytes` / `2026-12-27 06:38 UTC`.

## 4. Boots of the stamped EXE (`docs/qa/624c/logs/`)

Fresh copy of the stamp folder and a fresh data root for **every** run; cache
state read from the run's own `dataroot/data/cache` (`logs/boots-console.log`).
Audio driver was **Dummy** on all three runs.

| boot | exit | result | cache | stderr |
|---|---|---|---|---|
| Headless | 0 (27 s) | `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`, 0 ERROR, 0 SCRIPT ERROR, `version=godot-alpha.11.109` | `cache_before=absent` / `cache_after=present` | 0 B |
| Windowed D3D12 `--resolution 1200x690` | 0 (50 s) | `BUILD170_EXPORT ok=true checks=38 failures=0`, window `(1200, 690)`, adapter `AMD Radeon Graphics`, 9 stills at 1200x690, 0 ERROR, 0 SCRIPT ERROR | `cache_before=absent` / `cache_after=present` | 0 B |
| GL fallback (`opengl3`, `gl_compatibility`, `--qa-start294 --qa-tag=gl`) | 0 (48 s) | one GL run: `START294 summary tag=gl first_frame_ms=42278 enter_ms=42785 control_ms=-1 veil_ms=-1 frames=193 mean_dt_ms=196.66 worst_dt_ms=35044.13 lum_frames=0 near_black=0 first_lum_ms=-1 first_lit_ms=-1 first_lit_mean=-1.00`, `START294 end`, 0 ERROR, 0 SCRIPT ERROR | `cache_before=absent` / `cache_after=present` | 0 B |

The kept boot logs are `docs/qa/624c/logs/headless.log`,
`docs/qa/624c/logs/window.log` and `docs/qa/624c/logs/gl-fallback.log`, with
the 0 B stderr files `headless-stderr.log`, `window-stderr.log` and
`gl-fallback-stderr.log`. `docs/qa/624c/logs/gl-fallback.log` is the log of the
one GL run; no per-attempt GL log is kept in this repo and none is cited here
(earlier records named a `logs/gl-attempt1.log`; it does not exist in this
tree). The exit codes and the seconds in the table (27 s, 50 s, 48 s) are the
runner wall times in `docs/qa/624c/logs/boots-console.log` (`exit=` and
`sec=`). The measured GL timings are the probe's own stamps in the kept
`gl-fallback.log`: `first_frame_ms=42278` (42.278 s) and `enter_ms=42785`
(42.785 s). **Measured difference from 11.108:** the GL
fallback reached `control_ms=-1` and `veil_ms=-1` with `frames=193` (11.108,
from `docs/qa/622/logs/gl-fallback.log`: `control_ms=40199`, `veil_ms=2546`,
`frames=538`); the run still printed
`START294 end`, 0 ERROR lines and exit 0. Not diagnosed. The windowed boot ran
at the 1200x690 resolution asked for in this piece, so the 9 boot stills in the
seal are **1200x690** (11.108: 1920x1050); that is why the seal folder is
8,982,380 bytes smaller than 11.108 while the EXE is 2,336 bytes larger.

## 5. Seal, SHA256SUMS, Desktop and ally zip

- Stamp folder `godot/build/windows-11.109-final`: **30 files, 216,140,520
  bytes** (11.108: 225,122,900). Top level 9 (with `BUILD-NOTES.md`),
  `licenses/` 7, `logs/` 5 (`build.log`, `headless.log`, `window.log`,
  `gl-fallback.log`, `suite-summary.txt`), `stills/` 9 (at 1200x690).
  `START-HERE.txt`, `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md` copied
  unchanged from `godot/releases/`.
- **`SHA256SUMS`: 29 lines over the 29 files besides itself.** `sha256sum -c`
  exit 0, **29/29 OK** on the stamp and on the Desktop copy
  (`logs/sha-check-stamp.log`, `logs/sha-check-desktop.log`).
- **Seal check (`seal_check.ps1 -Seal`): exit 0** on the stamp and on the
  Desktop folder; `SEAL LOGS OK: headless, windowed, fallback, build console
  and the gate summary are all present`; headless.log `ERROR=0 SCRIPT
  ERROR=0`; build.log `GATE OK=1 Built=1` (`logs/seal-console.log`,
  `logs/verify-desktop.log`).
- **Desktop folder** `C:\Users\error\Desktop\StarlightHollow-11.109-2026-12-26`:
  30 files, 216,140,520 bytes (= stamp); EXE 208,858,480 bytes, SHA-256
  `ded96ed2…b7b708a` equal to the stamp; `BUILD.txt` `godot-alpha.11.109` /
  `2026-12-27 06:38 UTC`; seal check exit 0.
- **Ally zip** `C:\Users\error\Desktop\StarlightHollow-ally-11.109.zip` (whole
  Desktop folder, forward-slash entries only): **139,832,606 bytes**, SHA-256
  **`50d1e5009cc38b6e8e91b6676120b135483e2b06e5ef54122bc63c05d8710bf1`**,
  **entries 30, backslashes 0, dir entries 0**, `unzip -t` exit 0 ("No errors
  detected"); unzipped to scratch: 30 files, `sha256sum -c` **29/29 OK**
  (`logs/zip-console.log`, `logs/zip-hash.txt`, `logs/zip-test.log`,
  `logs/sha-check-unzip.log`).
  Harness note (scratch zip script only): the first zip run failed because the
  scratch PowerShell script reused the parameter name as a local variable
  (`$Zip` / `$zip` are the same variable in PowerShell); it wrote no valid
  zip. Fixed in the scratch script and the zip was re-made and re-checked; the
  Desktop folder itself had already passed its 29/29 check and seal check.
- **Old folder moved, not deleted, not in Documents:**
  `StarlightHollow-11.108-2026-12-26` is now at
  `C:\Users\error\freebuff\build\old-builds\StarlightHollow-11.108-2026-12-26`
  (beside the kept 11.103–11.107 folders). `StarlightHollow-ally-11.108.zip`
  stays on the Desktop. The Desktop now holds one playable build (11.109) and
  ally zips 11.94–11.109.

## 6. Delta since 11.108 (`db6f6c46..79b8189`)

Commits: `dc1362f` (623 measure, docs only), `b612234` (623b), `89fc80e`
(623c), `0e6fbc4` (docs: correct the 622 record, drop 11 duplicate 619
stills), `f663db6` (623d pickup 28 nudge + probe), `55f8d7f` (623d record),
`53d686f` + `3cb2f98` (624 stop record), `79b8189` (624b red fixes).
**No GLB changed and no `src/world/puzzleArt.js` change; triangle counts
unchanged.** No change to `godot/assets`, `godot/tests`,
`godot/tools/qa/run_suite.sh` or `pack_allowlist.txt` (2,250 rows; suite 124
entries). 13 code/tool files changed:

| file | lines | piece / what |
|---|---|---|
| `godot/world/meadow_world.gd` | 93 (+64/−29) | 623b: `STAR_TREE_Z := 5.4` (was 4.0) — Sun Tree node, collider, glow orb (z 7.05), rune disc, trunk light (z 7.4), roots, patches, limbs, HoneyNest (z 7.0), face, crown, festival lights move +1.4 m north; east hanging vines i=3..5 shortened to 1.20 / 1.25 / 1.30 m; crest mast 2.55 -> 7.15 m (+4.60 m; crest bar at `mast_at + 7.10`, flags +6.65, streamers +5.95, crest top +7.55); tree face at `bark.end.z - 0.26` (was − 0.10, 0.16 m closer). 623c: `const SPIRE_AT := Vector3(4.6, 0.0, -1.4)` (was fixed (5.05, 0.25)); market lantern spire built at `SPIRE_AT` |
| `godot/world/fun_pass.gd` | 106 (+90/−16) | 623d: `ROUTE_NUDGE := {28: 2.0}`, `_along_route(i, metres)`, applied in `_build_pickups`. 624b: `_approach_clear` in `_clear_of_props` (candidates reachable from the previous route point without meeting a solid first, old search as fallback) |
| `godot/world/meadow.gd` | 27 (+16/−11) | 623b: moved Sun Tree anchors (spawn/guide/motes/star wake points). 624b: Star Seed `star_reward.position` z 9.6 -> 11.0 (`_ground_at(0, 11.0)`) and guide fallback navigation (0, 0, 9.6) -> (0, 0, 11.0) |
| `godot/world/adventure/tree_workshop.gd` | 9 (+6/−3) | 623b: TreeWorkshop base and hung ornaments move with the tree |
| `godot/world/intro_cinematic.gd` | 4 (+2/−2) | 623b: intro TITLE_LOOK / REVEAL_LOOK z 4.0 -> 5.4 |
| `godot/world/storybook_scenery.gd` | 2 (+1/−1) | 623b: meadow fireflies z 4.0 -> 5.4 |
| `godot/world/adventure/opening_quest.gd` | 2 (+1/−1) | 623b: fallback position / `current_position()` (0, 0, 4) -> (0, 0, 5.4) |
| `godot/world/adventure/content.json` | 2 (+1/−1) | 623b: opening marker `meadow-sunbeam-root` `[0,0,4]` -> `[0,0,5.4]` |
| `godot/tools/qa/qa_372_market_check.gd` | 30 (+25/−5) | 623c: mirrors `SPIRE_AT`; `ARRIVAL_HIDDEN_PICKUPS := ["pickup27"]`; checks 95 -> 94 |
| `godot/tools/qa/qa_553_d29_star_seed.gd` | 13 (+9/−4) | 624b: hook look-at, hook stance, part 2 stance and aim point moved +1.4 m in z with the seed (same 19 checks) |
| `godot/tools/qa/qa_third_person.gd` | 8 (+7/−1) | 624b: up-look stand z 9.0 -> 10.4 (same check, same 0.01 rad tolerance) |
| `godot/tools/qa/qa_623_stills.gd` | 438 (+438/−0) | 623b/c: evidence-only stills probe (not in the suite) |
| `godot/tools/qa/qa_623d_pickups.gd` | 444 (+444/−0) | 623d: pickup probe FLOOR / CLEAR / REACH / SEE over the 40 meadow pickups (not in the suite) |

Docs/evidence in the range (not code): `docs/qa/623/`, `623b/`, `623c/`,
`623d/`, `docs/qa/623-look-pass.md`, `docs/qa/623d-pickup-check.md`,
`docs/qa/624-build-11.109.md` + `docs/qa/624/`, `docs/qa/624b-red-fixes.md` +
`docs/qa/624b/`.

## 7. Stills viewed

All stills below were opened and viewed by the agent (760 px previews; crops
with the repo's `shot-crop.ps1` 2x/4x). **No person has seen them.**

### 1920x1050 sealed-EXE stills (`docs/qa/624c/stills/`, 9; window 1280x720, script resizes)

Captured by console 4.7.2 host with `--main-pack <Desktop 11.109 EXE>`:
`qa_621_stills` (`S621_17006=1`, `S621_PREFIX=624c`), `qa_623_stills`
(`S623_PREFIX=624c`, `S623_SHOTS=bridge,spawn,archpath,tree15,market`) and
scratch `qa_624c_stills` (same harness; pavilion and pickup 6 stands). Each
run exit 0, 1 check / 0 failures, 0 B stderr (`docs/qa/624c/probes/stills-*.log`).

- `624c-170-06.png` — **the 170-06 boot camera**: child at (21, -1, 2) facing
  the hub. The "Pebblecount / Cove" plate **reads whole** (no trunk, leaf or
  lantern in front of the text), the market lantern mast stands in the gap
  between the two plates, and "Letterleaf / Grove" reads whole at right; the
  leafy Sun Tree is left of the mast, stalls at the far left. 2x crop of both
  plates: "Pebblecount" / "Cove" and "Letterleaf" / "Grove" whole with frame
  margins; 4x crop on the Cove plate and mast: the tassels stop before the
  text and the mast is outside both plates. **Net-effect check passed: the
  170-06 sign view reads "Pebblecount" and "Cove" whole.**
- `624c-170-09-bridge.png` — bridge-deck view: **"Letterleaf / Grove" reads
  whole** with clear margins (2x crop: both words whole, a tiny light mote
  sits on the "a" of Letterleaf but the word reads); the "Pebblecount / Cove"
  plate at top-left has its first line cut by the frame top ("Cove" reads) —
  the known still-framing issue, not a plate change.
- `624c-arrival-spawn.png` — spawn chase camera: "Pebblecount / Cove" reads
  whole (2x crop), "Letterleaf / Grove" reads whole (a bright mote passes in
  front of the "l", the word reads), "Storysong / Glade" and "Pattern / Peaks"
  read whole (2x crop). The "Lantern / Hollow" plate does **not** read whole:
  the blue-roofed pavilion roof peak and its orange finial stand in front of
  the first letters of "Hollow" (3x crop: "Lantern" reads whole, "Hollow"
  reads only "…llow"). That is still framing of the pavilion roof, not an art
  change; the plate is not proven to read whole from this camera.
- `624c-cove-arch-path.png` — Cove arch from the worn path at 1.5 m eye
  height: both plates read whole ("Pebblecount / Cove" over its arch, "Letterleaf
  / Grove" at right); 2x/4x crops: the arch top and its keystone touch the
  bottom of "Cove" (the letters read whole) — nothing clipped.
- `624c-sun-tree-path-1p5m.png` — Sun Tree from the worn path at 1.5 m: the
  trunk with its face, the Tree Workshop ornament board at right, the raised
  crest mast with the golden bud above the leafy crown, the "…erleaf / …ove"
  arch plate behind the tree at left; clean, no missing mesh.
- `624c-market-lane-1p5m.png` — market lane at 1.5 m looking at the spire at
  (4.6, -1.4): Sun Tree trunk at left, stalls and awning; the market lantern
  spire stands behind the stalls near the centre of the frame, with only its
  teal lantern head and golden sun finial showing above the stall awning and
  its shaft behind the awning and posts. It is not at the right: the
  blue-roofed pavilion sits at the right edge. The "Lantern / …low" plate is
  partly behind the stall awning and a post ("Lantern" reads whole, the first
  letters of "Hollow" are hidden; same lane framing as before, not one of the
  changed plates); clean.
- `624c-pickup6-1p5m.png` — looking at FunPickup 6 from the clearing
  beside the pavilion: the big glowing orb sits on open grass in front of the
  blue-roofed pavilion (VillageStall2); 2x crop: the orb stands beside the
  pavilion counter with clear ground in front and no post between; "Tallybrook
  Falls" at right, "Pebblecount / Cove" far left.
- `624c-pavilion-east-1p5m.png` — the blue-roofed pavilion from the east:
  counter, posts, produce and awning; "Letterleaf" plate behind; clean.
- `624c-pavilion-lane-1p5m.png` — the pavilion from the north lane: pavilion
  mid-frame behind a tree trunk, "Storysong Glade" reads whole, "Pattern
  Peaks" partly behind a post, orbs glowing at right; clean.

### Boot stills of the stamped EXE (`stills/` in the seal, 9, 1200x690)

- `170-01-meadow-pads-sign.png` — "Sunbeam Meadow" sign, both green wind pads,
  Sun Clock left, gate and stalls behind; clean.
- `170-02-meadow-sun-wheel-air.png` — child lifted above the pads, sun wheel
  left, sun gate and shelf behind; clean.
- `170-03-falls-wide.png` — Falls wide view: child at the "ALMOST" bench, mill
  wheel right, lesson stand, pool and hillside; clean.
- `170-04-words-dusk.png` — Words at dusk: festival arch with the sun, coloured
  path, lanterns, pink sky; clean.
- `170-05-words-night.png` — Words at night: dark blue sky, moon top-right,
  lantern arch and glowing path; clean.
- `170-06-meadow-arrival.png` — **Meadow arrival: "Pebblecount / Cove" and
  "Letterleaf / Grove" both read whole**; the market lantern mast stands in
  the gap between the plates; leafy Sun Tree left of the mast, stalls far
  left. (In 11.108 this still showed only "…blec…" / "Co…".)
- `170-07-market-path.png` — market path with totem pole and banners, stalls,
  Sun Tree trunk at right, crest visible at top right; clean.
- `170-08-market-close.png` — "Storysong Glad…" clipped at the right frame
  edge, "Pattern Peaks" whole, "Brook Falls" at the left edge; stalls with
  fruit and the child; the known still-framing clipping only.
- `170-09-bridge-lantern-lit.png` — "Letterleaf / Grove" reads whole; the
  "Pebblecount" line is cut by the frame top ("Cove" reads) — known framing.

## 8. Sealed-EXE probe suite

All runs use the sealed Desktop 11.109 EXE as `--main-pack` in the 4.7.2
console engine (601 protocol: `--audio-driver Dummy --qa-no-focus-pause
--data-root=<fresh scratch> --script <scratch copy> -- <out>`; the copy only
rewrites `extends "res://tools/qa/qa_base.gd"` to `extends "qa_base.gd"`, with
`qa_base.gd` beside it), one at a time, windowed `--windowed
--rendering-driver d3d12 --resolution 1280x720 --position 0,0` or `--headless`.
Logs in `docs/qa/624c/probes/` (per-probe `.log` and `-stderr.log`,
`probe-runs.txt`). **20 probe runs + 3 stills runs.**

| probe | mode | checks / failures | exit | stderr | red mark | note |
|---|---|---|---|---|---|---|
| `qa_490_hub_guard` (hub) | headless | **39 / 0** | 0 | 0 B | green | |
| `qa_553_d29_star_seed` | headless | **19 / 0** | 0 | 0 B | green | seed plant, hook and plain-scenery rays |
| `qa_611_windperch` | windowed | **42 / 0** | 0 | 0 B | green | |
| `qa_372_market_check` | windowed | **94 / 1** | 1 | 478 B | **HEAD** | the one failure is `FAIL: MarketLanternSpire adds no collider, Area3D, ZapTarget, light or script` — same single failure as 624b at HEAD (check added in 623c; 11.108 had no such check). All other 93 pass: arrival camera blocks exactly `["pickup27"]`, hub camera 0 of 76, walk lane worst 0.633 m, spire axis min 3.640 m, 0 solid hits |
| `qa_623d_pickups` | windowed | **1 / 0** (40 pickup rows) | 0 | 0 B | green | 40/40 rows measured, 0 FAIL rows: pickup 6 base (12.782, -0.072, 9.811), floor `GroundCollision`, foot gap -0.000, reach 0.98, **see 65.3 %**; pickup 28 (-16.525, -0.818, 2.286) see 32.0 % (min); max reach 1.12 m (pickup 39); 32 rows walk/crouch=true, 8 airborne rows walk=false |
| `qa_feel` | windowed | **13 / 0** | 0 | 0 B | green | |
| `qa_579_aim_quest_objects` (aim) | windowed | **21 / 0** | 0 | 0 B | green | |
| `qa_579_vines_pointer` (vines) | windowed | **12 / 0** | 0 | 0 B | green | |
| `qa_599_closing_card` (closing) | windowed | **23 / 0** | 0 | 0 B | green | |
| `qa_599_desktop_menus` (menus) | windowed | **23 / 0** | 0 | 0 B | green | |
| `qa_574_a5_seed_aim_redirect` (extra) | windowed | **11 / 0** | 0 | 0 B | green | named seed aim |
| `qa_541_cam_occluders` | windowed | **11 / 0** | 0 | 0 B | green | 94 s (probe log; runner wall 97 s in `probe-runs.txt`) |
| `qa_534_whisk_clicks` (extra) | windowed | **59 / 0** | 0 | 0 B | green | seed target clicks |
| `qa_327_reach` (reach) | headless | **128 / 0** | 0 | 0 B | green | 220 s (probe log; runner wall 222 s in `probe-runs.txt`) |
| `island_hours_smoke` | headless | **290 PASS / 0 failures** | 0 | 1414 B | green | stderr is the deliberate `LandmarkArt: KINDS.book must declare rotor_rest` line (same as the gate log) |
| `qa_first_fifteen` | windowed | **21 / 7** | 1 | 3791 B | **HEAD** | same as 11.108 (21/7) |
| `qa_opening_loop` | windowed | **7 / 2** | 1 | 1002 B | **HEAD** | same as 11.108 (7/2) |
| `qa_331_perf` | windowed | **7 / 1** | 1 | 453 B | **HEAD** | same as 11.108 (7/1) |
| `qa_331_stills` | windowed | **24 / 1** | 1 | 655 B | **HEAD** | same as 11.108 (24/1) |
| `qa_356_cove_check` | windowed | **90 / 1** | 1 | 437 B | **HEAD** | same as 11.108 (90/1) |
| stills ×3 (`qa_621_stills`, `qa_623_stills`, `qa_624c_stills`) | windowed | **1 / 0** each | 0 | 0 B | green | evidence stills (§7) |

**Totals:** 13 green probes (402 checks, 0 failures) + `island_hours_smoke`
(290 PASS, 0 failures) + 3 green stills runs (3 checks) = **17 green runs**;
6 red runs (243 checks, 13 failures): `qa_372_market_check` (HEAD red, 1) and
the five known reds (12) — **0 new red**. Every green run wrote 0 B stderr
except `island_hours_smoke` (1414 B, deliberate `LandmarkArt` ERROR line).
Checks are counted as each probe reports them.

## 9. What the three 624b fixes do in this build

- **Star Seed plant and Falls arch.** On the stamped tree the gate's
  `quest_campaign` reads **214 PASS / 0 failures** (it failed with 31 PASS and
  an abort in the 624 gate): `Planting the Grove Seed opens the next region`,
  `The adventure earns the campaign star for grove`, `Arch to falls is awake`,
  `Normal arch travel reaches falls` and `Quest is present after normal travel
  to falls` all PASS, and the test walks into Falls. The gate ran on the
  stamped clone tree that the EXE packs (commit `c1491fea` = the gate
  `commit=`), not inside the EXE process. In the sealed EXE, the probes around
  the seed read green: `qa_553_d29_star_seed` 19/0 (one press plants the seed
  and the target resolves through the hook and plain scenery),
  `qa_574_a5_seed_aim_redirect` 11/0, `qa_534_whisk_clicks` 59/0, aim 21/0.
  **Seed plant and Falls arch work by these checks.**
- **`FunPickup6` and the opening route.** The sealed `qa_623d_pickups` measures
  pickup 6 at the open-clearing spot (12.782, -0.072, 9.811) with
  `GroundCollision` below, foot gap -0.000, reach 0.98 m and 65.3 % visible
  around the orb (no post in the line, see the 624c pickup 6 still); the gate's
  `first_sixty` reads **33.0 interactions/min, 39/40 reached, max gap 4.4,
  23 PASS** (was 6.0/min, 6/40). The known-red `qa_first_fifteen` stays at
  its 11.108 count (21/7), untouched.
- **`third_person` up-look.** Gate only: 53 checks / 0 failures, look 1.2509
  rad from stand (0, 10.4), same thresholds.

## 10. Not proven

- **No hand play on 11.109.** All proof is the gate, the boots, the sealed
  probes and the stills, with injected input or a scripted camera. No person
  played 11.109.
- **No ROG Ally run and no son play test.** The ally zip was verified as an
  archive only (30 entries, 29/29 hashes after unzip).
- **No real gamepad and no real touch screen used by a person.** The pad/touch
  guards are the gate's and the sealed probes' only.
- **Dummy audio only.** No real audio device was used.
- **No frame-rate measurement or frame table** in this piece; no fps claim is
  made against 11.108.
- **No person has viewed the stills.** The agent viewed the 9 boot stills and
  the 9 sealed 1920x1050 stills plus 8 crops (§7); all other crops and previews
  were scratch and are deleted.
- **The five known red probes stay red** (`qa_first_fifteen` 21/7,
  `qa_opening_loop` 7/2, `qa_331_perf` 7/1, `qa_331_stills` 24/1,
  `qa_356_cove_check` 90/1) and were not fixed here. `qa_372_market_check`
  keeps its one HEAD failure (collider-count rule), untouched.
- **The gate's `quest_campaign` plant and Falls travel ran on the stamped
  clone tree, not inside the exported EXE**; no sealed `qa_complete_campaign`
  was run in this piece.
- **GL fallback ended at `control_ms=-1 veil_ms=-1 frames=193`** (11.108:
  `frames=538`), with 0 ERROR lines, `START294 end` and exit 0; the cause is
  not diagnosed.
- **The boot stills are 1200x690**, not the 1920x1050 of 11.108, because the
  windowed boot ran at the 1200x690 resolution asked for in this piece.
- **The `170-09` still framing** still cuts the first line of the
  "Pebblecount / Cove" plate at the top-left edge (camera framing, unchanged
  from 11.108); `170-08` still clips "Storysong Glad…" at the right edge.
- **Android is untested**; Windows-first.

## 11. State

- Main repo, `godot-development`: start `79b8189` (no game code changed in this
  piece), then this record, `docs/qa/624c/` (`gate/` 124 logs + summary,
  `logs/`, `probes/`, `stills/` 9 PNGs) and the `MISSION_STATE.md` /
  `HANDOFF.md` checkpoint lines, committed and pushed (docs only). HEAD =
  origin after the push; tree clean.
- Clone only (not pushed, deleted after the record):
  `c1491fea0a6a16e53fd2cb70f2eeee8b8834a255`; clone
  `C:\Users\error\freebuff\build\starlight-build-11.109` deleted.
- `godot/VERSION` in the main repo remains `godot-alpha.11.75`.
- Scratch `C:\Users\error\freebuff\build\qa\624c` deleted; no StarlightHollow
  or Godot process left running.
- Desktop: `StarlightHollow-11.109-2026-12-26` and ally zips 11.94–11.109.
  Old 11.108 folder kept at
  `C:\Users\error\freebuff\build\old-builds\StarlightHollow-11.108-2026-12-26`
  (with 11.103–11.107).
