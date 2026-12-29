# 678 — Real differences between the seven hours on Grove, Peaks and Words

Dev tree only: no build, no export, `godot/VERSION` untouched, no gameplay
rule, check, count, threshold, budget or timeout changed. Branch
`godot-development`, start `75bdbe6` (677). Meadow, Falls, Cove, Hollow and the
hub are not changed. The shipped 11.120 pack keeps the old 677 Hollow plate
position and does not contain this piece; both go into the next build.

## 1. What exists, and the mechanism used

* **Hour table** (`godot/world/adventure/content.json` -> `hours`, read by
  `godot/world/island_hour.gd::apply_hour`): seven hours `dawn`, `green-noon`,
  `mist`, `golden`, `dusk`, `low-tide`, `night`, each with `sky_top`,
  `sky_bottom`, `grass`, `fog`, `ambient`, `sun`, `sun_angle`, `sun_energy`,
  `ambient_energy`, `background_energy`, `fog_density`, `fog_sky_affect`,
  `stars`, `lamp`, `sky_curve`, `line`. Exposure is shared
  (`RenderStyle.exposure_for()`, 0.960) and is not touched.
* **Per-zone keys in `content.json`**: `hour_start`, `palette` (skyTop,
  skyBottom, fog, grassA/B/C, edge, trunk, leaf, leafAlt, crystal, accent, sun,
  ambient), `spawn`, `spawn_yaw`, `center`, `radius`, plus stations, secrets,
  portals, friends, curios, landmark. **There is no per-zone, per-hour key in
  `content.json`**: a zone names only its starting hour.
* **Zone air** (`godot/world/adventure/island_runtime.gd`, `ZONE_LIGHT` table
  + `apply_zone_light` + `_apply_zone_air`): one flat row for each of five zones
  (`meadow`, `grove`, `falls`, `peaks`, `words`; `cove` and `hollow` have no
  row), applied after every hour change. Keys it already had: `ambient_energy`,
  `ambient_warmth`, `ambient_color`, `ambient_mix`, `fog_color`, `fog_mix`,
  `fog_density_mul`, `sky_top`, `sky_horizon`, `sky_mix`, `sun_color`,
  `sun_mix`, `sun_energy_mul`, `sun_angle`, `key_energy`/`key_color`/
  `key_pitch`/`key_swing`, and an existing optional `hours` whitelist (the zone
  air applies only to the listed hour keys; no zone used it). Grove, Peaks and
  Words pinned `sun_angle` and mixed `sky_top`/`sky_horizon` at 0.72–0.80, so
  their sky and sun did not move with the hour — the 677 finding.
* **No per-zone per-hour override exists.** The closest existing mechanism is
  that same `ZONE_LIGHT` row. I added one optional key to it, `by_hour`: a map
  from an hour key to a row that uses **the same keys** and wins for that hour.
  `apply_zone_light` merges it over the zone row (`spec = spec.duplicate();
  spec.merge(by_hour[hour.hour_key], true)`, 6 lines) and everything else —
  blending, clamping, the meadow ending rule, the `hours` whitelist — runs
  unchanged. No new system, no new content key, no change to `apply_hour`.
  `ZONE_AIR` now prints `hour=` so each still's values can be read in the log.
* **Rule for the rows**: each listed hour row sets the colour, angle and energy
  keys explicitly (`key_energy` stays inherited from the zone row, 0.0; Peaks
  golden also writes `fog_density_mul: 1.0` where the zone row had no key, the
  same applied value as no multiplier). The zone's own `hour_start` row gives
  the same applied air as the 677 zone row (Grove green-noon is identical
  key-for-key; Peaks golden logs the same `ZONE_AIR` values in the 677 and 678
  logs), so those two islands' default look is unchanged from 677. Words started at dusk,
  and its dusk row is now long and violet with an amber horizon (the one
  deliberate change to a default hour, asked for by the brief).
* **Grass**: the hour's `grass` colour (used for the sky ground) is not
  overridden; the ground keeps the hour's grass tone.

## 2. How the difference was measured

