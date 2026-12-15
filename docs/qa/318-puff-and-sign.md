# 318 — the puff is strict past 4 m, the arch name is 24 px, the flags face the path

Date: 15 December 2026. Branch `godot-development`. Start HEAD `85a0311`, code
commit **`af25db8`**. No version bump, no export, no seal, no publish — by order.

Runs: `godot/build/qa/318/reach/` (the reach probe, log quoted below),
`godot/build/qa/318/stills3/` (the sign and market stills), `godot/build/qa/318-suite/`
(the gate). `stills/` and `stills2/` are two earlier passes of the same probe and
are not the run of record.

This piece answers the 317 audit (`docs/qa/317-audit-316.md`), which failed the
316 **record** and said the aim help went too far. Nothing forbidden moved: no
regrade, no fog or exposure ceiling, no `art_style_smoke` pin, no renderer or
driver, no `rendering_method.mobile`, no change to the child's movement, no
change to any secret's reward, no change to the 2.2 m find prompt.

> **Correction — 321.** Two sentences in §1 below gave the allowed angle at
> 4 m as "31.5–33.7°". It is **32.0–33.7°** at 4 m (32.0° pinwheel, 33.7° log,
> 32.9° bird); **31.5°** is the 6 m value (and the plain-cone value from 3.7 m
> out). The wrong text is kept below with a `[Corrected by 321: …]` marker.
> Reason: `aim_ceiling` at 4 m is 0.505 rad and the three radii give 32.0°,
> 33.7° and 32.9°; at 6 m the ceiling is back at 0.55 rad = 31.5°. See
> `docs/qa/321-crouch-and-credits.md` §5.

## 1. The aim rule, tightened

### The one formula

```gdscript
# wind_puff.gd
const HALF_ANGLE := 0.55      # 31.5 deg, 287's cone, unchanged
const REACH := 6.0            # unchanged
const NEAR_RADIUS := 1.6      # unchanged
const AIM_NEAR := 1.5         # m, where the ceiling starts to fall
const AIM_WIDE := 0.88        # rad (50.4 deg), the ceiling at 1.5 m and closer
const AIM_FALL := 0.15        # rad per metre past AIM_NEAR

static func aim_ceiling(distance: float, half := HALF_ANGLE) -> float:
    return maxf(half, AIM_WIDE - AIM_FALL * maxf(0.0, distance - AIM_NEAR))

static func aim_allowance(distance: float, radius: float, half := HALF_ANGLE) -> float:
    if radius <= 0.0 or distance <= 0.001:
        return half
    return minf(aim_ceiling(distance, half), half + asin(clampf(radius / distance, 0.0, 0.95)))
```

