# 677 — Look check across island hours

Dev tree only: no build, no export, `godot/VERSION` untouched, no gameplay
rule, check, count, threshold, budget or timeout changed. Branch
`godot-development`, start `6bd3aee` (676 audit record).

## 1. How island hours work, and the switch this probe reuses

* The hour table lives in `godot/world/adventure/hour_rules.gd`
  (`HourRules.ORDER`) and the seven entries in
  `godot/world/adventure/content.json` -> `hours`. **The game has seven hours,
  not four**: `["dawn", "green-noon", "mist", "golden", "dusk", "low-tide",
  "night"]`. Every zone names its starting hour in `hour_start` (table below).
  The hourglass cycles the whole seven-hour ring on every island
  (`HourRules.next`).
* Applying an hour is `IslandHour.apply_hour(key, false)`
  (`godot/world/island_hour.gd`): it sets the sky, calls
  `RenderStyle.apply_environment`, ambient, exposure
  (`RenderStyle.exposure_for()`, 0.960 in Forward+/D3D12) and fog, the sun, then
  `host.apply_zone_light(environment, sun, ambient)` for the zone air, and
  prints `STORY_NIGHT zone=... hour=...` plus `ZONE_AIR ...`. The hourglass
  `_cycle` uses the same call with `announce = true`, and
  `qa_full_campaign._set_hour` falls back to it. **The probe reuses this
  existing switch; nothing new was added to the game.**
* Loading an island uses the existing `game._load_island(zone)` path (the same
  one the 649 look probe used). Nothing else in the game was touched for the
  capture.

## 2. Hour table (values from `content.json`, not invented names)

| hour key | name | sky_top | sky_bottom | grass | fog | ambient | sun | sun_angle | sun_e | ambient_e | bg_e | fog_density | fog_sky | stars | lamp | sky_curve |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `dawn` | Dawn | #6a9fc7 / 6987719 | #ffd7ef / 16766959 | #7faa5e / 8366686 | #f2d9c4 / 15915460 | #ffd8b8 / 16767160 | #ffb56e / 16758126 | (-18, -50) | 0.78 | 0.55 | 0.86 | 0.00035 | 0.12 | 0 | 0.12 | 0.23 |
| `green-noon` | Green Noon | #5fa7d8 / 6268888 | #e8f7e4 / 15267812 | #6e9f55 / 7249749 | #ddf3e3 / 14545891 | #e4f2d8 / 15004376 | #fff6d6 / 16774870 | (-64, -22) | 0.95 | 0.54 | 0.84 | 0.00022 | 0.08 | 0 | 0 | 0.18 |
| `mist` | Mist | #5e8ea8 / 6196904 | #dce1ea / 14475754 | #73977a / 7575418 | #d7e8e8 / 14149864 | #d9e8e4 / 14280932 | #fff0ce / 16773326 | (-22, -100) | 0.62 | 0.58 | 0.88 | 0.00075 | 0.2 | 0 | 0.28 | 0.2 |
| `golden` | Golden Hour | #8b6a9c / 9136796 | #ffc27a / 16761466 | #9b8b5b / 10193755 | #ffd39b / 16765851 | #ffd2a0 / 16765600 | #ffa852 / 16754770 | (-10, -35) | 0.74 | 0.5 | 0.86 | 0.00045 | 0.14 | 0.08 | 0.45 | 0.22 |
| `dusk` | Dusk | #3e3a6f / 4078191 | #ff9e8a / 16752266 | #6a4c75 / 6966389 | #c98f9e / 13209502 | #a88bb8 / 11045816 | #ff8d6a / 16747882 | (-3, -28) | 0.55 | 0.4 | 0.88 | 0.0006 | 0.18 | 0.55 | 0.82 | 0.24 |
| `low-tide` | Low Tide | #438bc4 / 4426692 | #e8f7f3 / 15267827 | #b5927d / 11899517 | #d8f0f0 / 14217456 | #e0f0e8 / 14741736 | #fff4c8 / 16774344 | (-58, -10) | 0.92 | 0.56 | 0.84 | 0.0003 | 0.1 | 0 | 0.05 | 0.18 |
| `night` | Night | #0e1838 / 923704 | #33436b / 3359595 | #34464e / 3425870 | #2f3a55 / 3095125 | #55558f / 5592463 | #b9c7ff / 12175359 | (-24, 150) | 0.38 | 0.34 | 0.92 | 0.00045 | 0.2 | 1 | 1 | 0.28 |

