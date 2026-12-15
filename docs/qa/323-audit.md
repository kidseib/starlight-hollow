# 323 — independent audit of piece 323 (licences, CI package, elevated pickups, real sign plate, wording slips)

15 December 2026, `godot-development`, HEAD `9b0410a`, tree clean at start and end.
Commits under audit: `bc98405`, `f915471`, `94d54e1`, `e2aecc2`, `49ac3b8`, `9b0410a`.
Audit only: nothing fixed, no version bump, no export, no seal, no publish, suite not re-run
(the 323-suite logs are counted, not regenerated).
The claims are in `docs/qa/323-fixes.md`; the code, the logs, the stills and the files on disk are
the evidence. My own pixel pass and hash checks are independent of the 323 probe and record.

| Item | Verdict |
|---|---|
| 1. Seven licence texts, credits table, export presets | **PASS** |
| 2. CI package: workflow copies, upload, `zip -r -D`, 15-name list, 11 sums | **PASS** on reading (workflow not run) |
| 3. Elevated pickups: `WALK_IN_MAX_BASE_HEIGHT`, code path, corrected old-gap sentence | **PASS** |
| 4. Sign: font 60, plate 9.2×5.45, real-plate probe, own measurement, 24 px floor | **PASS** |
| 5. Wording slips | **FAIL (doc only, minor)** — `speech_policy.gd`, 230 note and `$outDir` are true; the 321 note still carries one clause that is false of the code |
| Gate logs `323-suite` (73 / 3,288 / 0 / exit 0, `art_style` 44/0, `version_stamp` 9/0) | **PASS** |
| Export proof in `godot/build/qa/323/export-proof/` | **FAIL on "sha256sum -c all OK"** — 3/11 OK from the proof folder; 7 licence copies are flat, EXE deleted (see §7) |

---

## 1. Licence texts beside the EXE — PASS

`godot/licenses/` now holds seven files. I hashed each one, read its first heading and its last
lines, compared the hash with the row in `godot/ASSET_CREDITS.md` (table at lines 112–118), and
fetched each source URL on 15 December 2026 and hashed the download.

| File | Bytes | Heading / type | SHA-256 on disk = doc table | Upstream URL fetched 15 Dec 2026 |
|---|---|---|---|---|
| `Apache-2.0.txt` | 11,358 | `Apache License / Version 2.0, January 2004`; ends `limitations under the License.` | `cfc7749b…523d30` | HTTP 200, byte-identical (`cfc7749b…`) |
| `CC0-1.0.txt` | 7,048 | `Creative Commons Legal Code / CC0 1.0 Universal`; ends `this CC0 or use of the Work.` | `a2010f34…cf0499` | HTTP 200, byte-identical (`a2010f34…`) |
| `LICENSE-DejaVu.txt` | 8,816 | `Fonts are (c) Bitstream…`; contains `Bitstream Vera Fonts Copyright` and the permission grant; ends `$Id$` | `7a083b13…e5958a93` | HTTP 200, byte-identical (`7a083b13…`) |
| `MIT-Godot.txt` | 1,149 | `Copyright (c) 2014-present Godot Engine contributors…`; full MIT grant and disclaimer; ends `DEALINGS IN THE SOFTWARE.` | `b0435e3b…855c80` | HTTP 200, byte-identical (`b0435e3b…`) |
| `MIT-StarlightHollow.txt` | 1,065 | `MIT License / Copyright (c) 2026 kidseib2`; ends `DEALINGS IN THE SOFTWARE.` | `87692dba…c773a9` | repo raw `LICENSE` HTTP 200, byte-identical (`87692dba…`); same as root `LICENSE` |
| `OFL-Fredoka.txt` | 4,388 | `Copyright 2016 The Fredoka Project Authors…` + `SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007`; ends standard OFL disclaimer | `5c9e7eee…375bab` | HTTP 200, byte-identical (`5c9e7eee…`) |
| `OFL-Nunito.txt` | 4,385 | `Copyright 2014 The Nunito Project Authors…` + `SIL OPEN FONT LICENSE Version 1.1`; ends standard OFL disclaimer | `580df76c…5fdf65` | HTTP 200, byte-identical (`580df76c…`) |

