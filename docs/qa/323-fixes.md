# 323 — close the five findings of the 322 audit: licences, CI package, elevated pickups, real sign plate, wording slips

Date: 15 December 2026. Branch `godot-development`. Start HEAD **`f044a1f`**,
tree clean. Code and record commits: **`bc98405`** (licence texts and credits),
**`f915471`** (CI workflow packaging), **`94d54e1`** (elevated pickups and
probe), **`e2aecc2`** (sign type, real-plate probe and 320 record correction),
**`49ac3b8`** (speech wording, 230/321 notes and `$outDir`). Gate run on
**`49ac3b8`**, clean tree, nothing written during the run. This record and the
two ledger entries are the commit after it; HEAD differs from the gate commit in
documents only. No version bump (`godot-alpha.11.61`), no release export, no
seal, no publish, no regrade, fog/exposure, pin, renderer/driver, movement, jump,
glide, reward or new-system change.

Runs: `godot/build/qa/323-suite/` (the gate), `godot/build/qa/323/sign2/`
(`qa_318_sign.gd`), `godot/build/qa/323/pickup/` (`qa_321_crouch.gd`), and
`godot/build/qa/323/export-proof/` (copies of the export sums and text files).
All are under `godot/build/`, which is gitignored, so every log below can be
re-run.

## 1. Licence texts beside the EXE (release blocker)

**What changed.** `godot/licenses/` held only `Apache-2.0.txt` at start. It now
holds seven files: the three font licences (copied byte-identical from
`godot/assets/fonts/`), the Apache text, a Godot MIT text, the project's own
MIT text and a CC0 1.0 text. `godot/ASSET_CREDITS.md` ("Licence texts shipped
with the game") now lists each file beside the EXE, its licence, the URL it was
taken from and its SHA-256; the old `assets/fonts/...` paths were corrected to
`licenses/...`. Both export presets name all seven files in `include_filter`
(they also remain in the embedded pack). `build.ps1` already copies every file
in `godot/licenses/` to `licenses/` beside the EXE; no change to that loop was
needed.

**The licence table (every item the credits name has a file beside the EXE; no
licence named in the credits lacks a file).**

| Item the credits name | Licence named | File beside the EXE | Source URL | SHA-256 |
|---|---|---|---|---|
| Quaternius Nature Pack; Quaternius Animals Pack — Honeybee | CC0 1.0 Universal | `licenses/CC0-1.0.txt` | <https://creativecommons.org/publicdomain/zero/1.0/legalcode.txt> | `a2010f343487d3f7618affe54f789f5487602331c0a8d03f49e9a7c547cf0499` |
| Fredoka | SIL Open Font License 1.1 | `licenses/OFL-Fredoka.txt` | <https://raw.githubusercontent.com/google/fonts/main/ofl/fredoka/OFL.txt> | `5c9e7eee5c6b25f4b05b8d53b2e470ea4962f9ced742d044a98f7d95d1375bab` |
| Nunito | SIL Open Font License 1.1 | `licenses/OFL-Nunito.txt` | <https://raw.githubusercontent.com/google/fonts/main/ofl/nunito/OFL.txt> | `580df76c95a1ec5ab878ceb25bb3d85c6a076804e9c970c8c6972aea775fdf65` |
| DejaVu Sans | Bitstream Vera Fonts licence | `licenses/LICENSE-DejaVu.txt` | <https://raw.githubusercontent.com/dejavu-fonts/dejavu-fonts/master/LICENSE> | `7a083b136e64d064794c3419751e5c7dd10d2f64c108fe5ba161eae5e5958a93` |
| Kokoro-82M voice clips | Apache License 2.0 | `licenses/Apache-2.0.txt` | <https://www.apache.org/licenses/LICENSE-2.0.txt> | `cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30` |
| Godot Engine 4.7.2 | MIT License | `licenses/MIT-Godot.txt` | <https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/LICENSE.txt> | `b0435e3b3e4e55238f05f4b306f30524a1b2e20147810d436eaa554fa6855c80` |
| Project-generated work | MIT License, copyright 2026 kidseib2 | `licenses/MIT-StarlightHollow.txt` | <https://github.com/kidseib/starlight-hollow/blob/godot-development/LICENSE> | `87692dba6485fd435a66809f7c032484f45b477433d191e8d8a661c266a773a9` |

Sizes: CC0 7,048 bytes, OFL-Fredoka 4,388, OFL-Nunito 4,385, DejaVu 8,816,
Apache 11,358, MIT-Godot 1,149, MIT-StarlightHollow 1,065. The three font files
are byte-identical to both the copies in `godot/assets/fonts/` and fresh
downloads from the URLs above (`cmp` returned 0 for all three). The project MIT
text is copied byte-identical from the repository root `LICENSE`.

**Proof.** The throwaway export (`-Gate build/qa/323-suite`) put all seven files
in `licenses/` beside the EXE; `sha256sum -c SHA256SUMS` read 11/11 `OK`; each
exported licence file compared byte-identical (`cmp`) to its source (font copies,
upstream downloads, root `LICENSE`); 7 licence files + 2 credits files all match
their sources. See §4 for the file list.

## 2. The CI package (`.github/workflows/godot-playtest.yml`)

**What changed** (`f915471`). The workflow runs on Ubuntu with the Linux engine,
so it does not call the Windows PowerShell `build.ps1`; it copies the same list:

- `windows-preview` now has a step **"Package credits, licences and SHA256SUMS
  beside the EXE"** after the export. It writes `BUILD.txt` (version, exe name,
  byte size, UTC minute — the same four lines `build.ps1` writes), copies
  `docs/ASSET_CREDITS.md` → `ASSET_CREDITS.md`, `godot/ASSET_CREDITS.md` →
  `RUNTIME_CREDITS.md`, `godot/licenses/*` → `licenses/`, then writes
  `SHA256SUMS` as sorted `<sha256> *<relative/posix/path>` over every file
  except itself, checks the line count equals the file count, and runs
  `sha256sum -c SHA256SUMS`.
