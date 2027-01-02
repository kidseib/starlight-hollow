# 747 audit: build godot-alpha.11.130

Read-only audit of build 11.130 (piece 746). Date 2027-01-02, branch `godot-development`.
State audited: HEAD = origin = `ab1d88c823026308035185ffca036e885e4f4a0b`
(`9bbecb0` 745 audit, `e9e1fc7` record fixes, `37c8ec6` VERSION bump, `ab1d88c` build record).
Tracked tree clean before and after.

Method: I made every run below myself, in a clean clone of `ab1d88c` at
`C:\Users\error\freebuff\build\747-clone` (`git clone --shared`, `core.autocrlf=false`,
`--import` headless exit 0, tracked tree clean before and after). My script is
`docs/qa/747/scripts/run-747.sh`; all my logs are in `docs/qa/747/logs/` (untracked, like
the other audit logs). I did not edit the build, the stamp, the Desktop, the zip or any
product file, and I did not rebuild anything. Boots and the packed probe ran on copies of
the Desktop folder in `build/747-run/`.

## Verdict: NO-GO (narrow: the record is false on three carried open items; the build, sums, gate, boots, probes and pins all check out)

The shipped folder matches its sums. The gate suite really ran and passed on `37c8ec6`
(128 / 5426 / 0 / exit 0 / wall 3456 s). The EXE, the zip, the boots, the stills, the
record fixes and the product delta all check out. One group of claims in the record
`docs/qa/746-build-11.130.md` (line 138, "What is not proven", "Open items carried") is
false for 11.130 because it was copied from the 11.129 record and 742 has since changed
the facts:

1. "the raised hoop has no collider (700)" - false. Since 742 the Grove `StandRing`
   holds 24 unlit + 24 lit hoop boxes (`godot/world/roll_stand.gd`; 744 kept all 48; 742
   record section 4 measured landing on the hoop: `hoop_land_unlit` rests at y 2.27,
   `hoop_land_lit` at y 2.68; the pack probe counts `hoop=24 lit=24`).
2. "the Wishing court orb seats/stems have no collider ..." - false for the collider
   part. Since 742 `HollowOrbSolids742` gives all six seats and six stems at the court
   ring round the wish (0.0, 8.7) colliders (6 seat cylinders r 0.16 h 0.05 + 6 stem
   cylinders r 0.035 h 0.51; `island_runtime.gd` lines 850-890; 742 record section 2:
   12 shapes). The visual sentence about the outer side of the ring clipping the seat
   and stem was not tested by me.
3. "the perch rail and vane have no collider" - false as written. Since 742
   `PerchRailBody` is solid: 4 posts, north / south / east bars and the vane pole
   cylinder (8 shapes). The real residuals (742 record section 11): the west top bar has
   no collider (the wind ride needs it open) and the vane head above the pole has no
   collider.