- No file is truncated: each has its closing clause. Each text is the licence its name and row say.
- The three font texts are byte-identical to the copies still in `godot/assets/fonts/`
  (`5c9e7eee…`, `580df76c…`, `7a083b13…`).
- `godot/ASSET_CREDITS.md` lines 112–118 list each file as `licenses/…` with licence, covered item,
  source URL and SHA-256; the prose below (lines ~120–131) names the old `assets/fonts/...` paths as
  historical and says `licenses/` is the on-disk delivery now. The old file at `f044a1f` listed
  `assets/fonts/OFL-Fredoka.txt`, `assets/fonts/OFL-Nunito.txt`, `assets/fonts/LICENSE-DejaVu.txt`
  and `licenses/Apache-2.0.txt` (5 lines, no URLs, no hashes for the fonts); those lines are gone.
- Both export presets in `godot/export_presets.cfg` name all seven files in `include_filter`:
  line 6 (Windows Desktop) and line 20 (Android): `licenses/Apache-2.0.txt, licenses/CC0-1.0.txt,
  licenses/LICENSE-DejaVu.txt, licenses/MIT-Godot.txt, licenses/MIT-StarlightHollow.txt,
  licenses/OFL-Fredoka.txt, licenses/OFL-Nunito.txt`. `exclude_filter` (lines 7, 21) does not
  exclude `licenses/`.
- Every licence the runtime credits name for a shipped asset maps to one of the seven: Quaternius
  nature/animals CC0, Fredoka OFL, Nunito OFL, DejaVu Bitstream Vera, Kokoro-82M Apache-2.0,
  Godot Engine MIT, project work MIT. `docs/ASSET_CREDITS.md` (shipped as `ASSET_CREDITS.md`) also
  lists development-tooling skills under MIT/Apache-2.0 with their texts in the repository skill
  directories; those are repo tools, not game assets, and were outside the 322 finding.
- `build.ps1` (lines ~211–221) copies every file in `godot/licenses/` to `licenses/` beside the EXE
  and throws if the folder is missing or empty. It did not need a change for seven files.

## 2. CI package — PASS on reading; not run

`.github/workflows/godot-playtest.yml`, read at HEAD:

- `windows-preview` (first job after `prepare`): exports `godot/build/windows/StarlightHollow.exe`
  from the `Windows Desktop` preset. The preset has `binary_format/embed_pck=true` and
  `export_path="build/windows/StarlightHollow.exe"` (lines 4–8), so the preset writes one file, the
  EXE (no separate `.pck`).