**In words:** the cone's half angle is the 31.5° cone, opened by the target's own
size (`asin(radius / distance)`, 316's shape, kept), and capped by a ceiling that
starts at **50.4°** at 1.5 m and closer and falls by **8.6° per metre** past it —
**33.2° at 3.5 m**, reaching the plain 31.5° cone at **3.7 m** and staying there.
The ceiling never goes below `HALF_ANGLE`, so from 3.7 m out the puff is **exactly
as strict as 287 was**. A target with no size
(`radius = 0`) still gets the plain 31.5°, so the shipped `wind_puff_smoke` reads
the rule it was written for — no check was edited.

316's single flat cap `WIDEST` 0.95 rad (54.4°) is gone. That cap is what let the
Falls log answer a look 44.4° away at 3.8 m.

### Measured: allowed angle at 2 / 4 / 6 m, before and after

`qa_316_reach.gd`, fixed (see §4), run at `af25db8`:
`qa.ps1 -Out build/qa/318/reach -Scenario tools/qa/qa_316_reach.gd`, **exit 0,
0 failure(s), 0 `ERROR` lines**. Quoted from `qa_316_reach.log`:

```text
REACH318 rule half=0.55 near=1.50 wide=0.88 fall=0.15 reach=6.00 near_ball=1.60
REACH318 use=meadow kind=pinwheel radius=0.80 aim_up=2.35 stand=2.00 muzzle=1.81 near=false allow_before=31.5 allow_after=47.8 turn_before=0.0 turn_after=43.5
REACH318 use=meadow kind=pinwheel radius=0.80 aim_up=2.35 stand=4.00 muzzle=3.64 near=false allow_before=31.5 allow_after=32.0 turn_before=0.0 turn_after=28.6
REACH318 use=meadow kind=pinwheel radius=0.80 aim_up=2.35 stand=6.00 muzzle=5.58 near=false allow_before=31.5 allow_after=31.5 turn_before=18.0 turn_after=29.2
REACH318 use=falls kind=log radius=1.15 aim_up=1.05 stand=2.00 muzzle=1.45 near=true allow_before=31.5 allow_after=50.4 turn_before=0.0 turn_after=37.5
REACH318 use=falls kind=log radius=1.15 aim_up=1.05 stand=4.00 muzzle=3.45 near=false allow_before=31.5 allow_after=33.7 turn_before=23.5 turn_after=28.6
REACH318 use=falls kind=log radius=1.15 aim_up=1.05 stand=6.00 muzzle=5.45 near=false allow_before=31.5 allow_after=31.5 turn_before=26.9 turn_after=28.6
REACH318 use=words kind=bird radius=0.55 aim_up=0.24 stand=2.00 muzzle=1.63 near=false allow_before=31.5 allow_after=49.3 turn_before=50.4 turn_after=40.7
REACH318 use=words kind=bird radius=0.55 aim_up=0.24 stand=4.00 muzzle=3.54 near=false allow_before=31.5 allow_after=32.9 turn_before=41.5 turn_after=28.6
REACH318 use=words kind=bird radius=0.55 aim_up=0.24 stand=6.00 muzzle=5.51 near=false allow_before=31.5 allow_after=31.5 turn_before=0.0 turn_after=28.9
```

| use | stand | muzzle | **allowed before** | **allowed after** | turn before | turn after |
|---|---|---|---|---|---|---|
| Meadow pinwheel (r 0.80) | 2 m | 1.81 m | 31.5° | **47.8°** | 0.0° | 43.5° |
| Meadow pinwheel | 4 m | 3.64 m | 31.5° | **32.0°** | 0.0° | 28.6° |
| Meadow pinwheel | 6 m | 5.58 m | 31.5° | **31.5°** | 18.0° | 29.2° |
| Falls log (r 1.15) | 2 m | 1.45 m | 31.5° | **50.4°** (inside the 1.6 m ball) | 0.0° | 37.5° |
| Falls log | 4 m | 3.45 m | 31.5° | **33.7°** | 23.5° | 28.6° |
| Falls log | 6 m | 5.45 m | 31.5° | **31.5°** | 26.9° | 28.6° |
| Words bird (r 0.55) | 2 m | 1.63 m | 31.5° | **49.3°** | 50.4° | 40.7° |
| Words bird | 4 m | 3.54 m | 31.5° | **32.9°** | 41.5° | 28.6° |
| Words bird | 6 m | 5.51 m | 31.5° | **31.5°** | 0.0° | 28.9° |

- `allow` is the rule's half angle at the muzzle distance. `before` is 287's:
  a point, 31.5° always. `after` is 318's.
- `turn` is how far the child may turn **off a look at the aim point** and still
  be answered. It is smaller than `allow` where the muzzle swings sideways as he
  turns. `turn_before` is the room the old rule actually left when he looked at
  the part that moves, and it is **0.0°** where the prop's own foot was already at
  the cone's edge or out of reach (the bird's foot is 1.05 m east and 0.55 m north
  of its aim point, and at 6 m it is 6.63 m from the muzzle — out of the old 6.0 m
  reach).
- The Words bird's aim point **hops** (`body.position.y` rises 0.12 m at rest), so
  its `aim_up` reads 0.23–0.34 m and its angles move by up to 0.4° between runs.
  The pinwheel and the log are fixed.
- "Stand" is the child's horizontal distance from the aim point; the muzzle is
  0.55 m ahead of the chest, at chest height 1.10 m.

### Does a careless look still miss?

Yes. Checks in the same probe, all passing at `af25db8`:

- a look **36° off** the aim point **misses** at 4 m and at 6 m for all three
  targets (allowed there is 31.5–33.7°) **[Corrected by 321: at 4 m the allowed
  angle is 32.0–33.7° — 32.0° pinwheel, 33.7° log, 32.9° bird; 31.5° is the 6 m
  value (and from 3.7 m out). The 36° look misses at both distances. See
  `docs/qa/321-crouch-and-credits.md` §5.]**;
- a look **44.4° off** — the look 316 answered from the Falls log at 3.8 m —
  **misses** at 4 m and at 6 m for all three;
- a look **20° off** hits at 2 m, 4 m and 6 m for all three;
- a look straight at the part hits at 2, 4 and 6 m for all three;
- at 6 m the cone is **exactly** `HALF_ANGLE` (31.5°) for every radius;
- no target opens the cone past `AIM_WIDE` (50.4°).

What the audit measured at 3.8 m as 44.4° (log), 35.0° (pinwheel) and 33° (bird)
is now **35.4°, 33.4° and 34.4°** at 3.8 m, and **31.5–33.7°** from 4 m out
**[Corrected by 321: from 4 m out it is 32.0–33.7° at 4 m (32.0° pinwheel,
33.7° log, 32.9° bird) and 31.5° at 6 m and beyond. See
`docs/qa/321-crouch-and-credits.md` §5.]**.

