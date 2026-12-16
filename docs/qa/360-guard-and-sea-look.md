# 360 — Universal QA completion guard and the 356 sea look

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `7196905` (clean), version `godot-alpha.11.67`.  
Audited record: `docs/qa/359-audit.md`; earlier records `docs/qa/358-cove-fix.md`
and `docs/qa/356-cove.md`.  
No version bump, export, seal, art-direction change or prop move. Commits:
`73a913f` (universal guard + suite crash fixture), `ba2be2e` (sea look shader,
credits, 360 probes), `1ac5f4a` (stamp the `third_person` probe the guard
caught), record/checkpoint on top. All numbers below were measured in this
piece unless a quoted value is explicitly attributed to 359.

## Verdicts

| Item | Result |
| --- | --- |
| 1. Completion guard universal | **Fixed and proven both ways.** Default stamp is `false`; every suite probe stamps `_complete()` or opts out explicitly; unguarded crash fixture prints FAIL, exits 1 and the runner reports FAIL; suite entry `guard_fixture` requires that loud failure; normal and early-exit probes pass. |
| 2. Sea look back toward 356 | **Restored.** Final sea-pixel means are within **1.8%** of 356 in red, **0.5%** in green and **0.3%** in blue; sea pixels changed by more than 24 = **0** at shore, strand-east and strand-west (was 73.8–87.8%). Cost over hidden sea **+0.085 ms** [95% CI −0.029, 0.199] vs 356 lit shader **+0.518 ms** saved. |

---

## 1. Completion guard

### What was wrong

358 added `_scenario_completed()` in `godot/tools/qa/qa_base.gd`, but its
default returned `true`. Only `qa_356_cove_positions.gd` overrode it. 359 proved
this with an unguarded throwing fixture: 2 checks, 0 failures, exit 0, runner
`ok`. A generic probe that died mid-way still read as a pass.

### What changed

- `godot/tools/qa/qa_base.gd` (SHA-256
  `301ce12bd0032859361dbdffb87f87cc3201d85ec5b3db481794956f462f5f54`):
  - `completed` starts `false`; `early_exit_allowed` starts `false`.
  - `_complete()` sets the completion stamp. Every probe calls it on the last
    line of `_scenario()`.
  - `_allow_early_exit()` is the only opt-out. It is called inside the branch
    that returns early, so the opt-out is visible in the probe's own code.
  - `_scenario_completed()` returns `completed or early_exit_allowed`. If false
    after `await _scenario()`, `_run()` records
    `FAIL: the probe reached its own end (no script error aborted it)`, adds a
    failure and exits 1.
- All **23** real suite probes that extend `qa_base.gd` now call `_complete()`
  at the end of `_scenario()` (the 24th suite entry extending `qa_base.gd` is the
  unguarded crash fixture, which must not stamp; corrected in 361 from "24").
  This includes `qa_third_person.gd`, which was missed in
  the first pass because its `extends` line is not line 1; the first clean-tree
  suite on `ba2be2e` failed only that entry (54 checks, 1 failure: the guard
  line) and `1ac5f4a` stamps it (53 checks, 0 failures).
- **Explicit opt-outs added:**
  - `qa_197_settings.gd`: the `STARLIGHT_QA_197_DIRECT=1` frame-pair branch
    calls `_allow_early_exit()` before its intentional early return.
  - `qa_238_secrets.gd`: the three environment modes (`STARLIGHT_QA_RESUME=1`,
    `STARLIGHT_QA_MEASURE=1`, `STARLIGHT_QA_STILLS=1`) each call
    `_allow_early_exit()` before returning.
  - `qa_359_fixture_early_exit.gd` (kept as 359 history, not a suite entry) now
    calls `_allow_early_exit()`.
  - New `qa_360_fixture_early_exit.gd` is the passing early-exit fixture.
  Any other early return in a suite probe is a failure path that already records
  a failed check (or reports a missing world); it does not opt out, so the guard
  also adds its own failure there.
- New suite entry: `guard_fixture||tools/qa/qa_360_fixture_unguarded.gd` in
  `godot/tools/qa/run_suite.sh`. Both runners (`run_suite.sh` and
  `tools/qa/windows/qa.ps1`) special-case that entry: it passes only when the
  process exits non-zero, its `QA ... failure(s)` count is at least 1, and the
  log contains the guard's `FAIL: the probe reached its own end` line. If the
  guard ever weakens and the fixture reads clean, `guard_fixture` fails the
  suite.
