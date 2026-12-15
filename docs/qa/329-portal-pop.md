# 329 — The portal-pickup pop defect is fixed and the walk probe catches it

Date: 15 December 2026  
Branch: `godot-development`  
Start HEAD: `d860bd7a637ce79edd5631c57fe02e1fdccbd832` (328 audit)  
Game commit: `11d3f92` — `329: place every pickup take reach outside the portal trigger so the pop completes`  
Probe commit: `a4c1612` — `329: keep walking past each walk-in take so the reach probe fails a portal cut`  
Gate commit: `a4c1612515b7baf95bbb0841357ca3b244cbf141`  
Version: `godot-alpha.11.62` (not bumped; build 11.62 was not re-cut, its seals were not touched).

## 1. Defect reproduced before any change

The 328 audit found that `godot/world/fun_pass.gd:400-413` `_portal_safe_at` tested a point
farther from the portal (`cx + dx/d * take`) instead of the nearest point of the pickup's take
reach, so pickups could sit inside the 2.35 m portal trigger
(`godot/world/adventure/island_runtime.gd:647-653`). A straight walk past the pickup took it,
then the portal fired while the pop was still rising and the island changed.

Temporary repro script (gitignored, removed after the run): `godot/build/qa/329/repro.gd`.
Each case stands 2.8 m from the pickup on the far side from the portal, faces the orb, holds
`W` through the take and keeps holding it past the pickup; it records the nearest portal
distance, take frame, travel frame, hidden frame and pop peak. Log
`godot/build/qa/329/before/repro.log`.

| Case (old tree `d860bd7`) | Pickup-to-portal horizontal | Pickup ground point 3D | Take frame | Travel frame → island | Hidden frame | Pop peak |
|---|---:|---:|---:|---:|---:|---:|
| Meadow `FunPickup26` → words portal | 0.924 m | 1.959 m | 15 | 23 → `words` | never | 0.654 m |
| Meadow `FunPickup20` → falls portal | 1.392 m | 1.661 m | 15 | 22 → `falls` | never | 0.588 m |
| Meadow `FunPickup39` → hollow portal (locked in this script) | 1.642 m | 1.807 m | 15 | none | 32 | 0.899 m |
| Grove `FunPickup20` → meadow portal | 1.432 m | 1.432 m | 15 | 21 → `meadow` | never | 0.517 m |
| Meadow `FunPickup1` (control) | 39.318 m | 39.319 m | 15 | none | 32 | 0.898 m |

The horizontal gaps match the 328 audit (0.926 / 1.391 / 1.435 / 1.639 m from full-precision
positions; the repro prints rounded coordinates). The three live portals cut the pop 6–8 frames
after the take and the pickup never hid.

## 2. Fix (`11d3f92`)

`godot/world/fun_pass.gd` only.

- `_portal_safe_at` now tests the **whole pickup reach against the portal's 3D trigger**:
  - a walk-in pickup is taken anywhere inside a 1.45 m horizontal circle around its centre, so
    the check samples the centre and 12 ring points at 30° steps (the ring includes the nearest
    point toward the portal);
  - an elevated pickup is aimed, so the child can stand under it; the check samples its centre;
  - every sample is at the child's feet on the ground (`GroundProbe.height`) and is tested
    against the portal's 3D position from `content.json`, so the portal's height offset is
    included; the limit is 2.45 m = the 2.35 m trigger plus 0.10 m clearance for the sampled
    circle;
  - a horizontal quick-reject (`d >= 2.45 + reach`) skips the raycasts for distant portals.
- `_clear_of_portals` now also requires `_open_ground` on the slide target and prefers sliding
  along the route leg (directions to the neighbouring route points, then the old radial
  directions), so a moved pickup stays on the path the child walks. The radial-only slide was
  measured first: `first_sixty_smoke` fell from 31 to 27 interactions and 37 to 31 reached
  (`godot/build/qa/329/after-fix/first_sixty.log`, `first_sixty_new2.log`); the route-leg
  slide keeps the opening route at 31 interactions and `max_gap=4.6`.

Placement was chosen over making the portal wait for the pop because the change stays local
to pickup placement and leaves the portal trigger and travel timing in `island_runtime.gd`
untouched; the corrected check also protects any future prop slide through `_clear_of_props`.