### 289's walk, on the fixed probe

```text
REACH318 recorded kind=bird stand=3.07 yaw=27 off_before=22.5 allow_before=31.5 hit_before=true off_after=36.9 allow_after=39.8 hit_after=true
```

A level look at 3.07 m from the **aim point** still hits, before and after — that
is the reading 316's probe took. The audit's reading (3.07 m and 27° to the
**prop's origin**, as 289's own probe measured) misses on the old rule at 39.1°
off against 31.5° allowed; the probe prints that line too:

```text
REACH318 recorded kind=log stand=3.07 yaw=27 off_before=39.1 allow_before=31.5 hit_before=false off_after=32.5 allow_after=41.0 hit_after=true
```

(The log line is the nearest authored prop to the same stand; its foot is 39.1°
off, the same number the audit computed for the bird's foot — the pinwheel's is
39.7°. The bird's own recorded line is the first one: `off_before=22.5`,
`hit_before=true`, because the probe stands relative to the aim point.)

## 2. The six finds: the press notice pulled in to 2.9 m

`found_secret.gd`: `NOTICE` **3.2 → 2.9 m**. `REACH` stays **2.20 m** and `TOUCH`
stays **2.60 m**; `HOLD_TIME` stays 0.80 s; the reward is untouched. The probe
prints `secret_prompt=2.20 secret_touch=2.60 secret_notice=2.90 hold=0.80` and
checks `NOTICE` is 2.9, above `TOUCH` and that the prompt is still 2.2 m.

The six-find lines read the radii from the `FoundSecret` class; the six names and
their (x, z) coordinates are hard-coded in the probe, as in 316. They were not
measured against the built finds.

## 3. The pads sign, bigger and still dark on cream

`island_runtime.gd`, the arch title `Label3D`:

| | 11.61 / 316 | **318** |
|---|---|---|
| `font_size` | 52 | 52 |
| `pixel_size` | **0.013** | **0.026** |
| world size of one em | **0.676 m** | **1.352 m** |
| text | `Sunbeam Meadow` (one line) | `Sunbeam` / `Meadow` (two lines) |
| ink / rim / outline | `#3b2f26` / `#fdf3dc` / 15 | same |

The world size of the name **doubles**; it is set on two lines so the label keeps
the width it had (138 px) instead of becoming a ~15 m banner over a 4 m arch.
Position `(0, 5.88, 0)` and the `BILLBOARD_FIXED_Y` are unchanged.

Measured, `qa_318_sign.gd` at `af25db8` (`build/qa/318/stills3/qa_318_sign.log`,
**12 checks, 0 failures**), the usual 288 stand: child at (8.2, 20.6), camera
(12, 18) at 2 m, **label 30.76 m away**, 1280x720:

```text
SIGN318 stand child=(8.0, 0.0, 21.0) cam=(12.0, 2.0, 18.0) label_at=(0.0, 6.0, 46.0) distance=30.76 m text=Sunbeam / Meadow font=52 pixel=0.0260 em=1.352 m ink=3b2f26 rim=fdf3dc outline=15
SIGN318 state=after size=1280x720 ink=3b2f26 outline=15 rim=fdf3dc screen=(250.0, 145.0) glyph=140x70 glyph_px=1927 line_h=25 lines=2 box=(0, 44) ink_lo=0.353 ink_hi=0.749 sky=bcc9ca sky_rel=0.5673 ink_rel=0.0310 ink_ratio=7.62 rim_rel=0.9015 rim_ratio=1.54
SIGN318 state=before size=1280x720 ink=fff3d9 outline=11 rim=000000 screen=(250.0, 145.0) glyph=138x12 glyph_px=552 line_h=12 lines=1 box=(0, 44) ink_lo=0.710 ink_hi=0.935 sky=bcc8ca sky_rel=0.5626 ink_rel=0.9037 ink_ratio=1.56 rim_rel=0.0000 rim_ratio=12.25
```

- **Height at the start distance: 12 px → 25 px per line** (`line_h`, the longest
  run of rows that carry a glyph pixel), two lines, block 140 x 70 px. The brief
  asked for at least 24 px; the still measures **25 px**.
- **Width: 138 px → 140 px** — unchanged, as intended.
- The glyph height is measured with the ink set to magenta and the outline off,
  so the mask is the bare glyphs and nothing else; diffing two frames does not
  work here because the clouds and the grass move between them.
- **Contrast, measured from the still, not from a nominal sky:** the median of
  the pixels inside the label's box, from the same frame, is `#bcc9ca`
  (relative luminance 0.5673). Ink `#3b2f26` is 0.0310 → **7.62:1**. Before, the
  same box reads `#bcc8ca` (0.5626) against cream `#fff3d9` (0.9037) →
  **1.56:1**. The cream rim is 1.54:1 against the same sky — it is not there for
  contrast against the sky, it keeps the dark letters off a dark tree.