Zone starting hour (`hour_start`, `content.json`):

| island | zone id | hour_start | arrival spawn | spawn_yaw |
|---|---|---|---|---|
| Meadow | `meadow` | `dawn` | (0, -1.0138, 30) | 0 |
| Grove | `grove` | `green-noon` | (0, -0.1002, 32) | 0 |
| Falls | `falls` | `mist` | (7, 0, 27) (`hour_at`) | 0 |
| Peaks | `peaks` | `golden` | 2932 | 0 |
| Words | `words` | `dusk` | (0, 0.119, 32) | 0 |
| Cove | `cove` | `low-tide` | 6300 | 0 |
| Hollow | `hollow` | `night` | (0, -1.664, 31) | 0 |

## 3. Capture

Probe: `docs/qa/677/scripts/qa_677_look_hours.gd` (run by
`docs/qa/677/scripts/run-677.sh look`), windowed D3D12 1200x690, HUD visible
(task card, control strip, reticle), narration caption cleared. Log:
`docs/qa/677/logs/look-677.log` (171 checks, 0 failures, 128 s; `QA677_LOOK`
line per still: camera/eye position, pitch, exposure, fog, ambient, sun, sky).

* 7 islands x 7 hours x 2 views = **98 stills**, 1200x690, in
  `docs/qa/677/stills/` (`<zone>-<hour>-arrival.png`, `<zone>-<hour>-walk.png`).
  `*_LOOK` log lines confirm `exp=0.960` on all 98 and `hud=true`.
* **Arrival** = the player's eye at the zone arrival spot: `spawn + 0.06 up`,
  `spawn_yaw`, level look (`meadow.gd::_enter_island` sets the same pose);
  third-person chase camera, HUD shown.
* **Walk** = one walking view per island-hour, on the arrival-to-centre line.
  One probe framing fix: at 8 m and 4 m into Hollow the chase boom collapses
  onto the child (`reticle=blocked`, camera at the child's position, the child
  out of frame), so Hollow's walking view steps 2 m down the path with
  `look_pitch -0.32`; the other six islands step 8 m with `look_pitch -0.22`
  so the child and the ground ahead stay in frame.
* The probe was run once for all 98 (`docs/qa/677/stills/` = **before**), then
  again for Hollow only after the fix, into `docs/qa/677/stills-after/`
  (14 stills, 28 checks, 0 failures, 29 s; log
  `docs/qa/677/logs/look-zones-677-hollow.log`).
* Viewing: all stills were read as 1200x690 JPEG q2 copies of the PNGs
  (PNG > 768 KB cannot be attached), plus 1:1 pixel crops of the reticle,
  the arch plates and the task card for the close judgments.

## 4. Every still, judged (before fix)

Six criteria per still, one cell each; `PASS` or the named defect. Rows are
the 98 files in `docs/qa/677/stills/`.