Pickups that moved (measured with `dump_positions.gd`, log
`godot/build/qa/329/after-final/dump.log`):

| Pickup | Before (x, z) | After (x, z) | Nearest portal | Horizontal gap before → after | Nearest reach point 3D after |
|---|---|---|---:|---:|---:|
| Meadow `FunPickup20` | (1.23, -41.35) | (3.01, -39.57) | falls `(0, -0.47, -42)` | 1.391 → 3.870 m | 2.535 m |
| Meadow `FunPickup23` | (27.42, -18.33) | (27.04, -18.65) | peaks `(30, -0.70, -16)` | 3.476 → 3.973 m | 2.526 m |
| Meadow `FunPickup26` | (39.10, 14.22) | (36.60, 14.09) | words `(40, -0.39, 14)` | 0.926 → 3.405 m | 2.499 m |
| Meadow `FunPickup39` | (20.50, -33.34) | (18.80, -31.86) | hollow `(22, -0.13, -34)` | 1.639 → 3.849 m | 2.543 m |
| Grove `FunPickup20` | (0.21, 44.58) | (0.58, 42.11) | meadow `(0, -0.53, 46)` | 1.435 → 3.932 m | 2.482 m |

`FunPickup23` was not in the audit's four named items but its 1.45 m take circle reached
inside the peaks trigger (horizontal nearest point 3.476 − 1.45 = 2.026 m), so the corrected
whole-reach check moved it 0.50 m. Words `FunPickup21` stays (nearest reach point 3D 2.641 m).

After-fix straight walks, same repro script and start (`godot/build/qa/329/after-final/repro.log`):

| Case (fixed tree) | Take frame | Hidden frame | Travel frame → island | Pop peak |
|---|---:|---:|---:|---:|
| Meadow `FunPickup26` | 16 | 33 | 45 → `words` | 0.898 m |
| Meadow `FunPickup20` | 15 | 32 | 43 → `falls` | 0.902 m |
| Meadow `FunPickup39` | 15 | 32 | none (hollow locked in this script) | 0.899 m |
| Grove `FunPickup20` | 15 | 32 | 43 → `meadow` | 0.899 m |
| Meadow `FunPickup1` (control) | 15 | 32 | none | 0.898 m |

The pop now completes (full peak ~0.900 m, hidden at 32–33 frames) before portal travel, which
fires 11–12 frames after the pop hid on the three lines that travel.

## 3. Probe extension (`a4c1612`)

`godot/tools/qa/qa_327_reach.gd`:

- After a walk-in take the probe keeps holding `W` until the pop hides (or 48 frames, or portal
  travel interrupts). It tracks the pop peak from the take frame, hidden state, and island /
  `travel_queued` on every frame.
- A walk-in row now passes only if the pop reaches a full peak (`pop_rise >= 0.85 m`; measured
  full peaks are 0.898–0.902 m, cut peaks 0.412–0.759 m), the pickup hides, the island did not
  change, and the row is on walkable ground with the interaction and feedback gains. A portal
  cut is recorded as `portal travel interrupted the reward/pop while the child kept walking`.
- The probe now sets `game.progress.wishes = 1` so the Hollow portal is unlocked during the
  probe as well, and the pickup beside it is walked into a live trigger.

**Fails on the old broken placement** (`godot/build/qa/329/probe-old/`, the old `fun_pass.gd` from `d860bd7`):

- `--zone=meadow`: `REACH327_SUMMARY taken=39/42 failures=3`, exit 1 — Meadow `FunPickup20`
  pop 0.519, `FunPickup26` 0.587, `FunPickup39` 0.759, all `hidden=false`.
- `--zone=grove`: `REACH327_SUMMARY taken=39/40 failures=1`, exit 1 — Grove `FunPickup20`
  pop 0.412, `hidden=false`.

**Passes on the fixed tree** (`godot/build/qa/329/probe-fixed/full.log`):

- `REACH327_SUMMARY taken=126/126 failures=0`, `QA qa_327_reach: 128 check(s), 0 failure(s),
  214 s`, exit 0; 126 `PASS: reach327` lines; 96 walk-in rows all `hidden=true` with
  `pop_rise` 0.898–0.902 m; 24 elevated, 6 finds.
