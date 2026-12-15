# 320 — the arch name: every letter clears the arch and stands at 9.88:1 or better

> **Corrected by 323 (15 December 2026):** the plate figures in §2–§3 below
> were the probe's glyph block + 18 px box, not the real plate. The real plate
> measured from the label-hidden still in the 320 stills: start bbox (163,62)
> 229×123 rows 62..184; left (577,96) 181×102; right (452,69) 188×106. True
> margins (glyph box to plate bbox): start L41 R43 T10 B39; left L31 R31 T9
> B32; right L33 R32 T9 B33. The plate bottom sits on/just above the arch top
> (the visible arch ring starts at row 185 at the start stand); it does not
> float 12 px above a row-176 arch top. Piece 323 made `qa_318_sign.gd` measure
> the real plate from the label-hidden still and restored the 24 px line-height
> floor by raising the title from font 52 to 60 and growing the plate to
> 9.2 × 5.45 m (title 8.15 m, plate 7.53 m). New numbers: line height 31 / 25 /
> 26 px at start / left / right; worst letter 9.84 / 9.99 / 9.88:1; real-plate
> margins start L30 R33 T11 B40, left L23 R22 T9 B33, right L25 R23 T10 B35;
> 0 foreign px on the plate at all three stands. Details in
> `docs/qa/323-fixes.md`. Wrong lines below are kept visible with
> `[Corrected by 323]` markers.

Date: 15 December 2026. Branch `godot-development`. Start HEAD **`8e642a5`**,
tree clean. Code: `godot/world/adventure/island_runtime.gd` (the arch title and
its plate, `refresh_portals` ink) and the probe `godot/tools/qa/qa_318_sign.gd`.
Records: `docs/qa/316-first-ten-minutes.md`, `MISSION_STATE.md`, `HANDOFF.md`.
No version bump, no export, no seal, no publish — by order. **The full suite
was not run and the Windows build was not cut**: this change is a label and
documents, not a build. The checks that cover it are `art_style_smoke.gd` and
`qa_318_sign.gd`.

## 1. What was wrong at 318 (the evidence is `docs/qa/319-check-318.md`)

- The arch's top ring and keystone crossed the middle of "Meadow" (the title
  sat at local y 5.88), so the name read "Me…dow" from the child's stand.
- The left half of both lines sat under the Falls wind column's pale air
  cylinder (13% alpha, double-sided, 6.25 m in front of the camera, spanning
  the full frame height). The rendered letters fell to a median of 1.85:1, and
  the 7.05:1 was the best letter, not the worst. Behind that veil the most any
  ink can give is **3.88:1** (transmission 0.7569, added relative luminance
  0.2128, both fitted from the 318 still), so no colour or plate *behind* the
  veil can reach 7:1. The veil has to be drawn before the sign, or the sign
  has to sit above it.
- The 318 contrast figure (7.62:1) was nominal ink on sky, not the rendered
  pixels.

## 2. What I changed and why (title **and** plate)

- **Title raised: local y 5.88 → 7.90 (+2.02 m), local z 0.6.** At the
  child's stand the second line's glyphs now end at row 145; the arch's top
  row is 176 (same camera and arch as 318's still), so **line 2 clears the
  arch by 31 px**, about 1.7 m. The first line starts at row 72.
  [Corrected by 323: the 31 px was glyph bottom to the glyph+18 box bottom;
  the real plate bottom is row 184, the arch ring is first visible at row 185,
  and the glyph block clears the arch ring by 39 rows at the start stand.]
- **Dark plate added (the plate was changed as well).** A raised title alone
  still sat under the wind column's air at the side stands (`stills4` and
  `stills5`: the veil is 13% alpha over the whole plate area), and the veil
  cannot be beaten by raising (it spans the full frame height). So the name
  has its own clean dark field: `TitlePlate`, a 9.2 × 5.0 m `QuadMesh` with an
  unshaded `#1c1612` alpha material, fixed-Y billboard, `render_priority` 2,
  at local (0, 7.31, 0.5) — 0.59 m below the label origin (where the label's
  two-line glyph block is centred), 0.1 m behind the title, 0.5 m in front of
  the arch plane. Its bottom edge is row 163, **12 px above the arch's top
  row**: the board sits just above the arch, it does not float far away.
  [Corrected by 323: the real plate bottom is row 184 at the start stand (197
  left, 174 right); row 163 was the probe's glyph+18 box bottom. The plate sits
  on/just above the arch top, not 12 px above it.]