- New step "Package credits, licences and SHA256SUMS beside the EXE" (line 150): writes
  `BUILD.txt` with the same four lines as `build.ps1` (version, exe name, byte size, UTC minute),
  copies `docs/ASSET_CREDITS.md` → `ASSET_CREDITS.md` and `godot/ASSET_CREDITS.md` →
  `RUNTIME_CREDITS.md`, copies `godot/licenses/*` → `licenses/`, writes `SHA256SUMS` over every
  file except itself (lines 169–173) and runs `sha256sum -c SHA256SUMS`. The folder then holds 11
  files: EXE, `BUILD.txt`, `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `SHA256SUMS` and the 7 licence
  files. `upload-artifact` (line 187) uploads `godot/build/windows/` (the whole folder).
- `adventure-alpha-release`: downloads the artifact into `build/windows`, copies the three release
  docs from `godot/releases/` (`START-HERE.txt`, `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md` — all
  present, 2,219 / 2,995 / 2,663 bytes) plus the 8 artifact files (EXE, both credits, `BUILD.txt`,
  `SHA256SUMS`, `licenses/*`), zips with `zip -r -D` (line 303, no directory entries) naming
  `StarlightHollow.exe START-HERE.txt DEVELOPER-CONSOLE.md PORTABLE-SAVES.md ASSET_CREDITS.md
  RUNTIME_CREDITS.md BUILD.txt SHA256SUMS licenses`, and the verification Python (lines 407–421)
  asserts:
  - `set(names) == expected`, where `expected` is the 8 named files plus the 7
    `licenses/<file>` names = **15 names**;
  - `covered == covered_files`, where `covered` is read from `SHA256SUMS` inside the zip and
    `covered_files` is EXE + `ASSET_CREDITS.md` + `RUNTIME_CREDITS.md` + `BUILD.txt` + the 7
    licences = **11 files**.
- **No name is asserted that the producer does not write, and no produced file is left out of the
  assertion or of the sums.** The 15 names are exactly: the 8 files the export/packaging/release
  copies make plus the 7 licences; the 11 sums rows are exactly every artifact file except
  `SHA256SUMS`. `zip -r -D` on `licenses` adds the 7 files and no `licenses/` directory entry.
- `Bun.YAML.parse` reads the file with four jobs: `prepare`, `windows-preview`, `android-preview`,
  `adventure-alpha-release`.
- The release re-download loop (lines 393–421) now also checks `RUNTIME_CREDITS.md` and
  `BUILD.txt` as release assets, and `SHA256SUMS.txt`/release notes include them.

**Not run.** The workflow was not executed here: no Ubuntu runner, no `zip` in this Git Bash, and
no export was cut. The proof is reading the preset, the job steps and the assertion together.

## 3. Elevated pickups — PASS

Code (`godot/world/fun_pass.gd`):

- Line 20: `const WALK_IN_MAX_BASE_HEIGHT := 1.10`.
- `_build_pickups`: an elevated pickup has `point.y = ground + 0.72`, then `_create_pickup` adds
  `Vector3.UP * 0.88`, so its node base is `1.60 m` above its own ground; ordinary pickups are
  `0.88 m`; the one lowered pickup (pond bridge) is `0.43 m`. `elevated := pickups.size() % 5 == 2`
  gives 8 of 40.
- `_create_pickup` lines 308–309: `base_above_ground = node.position.y - _ground_at(at.x, at.z)`;
  `walk_in := base_above_ground <= WALK_IN_MAX_BASE_HEIGHT`. Stored on the pickup at line 322.
  The 32 hand-reachable pickups (31 standing + 1 lowered) get `walk_in=true`; the 8 at 1.60 m get
  `walk_in=false`.
- `_process` line 143: the walk-in test runs only `if bool(item.walk_in) and is_instance_valid(player)`,
  with the 321 flat gap `Vector2(dx, dz).length() < 1.45` (line 145) unchanged and no y test.
- `_take_pickup` has exactly two callers: the walk-in loop (line 147) and the aimed zap
  `target.zapped.connect(_take_pickup…)` (line 319). `_on_zap` only plays a sound and feedback;
  it does not take pickups. So an elevated pickup cannot be taken by walking, only by the zap
  ray hitting its `ZapTarget`.

Probe (`godot/tools/qa/qa_321_crouch.gd`, run `godot/build/qa/323/pickup/qa_321_crouch.log`):
**50 PASS / 0 FAIL**, exit 0. It moves the real explorer and lets the game loop run
(`fun.set_process(true)`); `taken` is read off `item.taken`. Inventory:
`CROUCH321_PICKUPS total=40 crouched=1 standing=31 elevated=8 other=0`. Elevated item
`FunPickup37` at `(2, 0, -19)`, `base_above_ground=1.600`, `walk_in=false`:
walk-in at 1.25 m, standing and lowered child → `aimed=false, taken=false, rise=0.000, hidden=false`;
zap at 2.00 m, standing and lowered child → `aimed=true, taken=true, rise=0.900, hidden=true`.
The 32: crouched `FunPickup30` (0.430) and standing `FunPickup28` (0.880) walk in at 1.25 m for both
children (`taken=true`, rise 0.790–0.975 m), refuse at 1.50 m, and zap clear at 2.00 m
(rise 0.900 m, hidden).

Corrected old-gap sentence: the pre-321 code was
`player.global_position.distance_to(node.global_position) < 1.45` (shown in `ff582d5`'s diff).
The explorer node sits 0.10 m above ground (confirmed from the probe's own `gap_3d`: e.g. elevated
at flat 1.25 gives 2.013, i.e. vertical 1.578 m with bob +0.08), and the elevated orb bobs ±0.11 m
around 1.60 m, so the vertical gap was **1.39–1.61 m**. It could fire when the vertical gap was
under 1.45 m, i.e. bob < −0.05 m, with horizontal reach at most
`sqrt(1.45² − 1.39²) = 0.413 m`. The 321 record's corrected text
("1.39–1.61 m … within about 0.41 m horizontally — directly underneath") is right; §7's
"1.39–1.61 m could fire only within about 0.41 m directly underneath at the bob bottom, not
'never'" is also right.

## 4. The sign — PASS

Code (`godot/world/adventure/island_runtime.gd`): `title.font_size = 60` (line 3088),
`pixel_size = 0.026` (line 3104, em 1.560 m), `outline_size = 15`, `title.position = (0, 8.15, 0.6)`
(line 3119), plate `QuadMesh` `Vector2(9.2, 5.45)` (line 3132), colour `#1c1612` (line 3136),
`plate.position = (0, 7.53, 0.5)` (line 3146). The probe log prints
`font=60 pixel=0.0260 em=1.560 m`. (An older comment block above still says "raised to 7.90 m";
the code value is 8.15 m. Not one of the listed slips.)

Probe (`godot/tools/qa/qa_318_sign.gd`): reads the real plate from the label-hidden `-bg` still as
the 4-connected dark region (WCAG relative luminance < 0.15) containing the glyph block; takes
that component's bbox as the plate; measures line bands from the magenta `-mask`; requires
`line_h >= 24`; requires zero bright pixels (`rel >= 0.15`) on the real plate in the full still
outside the glyphs and their 2 px fringe; requires the glyph block ± 6 px area to be ≥ 98% dark.
`line_h` is computed as the **taller** of the two line bands (`maxi` over bands). Log
`godot/build/qa/323/sign2/qa_318_sign.log`: **30 PASS / 0 FAIL**, exit 0.

### My own pixel measurement

Tool: my own PowerShell + `System.Drawing` (C#) pass over the 1280×720 PNGs in
`godot/build/qa/323/sign2/` (`320-sign-{start,left,right}.png`, `-bg.png`, `-mask.png`), written
for this audit and deleted after. Independent rules: glyph pixels = magenta mask pixels; line
bands = contiguous rows carrying a glyph pixel, height = last − first + 1; plate = dark connected
region (rel < 0.15) of the label-hidden still seeded at the darkest pixel near the glyph block;
foreign = full-still pixels on the plate component not within 2 px of a glyph pixel with
rel ≥ 0.15; contrast = median glyph pixel rel vs median plate pixel colour (from `-bg`) in each
letter's bbox + 4 px. I also viewed the three 800×450 `-view.png` previews (the full-size PNGs
were measured, not eyeballed).

| Stand | Line 1 rows / height | Line 2 rows / height | Shorter line | Plate bbox (x,y) W×H, rows | Margins L/R/T/B | Plate px / fill | Foreign bright px on plate | Glyph area (±6 px) dark | Glyph px in full: lowest rel / green / dark (<0.3) | First bright row below plate (`-bg`) |
|---|---|---|---|---|---|---|---|---|---|---|
| start | 61..91 / **31** | 116..145 / **30** | 30 | (162,50) 230×136, rows 50..185 | L30 R33 T11 B40 | 29,466 / 94.2% | **0** | 179×97, 100.00% | 3,341 px, 0.384 / 0 / 0 | 186 |
| left (3 m) | 96..120 / **25** | 141..164 / **24** | 24 | (576,87) 182×111, rows 87..197 | L23 R22 T9 B33 | 19,883 / 98.4% | **0** | 149×81, 100.00% | 2,292 px, 0.390 / 0 / 0 | 198 |
| right (3 m) | 69..94 / **26** | 116..140 / **25** | 25 | (451,59) 189×117, rows 59..175 | L25 R23 T10 B35 | 21,464 / 97.1% | **0** | 153×84, 100.00% | 2,465 px, 0.385 / 0 / 0 | 176 |

- **Line height: the floor of 24 px holds at all three stands.** The probe's `line_h` (the taller
  line) reads 31 / 25 / 26 px. My per-line measurement shows the shorter line is 30 / 24 / 25 px —
  still ≥ 24 px at every stand. The left stand's second line is **exactly 24 px**: on the floor,
  with zero slack. No lower floor is used anywhere in the probe (the old 20 px check is gone;
  `line_h >= 24` is the only test).
- **Arch part or bright pixel on a glyph: none.** At all three stands there are 0 foreign bright
  pixels on the real plate component (not within 2 px of a glyph), the glyph block ± 6 px area is
  100% dark, and every mask glyph pixel in the full still is cream ink: 0 green-dominant pixels,
  0 pixels below rel 0.3 (the lowest glyph pixel is 0.384, an anti-aliased edge). The plate bottom
  rows are 185 / 197 / 175 and the first bright arch row below the plate is 186 / 198 / 176, so
  the plate sits directly on the arch with no arch crossing the plate or a glyph.
- Probe vs my numbers: plate bboxes, rows, margins, fills, glyph boxes and ratios match exactly
  (e.g. start plate `(162,50) 230×136`, margins L30 R33 T11 B40, worst 9.84 'S'). Glyph pixel
  counts differ by ≤ 12 px (3,341 vs 3,353; 2,292 vs 2,299; 2,465 vs 2,474) because my byte
  threshold is one step stricter than the probe's float threshold; no letter bbox or ratio changes.

### Each letter's contrast ratio (my measurement; all ≥ 7:1, range 9.84–10.30)

| Stand | S | u | n | b | e | a | m | M | e | a | d | o | w | Worst |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| start line 1 / line 2 | 9.84 | 9.99 | 10.00 | 10.03 | 10.15 | 10.15 | 10.18 | 10.00 | 10.00 | 10.14 | 10.15 | 10.15 | 10.30 | **9.84** 'S' (line 1, letter 1) |
| left | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | 9.99 | 9.99 | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | **9.99** 'a' (line 1, letter 6) |
| right | 9.88 | 9.99 | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | 10.00 | 10.03 | **9.88** 'S' (line 1, letter 1) |

The table rows are "Sunbeam" (first 7 columns) then "Meadow" (last 6), as read left to right from
the mask components. The 323 record's worst values (9.84 / 9.99 / 9.88) are the ones I measure.

### 320 record corrected, old text still visible

`docs/qa/320-arch-name.md` was changed in `e2aecc2` by **additions only** (42 lines added, no
lines deleted): a "Corrected by 323" block at the top, and inline `[Corrected by 323: …]` markers
after each wrong claim. The old wrong text is still on the page: the "line-height floor is
20 px" paragraph (old start 27 px, sides 22 and 23 px), the "plate box is the glyph block expanded
18 px" paragraph, the old "plate's bottom row is 163 / arch top row 176 / 31 px clearance" lines,
the old table's plate-box columns and the old `font=52` lines. Nothing was silently rewritten.

## 5. The wording slips — FAIL (doc only, minor)

- `godot/world/adventure/speech_policy.gd` — **true of the code.** Comments at lines 22–26,
  70–71 and 104–107 say a wrong third slot is reported with `push_error` when the line is parsed
  (one engine ERROR line per distinct value), the line falls back to CUT, the game keeps running,
  and it is not a load/hard failure. `_report` at lines 108–114 does exactly that
  (`push_error("SPEECH321 bad speech policy …")`, guard via `_unknown`), and `_policy_of_slot`
  returns `Mode.CUT`. The word "load error" is gone from the file.
- `docs/qa/230-speech-policy.md` (the quoted error line at 116–119) — **true of the code.** The
  quoted text `ERROR: SPEECH321 bad speech policy 'wait' (typeof 4): a line's third slot must be
  absent (CUT), true (WAIT) or "must" (FORCE); the line runs as CUT` matches the format string in
  `speech_policy.gd:114`; the old stdout `SPEECH230 unknown policy=…` line is correctly described
  as gone; the boundary reference `speech_policy.gd:73` is the line that reads `line[2]`.
- `godot/tools/qa/windows/build.ps1` — **true of the code.** Line 192 writes `BUILD.txt` through
  `(Join-Path $outDir "BUILD.txt")`; every other output in the export path uses `$outDir` (lines
  145–146, 206, 209, 212, 220, 226–227). PowerShell's own parser reads the file with 0 errors.
- `docs/qa/321-crouch-and-credits.md` — **the corrected §3 "not a failed load" text and the §7
  old-gap text are true of the code (line 221: "it is not a failed load"; line 411: "old 3-D gap
  of 1.39–1.61 m … about 0.41 m"), and the old sentence is kept visible as a quote — but the
  corrected §3 paragraph still contains one live clause that is false of the code:**
  line 128–130 says *"It was not 'never fired before'; with the horizontal rule they now have the
  same 1.45 m walk-in circle as the other 32."* Since `94d54e1` the 8 elevated pickups have **no**
  walk-in circle: `walk_in=false` removes them from the walk-in test (fun_pass.gd:143, 309). The
  very next sentence ("Piece 323 keeps walk-in for the 32 … and leaves the 8 elevated on the aimed
  zap") contradicts it. The clause is left over from the old sentence and is stated in the
  present tense. Fix: "with 321's horizontal rule alone they would have had the same 1.45 m
  walk-in circle as the other 32; 323 excludes them."

## 6. Gate suite, logs and tree

- `godot/build/qa/323-suite/`: 74 entries = **73 `*.log` files + `suite-summary.txt`**. Counted
  from the logs: **3,288 lines starting `^PASS`**, **0 lines starting `^FAIL`**, and **0 logs
  contain the string `FAIL` anywhere**.
- `suite-summary.txt`: `suite run 2026-12-15 05:52:20 UTC`, `commit=49ac3b8110d2cf8d5eb5ca70f4ac93aae0fcacdc`,
  `tree=clean`, `entries=73`, `pass-lines=3288`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`.
- `art_style.log`: **44 PASS / 0 FAIL**, last line `Art style smoke: 0 failure(s)`.
  `version_stamp.log`: **9 PASS / 0 FAIL**, last line `Version stamp smoke: 0 failure(s)`, with
  both `VERSION and the running engine agree (godot-alpha.11.61 vs godot-alpha.11.61)` and the same
  for `project.godot`.
- HEAD is `9b0410a…`; `git diff 49ac3b8..9b0410a` is `HANDOFF.md` (+2), `MISSION_STATE.md`
  (4 lines changed) and `docs/qa/323-fixes.md` (new, 339 lines) — documents only, no `godot/`
  file. So the gate commit's code is the shipped code. Tree clean at HEAD before this audit;
  this audit adds only `docs/qa/323-audit.md`.
- That the working tree was clean *during* the 05:52 UTC run is recorded by the summary's own
  `tree=clean` line; I can confirm the tree is clean now, not time-travel to the run.

## 7. Export proof — FAIL on the "sha256sum -c all OK" claim as stored

`godot/build/qa/323/export-proof/` holds 11 files: `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`,
`BUILD.txt`, `SHA256SUMS`, and the 7 licence `.txt` files. What I verified:

- The 7 licence copies are byte-identical to `godot/licenses/*`, and their hashes equal the seven
  `licenses/…` rows in `SHA256SUMS` (`cfc7749b…`, `a2010f34…`, `7a083b13…`, `b0435e3b…`,
  `87692dba…`, `5c9e7eee…`, `580df76c…`).
- `ASSET_CREDITS.md` = `docs/ASSET_CREDITS.md` (`5cd873a6…`, matches its `SHA256SUMS` row).
- `RUNTIME_CREDITS.md` = `godot/ASSET_CREDITS.md` (`ebf554ae…`, matches its row).
- `BUILD.txt` hash = its row (`e6ac0749…`); content: `godot-alpha.11.61 / StarlightHollow.exe /
  211088672 bytes / 2026-12-15 05:53 UTC`.
- **`sha256sum -c SHA256SUMS` run in `export-proof/`: 3 OK, 8 FAILED (exit 1).** The proof folder
  stores the 7 licence copies flat beside `SHA256SUMS`, but the sums rows name them as
  `licenses/<file>`, so `sha256sum` cannot open them; `StarlightHollow.exe` (row `722449a7…`,
  211,088,672 bytes) is absent because the throwaway export folder was deleted. The 323 record
  says 11/11 OK was checked in `godot/build/qa/323-export/` before deletion; that folder no longer
  exists (`godot/build/qa/` holds only `323/` and `323-suite/` under 323). So the "11/11 OK" line
  rests on the record, not on a surviving artifact, and the retained proof cannot reproduce it.
  What *is* independently proven is that the 10 surviving files are the right bytes and match
  their rows; the EXE's hash and size cannot be re-verified.
- The export was not re-run here (a re-export is out of scope for this read-only audit), and the
  EXE was not opened, so that the seven texts are also inside the embedded pack rests on the
  `include_filter` of both presets (`embed_pck=true`).

## Must be fixed before the 11.62 cut

**Product code: nothing.** No defect found in the licences, the export presets, the pickup rule,
the sign, the probe, or the CI workflow text.

Record/evidence only (cheap, no product change):

1. `docs/qa/321-crouch-and-credits.md` lines 128–130: the live clause "with the horizontal rule
   they now have the same 1.45 m walk-in circle as the other 32" is false of the code after 323
   (item 5 FAIL). Reword as in §5 above. One-line doc edit.
2. `godot/build/qa/323/export-proof/`: either move the 7 licence copies under
   `export-proof/licenses/` so `sha256sum -c SHA256SUMS` reads 10/11 OK with only the deleted EXE
   missing, or state in `docs/qa/323-fixes.md` that the proof folder holds flat copies of the
   sources (not a runnable `sha256sum -c` set) and that the EXE row is unverifiable. Evidence
   housekeeping, not a release blocker.

## What is not proven

- **The CI workflow was not run.** YAML parses (`Bun.YAML.parse`, 4 jobs) and the packaging,
  upload, `zip -r -D`, 15-name assertion and 11-file sums assertion were read and cross-checked
  against the export preset and `build.ps1`, but the Ubuntu bash block and `zip -r -D` were not
  executed here. The Windows export was not re-run for this audit.
- **The throwaway EXE is gone.** Its hash (`722449a7…`) and size, and the presence of the seven
  licence texts inside the embedded PCK, are unverified; only `include_filter` and
  `embed_pck=true` support the pack claim.
- **`sha256sum -c` on the full 11-file export** cannot be reproduced from what is retained (see §7):
  10 of 11 files are verified byte-identical to source and to the sums rows; the EXE is not.
- **7 of the 8 elevated pickups** were not individually probed — only `FunPickup37`. The code path
  is generic (`walk_in = base_above_ground <= 1.10`), but the other seven were not walked.
- **The sign is three 1280×720 stills** at one stand each (start, 3 m left, 3 m right; default
  unlocked ink, the probe's own hour). Locked ink, other hours, other angles and other aspect
  ratios were not shot. I measured the full-size PNGs and looked at the 800×450 previews; no human
  looked on a monitor, and no child read it. The left stand's second line is exactly 24 px, with no
  margin above the floor.
- **The gate was not re-run** by this audit: totals are counted from the `49ac3b8` logs and the
  summary's commit/exit lines; HEAD differs from the gate commit in documents only.
- **Not legal advice.** I fetched the seven URLs on 15 December 2026 and each file is byte-identical
  to its upstream; whether the credits table is legally complete is not something a hash can prove.
- The old 320 stills' real-plate numbers quoted in the 323 correction are the 322 audit's; I did
  not re-measure `godot/build/qa/320/` in this piece.
- Nothing here is a playtest or hardware/GPU evidence.