The same three lines are in `docs/qa/746/BUILD-NOTES.md` lines 272-278 and therefore in
the sealed `BUILD-NOTES.md` inside the stamp and the Desktop folder ("Carried open items
(unchanged from 11.129)"). They understate the build, not overstate it, but the rule for
this audit says GO only if no claim in the record is false. The fix is docs-only first
(record + BUILD-NOTES; then the folder copies and `SHA256SUMS` need a reseal, which
touches the build, so that part is for the user / next piece).

Minor items (not the verdict): draws not reproduced in my window (item 4); opening
angle 143.72 vs 143.71 from the exact constants (item 7); one stale evidence line
`zip-manifest-check.log` "zip record == repo record" (item 7); one still description
mentions a ball I cannot see (item 6).

## Item 1: Desktop folder, stamp, sums, seal_check, diff, record, VERSION

| Check | Desktop | Stamp | Source |
|---|---|---|---|
| files / bytes | 34 / **211,322,038** | 34 / **211,322,038** | `find`, same as claim |
| `sha256sum -c SHA256SUMS` | **33 OK**, 0 bad, exit 0 | **33 OK**, 0 bad, exit 0 | `logs/747-sha-Desktop.log`, `logs/747-sha-build.log` |
| `seal_check.ps1 -Seal` | exit **0**, `SEAL LOGS OK` | exit **0**, `SEAL LOGS OK` | my PowerShell runs (log sizes 14,339 / 16,437 / 3,788 / 2,120 B, suite exit=0) |
| `diff -rq` Desktop vs stamp | **0 lines** | | my run |
| `SHA256SUMS` lines | 33 | 33 | same |

- EXE in both: **208,711,088 bytes**, SHA-256
  **`eb84dde42a4669c46a5643e17e9e7f4452389ae66690cbefc81fdae6ed891a61`**. Same in the claim.
- `BUILD.txt`: `godot-alpha.11.130|StarlightHollow.exe|208711088 bytes|2027-01-02 04:30 UTC`.
- **`godot/VERSION`: there is no `godot/VERSION` file in either build folder** (the folder
  is an exported game: 5 flat files, `licenses/`, `logs/`, `stills/`), so the compare is:
  repo at `ab1d88c`: `godot/VERSION` = `godot-alpha.11.130`, `godot/project.godot`
  `config/version="godot-alpha.11.130"` (changed +1/-1 each in `37c8ec6`); build folder
  `BUILD.txt` = `godot-alpha.11.130`; the build at runtime prints
  `version=godot-alpha.11.130` (my headless and windowed boots, item 5). Match.
- **Record copy in the folder** (`logs/build-11.130-record.md`, sha256 `dc9b4ad9...`) vs
  repo `docs/qa/746-build-11.130.md` at `ab1d88c` (sha256 `c95da781...`): **6 diff lines =
  2 changed lines**, the ally-zip byte size and SHA-256 (repo copy only) and the sentence
  about it. The record declares this itself (lines 127-128, "Record copies") and the zip
  copy is byte-identical to the folder copy (diff 0). So this is a declared difference,
  not a mismatch. The folder copy and `SHA256SUMS` match each other.
- Desktop holds only `StarlightHollow-11.130-2027-01-01` under `Starlight*`; the 11.129
  Desktop folder is in `build/old-builds`, as the record says.

## Item 2: EXE in Desktop, stamp and ally zip

- Desktop EXE, stamp EXE, extracted zip EXE: all **208,711,088 bytes**, SHA-256
  **`eb84dde4...ed891a61`** (my `sha256sum`, `logs/747-zip-sha.log` is the extracted
  manifest check). Same file.
- Ally zip `build/old-builds/StarlightHollow-ally-11.130.zip`: **133,115,238 bytes**,
  SHA-256 **`3085e28dcf19f20146d375c5c08a4ed1f0d7be2fd40866e1248416be31359cd2`**,
  `unzip -l` 37 entries (34 files + 3 folders + root). My extraction: 34 files, 4 dirs,
  211,322,038 bytes, `sha256sum -c` **33 OK exit 0**, `diff -rq` vs Desktop **0 lines**.
  All equal to the claim.

## Item 3: gate suite log, and my own three probes in a clean clone of ab1d88c

**Builder's gate log** (`docs/qa/746/logs/gate-*` and the gate folder still present at
`build/starlight-build-11.130/godot/build/qa/746-gate`, 129 files):

- `gate-head.txt` = `37c8ec64bc780a6430efe5eb341356d6bfb9da4a`; that clone's HEAD is still
  `37c8ec6`, tracked status 0; `gate-status-before.txt` / `gate-status-after.txt` 0 bytes.
- `gate-start-utc.txt` 2027-01-02 03:31:42 UTC, `gate-end-utc.txt` 04:29:18 UTC =
  **3456 s** (57 min 36 s), same as the claim.
- **128** `.log` files in the gate folder; `gate-console.log` has **128 `ok ` lines** and
  0 `FAIL` lines; `gate-exit.txt` = `0`; `gate-summary.txt` = `entries=128 pass-lines=5426
  fail-lines=0 exit=0 verdict=SUITE PASSED`. My own count over the 128 gate logs:
  `^PASS` lines = **5426**; `ERROR: FAIL` lines = 2, both in `guard_fixture.log`, the
  expected loud-crash fixture (`ok guard_fixture (expected loud crash: exit=1 failures=2)`).