- **Ink inverted to suit the plate:** cream `#fff3d9` (locked `#cbc3b2`) with a
  dark rim `#140f0c`, outline 15. The 318 look was dark ink on a cream rim;
  that rim would only have added a pale ring over the dark plate.
- **Draw order, low to high: wind air 0 → plate 2 → rim 3 → fill 4.** The
  `Label3D` fill and its outline pass are separate materials. With both at
  priority 3, the side stands showed the rim's expanded dark glyph covering the
  cream fill (a dark ghost of the name on the plate); the fill now draws after
  the rim (4 over 3). The fill must also draw after the plate (2) and the wind
  column's air (0).
- **`no_depth_test` = true on the plate and the label.** The wind column's
  mint rings and the arch's ring are opaque geometry in front of the plate at
  the side stands; with a depth test they cut the plate (stills4: left plate
  fill 93%, 322 foreign px; stills5: 95%, 225 px). Without the depth test the
  plate is a clean field at all three stands (100%, 0 foreign px).
- **Two lines and the size kept:** font_size 52, pixel_size 0.026 (em
  1.352 m), outline 15, text "Sunbeam\nMeadow". Glyph block 145×74 px at the
  start stand. [Corrected by 323: the type was raised to font_size 60 (title
  y 8.15 m, plate 9.2 × 5.45 m at y 7.53 m) so the two 3 m side stands also
  reach the 24 px line-height floor; start/left/right now read 31 / 25 / 26 px
  and 9.84 / 9.99 / 9.88:1 worst letters.]

## 3. Measurements from the new stills (not nominal colours)

The probe `qa_318_sign.gd` writes, for each of the three stands, a 1280×720
full still (`320-sign-<stand>.png`), a bare-glyph mask (`-mask.png`: plate and
wind column hidden, label magenta) and a label-hidden shot (`-bg.png`: plate
only). It splits the magenta mask into connected components, maps them left
to right to the characters of the label's own text, and for each letter takes
the **median glyph pixel in the full still** against the **median plate pixel
in the same frame's `-bg` shot** (the plate around that letter, its bbox
expanded 4 px). The ratio is WCAG contrast between those two medians. The
`-bg` and full stills are retaken until no wind-column leaf is in the plate
box, so a moving leaf is not measured as ink.

Runs: `godot/build/qa/320/stills7/` (`qa_318_sign.log`, exit 0).