- Table `godot/build/qa/329/probe-fixed/327-reach.csv`: 127 lines (1 header + 126 rows), all
  126 `ok=true` (checked with PowerShell `Import-Csv`).

## 4. Corruption/regression checks

- `first_sixty_smoke` after the fix (`godot/build/qa/329-suite/first_sixty.log` line 88):
  `FIRST_SIXTY: seconds=60.00 frames=3600 reached=38/40 interactions=31 per_minute=31.0 max_gap=4.6`,
  0 failures. Old gate value was `max_gap=4.6`, 31 interactions, reached=37/40; it did not get
  worse.
- Full clean-tree suite on `a4c1612`, fresh folder `godot/build/qa/329-suite/`:

```
suite run 2026-12-15 10:26:33 UTC
commit=a4c1612515b7baf95bbb0841357ca3b244cbf141
tree=clean
entries=74
pass-lines=3416
fail-lines=0
exit=0
verdict=SUITE PASSED
```

  Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/329-suite`.
  Runner exit 0; 74 logs, 3,416 `^PASS` lines and 0 `^FAIL` lines recounted from the logs;
  `reachability.log` has `REACH327_SUMMARY taken=126/126 failures=0` and
  `QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`; `version_stamp` passes at
  `godot-alpha.11.62`.
- Seals untouched: `godot/VERSION` is still `godot-alpha.11.62` and the 11.62 audit hashes
  still match — EXE
  `8a4d1a50e09dd9e6dc7488eada1d1523b91fbc99527b55ce4901f7c1e515963d` (211,088,672 B), zip
  `70ac42e2d6d093aed6adc749a615ac00ccfc5398b43c67ccab88717006d63a55` (134,995,635 B).

## 5. Record corrections

`docs/qa/327-reachability.md`:

1. `first_sixty_smoke` failed at **5.0 s**, not 5.1 s: `godot/build/qa/327-suite/first_sixty.log`
   line 89 reads `max_gap=5.0` and line 194 `No interaction gap exceeds five seconds (5.0)`.
2. The probe table goes to the shared default `godot/build/qa/shots/327-reach.csv` and is
   published to `godot/build/qa/327-reach/327-reach.csv`; `327-suite2/` has no CSV of its own.
3. The `c39a71f` portal fix claim is corrected: its check tested the far point, four pickups
   still sat inside the trigger and cut the pop; the 329 fix and measured numbers are recorded
   in its place.
4. Stills result is **57 PASS / 0 FAIL** (56 `still327` checks plus the boot check; log
   `QA qa_327_stills: 57 check(s), 0 failure(s)`), not 56.
5. "Not proven" now states the probe stand is script-chosen and not proven joined to the
   route/spawn, and elevated aiming can fall back to `_aim_at` while the row says `aimed=true`.

`MISSION_STATE.md` and `HANDOFF.md`: the same 5.1 s claim is corrected to 5.0 s, the 56 stills
PASS is corrected to 57, the 327 `c39a71f` entry is marked superseded, and a 329 checkpoint is
prepended.

## 6. Not proven

- An automated walk is not a child. The repro and the probe use scripted stands, look input
  and held `W`; the probe's stand is script-chosen and not proven reachable on foot from the
  route or spawn.
- Elevated aiming can fall back to `_aim_at`, which snaps the aim directly while the row still
  says `aimed=true`.
- No gamepad, touch input, human playtest or child review was run; nothing was measured on the
  ROG Ally (frame rate, loading, thermals).
- Only two of the five moved pickups, Meadow `FunPickup20` and `FunPickup26`, were in the 327
  still set; the other three had no 327 still. Their reachability and open-ground state is
  covered by the probe (`walk_above=0.880`, `ok=true`), not by new pictures.
- `FunPickup39`'s Hollow portal is locked in the 2.8 m repro script. The fixed probe sets
  `wishes=1` and unlocks the arch, but it stops at the pop-hidden frame before the 2.35 m
  trigger, so it does not exercise travel there; the old-placement probe run records the
  portal cut at that arch (and the 330 audit ran a live-Hollow straight walk that shows
  hidden 33 → travel 43).
- The sealed build 11.62 was not re-cut, launched or changed for this piece; no audio, voice
  or Windows export check was made.