`docs/qa/678/scripts/measure-hours.sh`: for each island and view, the 21 pairs
of the seven hour stills; per pair the mean absolute luma difference (BT.601
Y, 0..255) over the whole 1200x690 PNG: ffmpeg
`blend=all_mode=difference` -> `format=gray` -> `signalstats YAVG`. One number
per island and view: the mean of the 21 pairs (plus smallest and largest pair).
A first attempt that read a 1x1 downscale from a raw pipe gave wrong zeros on
pairs that clearly differ; it was discarded and every number below is from
`signalstats YAVG`. Full pair tables: `docs/qa/678/logs/before-measure.log`
(stills `docs/qa/677/stills/`, the 677 set) and
`docs/qa/678/logs/after-measure.log` (stills
`docs/qa/678/stills-after/`).

| island | view | before mean | before min / max | after mean | after min / max | change |
|---|---|---|---|---|---|---|
| Grove | arrival | 8.71 | 1.50 (green-noon/low-tide) / 19.35 (mist/night) | **20.36** | 3.03 (dawn/golden) / 52.65 (low-tide/night) | x2.34 |
| Grove | walk | 10.17 | 3.99 (dawn/mist) / 18.81 (mist/night) | **19.17** | 4.15 (dawn/golden) / 45.58 (low-tide/night) | x1.89 |
| Peaks | arrival | 13.26 | 0.85 (green-noon/low-tide) / 26.60 (low-tide/night) | **41.33** | 4.47 (green-noon/low-tide) / 97.72 (green-noon/night) | x3.12 |
| Peaks | walk | 11.01 | 0.99 (green-noon/low-tide) / 21.20 (low-tide/night) | **36.29** | 4.30 (green-noon/low-tide) / 82.98 (green-noon/night) | x3.30 |
| Words | arrival | 17.45 | 1.67 (green-noon/low-tide) / 36.50 (low-tide/night) | **39.39** | 5.09 (green-noon/low-tide) / 98.53 (low-tide/night) | x2.26 |
| Words | walk | 15.68 | 1.70 (green-noon/low-tide) / 32.93 (low-tide/night) | **36.37** | 4.49 (green-noon/low-tide) / 85.25 (low-tide/night) | x2.32 |

Every island's seven hours now differ more (x1.89 to x3.30; Grove walk at
x1.89 is just under twice, the other five rows are over twice), and the
smallest pair (still the two closest hours) rose from 0.85–3.99 to 3.03–5.09. Capture: the 677 probe re-run for `--zones=grove,peaks,words` into
`docs/qa/678/stills-after/` (42 stills, 1200x690, D3D12, HUD on, 78 checks,
0 failures; log `docs/qa/678/logs/after-capture.log`).

## 3. Old and new rows (`ZONE_LIGHT`, same keys, hex is the authored value)

Old = the single zone row applied at all seven hours. New = the `by_hour` row
for that hour. Grove green-noon and Peaks golden are unchanged (own hour).

### Grove (own hour green-noon) — old at every hour: `sun_angle (-38,-22)`, `sun_color ffd68a` mix .70 mul .82, `sky_top 2c6e58` / `sky_horizon b9d9a0` mix .72, `ambient_color 2e5a44` mix .60 warmth .55 energy .62, `fog_color cfe8c8` mix .60 mul 1.25