- Still: `godot/build/qa/318/stills3/318-sign-after.png` (and a 800x450 `-view`
  copy). The before shot is the same frame with 11.61's label set back on the same
  node.

**Opened and read:** "Sunbeam" over "Meadow" is legible in the 1280x720 still and
in the 800x450 copy at 30.76 m. **Not proven:** that a seven-year-old reads it —
that needs a child, not a still.

## 4. The market flags now face the path

`meadow_world.gd`, `_market_bunting()`. 316 set `flag.rotation.y = PI * 0.5`, which
turned each 0.24 m width along the cord's normal and showed the child the 0.02 m
edge. **The turn is removed:** the cord runs along x, so an unrotated 0.24 x 0.30
box shows its face along z, to the path.

The cord now **follows the sag** as five short boxes, so the cloth hangs from a
line and not from air; 316 ran one straight box at 2.90 m while the flag tops
sagged 0.30 m below it at the middle. Posts, cord, sag and the no-collider rule
are all kept — 18 leaf meshes instead of 15, still no `StaticBody`, no light, no
shader. `BAND_PAINT` and `_market_read()` (308's lavender band) were not touched.

From the built scene (`qa_318_sign.gd`, same log):

```text
FLAG318 count=12 face_the_path=12 lowest_bottom=1.71 m highest_bottom=2.08 m
CORD318 count=5 end=2.38 m mid=2.06 m sag=0.32 m
```

- **All 12 flags face the path**: `|flag.global_basis.z · (0,0,1)| = 1.000` for
  every one.
- **Heights, correctly this time.** Posts 2.95 m tall. The cord runs **2.90 m
  above the ground at each post** and sags 0.30 m to **2.60 m above the ground at
  the middle**. Each flag hangs from that line: its bottom edge is **2.28 m above
  the ground at the middle** and 2.51 m at the ends. Measured in **world y** the
  bottoms read **1.71 m (middle) to 2.08 m (ends)** because the market ground
  there sits about 0.43–0.57 m below the arch's zero — 316's record said "hung
  2.9 m up", which was the post top, not the cloth.
- **No collider** was added.
- Stills, 1280x720: `godot/build/qa/318/stills3/318-market-path.png` and
  `318-market-close.png` (+ `-view` copies). **Opened:** in the path still the
  row reads as red, amber and indigo cloth faces across the way in, not as the
  narrow strips 316 showed.

## 5. The gate, on a clean tree, nothing written during the run

Exact command, started at 02:15:32 UTC at `af25db8` with `git status --porcelain`
empty, and nothing written into the repo until the suite ended:

```text
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/318-suite
```

Quoted whole from `godot/build/qa/318-suite/suite-summary.txt`:

```text
suite run 2026-12-15 02:32:11 UTC
commit=af25db8e4e2723af27800971b4d6d4ff54d1777d
tree=clean
entries=73
pass-lines=3288
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- **Runner exit code 0.** 73 `*.log` files, **3,288 `^PASS`**, **0 `^FAIL`**,
  recounted from the logs.
- **`version_stamp.log`: 9 `PASS`, 0 `FAIL`**, `Version stamp smoke: 0 failure(s)`.
- **`art_style.log`: 44 `PASS`, 0 `FAIL`**, `Art style smoke: 0 failure(s)`.
- **`tree=clean` for the whole run.** `git status --porcelain` was empty before and
  after. The two new probes are not entries in `run_suite.sh`, so the count stays
  the 11.61 count of 73 / 3,288 — no check added, removed, weakened or edited.

## What is not proven

- **No playtest.** Nobody puffed at the three things with a pad or a thumb, and no
  child held a hand on a find. Every angle is geometry read through the game's own
  functions.
- **No child read the sign.** 25 px in a 1280x720 frame is 3.6 % of the frame
  height; whether a seven-year-old reads "Sunbeam Meadow" at 30.76 m is a reading
  test, not a pixel count.
- **The sign was opened in one zone and one frame** (the Falls stand looking back
  at the Meadow arch). All seven arch titles come from the same `_add_portal` code
  and the same two-line change, but the other six arches were not shot.
- **The bunting was not walked to** and is not in a build; the stills are
  source-tree frames.
- **The six finds' positions were not re-measured**; the probe prints class
  constants and hard-coded coordinates.
- **The Words bird's aim point hops**, so its numbers in the table are ±0.4°.
- **The census does not see the Meadow world at its 40-frame sample** (the 317
  audit's finding); the 18 bunting meshes sit on top of the 775 hidden ones.
- No export, no seal, no version bump, no publish — by order.