- The upload-artifact path changed from the EXE alone to
  `godot/build/windows/` (all files + `licenses/`).
- `adventure-alpha-release` now copies the whole artifact set into
  `build/release/` and zips it with `zip -r -D` (no directory entries) together
  with `START-HERE.txt`, `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`.
  `SHA256SUMS.txt` (the release-asset sums) and the release notes now list
  `RUNTIME_CREDITS.md` and `BUILD.txt` too.
- The name-list assertion was replaced. It now asserts the zip namelist equals
  exactly these 15 names:

```text
StarlightHollow.exe
START-HERE.txt
DEVELOPER-CONSOLE.md
PORTABLE-SAVES.md
ASSET_CREDITS.md
RUNTIME_CREDITS.md
BUILD.txt
SHA256SUMS
licenses/Apache-2.0.txt
licenses/CC0-1.0.txt
licenses/LICENSE-DejaVu.txt
licenses/MIT-Godot.txt
licenses/MIT-StarlightHollow.txt
licenses/OFL-Fredoka.txt
licenses/OFL-Nunito.txt
```

  Removed from the set fails the assertion (`set(names) == expected`); an extra
  name also fails it. A second assertion reads `SHA256SUMS` from inside the zip
  and requires its covered paths to equal the 11 artifact files (the EXE, the
  two credits, `BUILD.txt` and the seven licences), so a missing licence or a
  sums row for a missing file fails too. The release re-download loop also
  checks `RUNTIME_CREDITS.md` and `BUILD.txt` as release assets.

**Not run.** The workflow was not run. Its YAML parses (`Bun.YAML.parse`:
`prepare, windows-preview, android-preview, adventure-alpha-release`). The bash
packaging block was not executed on an Ubuntu runner here; the same commands
were checked on the Windows side by the `build.ps1` export (§4), but `zip -r -D`
was not run here (this Git Bash has no `zip`).

## 3. Elevated pickups (ruling)

**What changed** (`94d54e1`). `godot/world/fun_pass.gd` gained one named
constant:

```gdscript
## 323: the highest base a pickup can have above its own ground and still be
## hand-reachable for the walk-in pickup. The 32 standing/lowered pickups sit
## at 0.88 m and 0.43 m; the 8 elevated pickups sit at 1.60 m (1.49–1.71 m with
## the bob), above a child's head, so those stay on the aimed zap only.
const WALK_IN_MAX_BASE_HEIGHT := 1.10
```

`_create_pickup` computes each pickup's base height above its ground
(`node.position.y - _ground_at(at.x, at.z)`: 0.88 standing, 0.43 lowered,
1.60 elevated) and stores `"walk_in": base_above_ground <= 1.10`. `_process`
keeps the 321 flat horizontal test `Vector2(dx, dz).length() < 1.45` **only for
`item.walk_in`**; the 8 elevated pickups never enter the walk-in test and remain
on the aimed zap. No y test was reintroduced, so the 321 crouch-height
independence stays for the 32 hand-reachable pickups.