| hour | sun_angle | sun_color / mix / mul | sky_top / sky_horizon / mix | ambient_color / mix / warmth / energy | fog_color / mix / mul | tone |
|---|---|---|---|---|---|---|
| dawn | (-14, -58) | d6e3c4 / .55 / 0.90 | 3a6f5c / c2dcc4 / .70 | 40675a / .55 / 0.35 / 0.70 | c8dccb / .65 / 1.35 | cool, low, pale green |
| green-noon | (-38, -22) | ffd68a / .70 / 0.82 | 2c6e58 / b9d9a0 / .72 | 2e5a44 / .60 / 0.55 / 0.62 | cfe8c8 / .60 / 1.25 | unchanged own hour |
| mist | (-30, -100) | d9e2d2 / .65 / 0.55 | 4a7568 / c8d4c4 / .78 | 4a6b5c / .70 / 0.40 / 0.62 | cfdccc / .80 / 1.45 | flat grey-green |
| golden | (-12, -70) | ffc46a / .75 / 0.95 | 5a7a4a / e6d79c / .72 | 6a6a44 / .55 / 0.45 / 0.66 | e4d9a8 / .65 / 1.15 | warm side-lit |
| dusk | (-6, -28) | ff9e9c / .70 / 0.65 | 4a4f8a / c9a8d8 / .80 | 5a5482 / .60 / 0.35 / 0.50 | b9a8cf / .70 / 1.30 | long, violet |
| low-tide | (-55, -15) | fff3d6 / .55 / 1.05 | 3f8a86 / dff0e0 / .68 | 7fa898 / .50 / 0.50 / 0.80 | dff0e2 / .60 / 1.05 | bright warm-white |
| night | (-24, 150) | a9c2ff / .80 / 0.85 | 1b3550 / 3e6280 / .82 | 243d5c / .75 / 0.20 / 0.55 | 4a6888 / .75 / 1.15 | dark blue |

### Peaks (own hour golden) — old at every hour: `sun_angle (-42,-35)`, `sun_color e6efff` mix .80 mul .86, `sky_top 4f63c8` / `sky_horizon e4ebff` mix .78, `ambient_color 9fabff` mix .80 warmth 0 energy 1.15, `fog_color dfe6ff` mix .80 (no density mul = 1.0)

| hour | sun_angle | sun_color / mix / mul | sky_top / sky_horizon / mix | ambient_color / mix / warmth / energy | fog_color / mix / mul | tone |
|---|---|---|---|---|---|---|
| dawn | (-14, -55) | cfd8ff / .70 / 0.90 | 5a6ec8 / d9d6f2 / .78 | 8fa2e8 / .75 / 0.15 / 0.95 | d6d8f5 / .75 / 1.10 | cool, low lilac |
| green-noon | (-66, -18) | f2f3ff / .60 / 1.05 | 3f7fd6 / d6ecff / .70 | a8c0ff / .70 / 0.20 / 1.20 | dfeaff / .70 / 0.85 | high, clear blue |
| mist | (-26, -105) | d3ddd8 / .70 / 0.60 | 6f7f9a / c6d0d2 / .82 | 99aab8 / .75 / 0.20 / 1.05 | d2dcd8 / .82 / 1.20 | flat grey-green |
| golden | (-42, -35) | e6efff / .80 / 0.86 | 4f63c8 / e4ebff / .78 | 9fabff / .80 / 0.0 / 1.15 | dfe6ff / .80 / 1.0 | unchanged own hour |
| dusk | (-5, -24) | ffa0c8 / .75 / 0.70 | 4a3d8f / d9a4d4 / .82 | 8a72c8 / .75 / 0.15 / 0.90 | c9a8d8 / .78 / 1.15 | long, violet |
| low-tide | (-58, -8) | fff2dc / .60 / 1.00 | 5a86c8 / f2ead8 / .72 | c4c4ee / .65 / 0.30 / 1.15 | eae6ec / .70 / 0.90 | bright warm-white |
| night | (-24, 150) | 9cb4ff / .80 / 0.95 | 1a2a5c / 34488a / .85 | 4a5aa8 / .80 / 0.0 / 0.85 | 4a5a96 / .82 / 1.05 | dark blue |

### Words (own hour dusk) — old at every hour: `sun_angle (-24,-28)`, `sun_color ffd489` mix .85 mul 1.45, `sky_top b07840` / `sky_horizon fff4dc` mix .80, `ambient_color ffe2b0` mix .55 warmth .95 energy 1.60, `fog_color ffe9c4` mix .70