| still | ground | path ahead | sign / station text | HUD bars + reticle | magenta / pink | child vs ground |
|---|---|---|---|---|---|---|
| meadow-dawn-arrival.png | PASS | PASS | DEFECT D2: 'Lantern Hollow' plate behind the stall umbrella (other five names readable) | PASS | PASS | PASS |
| meadow-dawn-walk.png | PASS | PASS | PASS (name list at right edge, readable) | PASS | PASS | PASS |
| meadow-green-noon-arrival.png | PASS | PASS | DEFECT D2: 'Lantern Hollow' plate behind the stall umbrella (other five names readable) | PASS | PASS | PASS |
| meadow-green-noon-walk.png | PASS | PASS | PASS (name list at right edge, readable) | PASS | PASS | PASS |
| meadow-mist-arrival.png | PASS | PASS | DEFECT D2: 'Lantern Hollow' plate behind the stall umbrella (other five names readable) | PASS | PASS | PASS |
| meadow-mist-walk.png | PASS | PASS | PASS (name list at right edge, readable) | PASS | PASS | PASS |
| meadow-golden-arrival.png | PASS | PASS | DEFECT D2: 'Lantern Hollow' plate behind the stall umbrella (other five names readable) | PASS | PASS | PASS |
| meadow-golden-walk.png | PASS | PASS | PASS (name list at right edge, readable) | PASS | PASS | PASS |
| meadow-dusk-arrival.png | PASS | PASS | DEFECT D2: 'Lantern Hollow' plate behind the stall umbrella (other five names readable) | PASS | PASS | PASS |
| meadow-dusk-walk.png | PASS | PASS | PASS (name list at right edge, readable) | PASS | PASS | PASS |
| meadow-low-tide-arrival.png | PASS | PASS | DEFECT D2: 'Lantern Hollow' plate behind the stall umbrella (other five names readable) | PASS | PASS | PASS |
| meadow-low-tide-walk.png | PASS | PASS | PASS (name list at right edge, readable) | PASS | PASS | PASS |
| meadow-night-arrival.png | PASS | PASS | DEFECT D2: 'Lantern Hollow' plate behind the stall umbrella (other five names readable) | PASS | PASS | PASS |
| meadow-night-walk.png | PASS | PASS | PASS (name list at right edge, readable) | PASS | PASS | PASS |
| grove-dawn-arrival.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-dawn-walk.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-green-noon-arrival.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-green-noon-walk.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-mist-arrival.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-mist-walk.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-golden-arrival.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-golden-walk.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-dusk-arrival.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-dusk-walk.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-low-tide-arrival.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-low-tide-walk.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-night-arrival.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| grove-night-walk.png | PASS | PASS | PASS (no written board in view; board glyphs and card text readable) | PASS | PASS | PASS |
| falls-dawn-arrival.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-dawn-walk.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-green-noon-arrival.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-green-noon-walk.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-mist-arrival.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-mist-walk.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-golden-arrival.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-golden-walk.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-dusk-arrival.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-dusk-walk.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-low-tide-arrival.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-low-tide-walk.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-night-arrival.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| falls-night-walk.png | PASS | PASS | PASS ('ALMOST' board readable) | PASS | PASS | PASS |
| peaks-dawn-arrival.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-dawn-walk.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-green-noon-arrival.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-green-noon-walk.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-mist-arrival.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-mist-walk.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-golden-arrival.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-golden-walk.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-dusk-arrival.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-dusk-walk.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-low-tide-arrival.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-low-tide-walk.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-night-arrival.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| peaks-night-walk.png | PASS | PASS | PASS (glyph boards and stone plaques readable) | PASS | PASS (pink crystals are authored, not a fallback) | PASS |
| words-dawn-arrival.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-dawn-walk.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-green-noon-arrival.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-green-noon-walk.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-mist-arrival.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-mist-walk.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-golden-arrival.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-golden-walk.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-dusk-arrival.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-dusk-walk.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-low-tide-arrival.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-low-tide-walk.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-night-arrival.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| words-night-walk.png | PASS | PASS | PASS (icon board and card text readable) | PASS | PASS | PASS |
| cove-dawn-arrival.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-dawn-walk.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-green-noon-arrival.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-green-noon-walk.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-mist-arrival.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-mist-walk.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-golden-arrival.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-golden-walk.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-dusk-arrival.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-dusk-walk.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-low-tide-arrival.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-low-tide-walk.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-night-arrival.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| cove-night-walk.png | PASS | PASS | PASS (no station board in frame; card text readable) | PASS | PASS | PASS |
| hollow-dawn-arrival.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (tree crown covers 'ow') | PASS | PASS | PASS |
| hollow-dawn-walk.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (lantern post covers 'ow') | PASS | PASS | PASS |
| hollow-green-noon-arrival.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (tree crown covers 'ow') | PASS | PASS | PASS |
| hollow-green-noon-walk.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (lantern post covers 'ow') | PASS | PASS | PASS |
| hollow-mist-arrival.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (tree crown covers 'ow') | PASS | PASS | PASS |
| hollow-mist-walk.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (lantern post covers 'ow') | PASS | PASS | PASS |
| hollow-golden-arrival.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (tree crown covers 'ow') | PASS | PASS | PASS |
| hollow-golden-walk.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (lantern post covers 'ow') | PASS | PASS | PASS |
| hollow-dusk-arrival.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (tree crown covers 'ow') | PASS | PASS | PASS |
| hollow-dusk-walk.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (lantern post covers 'ow') | PASS | PASS | PASS |
| hollow-low-tide-arrival.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (tree crown covers 'ow') | PASS | PASS | PASS |
| hollow-low-tide-walk.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (lantern post covers 'ow') | PASS | PASS | PASS |
| hollow-night-arrival.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (tree crown covers 'ow') | PASS | PASS | PASS |
| hollow-night-walk.png | PASS | PASS | DEFECT D1: arch plate reads 'Sunbeam / Mead' (lantern post covers 'ow') | PASS | PASS | PASS |