**The 321 record sentence corrected.** `docs/qa/321-crouch-and-credits.md`
(elevated-pickup consequence and §7) now says: the old orb-to-child-node 3D
vertical gap for an elevated pickup was `1.50 m ± 0.11 m bob = 1.39–1.61 m`, so
the old `< 1.45 m` rule could fire when the orb was at the bottom of its bob
within about `0.41 m` horizontally — directly underneath, not from the side. It
was not "never fired before". Old text kept visible with a `[Corrected by 323]`
marker.

**Probe** (`qa_321_crouch.gd`, run `godot/build/qa/323/pickup/`,
`qa_321_crouch.log`): **50 checks, 0 failures**, exit 0. Pickup inventory:
`CROUCH321_PICKUPS total=40 crouched=1 standing=31 elevated=8 other=0`; the
elevated item chosen is `FunPickup37` at `(2, 0, -19)`, base 1.600 m above
ground, `walk_in=false`. New rows:

| item | child | route, distance | aimed | taken | rise | hidden |
|---|---|---|---|---|---|---|
| elevated (`FunPickup37`) | standing | walk 1.25 m | false | **false** | 0.000 | false |
| elevated | crouched (held 0.45 m lower) | walk 1.25 m | false | **false** | 0.000 | false |
| elevated | standing | zap 2.00 m | **true** | **true** | 0.900 | true |
| elevated | crouched | zap 2.00 m | **true** | **true** | 0.900 | true |

The 32 hand-reachable pickups still behave as in 321: all four walk-ins at
1.25 m take (rise 0.790–0.975 m), none at 1.50 m, all four zaps at 2.00 m take
(rise 0.900 m, hidden). The find half is unchanged (same prompt, held hand,
ring, lift and pop for standing and lowered child).

## 4. The sign, done honestly

**What changed** (`e2aecc2`). `godot/tools/qa/qa_318_sign.gd` no longer uses a
glyph block + 18 px box as the plate. It reads the real plate from the
label-hidden `-bg` still as the connected dark region (WCAG relative luminance
< 0.15) containing the glyph block, takes that component's bounding box as the
plate, reports the true margins, requires **line height ≥ 24 px** at all three
stands and **zero foreign bright pixels anywhere on the real plate** in the full
still. The pair of stills is retaken until no green leaf is on the real plate.

`godot/world/adventure/island_runtime.gd` raised the title from font 52 to
**60** (`pixel_size` 0.026, outline 15 unchanged), title local y from 7.90 to
**8.15 m**, and grew the plate from 9.2 × 5.0 m to **9.2 × 5.45 m** at local y
**7.53 m** so the plate bottom stays on/just above the arch and the top margin
stays ~9–11 px. `docs/qa/320-arch-name.md` has a `[Corrected by 323]` block and
in-place markers; its old wrong text is kept visible.

**Real-plate numbers** (`godot/build/qa/323/sign2/qa_318_sign.log`; **30 checks,
0 failures**, exit 0). Line height is the probe's mask-row measure; contrast is
WCAG median glyph pixel vs median label-hidden plate pixel, per letter.

| Stand | Line height (floor 24) | Worst letter | Glyph block | Real plate bbox (rows) | True margins L/R/T/B | Plate fill of bbox | Foreign px on plate |
|---|---|---|---|---|---|---|---|
| start | **31 px** | **9.84:1** 'S' (line 1, letter 1) | (192,61) 167×85 | (162,50) 230×136, rows 50..185 | **L30 R33 T11 B40** | 94.2% | 0 |
| left (3 m) | **25 px** | **9.99:1** 'a' (line 1, letter 6) | (599,96) 137×69 | (576,87) 182×111, rows 87..197 | **L23 R22 T9 B33** | 98.4% | 0 |
| right (3 m) | **26 px** | **9.88:1** 'S' (line 1, letter 1) | (476,69) 141×72 | (451,59) 189×117, rows 59..175 | **L25 R23 T10 B35** | 97.1% | 0 |

- **All three stands now read 24 px or more with the real plate measured:**
  31 / 25 / 26 px (were 27 / 22 / 23 at font 52; the 20 px floor is gone).
- Every letter is 7:1 or better at all three stands; plate fill below 100% is
  the perspective trapezoid's own bbox, not a dark-field failure (all plate
  pixels are plate; 0 foreign bright px, glyph area 100% plate).