| hour | sun_angle | sun_color / mix / mul | sky_top / sky_horizon / mix | ambient_color / mix / warmth / energy | fog_color / mix / mul | tone |
|---|---|---|---|---|---|---|
| dawn | (-15, -55) | e6d2c0 / .60 / 0.85 | 7a5a78 / f2dcd0 / .78 | c8b0b8 / .55 / 0.50 / 0.95 | e6d2c8 / .70 / 1.10 | cool mauve, low |
| green-noon | (-64, -20) | fff4d3 / .65 / 1.05 | 6f96b8 / fff0d2 / .78 | ffe8be / .55 / 0.80 / 1.20 | f2ead8 / .70 / 0.90 | high, clear, amber horizon |
| mist | (-24, -100) | e2dcc8 / .65 / 0.60 | 8a8f80 / dcd9c8 / .80 | d8cfb8 / .65 / 0.60 / 0.90 | e6e2d2 / .80 / 1.40 | flat grey-green |
| golden | (-11, -42) | ffc46e / .80 / 1.05 | 9a6a3c / ffd69c / .80 | ffd49c / .60 / 0.85 / 1.15 | ffdca8 / .72 / 1.05 | warm side-lit |
| dusk | (-7, -30) | ffab7a / .78 / 0.95 | 6a4a86 / ffc9a8 / .80 | b48cb0 / .55 / 0.75 / 1.10 | d6b0b8 / .70 / 1.15 | long violet, amber horizon |
| low-tide | (-56, -12) | fff6e0 / .60 / 1.05 | 8d9cb0 / fff6e2 / .76 | ffecc8 / .50 / 0.90 / 1.30 | f6eedc / .70 / 0.90 | bright warm-white |
| night | (-24, 150) | b9c7ff / .80 / 1.05 | 1c2444 / 3e4a78 / .85 | 5a5e92 / .70 / 0.30 / 0.95 | 586088 / .78 / 1.15 | dark blue |

### Resulting applied air per hour (from `ZONE_AIR` in `docs/qa/678/logs/after-capture.log`; old applied air per hour is in `docs/qa/677/logs/look-677.log`)

| island | hour | fog | fog_density | ambient | ambient_e | sky_top | sky_horizon | sun | sun_e | sun_rot |
|---|---|---|---|---|---|---|---|---|---|---|
| grove | dawn | d8dcc9 | 0.000898 | 949a87 | 0.385 | 437673 | d4dbd1 | e8ce9d | 0.70 | (-14, -58) |
| grove | green-noon | d9eacf | 0.000523 | 769780 | 0.335 | 367672 | c6e1b3 | ffe0a1 | 0.78 | (-38, -22) |
| grove | mist | d3decf | 0.001500 | 749186 | 0.360 | 4b7670 | ccd7cc | e6e7d1 | 0.34 | (-30, -100) |
| grove | golden | edd9a9 | 0.000983 | ab9970 | 0.330 | 61715a | edd192 | ffbd64 | 0.70 | (-12, -70) |
| grove | dusk | c3a9c4 | 0.001482 | 776b98 | 0.200 | 464981 | d4a6c8 | ff998d | 0.36 | (-6, -28) |
| grove | low-tide | e2eee2 | 0.000598 | afccc1 | 0.448 | 3d8390 | e2f2e6 | fff3d0 | 0.97 | (-55, -15) |
| grove | night | 556b85 | 0.000983 | 304367 | 0.187 | 182f4a | 3c5c7c | acc3ff | 0.32 | (-24, 150) |
| peaks | dawn | ded9e9 | 0.000731 | a9b0de | 0.523 | 5a73c1 | e1d6f1 | ddced4 | 0.70 | (-14, -55) |
| peaks | green-noon | e2ebf4 | 0.000355 | b9cff5 | 0.648 | 4483cc | dbeff7 | f7f4ef | 1.00 | (-66, -18) |
| peaks | mist | d5ded9 | 0.001500 | a8bac4 | 0.609 | 697e98 | cad3d6 | e0e3d5 | 0.37 | (-26, -105) |
| peaks | golden | e5e3ee | 0.000855 | b1b3ee | 0.575 | 5761b9 | eae2e2 | ebe1dc | 0.64 | (-42, -35) |
| peaks | dusk | cda9ce | 0.001311 | 9079c4 | 0.360 | 463b86 | e0a3c7 | ff9bb1 | 0.39 | (-5, -24) |
| peaks | low-tide | e9e8e9 | 0.000513 | cdd3ed | 0.644 | 5181be | efeee0 | fff3d4 | 0.92 | (-58, -8) |
| peaks | night | 525f91 | 0.000898 | 4c59a2 | 0.289 | 182755 | 344785 | a2b8ff | 0.36 | (-24, 150) |
| words | dawn | ebd5c7 | 0.000731 | dfc2ba | 0.523 | 736482 | f5dbd7 | f0c69f | 0.66 | (-15, -55) |
| words | green-noon | efebd8 | 0.000376 | f3edca | 0.648 | 6894b7 | faf2d6 | fff5d4 | 1.00 | (-64, -20) |
| words | mist | e6e3d4 | 0.001500 | d8d8c8 | 0.522 | 7e8a83 | dcdbcf | ece3ca | 0.37 | (-24, -100) |
| words | golden | ffdba8 | 0.000898 | ffd39e | 0.575 | 93674a | ffd295 | ffbe68 | 0.78 | (-11, -42) |
| words | dusk | d8afb4 | 0.001311 | ae8cb4 | 0.440 | 5f457e | ffc0a2 | ffa476 | 0.52 | (-7, -30) |
| words | low-tide | f1edde | 0.000513 | efeed8 | 0.728 | 7993ad | f9f6e6 | fff5d6 | 0.97 | (-56, -12) |
| words | night | 5f6485 | 0.000983 | 585c90 | 0.323 | 1a2241 | 3c4976 | b9c7ff | 0.40 | (-24, 150) |