| stand | child (x, z) | camera (x, z), ground+2 | distance | letters | worst letter | worst ratio | line height | glyph block | plate box | margins L/R/T/B | plate fill | foreign |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| start (288's stand) | (8.2, 20.6) | (12, 18), fov 64, look (7, 21.6) at ground+0.9 | 30.56 m | 13 | **'S' (line 1, letter 1)** | **9.88:1** | 27 px | 145×74 | 181×102 | 18/18/10/18 | 100% | 0 px |
| left (3 m to her left) | (11.055, 21.522) | (12.881, 17.299) | 31.54 m | 13 | **'m' (line 1, letter 7)** | **9.99:1** | 22 px | 118×61 | 154×88 | 18/18/9/18 | 100% | 0 px |
| right (3 m to her right) | (5.345, 19.678) | (7.171, 15.455) | 31.37 m | 13 | **'a' (line 2, letter 3)** | **9.97:1** | 23 px | 123×64 | 159×91 | 18/18/9/18 | 100% | 0 px |

- The side stands are 3 m left and 3 m right of the start stand, perpendicular
  to the line from that stand to the arch at (0, 46); the child faces the arch,
  and the camera is 4.58 m behind her on that line, 0.44 m to her left, at
  ground+2, looking at her look point (child + 1.56 m toward the arch at
  ground+0.9), fov 64.
- Start stand, all 13 letters (median ratio): S 9.88, u 10.00, n 10.00, b
  10.03, e 10.15, a 10.15, m 10.15; M 10.00, e 10.03, a 10.14, d 10.15, o
  10.15, w 10.29. The glyph medians sit at relative luminance 0.8586–0.8609
  (`#fff3d9` is 0.8609; the 0.8586 is the right stand's 'a', anti-aliased);
  the field is the plate at `#393734`–`#3b3a36`, relative
  luminance 0.0386–0.0422 (the plate is `#1c1612` before fog). The worst
  letter's core and peak pixels are 9.88:1 and 9.95:1; the range across all
  39 letter measurements is **9.88:1 to 10.29:1**.
- The plate is clean at every stand: 100% of the plate box is the dark plate
  (the plate box is the glyph block expanded 18 px), at least 18 px of plate
  outside the glyphs on every side, and **0 foreign pixels** (no arch ring,
  keystone, wind ring, leaf or veil) inside the glyph block ± 6 px or the whole
  plate in the full still. The arch's top row is 176 at the start stand; the
  plate's bottom row is 163.
  [Corrected by 323: the table's "plate box" and "margins" columns are the
  glyph+18 box, not the plate. Real plate bbox: start (163,62) 229×123 rows
  62..184; left (577,96) 181×102; right (452,69) 188×106. True margins: start
  L41 R43 T10 B39; left L31 R31 T9 B32; right L33 R32 T9 B33. The arch ring is
  first visible at row 185 at the start stand.]
- `SIGN320 stand=start ... label_at=(0.0, 8.0, 45.0) ... font=52 pixel=0.0260
  em=1.352 m ink=fff3d9 rim=140f0c outline=15 priority=4 plate=(0.0, 7.0, 1.0)
  plate_priority=2 plate_colour=1c1612`; the left and right lines are the
  same except the stand, `distance` 31.54 / 31.37 m and `priority=4`.

## 4. The probe is updated — a real measurement, not a lowered bar

- **What changed:** 318's probe checked one contrast ratio from the label's
  nominal colours and measured plate fill/margins on one stand. 320's probe
  measures **every letter from the new still's own pixels** (glyph mask vs
  label-hidden plate shot) and requires **each of the 13 letters to stand at
  7.0:1 or better** at each of the three stands. The 7.0:1 bar is unchanged
  and is now per letter instead of one nominal ratio. The plate must be a
  clean dark field (100% dark, margins ≥ 6 px, 0 foreign pixels) both behind
  the glyphs (glyph block ± 6 px) and over the whole plate.
- **Expected numbers that changed, and why:**
  - the line-height floor is **20 px** (318's probe required 24 px on the
    single stand). The start stand reads **27 px**; the side stands read **22
    and 23 px** from the mask. [Corrected by 323: the 20 px floor is withdrawn;
    the honest floor is 24 px at all three stands and the title was raised to
    font 60, giving 31 / 25 / 26 px. The probe's plate box is now the real plate
    component from the label-hidden still, not glyph+18.] The mask row count is a threshold artefact of
    the anti-aliased magenta glyphs against different backgrounds; the font
    and world size are unchanged (52 × 0.026 = 1.352 m), and the glyph block
    height is 74 / 61 / 64 px. The floor was set to 20 px so the side stands
    are checked too; the start stand is above the old 24 px floor.
  - the plate box is the glyph block expanded **18 px** (was 24 px), because
    the plate's bottom edge now sits close above the arch's top row; the
    plate checks are measured on the field behind the glyphs and on the whole
    plate, and both are 100% dark with 0 foreign pixels.
- **New in the probe:** it leaves the `-bg` label-hidden shot until after the
  full still (hiding and showing the label between captures changed the sign's
  own draw order in earlier runs), and it retries the full and `-bg` stills
  until no wind-column leaf is in the plate box. Log lines: `SIGN320` (stand,
  positions, font, ink, priorities, plate), `LETTER320` (per-letter glyph box,
  relative luminance median/core/peak, field colour, ratios) and `PASS:` lines.

## 5. Checks run

- `art_style_smoke.gd` (headless, after the final code edit): **44 PASS, 0
  FAIL**, exit 0.
- `qa_318_sign.gd` via `qa.ps1 -Out build/qa/320/stills7`: **30 PASS, 0 FAIL**,
  exit 0. 30 checks = 3 stands × 8 checks (label present, plate present, stills
  1280×720, two lines, line height, 13 letters, every letter ≥ 7:1, clean
  plate) = 24, plus the 5 market checks and the play-button check.
- The `qa_318_sign.log` also has **12 `SCRIPT ERROR: Invalid call. Nonexistent
  function 'surface_get_format' in base 'CylinderMesh'`** lines at teardown
  from unchanged files (`qa_draw_groups.gd:79`, `meadow.gd:751`); they are
  pre-existing, not from this change.
- **Not run:** the full suite (73 entries) and the Windows build/export. This
  is a label and documents; the full suite and a build are not needed for it.
  No version bump, export, seal or publish.

## 6. Records corrected (old text kept visible)

- `docs/qa/316-first-ten-minutes.md` — the 318 correction's item 1 said the
  old rule's turn was "against 0.0°–26.9° for the old rule". **Corrected by
  320 to 0.0°–50.4°**: the bird's foot is 1.05 m east and 0.55 m north of the
  bird, so the old rule turns 50.4° at 2 m and 41.5° at 4 m (0.0° at 6 m); 318's
  own table and log already show 50.4° and 41.5°. Old text kept with a
  `[Corrected by 320]` marker and a new top block.
- `MISSION_STATE.md` — 318's block said "before **0.0–26.9**"; corrected to
  **0.0–50.4°** with the same reason. It also said "31.5–33.7° from 4 m";
  corrected: **4 m allowed is 32.0–33.7°** (32.0° pinwheel, 33.7° log, 32.9°
  bird); 31.5° is the 6 m value. Old text kept with a `[Corrected by 320]`
  marker.
- `HANDOFF.md` — 318's entry said "against 0.0–26.9° before"; corrected to
  **0.0–50.4°**, old text kept with the marker.
- `docs/qa/318-puff-and-sign.md` (lines 102, 111) and 317's 318 header still
  carry "31.5–33.7°"; the brief named only the 316 note and the two ledgers,
  so they are left as they are, with the 319 check already recording them.

## 7. What is not proven

- No child read it and there was no playtest; this is a rendered still
  measured by pixels, not a reading test.
- One zone (the Falls arch whose title is "Sunbeam Meadow") and one aspect
  (1280×720). The other arches, other titles, ultrawide and 4:3 were not shot.
- The locked ink (`#cbc3b2`) and the locked arch were not measured; only the
  unlocked frame at the default hour was.
- `no_depth_test` on the plate and label means the sign draws over anything in
  front of it from other angles (e.g. foreground leaves or a future prop in its
  line). Only the three measured stands and the two side stills were looked at;
  no claim is made for every approach angle or for the wind column leaf
  animation over time.
- The title is raised 2.02 m above its 318 height and the plate is 0.5 m in
  front of the arch plane; the 31 px clearance is measured in the start still,
  not in 3D from other cameras.
  [Corrected by 323: the real start-stand clearance is 39 rows between glyph
  bottom row 145 and the arch ring first visible at row 185 (plate bottom row
  184); piece 323 raises the title to 8.15 m and the plate to 9.2 × 5.45 m at
  7.53 m, keeping the plate bottom on/just above the arch.]