Notes under the six columns:

* **Reticle, pixel check.** The third-person reticle (dark ink disc/ring with a
  cream core/ring) was visible on every one of the 98 stills, including the
  darkest centres (`cove-night-arrival` mean luma 81/255, `words-night-arrival`
  86, `falls-night-arrival` 88, `grove-night-arrival` 89; measured over the
  24x24 px at the reticle centre), and the brightest (`words-*` ~92–94,
  `falls-green-noon-arrival`). No reticle defect.
* **HUD bars.** The bottom control strip is a dark navy pill on every still and
  reads on every hour; the top-left task card (dark navy fill, cream title/goal,
  peach status) reads on every still where it is shown (it is not shown at the
  arrival moment on some islands; it appears in the walk view). 1:1 crops of
  the Words and Grove cards show the text sharp and legible.
* **Ground.** No still has a blown-white or muddy ground. The highest share of
  near-white pixels (luma >= 240) in the upper 1200x540 of a frame is 3.14 %
  (`falls-low-tide-arrival`: the white stone pages and the white tower face);
  the teal-green ground itself is below that.
* **Magenta / pink.** No magenta fallback material in any of the 98. Peaks'
  crystals are baked pink by design (carried limit, unchanged); the warm pink
  skies at dawn/dusk are sky colours, not a material fallback.
* **Child.** Visible from her back against brown path, stone pages or green
  ground on every still (dark green jacket with orange star, dark hair); at
  Hollow walk after the 2 m framing fix the child is in the bottom centre.
* **Hours that look alike.** Grove, Peaks and Words keep the same sun angle and
  a zone-air sky override at all seven hours (`ZONE_AIR` in the log; e.g. Grove
  `sun_rot=(-38,-22)` at every hour, Peaks sky `4f63c8..` all day), so those
  islands differ only a little between hours. Not a readability defect and not
  changed here; recorded as an observation for a later art piece.
* **Probe-only observation.** When the probe jumps straight to a later island
  the task card still shows the earlier zone's task (e.g. "The Moonlit Tide /
  Pebblecount Cove" while standing in Hollow). That is because the probe loads
  islands out of story order; it is not a look defect and the text reads fine.

## 5. Defects found (island, hour)