Exposure `exp=0.960` on all 42 stills. No zone row was deleted; the flat rows
stay as the identity reference and as the fallback for any hour a `by_hour`
map does not name.

## 4. Every after still, judged (42 stills, `docs/qa/678/stills-after/`)

| still | ground | path ahead | sign / station text | HUD bars + reticle | magenta / pink | child vs ground | line |
|---|---|---|---|---|---|---|---|
| grove-dawn-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | cool grey-green dawn; green ground and brown path read |
| grove-dawn-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | same, path ahead clear |
| grove-green-noon-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | own hour, identical to 677; reads |
| grove-green-noon-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | own hour, identical to 677 |
| grove-mist-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | flat grey-green fog; ground and path read |
| grove-mist-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | flat grey-green; reticle on path |
| grove-golden-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | warm amber side light on green; reads |
| grove-golden-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | warm side light, path clear |
| grove-dusk-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | violet sky, green ground still reads |
| grove-dusk-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | violet dusk, reticle and child read |
| grove-low-tide-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | bright turquoise-green, warm-white sun |
| grove-low-tide-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | bright, nothing blown |
| grove-night-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | dark blue starry night, lantern-lit path |
| grove-night-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | dark blue night, reticle disc and cream core read |
| peaks-dawn-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | cool low lilac dawn; lavender ground reads |
| peaks-dawn-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | same; prompt pill and reticle read |
| peaks-green-noon-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | high clear blue-lilac noon; not blown |
| peaks-green-noon-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | same; ground, path, boards read |
| peaks-mist-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | flat grey-lilac mist; ground and path read |
| peaks-mist-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | flat grey; reticle on plaque reads |
| peaks-golden-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | own hour, identical to 677 |
| peaks-golden-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | own hour, identical to 677 |
| peaks-dusk-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | violet dusk, stars, ground reads |
| peaks-dusk-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | violet dusk; boards and reticle read |
| peaks-low-tide-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | bright warm-white sun, pale lavender ground |
| peaks-low-tide-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | bright; path and child read |
| peaks-night-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | dark blue night; lantern-lit ochre path |
| peaks-night-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | dark blue night; reticle disc reads |
| words-dawn-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | cool mauve dawn; olive-gold ground reads |
| words-dawn-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | same; card, reticle, child read |
| words-green-noon-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | high clear sky, bright gold ground, not blown |
| words-green-noon-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | same; path and boards read |
| words-mist-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | flat grey mist; muted gold ground reads |
| words-mist-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | flat grey; reticle disc reads |
| words-golden-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | warm side-lit amber, stars |
| words-golden-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | warm; path, card, child read |
| words-dusk-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | NEW own hour: violet sky, amber horizon, stars |
| words-dusk-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | long violet dusk; board, reticle, child read |
| words-low-tide-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | bright pale sky, warm-white gold ground |
| words-low-tide-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | bright; reticle and boards read |
| words-night-arrival.png | PASS | PASS | PASS | PASS | PASS | PASS | dark blue starry night with moon, lantern path |
| words-night-walk.png | PASS | PASS | PASS | PASS | PASS | PASS | dark blue night; reticle disc reads |