- The three log copies in `docs/qa/746/logs` (`roll_stand-gate.log`,
  `solid_props742-gate.log`, `gate-summary.txt`) are byte-identical to the clone's gate
  logs (diff 0 after CR strip). The clone's `wind_lift.log`: `QA qa_wind_lift: 25
  check(s), 0 failure(s), 14 s`.
- `export.log` holds `GATE OK gate=37c8ec64... entries=128 pass-lines=5426 fail-lines=0
  exit=0 tree=clean`, `PACK OK entries=2262 allowlisted=2262 unexpected=0 missing=0
  forbidden=0`, `Built ...StarlightHollow.exe (208,711,088 bytes) godot-alpha.11.130`;
  export 04:29:36 - 04:30:28 UTC = 52 s.
- Cosmetic note: line 1 of `gate-console.log` is stray noise `p11-kit: 'a' is not a valid
  command. See 'trust --help'` before the first `ok` line. No effect on the exit code or
  the counts.

**My runs** (`docs/qa/747/scripts/run-747.sh`, clean clone of `ab1d88c`, `logs/`):

| Probe | Builder claim | My run | Match |
|---|---|---|---|
| `qa_742_solid_props` (headless, `STATE=after`) | 80 checks, 0 failures, 164 s (e9e1fc7), 163 s (gate) | **80 checks, 0 failures, 165 s**, exit 0, 80 `PASS` / 0 `ERROR: FAIL`; scan 16 take-offs: 3 inside, 3 leave, **0 trapped**; escape 2 of 8, best 8.945 m; walk-ins 1.170 / 1.185 / 1.170 / 1.193 (gaps 0.000 / 0.015 / 0.000 / 0.023) | yes |
| `qa_roll_stand` (windowed 1280x720, fresh data root) | 116 checks, 0 failures; gate 164 s; seats 116/0, 16.67 / 16.66 / 16.69 ms | **116 checks, 0 failures, 154 s**, exit 0; `ROLL688 mesh draws=9 tris=1460 materials=3`; `COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.52 lit_frame_ms=16.85 after_mean_ms=16.67 p95_ms=17.04 max_ms=17.20 over_22_2=0`; `view pairs add_draws=9.00 add_prims=1574.0` | counts, failures, ROLL688, over_22_2 yes; after mean 16.67 in the 16.66..16.69 band |
| draw probe: `probe_731.gd` mode `world` (windowed; clone then pack) | draws 374 / 161 / 214 / 275 / 393; pins 199/122/9/306/6/3 | **pins equal** (clone and pack); **tris equal** per view (414701 / 465915 / 414701 / 465915 / 455923); **draws different**: clone 379 / 123 / 221 / 277 / 394, pack 379 / 123 / 221 / 275 / 394 (dress-off 376 / 120 / 218 / 274 / 391) | pins yes; draws **no** (item 4) |

The `qa_roll_stand` view-pair number varies run to run (gate 8.92 / 1523.2; seat runs
8.92 / 1526.2, 5.58 / 658.5, 8.92 / 1610.0; mine 9.00 / 1574.0); the record calls it
view-pair sampling, not a pass bar. Seat after means: 11.129 16.68 / 16.66 / 16.68, 11.130
16.67 / 16.66 / 16.69, bar 16.66 / 16.66 / 16.67; my single run 16.67. The record states
the +0.01..+0.02 ms against the 735 bar openly.

## Item 4: pins and draws, my own windowed run of the packed build

`probe_731.gd` mode `world`, `STARLIGHT_QA_731_STATE=pack`, engine with
`--main-pack <stamp EXE>` (the stamp EXE itself, data root in `build/747-run/pack`),
windowed 1280x720 D3D12, 24 s, exit 0, `QA probe: 3 check(s), 0 failure(s)`.
Log `logs/probe731_world_pack.log`. I also ran the same probe on the clone
(`logs/probe731_world_clone.log`, 23 s, 3/0).

- **Pins (pack and clone, equal to the claim and to 742/744/745):**
  `bodies_all=199 camera_occ=122 lights=9 shadow_casters=306
  casters=MeshInstance3D=277,MultiMeshInstance3D=6,CPUParticles3D=6,Sprite3D=17
  moon_solids=6 dress_batches=3 dress_list=[HollowDressBatch0 HollowDressBatch1
  HollowDressBatch2] dress_bodies=0 dress_lights=0 dress_shadow=0`.
- **Scene content per view (pack = clone = claim):** nodes, surfaces, instances, tris and
  material counts are identical on all 10 view lines (e.g. arrival 328 / 342 / 4403 /
  414701; mid 361 / 375 / 4436 / 465915; observatory 328 / 342 / 4403 / 414701; wishing
  361 / 375 / 4436 / 465915; path 348 / 362 / 4423 / 455923).
- **Draws (dress-on, 6-frame average): builder 374 / 161 / 214 / 275 / 393; my pack run
  379 / 123 / 221 / 275 / 394; my clone run 379 / 123 / 221 / 277 / 394.** Not
  reproduced: +5 arrival, -38 mid, +7 observatory, 0/+2 wishing, +1 path.
- Cause I can see: the capture window differs. The probe's own line:
  `QA731 window tag=746 state=pack image=1422x800 logical=1152x648` in the 744, 745 and
  746 logs, but `image=3095x1682 logical=1191x648` in both of my runs (tag 747). The
  window/frustum is wider, so culling differs; the scene, tris and pins do not. My clone
  run and my pack run agree with each other exactly (dress-on draws 379 / 123 / 221, path
  394; wishing 277 vs 275), so this is the capture environment, not the build.
- Verdict on this claim: the builder's log `docs/qa/746/logs/pack-world-746.log` really
  holds 374.0 / 161.0 / 214.0 / 275.0 / 393.0 with the same window as 744/745, so the
  record quotes its own run correctly; but the draw numbers are window-dependent and
  "draws 374 / 161 / 214 / 275 / 393, all equal" is **builder's numbers, not reproduced
  by me**. I cannot confirm the 11.129-draw equality in my environment. The drawn
  geometry (tris, nodes, instances) is equal, and no new node was added by 742/744.

## Item 5: my own boots of the Desktop build

Fresh copy of the Desktop folder and a fresh data root per boot, Dummy audio; the shipped
copy was not run in place.

| Boot | Command | Exit | Time | Checks / key line | stderr | Version |
|---|---|---|---|---|---|---|
| headless | `StarlightHollow.exe --headless --qa-build-170 ...` | **0** | 28 s (claim 27 s) | `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`, 0 ERROR / SCRIPT ERROR lines | **0 B** | `godot-alpha.11.130` |
| windowed | `--qa-build-170 --resolution 1200x690 --windowed --rendering-driver d3d12` | **0** | 40 s (claim 46 s) | `BUILD170_EXPORT ok=true checks=38 failures=0`, 9 boot stills written, adapter AMD Radeon Graphics, window (1200, 690), 0 ERROR / SCRIPT ERROR lines | **0 B** | `godot-alpha.11.130` |

Logs: `logs/boot_headless.log`, `logs/boot_headless-stderr.log`, `logs/boot_window.log`,
`logs/boot_window-stderr.log`. EXE sha of the copies: `eb84dde4...ed891a61`.

- GL fallback: **not re-run by me**. The claim rests on the builder's log
  `docs/qa/746/logs/gl-fallback.log` (`START294 summary tag=gl first_frame_ms=45533
  enter_ms=45975 control_ms=52464 veil_ms=2696 frames=726 ...`) and `boot-console.txt`
  (`gl-fallback exit=0 sec=60 stderr_bytes=0`), which I read and found consistent.

## Item 6: the 3 stills

All three exist in `docs/qa/746-build/` and in the Desktop/stamp `stills/`, hashes equal
(repo = Desktop), 1280x720 RGB PNG, 778,800 / 726,046 / 773,348 bytes (same as the claim
and the git objects). I opened all three at full size:

- `746-grove-hoop-east.png`: the child on the grass path east of the Grove stand,
  third person, looking west: the raised pale hoop on its two posts and base ring, the
  trough rails leading west to it, the nook box behind, the big tree and brown ball to
  the left, meadow, lanterns and the "Sunbeam Meadow" sign top-left. Matches the record.
- `746-stand-ring.png`: close three-quarter from above: the pale hoop ring above the
  ground base ring, trough rails through it, the nook box to the left, the big tree and a
  small round stone to the right, the child on the trough and the bee. Matches the record
  except that the record also lists "ball" on the right; I do not see the brown ball in
  this frame (it sits behind the tree from this camera). Wording nit only.
- `746-hollow-observatory.png`: one Lantern Hollow view: the pale moon orb in its gold ring on the white observatory base, the purple moon columns,
  the Hourglass on the left path, the child, low-tide day sky, the "2" marker on the
  right. Matches the record.

## Item 7: record check, record fixes, roll_stand.gd

**Record fixes from the 745 audit (commit `e9e1fc7`):**

- Angle in `docs/qa/742-solid-props.md` line 346, `docs/qa/744-cage-fix.md` line 26 and
  `godot/world/roll_stand.gd` lines 162-163 now all read **108.14 to 251.86 deg (143.72
  deg)**. `git show e9e1fc7 -- godot/world/roll_stand.gd`: 2 changed lines, both `##`
  comments; **no code line changed** in `e9e1fc7` (the code diff in the whole range is
  none: roll_stand.gd's only diff a7e02c3..ab1d88c is those 2 comment lines).
- My own figure from the constants (`BASE_RING_INNER 0.68`, box centre radius 0.76,
  radial 0.16, 12 segments, `tan_len = TAU*0.76/12*1.12`, so tangential half 0.222844):
  inner-corner offset `atan(0.222844 / 0.68)` = 18.1446 deg -> **108.1446 to 251.8554
  deg, opening 143.7109 deg**. The two corners round to 108.14 and 251.86 as stated; the
  opening is 143.71 by the exact constants, 143.72 as the difference of the rounded
  corners (0.01 deg). Immaterial; 745's probe measured the same corners.
- 742 record corrections present: "never lands" appears only inside the sentence that
  says it is wrong; hoop top 1.939 m / lit 2.353 m; 307 aim + 6 control = 313; west bar
  `on_perch=true` at `end_y` 6.69 / 6.57; pre-existing walk-through list; no stand in
  Peaks / Words / Cove. 744 record section 7 added (gate snag, inside decision).
- `e9e1fc7` also added the confirmation paragraph in `docs/qa/745-audit.md` item 6.

**Record `docs/qa/746-build-11.130.md` checked against the logs and my runs:**

True (proven by me or by the log it cites): start HEAD `9bbecb0` and the three commits;
the product delta `git diff --numstat da66fe6..37c8ec6 -- godot/` matches the record
exactly (VERSION 1/1, project.godot 1/1, qa_742_solid_props 1022/0, qa_roll_stand 1/1,
run_suite.sh 1/0, island_runtime.gd 64/0, roll_stand.gd 82/0); gate 128 / 5426 / 0 /
exit 0 / 3456 s / tree clean; export GATE OK and PACK OK 2262 and EXE size/hash and
BUILD.txt; boots headless/window/GL lines and stderr 0 (headless and window re-run by
me); pack probe lines in `pack-probe-summary.txt` (not re-run by me); the 3 stills; seat
runs 116/0 and 16.67 / 16.66 / 16.69 (parsed from `seat-1..3.log` via
`seat-summary.txt`); seal logs: first seal 211,319,280 bytes, reseal 34 files /
211,322,038 bytes / 33 sums on both (`reseal-console.log`); zip numbers and manifest;
record copies declared as different from the repo copy.

**False in the record (the NO-GO reason):** the three "Open items carried" clauses in
line 138 (raised hoop no collider; Wishing court orb seats/stems no collider; perch rail
and vane no collider) and the same three in `docs/qa/746/BUILD-NOTES.md` lines 272-278
(and so in the sealed folder's `BUILD-NOTES.md`). Details in the verdict section.

**Other notes (not false claims of the record):**

- `docs/qa/746/logs/zip-manifest-check.log` last line says `zip record == repo record`.
  That was true when it was appended, before the repo copy got the archive hash; now
  the zip/folder record is `dc9b4ad9...` and the repo record is `c95da781...` (2 lines
  differ). The record itself declares the difference. Stale evidence line.
- "Not proven" section hides nothing I found: it lists no human play, no hand-played
  hoop run, no pad/touch, no handheld, no Hollow frame time, Dummy audio. The 3 false
  carried items sit in that section, which is why they were easy to miss.
- `docs/qa/746-build-11.130.md` says the agent viewed the 3 stills; I viewed them too.

## Item 8: changes a7e02c3..ab1d88c

`git diff --name-status a7e02c3..ab1d88c`: 69 added, 5 modified.

- `godot/VERSION` M (+1/-1) and `godot/project.godot` M (+1/-1, version line only):
  commit `37c8ec6`.
- `godot/world/roll_stand.gd` M: commit `e9e1fc7`, two `##` comment lines only (angle
  figure). No code line.
- `docs/qa/742-solid-props.md` M, `docs/qa/744-cage-fix.md` M, `docs/qa/745-audit.md` M:
  commit `e9e1fc7` (record fixes). `docs/qa/744-cage-fix.md` gained section 7.
- **One change beyond the user's list:** `docs/qa/745-audit.md` was added by commit
  `9bbecb0` ("745: audit the 744 Grove hoop base-ring fix (GO)") - the 745 audit doc,
  docs only, 310 lines, no scripts or logs committed with it.
- `docs/qa/746-build-11.130.md`, `docs/qa/746-build/` (3 PNG), `docs/qa/746/` (`BUILD-NOTES.md`,
  `CREDITS.md`, 10 scripts, 52 logs) = 68 added files, commit `ab1d88c`.
- **No other product file** in the range: the filter over `git diff --name-status` leaves
  only VERSION, project.godot and roll_stand.gd under `godot/`. No `run_suite.sh`, preset,
  `.pck`, allowlist or build script changed. `da66fe6` is the 11.129 bump commit.

## Proven / builder's claim only / false

**Proven by me (runs or direct hashes):** Desktop and stamp 34 files / 211,322,038 B /
33 sums OK / seal_check exit 0 / diff 0 lines; EXE hash and size in both folders and the
zip; ally zip 133,115,238 B, sha, 37 entries, extracted 33 OK, diff 0; folder record is
the declared seal-time copy; version string `godot-alpha.11.130` in repo, BUILD.txt and
both boots; gate folder 128 logs / 128 ok / 5426 PASS / 0 fail-lines (2 ERROR: FAIL in
the expected guard_fixture) / exit 0 / 3456 s / tree clean; export GATE OK, PACK OK 2262,
Built line; my clean-clone probes: `qa_742_solid_props` 80/0 165 s with the 744 numbers
(into 3 inside, 0 trapped, escape 2 of 8 best 8.945 m, walk-in gaps 0.000/0.015/0.000/
0.023), `qa_roll_stand` 116/0 154 s after 16.67 ms over_22_2=0, pins equal in clone and
pack, tris/nodes per view equal; my boots headless 28 s and windowed 40 s, exit 0,
stderr 0 B, 37/0 and 38/0 checks, 9 stills; 3 stills open and match; record fixes and
comment-only roll_stand diff; the change list a7e02c3..ab1d88c.

**Builder's claim only (log read, not re-run by me):** GL fallback boot (60 s,
`first_frame_ms=45533`); seat runs 2 and 3 (16.66, 16.69 ms) and the three seat logs (I
read the summary lines in `seat-summary.txt`); the pack probe `probe_746_pack.gd` 12/0
headless and windowed and its StandRing 57-shape line; `qa_wind_lift` in the gate
(25/0, 14 s from the gate log); the stills-window figures; **the draw numbers
374/161/214/275/393** (in `pack-world-746.log`, not reproduced in my window: 379 / 123 /
221 / 275 / 394 on the pack); the 11.129 equality of draws; `qa_362_words_check` /
`qa_366_falls_check` results (not run by me).

**False:** the three carried open items in the 746 record and BUILD-NOTES (and in the
sealed folder's copies). Stale evidence line in `zip-manifest-check.log`. Minor: opening
143.72 vs 143.71 from the exact constants; the ball not visible in the `stand-ring`
still despite the description.

## What I could not check

- Draw equality with 11.129: my window renders at 3095x1682 (logical 1191x648) where the
  builder's ran at 1422x800 (logical 1152x648), so draw calls are not comparable; pins
  and drawn triangles are.
- The GL fallback boot and the pack probe were not re-run (time); their logs are
  consistent with the record.
- The visual clipping of the orb seat / stem on the outer side of the ring was not
  tested.
- No human play, as the record states.
- The shipped folder's `BUILD-NOTES.md` and `logs/build-11.130-record.md` contain the
  false carried items; fixing them changes the sealed folder and its `SHA256SUMS`, so I
  did not touch them. That needs a reseal (user decision / next piece).

## Needed to reach GO

1. Correct the three carried open items in `docs/qa/746-build-11.130.md` and
   `docs/qa/746/BUILD-NOTES.md` to the real 11.130 residuals: raised hoop solid since 742
   (drop-only landing); Wishing court orb seats and stems solid since 742 (12 shapes);
   perch rail solid except the west top bar, vane pole solid, vane head above the pole
   without a collider.
2. Optionally add a note that draw calls in `probe_731` mode `world` depend on the
   capture window (log the window line each time), and fix the stale
   `zip-manifest-check.log` line and the 143.71/143.72 opening figure.
3. Reseal the folder copies (BUILD-NOTES, record copy, `SHA256SUMS`, zip) - or leave the
   shipped copy sealed and state the difference in the record.