| id | island | hours | view | defect | status |
|---|---|---|---|---|---|
| D1 | Hollow | all 7 (`dawn`, `green-noon`, `mist`, `golden`, `dusk`, `low-tide`, `night`) | arrival | The arch name plate "Sunbeam Meadow" reads **"Sunbeam / Mead"**: a foreground tree crown covers the right part of the plate (the letters "ow" and the plate's right rim). Readability of the sign at the arrival spot. | **FIXED** |
| D1 | Hollow | all 7 | walk (2 m in) | Same plate reads "Sunbeam / Mead" (the lantern post covers the end of "Meadow"). | **FIXED** |
| D2 | Meadow | all 7 | arrival | The "Lantern Hollow" arch plate is partly behind the stall umbrella ("Lantern" visible, the second line mostly covered; the other five arch names read in full). | reported, not changed (single worst defect chosen was D1) |

Both D1 and D2 are occlusion defects (a prop in front of an arch name plate),
identical at all seven hours; neither depends on exposure, ambient, fog or
contrast. No hour-dependent contrast red was found in any of the six criteria:
exposure is shared at 0.960 and the HUD, reticle, signs and child read at every
hour on every island, Grove included.

## 6. The fix (D1): arch plate shift for Hollow -> Meadow

* Mechanism: the existing optional portal key `sign_shift` (`[dx, dz]`, world
  metres, applied in `island_runtime.gd::_add_portal` to the billboarded title,
  frame and plate only; the arch, its portal, collider and worn path stay put;
  added in piece 621, already used on the Meadow -> Cove arch at `[-4.6, 0]`).
  No code change, no zone re-export: a 4-line addition to the portal spec.
* File: `godot/world/adventure/content.json`, zone `hollow`, `portals[0]`
  (`to: "meadow"`, `at: [0, -1.579417977058468, -36]`, `yaw: 0`).
* Old value: no `sign_shift` key (plate centred on the arch, world x = 0).
* New value: `"sign_shift": [-4.6, 0]` (plate drawn 4.6 m to the left of the
  arch centre, as seen from the Hollow arrival spot and from the path).
* Why this clears it: at 71 m from the arrival camera 1 m of shift moves the
  plate 6.3 px at 1200 wide; the tree crown covered the plate's right ~30 px,
  so -4.6 m moves the 76 px-wide plate left to open sky, beside the crown.
* Before / after stills (all 14 Hollow stills re-captured after the change):
  * before: `docs/qa/677/stills/hollow-<hour>-arrival.png` (reads "Sunbeam /
    Mead") and `docs/qa/677/stills/hollow-<hour>-walk.png`;
  * after: `docs/qa/677/stills-after/hollow-<hour>-arrival.png` (reads
    **"Sunbeam / Meadow"** in full on open sky, crown now beside the plate) and
    `docs/qa/677/stills-after/hollow-<hour>-walk.png` (reads **"Sunbeam /
    Meadow"** in full, clear of the lantern post).
* After verdicts (viewed all 14 after stills: 7 arrival, 7 walk): ground PASS,
  path PASS, sign/station PASS ("Sunbeam Meadow" full, readable on every
  hour), HUD + reticle PASS (reticle now sits on the pale round lantern, dark
  ring + cream core), magenta PASS, child PASS. Nothing else in the Hollow
  views got worse; other islands were not touched by the change and their
  stills are unchanged.
* Not proven for the fix: the view of the shifted plate from the Hollow side
  looking back at the arch (no still in this set), and motion/occlusion while
  walking past the crown. The plate is billboarded and depth-tested, and the
  same mechanism already ships on the Meadow -> Cove arch at the same shift.

## 7. Smoke after the change

All on the changed dev tree (after `sign_shift` was added), fresh data roots,
logs in `docs/qa/677/logs/`. No full 125-entry gate.

| check | result | log |
|---|---|---|
| headless boot (`--qa-build-170`) | **37 checks / 0 failures**, exit 0, 27 s, version `godot-alpha.11.120` | `boot-headless.log` |
| windowed D3D12 boot 1200x690 (`--qa-build-170`) | **38 checks / 0 failures**, exit 0, 40 s, adapter AMD Radeon Graphics | `boot-window.log` |
| `qa_first_five` (windowed D3D12 1200x690, `--qa-first-five --qa-first-five-budget=240`) | route **48 checks / 0 failures**, soft_locks 0, teleports 0; process exit 1 on its own performance gate only (`performance_pass: false`, `beat_gate_pass: false`, `beat_frames_over_budget: 2`, `beat_max_ms: 140.68`, `beat_p95_ms: 16.85`) — the same frame-pacing gate red is recorded on earlier builds (11.22b record `performance_pass=false`; 11.82 shipped EXE 513 record `performance_pass=false`, `beat_gate_pass=false`, 3 frames over, 73.8 ms at `second_pass_bud`; 11.72 sealed EXE 400 record; 11.21 record), no `FAIL:` line; the route runs Meadow only, the change is in Hollow's arch plate | `first_five.log` |
| `qa_third_person` headless | **54 checks / 0 failures**, exit 0, 30 s | `third-headless.log` |
| `qa_third_person` windowed D3D12 1200x690 | **56 checks / 0 failures**, exit 0, 42 s | `third-window.log` |
| `island_hours` (`tests/island_hours_smoke.gd`, headless) | **290 PASS / 0 FAIL** (`Island hours smoke: 0 failure(s)`), exit 0, 30 s | `island_hours.log` |
| stills guard: `qa_581_hud_legibility` (reads rendered 1200x690 pixels, HUD) | **19 checks / 0 failures**, exit 0, 35 s | `stills-guard.log` |
| `qa_491_3p_aim` (rendered reticle/aim guard) | **41 checks / 0 failures**, exit 0, 19 s | `aim-guard.log` |
| `qa_489_look_flicker` (rendered third-person look guard) | **15 checks / 0 failures**, exit 0, 65 s | `look-guard.log` |
| `qa_515_sign_depth` (rendered in-world sign guard, not a suite entry; extra check, launched at 1200x690 and again at 1280x720; the probe itself calls `DisplayServer.window_set_size(1280, 720)`, so both runs measured at 1280x720 and only `START_WINDOW` differs) | **83 checks / 3 failures**, identical pixel counts: hub arch 'Pattern Peaks' 93.5 % (41073/43949), 'Storysong Glade' 93.8 % (47472/50589), 'Lantern Hollow' 93.8 % (43131/45993) glyph pixels over plate vs the probe's 94 % bar (`glyph_ratio >= 0.94`; the file header comment says 97 %) — all three are the **Meadow** hub arch plates, which this change does not touch (piece 515/523 logged this probe at 83/0 on the 11.83/11.86 trees; not re-run at `75bdbe6^`, but the failing checks are Meadow hub arches and `75bdbe6` changes only the hollow zone portal, so it is pre-existing to this piece and not caused by the Hollow plate); every occlusion check passes and the Hollow arch title passes (`sign_px=334852, over=0, blocker=true`) | `sign-guard.log`, `sign-guard-1280.log` |

First `run-677.sh` pass hit a shell bug in the runner itself (`local` at top
level under `set -u`): headless boot, windowed boot and both `third_person`
runs finished, then `island_hours` and `first_five` aborted before starting.
The runner was fixed and those two plus the three pixel guards were run in the
second pass (logs `smoke-runner.log`, `smoke-runner2.log`, `smoke-runner3.log`).

## 8. What is still not proven

* **No human has looked at these stills.** Every verdict above is one
  automated agent reading 1200x690 frames; no person has played the build.
* **One screen, one size.** 1200x690 windowed, D3D12 Forward+, one machine
  (AMD Radeon Graphics). No 1920x1080, no 4:3, no ultrawide, no TV, no scaled
  window, no GL/Compatibility pass for these stills.
* **No handheld.** The next player is a child on a handheld; nothing here was
  run on a handheld, at handheld size (e.g. 1280x720 or 1024x600) or with a
  gamepad/touch HUD layout.
* **Single frames.** Flicker, shimmer, z-fighting, fog pop and reticle motion
  are not judged from stills.
* **First person not photographed.** All 98 stills are the default
  third-person view; the first-person reticle ring and the first-person HUD
  are not covered by this piece.
* **Travelling worlds not photographed.** The probe loads each island with
  `game._load_island`; the arrival stills are the authored arrival pose, not
  the moment after a real teleport or cinematic.
* **Hours pinned by zone air.** Grove, Peaks and Words keep their zone sun
  angle/sky at all seven hours, so this piece cannot say how those islands
  would read at a raw hour with the zone-air override removed.
* **D2 not fixed** (Meadow "Lantern Hollow" plate behind the stall umbrella),
  and the far-side view of the shifted Hollow plate, as noted above.
* **Packed build.** Every still and smoke here is the dev tree; the shipped
  11.120 pack still has the old Hollow plate position (no build or export in
  this piece).