Checks behind the lines: 1:1 crops of the reticle centre on the four darkest or
flattest new views (`grove-night-arrival`, `peaks-night-arrival`,
`words-night-arrival`, `peaks-mist-arrival`) show the dark disc with its cream
core on every one. No blown white: the largest share of pixels with luma >= 240
in the upper 1200x540 of any after still is 0.39 % (`words-low-tide-walk`,
prompt text); nothing else over 240. No magenta or pink fallback; Peaks'
crystals stay authored pink. No hour in any of the three islands was worse than
before: no hour reverted.

## 5. Smoke after the change

Changed dev tree, fresh data roots, logs in `docs/qa/678/logs/`
(`docs/qa/678/scripts/run-678.sh`). No full 125-entry gate.

| check | result | log |
|---|---|---|
| headless boot (`--qa-build-170`) | **37 checks / 0 failures**, exit 0, 27 s | `boot-headless.log` |
| windowed D3D12 boot 1200x690 (`--qa-build-170`) | **38 checks / 0 failures**, exit 0, 40 s | `boot-window.log` |
| `island_hours` (`tests/island_hours_smoke.gd`, headless) | **290 PASS / 0 FAIL** (`Island hours smoke: 0 failure(s)`), exit 0, 32 s | `island_hours.log` |
| `qa_581_hud_legibility` (rendered 1200x690 HUD pixels) | **19 checks / 0 failures**, exit 0, 36 s | `stills-guard.log` |
| `qa_489_look_flicker` (rendered third-person look) | **15 checks / 0 failures**, exit 0, 64 s | `look-guard.log` |
| `qa_491_3p_aim` (rendered reticle / aim) | **41 checks / 0 failures**, exit 0, 19 s | `aim-guard.log` |

## 5b. Commits

* `d4583c3` 678: per-hour zone air for Grove, Peaks and Words via `ZONE_LIGHT` `by_hour` rows (code, 42 after stills, measurement scripts and logs)
* `8164fe5` 678: smoke logs and `MISSION_STATE.md` checkpoint
* `b8a5ca3` 678: `docs/qa/678-hour-separation.md` record

## 6. What is still not proven

* **No human eyes** on these 42 stills or on the game; every line above is one
  automated agent reading 1200x690 frames.
* **One screen**: 1200x690 windowed, D3D12 Forward+, AMD Radeon Graphics. No
  1920x1080, 4:3, ultrawide, handheld size or GL/Compatibility pass.
* **No handheld** and no pad/touch HUD layout.
* **Single frames only**: flicker, fog pop, shimmer and motion between hours
  are not seen; the hourglass turn itself was not filmed.
* **Islands loaded directly** with `game._load_island` + `apply_hour`, not
  through real travel or the hourglass zap; the stills are the arrival pose and
  one walking pose per hour, not a walk through each hour.
* **One view direction per hour**: readability is judged from the arrival spot
  and one path point only; other landmarks (stations, portals, night-only
  secrets) were not re-photographed at the new hours.
* **Not in any build**: the shipped 11.120 pack keeps the old Hollow plate
  from 677 and does not contain this change; both go into the next build.
* Exposure, fog ceiling, `RenderStyle`, gameplay, checks, counts, budgets and
  timeouts are unchanged; only Grove, Peaks and Words air rows changed.