- `qa_356_cove_positions.gd` uses the universal `_complete()` stamp (its private
  override is removed). The header of `qa_356_cove_check.gd` now describes the
  universal guard and the `_complete()` / `_allow_early_exit()` rule (and its
  lighthouse wording is "taller than every new prop").
- `docs/qa/358-cove-fix.md` section 3 now records that the 358 hook was opt-in,
  that 360 made it universal, and that the 358 proof probe is historical.

### Proof, both ways

All fixture logs are copied under `godot/build/qa/360-guard/`; the headless
runner flags were the same as the suite.

| Probe | Behaviour | Checks / failures | Exit | `qa.ps1 -Scenario` output |
| --- | --- | ---: | ---: | --- |
| `qa_360_fixture_unguarded.gd` (no stamp, no opt-out) throws at `get_path` on a null node | `SCRIPT ERROR: Cannot call method 'get_path' on a null value.` then `ERROR: FAIL: the probe reached its own end (no script error aborted it)` | 3 / **1** | **1** | `FAIL qa_360_fixture_unguarded (exit=1, 1 failure(s))`, `SCENARIOS FAILED: 1`, exit 1 — **not `ok`** |
| `qa_360_fixture_early_exit.gd` (`_allow_early_exit()` in its early branch) | one PASS then intentional `return` | 2 / 0 | 0 | `ok qa_360_fixture_early_exit`, `SCENARIOS PASSED`, exit 0 |
| `qa_359_fixture_guarded.gd` (still overrides `_scenario_completed()`) | script error, guard FAIL | 3 / 1 | 1 | — |
| Normal probe: `qa_356_cove_positions.gd` (windowed via `qa.ps1 -Scenario`) | full probe | **11 / 0** | 0 | `ok qa_356_cove_positions`, exit 0 |
| Real probe caught unstamped: `qa_340_crouch.gd` before its stamp | `FAIL: the probe reached its own end …` | 95 / 1 | 1 | runner FAIL; after adding `_complete()`: **94 / 0**, exit 0 |
| Real probe caught unstamped: `qa_third_person.gd` in the first suite (`ba2be2e`) | guard FAIL | 54 / 1 | 1 | suite `FAIL third_person (exit=1 failures=1)`; after stamp: **53 / 0**, exit 0 |

`qa_356_cove_positions.gd` windowed run: **199 `POS356_*` lines**. Compared
with 358's 199-line log (`C:/Users/error/AppData/Local/Temp/358/pos-after/run.log`)
the diff is **0 lines after masking engine-generated node-name suffixes** (e.g.
`@MultiMeshInstance3D@3441` vs `@3523`); all position, count, RNG and flag data
are identical (`children=47`, `rng_state=-2905092805382076337`). A headless run
does not initialise MultiMesh transforms (all-zero clouds), so the windowed
runner result is the one used here.

### Suite entry and totals