- No arch part crosses a glyph or the plate (0 foreign px across the whole real
  plate at all three stands). The plate bottom rows are 185 / 197 / 175 (the
  320 audit measured the old real plate bottom at 184 / 197 / 174), so the plate
  stays on/just above the arch at all three stands. Viewed as 960×540 previews:
  the name reads "Sunbeam / Meadow", cream on the dark plate, plate just above
  the arch, no visual defect from the larger type.
- For comparison, the 320 audit's own pixel pass over the old stills gave real
  plate bboxes (163,62) 229×123, (577,96) 181×102, (452,69) 188×106 and true
  margins L41 R43 T10 B39 / L31 R31 T9 B32 / L33 R32 T9 B33. The new bboxes'
  margins are smaller only because the title is larger; the top margins stay
  9–11 px and the sides/bottom stay 22–40 px.

## 5. The small slips

- `godot/world/adventure/speech_policy.gd` (three comments, including line 23):
  a wrong third slot is reported with `push_error` **at parse time** (one engine
  ERROR line per distinct value); it is **not a load failure** — the game keeps
  running and the line falls back to CUT. `docs/qa/321-crouch-and-credits.md`
  §3 says the same ("reported with `push_error` at parse time; the line falls
  back to CUT, not a hard failure").
- `docs/qa/230-speech-policy.md` §3 quotes the current engine line
  `ERROR: SPEECH321 bad speech policy 'wait' (typeof 4): a line's third slot
  must be absent (CUT), true (WAIT) or "must" (FORCE); the line runs as CUT`
  and says the old stdout `SPEECH230 unknown policy=…` line is gone; its
  boundary line reference was updated to `speech_policy.gd:73`.
- `godot/tools/qa/windows/build.ps1`: `BUILD.txt` is now written through
  `(Join-Path $outDir "BUILD.txt")` like every other output, not `$Out`. The
  script parses clean and the export below wrote `BUILD.txt` in the output
  folder.

## 6. Gate and checks

**Full suite on `49ac3b8`, clean tree, nothing written during the run**
(`godot/build/qa/323-suite/suite-summary.txt`):

```text
suite run 2026-12-15 05:52:20 UTC
commit=49ac3b8110d2cf8d5eb5ca70f4ac93aae0fcacdc
tree=clean
entries=73
pass-lines=3288
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Runner exit 0; 73 logs recounted: **3,288 `^PASS`, 0 `^FAIL`**; `art_style.log`
**44 PASS / 0 FAIL** (`Art style smoke: 0 failure(s)`); `version_stamp.log`
**9 PASS / 0 FAIL** (all three roads `godot-alpha.11.61`). Same totals as the
321 baseline: 73 entries, 3,288 pass, 0 fail, exit 0. Logs carry the usual
pre-existing teardown `surface_get_format` lines in unchanged files; none is a
new failure.

Focused runs:
- `qa_318_sign.gd`: **30 checks, 0 failures**, exit 0, `godot/build/qa/323/sign2/`
  (numbers in §4; 12 pre-existing teardown `surface_get_format` script errors).
- `qa_321_crouch.gd`: **50 checks, 0 failures**, exit 0,
  `godot/build/qa/323/pickup/` (numbers in §3).
- `build.ps1` PowerShell parser: OK. Workflow YAML: parses (4 jobs).

## 7. Throwaway export from the gate commit

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1 -Gate build/qa/323-suite -Out build/qa/323-export`
printed `GATE OK commit=49ac3b8110d2cf8d5eb5ca70f4ac93aae0fcacdc entries=73 pass-lines=3288 fail-lines=0 exit=0 tree=clean`,
exit 0, `BUILD_EXIT=0`:

```text
Built ...\godot\build\qa\323-export\StarlightHollow.exe (211,088,672 bytes) godot-alpha.11.61
Credits: ASSET_CREDITS.md (13,315 bytes), RUNTIME_CREDITS.md (20,913 bytes), licenses/ (7 file(s))
SHA256SUMS 11 line(s), all verified: ASSET_CREDITS.md, BUILD.txt, licenses/Apache-2.0.txt, licenses/CC0-1.0.txt, licenses/LICENSE-DejaVu.txt, licenses/MIT-Godot.txt, licenses/MIT-StarlightHollow.txt, licenses/OFL-Fredoka.txt, licenses/OFL-Nunito.txt, RUNTIME_CREDITS.md, StarlightHollow.exe
```

Every file beside the EXE (11 files; `licenses/` holds 7):

```text
ASSET_CREDITS.md
BUILD.txt
RUNTIME_CREDITS.md
SHA256SUMS
StarlightHollow.exe
licenses/Apache-2.0.txt
licenses/CC0-1.0.txt
licenses/LICENSE-DejaVu.txt
licenses/MIT-Godot.txt
licenses/MIT-StarlightHollow.txt
licenses/OFL-Fredoka.txt
licenses/OFL-Nunito.txt
```

`SHA256SUMS` (copied to `godot/build/qa/323/export-proof/SHA256SUMS`):

```text
5cd873a6c9d6e57a63136f4fca70fd7753311949c3cd4b79c29632cb32ffab35 *ASSET_CREDITS.md
e6ac074950ded5b4ced237db9c9bcbdf4b5fc201442dd0cea26b51eaf5c0944f *BUILD.txt
cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30 *licenses/Apache-2.0.txt
a2010f343487d3f7618affe54f789f5487602331c0a8d03f49e9a7c547cf0499 *licenses/CC0-1.0.txt
7a083b136e64d064794c3419751e5c7dd10d2f64c108fe5ba161eae5e5958a93 *licenses/LICENSE-DejaVu.txt
b0435e3b3e4e55238f05f4b306f30524a1b2e20147810d436eaa554fa6855c80 *licenses/MIT-Godot.txt
87692dba6485fd435a66809f7c032484f45b477433d191e8d8a661c266a773a9 *licenses/MIT-StarlightHollow.txt
5c9e7eee5c6b25f4b05b8d53b2e470ea4962f9ced742d044a98f7d95d1375bab *licenses/OFL-Fredoka.txt
580df76c95a1ec5ab878ceb25bb3d85c6a076804e9c970c8c6972aea775fdf65 *licenses/OFL-Nunito.txt
ebf554ae58db63956a637de443273a9a1ab7d0c416e6fc608144e12b937feddf *RUNTIME_CREDITS.md
722449a743960318c323c7ad4b86089a5103689e9cb1ea70f694c1719f02bc53 *StarlightHollow.exe
```

`BUILD.txt` in the export:

```text
godot-alpha.11.61
StarlightHollow.exe
211088672 bytes
2026-12-15 05:53 UTC
```

`sha256sum -c SHA256SUMS` in the folder: **11/11 OK**, exit 0. `cmp`:
exported `ASSET_CREDITS.md` = `docs/ASSET_CREDITS.md`; exported
`RUNTIME_CREDITS.md` = `godot/ASSET_CREDITS.md`; each of the seven licence
files = its source (font copies, upstream downloads, root `LICENSE`). The
`godot/build/qa/323-export` folder was then **deleted** (`test -e` = NO). The
surviving proof folder `godot/build/qa/323/export-proof/` keeps `SHA256SUMS`,
`BUILD.txt`, both credits and the seven licence files under `licenses/`, with a
`README.txt` (added in 324). `sha256sum -c SHA256SUMS` there passes the 10
present files and fails only the `StarlightHollow.exe` row, which cannot be
verified because the throwaway EXE was deleted. `git status` was clean at the gate, during
the export command and after the deletion. No release build was cut, nothing was
sealed or published, and `godot/VERSION` stays `godot-alpha.11.61`.

## 8. What is not proven

- **The workflow was not run.** The CI packaging is proved only by YAML parsing,
  reading the diff, and the equivalent Windows `build.ps1` export above; the
  Ubuntu bash block and `zip -r -D` were not executed here.
- **The throwaway EXE was not launched** (deleted after hashing and file checks).
  That the seven licence texts are also inside the embedded pack rests on the
  export preset `include_filter`, not on opening the EXE or extracting the PCK.
  No one opened the export folder in Explorer or a zip viewer.
- **No child, playtest or listening test.** The sign is three 1280×720 stills
  at the unlocked default hour; the locked ink and other titles/angles/aspects
  were not shot. The stills were viewed as 960×540 previews, not at full size.
- **Only one of the 8 elevated pickups (`FunPickup37`) was probed** for the
  walk-in refusal and aimed zap; the other seven were not individually walked.
  The 32 hand-reachable pickups were represented by `FunPickup30` and
  `FunPickup28`, as in 321.
- **Licence texts are copied from the stated URLs and hash-checked; this is not
  legal advice** and no lawyer reviewed the credits table. The CC0 text was
  fetched from Creative Commons' canonical `legalcode.txt` URL; the Godot MIT
  text from the `4.7.2-stable` tag of the engine repository.
- **The full suite logs retain pre-existing engine error lines** (e.g.
  `surface_get_format` teardown errors in unchanged files); the runner gates
  only `close_clean` and those lines were present in the 321 baseline.
- **Nothing in this piece proves Windows runtime or performance**, and no
  version bump, seal or release was made by order.