The new entry is `guard_fixture` (`qa_360_fixture_unguarded.gd`). It adds **2
PASS lines** (the shared boot check and the fixture's own check) and its
intended guard failure is printed as `ERROR: FAIL: …` (not `^FAIL`), so the
suite's `^FAIL` line count stays 0 while the entry is verified through its
nonzero exit, `failure(s)` count and guard line. First clean-tree run on
`ba2be2e`: `entries=76 pass-lines=3461 fail-lines=0 exit=1 verdict=SUITE FAILED:
1 script(s)` only because `third_person` was not stamped. Passing clean-tree
re-run on `1ac5f4a`, `godot/build/qa/360-suite2/suite-summary.txt`:

```
suite run 2026-12-16 14:40:31 UTC
commit=1ac5f4aee1ef2bb175f3be3e505d93510fd499fc
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recounted from the 76 logs: **76 entries, 3,461 `^PASS`, 0 `^FAIL`, exit 0**;
the only log with `^SCRIPT ERROR` is `guard_fixture.log` (the designed crash).
Subtotals: `art_style` **44/0**, `game_feel` **43/0**, `reachability`
**128 checks / 0 failures** (`REACH327_TABLE rows=126`,
`REACH327_SUMMARY taken=126/126 failures=0`), `bridge_cross` **8/0**,
`ground_sites` **50/0**, `version_stamp` **9/0**, `third_person` **53/0**.
The entry line in the runner output is
`ok   guard_fixture (expected loud crash: exit=1 failures=1)`.

Separate runs on 360: `qa_356_cove_check` **90/0, exit 0**
(`COVE356_SHADOW geometry_nodes=9 mesh_nodes=3 multimesh_nodes=6
all_shadow_off=true`; `godot/build/qa/360-check/qa_356_cove_check.log`);
`qa_340_crouch` **94/0, exit 0**
(`godot/build/qa/360-crouch2/qa_340_crouch.log`); `qa_356_cove_positions`
**11/0, exit 0** (`godot/build/qa/360-pos/qa_356_cove_positions.log`); views
**11/0, exit 0**.

---

## 2. Sea look

### What was wrong

The 358 shader used `render_mode unshaded, cull_disabled` with one ripple sine,
a narrow glint and a scalar `1.12` brightness factor. Our own 360 look probe
(`qa_360_look.gd`, same design as 359's) reproduced 359's finding before any
change: sea-pixel means were red 13–23% low, green 7–9% low, blue within 1.7%,
and 73.8–87.8% of sea pixels changed by more than 24 against the 356 lit shader.
The crossing wave directions and the wider specular glint were gone.

### What changed

`godot/world/cove_sea.gdshader` (SHA-256
`f4ef6600166cab65244ee91ba044a4703ce49c2c891bc5a484a2f004631b5a9c`; 356 hash
`669463e1…`, 358 hash `3ebda8b6…`):

```glsl
shader_type spatial;
render_mode unshaded, cull_disabled;
...
float ripple = sin(world_point.x * 0.42 + TIME * 0.55) * 0.5
	+ sin(world_point.z * 0.37 - TIME * 0.42) * 0.5;
float glint = smoothstep(0.55, 0.95, ripple);
float swell = sin(world_point.x * 0.11 + world_point.z * 0.09 + TIME * 0.25) * 0.5 + 0.5;
float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
vec3 base = sea_color * vec3(1.29, 1.23, 1.085) * (0.94 + swell * 0.08);
ALBEDO = base + glint * vec3(0.18, 0.24, 0.23) + fresnel * vec3(0.145, 0.16, 0.09);
```

- Crossed ripples move against each other on X and Z; a slow swell modulates
  the base; the wider `smoothstep(0.55, 0.95)` glint restores the sparkle.
- Per-channel base gains (1.29, 1.23, 1.085) match the 356 lit base colour.
- A cheap grazing-angle term (`pow(..., 5.0)`) adds a warm sky tint that lifts
  the mid and far bands where the 356 lit shader's sky/specular reflection was
  strongest; it is ~0 at the near foam line.
- Still `unshaded, cull_disabled`; default opaque depth write/test; no fog or
  exposure setting changed (probe still shows fog and exposure affecting the
  sea: nofog changes 8.9–13.4% of sea pixels, exposure 1.50 changes 99.9–100%).
- Colour ramp order unchanged: pale foam at the shore, bright shallow
  turquoise, teal to deep blue. Final classes counted in the shore mask: foam
  71,863 / shallow 53,912 / deep 16,970 (strand-east 27,271 / 50,336 / 20,556;
  strand-west 39,217 / 59,855 / 20,805).
- `godot/ASSET_CREDITS.md`, `docs/qa/356-cove.md` and `docs/qa/358-cove-fix.md`
  record the new hash and the two older ones. `cove-sea.glb` (672 tris, 26,624
  bytes, SHA-256 `736d2858…`), the other eight GLBs, the ring geometry, the
  builder, VERSION and all runtime placement files are untouched.

**361 audit note (16 December 2026).** The guard was re-tested independently
(`docs/qa/361-audit.md`): the unstamped crash fixture and early-exit fixture
behave as recorded here, but the guard only sees a crash that aborts the direct
body of `_scenario()` before its last line. A runtime error inside an awaited
helper returns to `_scenario()`, which then still reaches `_complete()`; a crash
after `_complete()`, or after `_allow_early_exit()` (including inside the awaited
work before the opt-out in `qa_238_secrets.gd` RESUME/MEASURE/STILLS and
`qa_197_settings.gd` DIRECT), still reads `ok` and exits 0. So "a probe that dies
part-way never stamps it" is not true for helper crashes; the next guard fix
must also fail on engine script errors and move the opt-outs before their
awaited work.

### Look evidence (same comparison as 359)

`qa_360_look.gd` (copy of 359's look probe with the universal `_complete()`
stamp; 35 checks / 0 failures, exit 0). Frozen same-process 1280×720 stills at
the five 356 stands; masks and means by `godot/tools/qa/359/pixel_audit.ps1`,
threshold sum |ΔRGB| > 24. Before = 358 shader measured in this piece
(`C:/Users/error/AppData/Local/Temp/360/pixel-before.txt`), after = final 360
shader (`pixel-final.txt`). Both compared against the exact 356 lit shader in
the same process (`old356`).

| Stand | Sea mask px | Version | Mean RGB | vs 356 (R, G, B) | Changed >24 | Mean abs |
| --- | ---: | --- | --- | --- | ---: | ---: |
| shore | 125,775 (13.65%) | 358 before | 128.8, 210.1, 214.6 | −13.2%, −6.6%, +0.5% | 92,791 (73.8%) | 17.8 |
| shore | 125,775 | **360 after** | **150.3, 223.8, 213.6** | **+1.3%, −0.5%, 0.0%** | **0 (0.0%)** | 0.0 |
| shore | — | 356 reference | 148.3, 225.0, 213.6 | — | — | — |
| strand-east | 77,607 (8.42%) | 358 before | 89.7, 184.3, 199.4 | −23.4%, −9.3%, −1.5% | 68,103 (87.8%) | 19.9 |
| strand-east | 77,607 | **360 after** | **119.1, 203.9, 202.8** | **+1.6%, +0.2%, +0.1%** | **0 (0.0%)** | 0.0 |
| strand-east | — | 356 reference | 117.2, 203.4, 202.5 | — | — | — |
| strand-west | 99,072 (10.75%) | 358 before | 101.2, 188.3, 202.5 | −22.2%, −8.8%, −1.7% | 81,288 (82.1%) | 21.3 |
| strand-west | 99,072 | **360 after** | **132.5, 207.6, 206.6** | **+1.8%, +0.5%, +0.3%** | **0 (0.0%)** | 0.0 |
| strand-west | — | 356 reference | 130.1, 206.5, 206.0 | — | — | — |

`changed >24 = 0` means no sea pixel's sum of absolute RGB differences exceeds
24; it does not mean byte-identical pixels. The three sea means are within
1.8% red, 0.5% green and 0.3% blue of 356. Animation baseline was 0 pixels at
arrival, shore, strand-east and strand-west; at harbour this run had a 97-pixel
(0.01%) non-sea animation baseline and `shader_look` changed the same 97 pixels
(0 sea difference). Arrival `hide_sea` changed 432 px (0.05% sliver), unchanged.

Band means (same probe, shore `near / mid / far`): after 198.5,254.1,230.3 /
125.8,231.7,215.7 / 112.6,178.1,190.5 versus 356 195.9,254.3,227.9 /
125.1,235.1,216.1 / 110.1,178.3,193.0; strand-east after 138.2,239.9,218.0 /
113.5,217.7,211.2 / 114.5,170.9,186.3 versus 356 136.1,241.3,216.5 /
112.8,218.1,210.6 / 111.5,168.5,186.8; strand-west after 185.7,250.5,232.3 /
118.0,222.4,212.6 / 115.6,172.6,187.8 versus 356 181.4,250.9,230.2 /
117.1,222.1,211.9 / 113.1,169.9,188.1.

Fresh-process view stills (`qa_356_cove_views.gd` 11/0) at the five stands were
compared with 359's 356-after stills (`godot/build/qa/359-cove/views-after356`)
by the same pixel sum >24 rule:

| Stand | 356 after vs 360 after | 359's 356 after vs 358 after (for scale) |
| --- | --- | --- |
| arrival | 1,044 px (0.11%) | 2,247 (0.24%) |
| harbour | 2,285 px (0.25%) | 6,297 (0.68%) |
| shore | 7,837 px (0.85%) | 93,175 (10.11%) |
| strand-east | 8,287 px (0.90%) | 69,165 (7.50%) |
| strand-west | 9,763 px (1.06%) | 83,483 (9.06%) |

Fresh-process stills carry animation/run noise; the frozen same-process masks
above are the authoritative sea comparison. 360 stills are in
`godot/build/qa/360-cove/look/` (frozen, current/hidden/old356) and
`godot/build/qa/360-cove/views-after360/` (fresh views); 960×540 previews of
the shore, strand-east and strand-west stills were opened and read: pale foam
at the shore, crossed ripple glints, bright turquoise shallows and teal-to-deep
blue horizon read again.

### Cost evidence (359 cycling design)

`qa_360_sea_cycle.gd` (copy of 359's cycle probe with the `AUD360_` tag and
`_complete()`; 6 checks / 0 failures, exit 0) and
`godot/tools/qa/360/analyze_cycle.cjs`. One process, shore stand, Low preset,
1920×1080 window, 120 frames per sample, vsync disabled and `max_fps=0`
re-asserted before every sample, warm cache
(`AUD360_CYCLE_CACHE cold=false imported_files=17326
user_shader_cache_files=279`), host CPU and memory logged before and after
every sample (11–43% across the log). One discarded warm-up sample per mode
and one discarded warm-up round N,C,H, then 6 measured rounds, one per
permutation of N,C,H. Pre-registered-style cap/outlier rule from 359's
Addendum 2: a sample is invalid if the 60.5 Hz cap signature (fps 60.0–61.0,
ms 16.20–17.00, max ≤ 18.0), or fps < 80, over22 > 5, max > 22.0, vsync != 0,
max_fps != 0 or wrong frame count; an invalid sample repeats its round/slot.
Result: **6/6 rounds accepted first try, 0 rejects, 0 invalid samples, 24
samples**. N = exact 356 lit shader (inline), C = 360 tree shader, H = CoveSea
hidden. Log `godot/build/qa/360-cove/logs/cycle.log`, analysis
`cycle-analysis.txt`.

| Mode | fps mean | ms mean (range) | draws | prims |
| --- | ---: | --- | --- | --- |
| N = 356 lit shader | 113.08 | 8.843 (8.72–9.07) | 86 | 673,030 |
| C = 360 shader | 120.15 | 8.325 (8.18–8.50) | 86–87 | 673,030–673,606 |
| H = sea hidden | 121.40 | 8.240 (8.16–8.35) | 85–86 | 672,358–672,934 |

| Pair (positive = first slower) | Mean ms [95% CI] | SD / 80% floor | First slower |
| --- | --- | --- | ---: |
| N − C | **+0.518 [0.412, 0.625]** | 0.101 / 0.144 | 6/6 |
| C − H | **+0.085 [−0.029, 0.199]** | 0.108 / 0.154 | 4/6 |
| N − H | **+0.603 [0.532, 0.675]** | 0.068 / 0.097 | 6/6 |

- Our shader C is **8.325 ms**, against 359's measured C (358 one-ripple shader)
  of **8.217 ms** = **+0.108 ms slower** in our run. Our N (8.843 vs 359's
  8.837) and H (8.240 vs 359's 8.255) are nearly identical, so the comparison
  is on a similar host state; cache counts differ slightly (17,326/279 vs
  17,190/274) because this tree adds QA files.
- Cost over hidden sea is **+0.085 ms** (95% CI crosses zero, below the
  0.154 ms 80% floor, 4/6), versus the 356 lit shader's **+0.603 ms** over
  hidden and 358's −0.038 ms in 359. It buys a measured pixel match back to 356
  and stays far cheaper than the lit shader: **0.518 ms saved** against N.

---

## Could not prove

- No GPU timer or per-pass split; cost is one host (ASUS ROG Ally, Low preset,
  warm cache), one stand (shore), one process, 120 frames per sample. No
  cold-cache, other hardware, Medium/High preset or other stands.
- Look is frozen same-process 1280×720 still comparison and an adult's read of
  downscaled stills, not a child or human playtest and not a numeric
  readability score. `changed >24 = 0` is a threshold statement, not pixel
  identity; means still differ by 0.1–2.2 per channel.
- No shadow-map render; the shadow check still reads `cast_shadow` only.
- No export, packed build or seal; no version bump; no audio listened to.
- The 60.5 Hz present cap from 359 was not investigated here; the cycle run had
  no capped/invalid samples.
- Historical ad-hoc probes under `godot/tools/qa/` that are not suite entries
  and were not touched here do not call `_complete()`; they will now fail loud
  until they either stamp `_complete()` or call `_allow_early_exit()` in an
  intentional early branch. Suite probes, `qa_356_cove_*`, `qa_340_crouch` and
  the 360 probes are updated.
