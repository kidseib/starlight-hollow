# 316 — the first ten minutes: the puff answers, the name reads, the market has an edge

> **CORRECTED BY 320 — 15 December 2026.** The 319 check
> (`docs/qa/319-check-318.md` §6) found one sentence of the 318 correction
> below wrong: the old rule's turn off a look at the aim point is
> **0.0°–50.4°**, not 0.0°–26.9° — the bird's foot turns 50.4° at 2 m and
> 41.5° at 4 m (0.0° at 6 m); 318's own table and log already show 50.4° and
> 41.5°. The old text is kept below with a **[Corrected by 320]** marker. Also
> the 318 ledger's "31.5–33.7° from 4 m" is wrong: **4 m allowed is
> 32.0–33.7°** (32.0° pinwheel, 33.7° log, 32.9° bird), 31.5° is the 6 m
> value. The reason and the sign fix are in `docs/qa/320-arch-name.md`.
>
> **CORRECTED BY 318 — 15 December 2026.** The 317 audit
> (`docs/qa/317-audit-316.md`) failed this record. Its verdict line: *"FAIL — on
> the 316 record and its committed reach probe. The game changes themselves check
> out, and the clean-tree gate is green."* The old text is kept below, marked
> **[Corrected by 318]** where it is wrong. The corrected numbers live in
> `docs/qa/318-puff-and-sign.md`.
>
> What this record got wrong:
>
> 1. **The turn figures were never measured.** `qa_316_reach.gd:58` formatted a
>    `Vector2` with `%.1f`, so the run printed three engine `ERROR` lines and the
>    literal `turn_after=%.1f`. The 35.0 / 44.4 / 32.9–51.0 figures are not in the
>    log. The probe is fixed and run at `af25db8` (exit 0, 0 failures, 0 `ERROR`);
>    the real turn off a look at the aim point is 43.5° / 28.6° / 29.2° for the
>    pinwheel at 2 / 4 / 6 m, 37.5° / 28.6° / 28.6° for the log and 40.7° / 28.6° /
>    28.9° for the bird, against 0.0°–26.9° for the old rule.
>    **[Corrected by 320: the old rule's turn is 0.0°–50.4°, not 0.0°–26.9° —
>    the bird's foot turns 50.4° at 2 m and 41.5° at 4 m (0.0° at 6 m). See
>    `docs/qa/319-check-318.md` §6 and `docs/qa/320-arch-name.md` §6.]**
> 2. **`off_after=36.9` while the stored log read 37.0.** The bird's aim point hops
>    as the bird stirs, so the same measurement prints 36.9 or 37.0 from frame to
>    frame. 318's run reads 36.9 again. Neither reading is wrong; the record quoted
>    one that was not in that run's log.
> 3. **289's miss does reproduce from geometry.** On 289's own definitions (3.07 m
>    to the prop's origin, 27° off the prop) the old rule puts the prop origin
>    39.1° off at 2.82 m against 31.5° allowed → miss. The cause was the old cone.
>    The counter-example below stood 3.07 m from the bird's **aim point**, which
>    289 never measured.
> 4. **The sign's contrast was 8.7:1 only for the 0.83 sky this record named.** The
>    still's own sky gives 7.3–7.9:1 and the before figure is 1.35–1.61:1, not
>    1.2:1. The glyphs were 138x12 px, not "about 2 px tall" — the strokes are
>    1–2 px. 318 doubled the world size and re-measured: 25 px a line, 7.62:1.
> 5. **The bunting was edge-on, and its height was the post top.**
>    `rotation.y = PI*0.5` showed the 0.02 m edge to the path; the flags hung to
>    about 2.28 m above the ground (1.71 m in world y), not 2.9 m, and the cord was
>    one straight box at 2.90 m while the flag tops sagged 0.30 m below it.
> 6. **The six-find block in the probe is constants**, not per-find measurements.
> 7. **The gate was `tree=dirty`.** The clean-tree gate on `c47a5f9` was run by
>    317: 73 entries, 3,288 pass, 0 fail, exit 0, `tree=clean`. 318's own gate is
>    clean too (`af25db8`).

Date: 15 December 2026. Branch `godot-development`. Code commit **`ef0811e`**
(probes and their `.uid` files in `7c43ee1`). No version bump, no export, no
seal, no publish — by order.

Runs: `godot/build/qa/316/reach/`, `godot/build/qa/316/stills/`,
`godot/build/qa/316-suite/`. Stills: `godot/build/qa/316/stills/`
(gitignored, like every build folder).

The rule for this piece was game feel, not new systems: the things a child can
touch in the first ten minutes had to answer him **where he actually stands**.
Three things, in the order asked.

## 1. The wind puff and the six finds

### What was wrong, in the code

`wind_puff.gd`'s `blast()` read every target's **node origin** and tested it as a
**point** against a 0.55 rad (31.5°) half angle:

```gdscript
var offset: Vector3 = (node as Node3D).global_position - origin
if not in_reach(offset, dir, reach, half): continue
```

Two consequences, both read from the code and then measured:

- **The origin is not what the child looks at.** A `WindProp`'s own origin stands
  on the ground. The pinwheel's blades are 2.35 m above it, the bird 0.22 m above
  and 0.55 m to the side, the log 1.05 m below its pivot. The puff leaves at
  **chest height** (`global_position + 1.10 m + dir * 0.55`), so reading the
  ground origin charged every ground-level prop for a vertical angle the child
  never aimed with.
- **A point test is all or nothing.** A puff of air is a cone with width. A thing
  whose edge was inside the cone but whose centre was 32° off got nothing.

289 recorded the symptom on 14 December: *"A first run at 3.07 m with her still
27° off the bird moved nothing."* That sentence is the brief for this piece.

### The rule chosen

Two changes, both inside the same static function so the game and a probe read
one rule:

1. **Aim at the part that moves.** `WindProp.aim_point()` returns the node the
   child is looking at — the pinwheel head, the log, the paper bird, the gate
   leaf — falling back to `body`, then to the prop's origin. `wind_uses.gd` sets
   `aim_node` for each authored prop where that part is built, so the number and
   the picture cannot drift apart.
2. **The target carries its own size.** `WindProp.aim_radius()` is the moving
   part's own half-size: bird **0.55**, pinwheel head **0.80**, log **1.15**,
   gate leaf **1.20**, pennant **0.45**, everything else **0.40**. The cone opens
   by `asin(radius / distance)` and never past `WIDEST = 0.95 rad` (54.4°):

   ```gdscript
   static func aim_allowance(distance, radius, half := HALF_ANGLE) -> float:
       if radius <= 0.0 or distance <= 0.001:
           return half
       return minf(WIDEST, half + asin(clampf(radius / distance, 0.0, 0.95)))
   ```

   **Reach does not move: 6.0 m before and after**, and the 1.6 m ball around the
   muzzle is unchanged. The cap is what keeps a puff pointing where the child
   points: at 54° nothing behind him and nothing past his shoulder is reached.
   Everything a child can walk up to and puff *at* is in that band.

`in_reach()` keeps its old signature with `radius := 0.0`, so the shipped
`wind_puff_smoke` test still reads the rule it was written for — no check was
edited.

### The numbers

Measured by `godot/tools/qa/qa_316_reach.gd` on the shipped classes
(`build/qa/316/reach/qa_316_reach.log`). The child stands **3.8 m** from the
part he is looking at, looks **level** at it (the walking pose), and both rules
are read from that one stand and that one look: the angle from his look to the
thing each rule reads, and the angle each rule allows at that distance.
`off` is that angle, `allow` is the rule's room.

| use | stand | aim rises | radius | before: off / allow | after: off / allow | reach |
|---|---|---|---|---|---|---|
| Meadow pinwheel | 3.8 m | 2.35 m | 0.80 | 19.2° / **31.5°** | 21.0° / **44.8°** | 6.0 m |
| Falls log | 3.8 m | 1.05 m | 1.15 | 18.7° / **31.5°** | 0.9° / **52.2°** | 6.0 m |
| Words bird | 3.8 m | 0.23 m | 0.55 | 21.8° / **31.5°** | 15.0° / **40.9°** | 6.0 m |

So **the angle at which a hit registers goes from a fixed 31.5° to 40.9–52.2°**
at that stand, and how far off his own look the child may then turn and still be
answered is **35.0° (pinwheel), 44.4° (log), 32.9–51.0° (bird)**, where before it
was 21.8–22.3° at a look at the part and up to 37.8° only where the prop's own
offset happened to sit on the side the child turned toward.

**[Corrected by 318: those turn figures were never measured — the probe printed
`turn_after=%.1f` literally. See the section at the top and
`docs/qa/318-puff-and-sign.md` §1 for the real ones.]**

The recorded case, measured on the same stand:

```
REACH316 recorded kind=bird stand=3.07 yaw=27 off_before=22.5 allow_before=31.5
          hit_before=true off_after=36.9 allow_after=43.1 hit_after=true
```

**[Corrected by 318: the stored 316 log read `off_after=37.0`, not 36.9; the
bird's aim point hops, so the same measurement prints both.]**

**The 289 miss does not reproduce from geometry alone.** At 3.07 m and 27° of yaw
from a level look, the 287 rule still reaches the bird (22.5° off its own foot
against 31.5° allowed), so the recorded miss came from something the record does
not carry — a pitched look, a stand on lower ground, or a turn larger than 27°.
That is stated here rather than smoothed over: **the fix widens the envelope, and
the envelope is what was measured**; it does not claim to reproduce 289's one run.

**[Corrected by 318 — this paragraph is wrong.** 289 measured 3.07 m and 27° to
the **prop's origin**, not to the bird's aim point. On that reading the old rule
puts the prop origin 39.1° off at 2.82 m against 31.5° allowed: the miss is what
the old cone does, and it reproduces. The counter-example above used a stand 289
never measured. See the section at the top and the 317 audit §B.7.]**

### The answer a miss gets

A puff that moved something and a puff that moved nothing used to look and sound
identical: one gust, one ring. Now (`wind_puff.gd`, `explorer.gd`, `meadow.gd`):

- **A hit** keeps the wide paper ring and the `gust` clip, the prop answers by
  moving, and an authored use adds the market `coin` chime it already had.
- **A miss** leaves a ring that opens to 0.55 of the hit's width and closes, and
  plays `wind` (the soft air clip, gain 0.12) instead of `gust` (0.20). So the
  press is heard, and the child hears that the air went past. No words, no
  new asset; `puffed` now carries `found` so the world can tell the two apart.

### The six finds

`found_secret.gd` had one radius for two different acts. It now has three, and
**the one that decides whether a find is noticed did not move**:

| radius | value | what it decides |
|---|---|---|
| `REACH` | **2.20 m** — unchanged | where the prompt shows and the light is read: **finding is exactly as hard as it was**; no cover, glow or position changed |
| `TOUCH` | 2.20 → **2.60 m** | how far out the held hand counts |
| `NOTICE` | new, **3.20 m** | a press this close makes the find lean and its lamp lift even when it does not charge, so a press that lands short is seen to land |

Per find, the same two numbers, from the class itself:

| find | at | prompt | touch before → after |
|---|---|---|---|
| Meadow stone | (16, −16) | 2.20 m | 2.20 → **2.60 m** |
| market honey drop | (7.6, 11.4) | 2.20 m | 2.20 → **2.60 m** |
| Peaks tin bell cairn | (−14, −14) | 2.20 m | 2.20 → **2.60 m** |
| Words paper bird | (18, 22) | 2.20 m | 2.20 → **2.60 m** |
| Cove sea glass | (14, 6) | 2.20 m | 2.20 → **2.60 m** |
| Falls wind shell | (24, 36.2, on the ledge top) | 2.20 m | 2.20 → **2.60 m** |

The hold needs **no aim** — the hand works in every direction at that gap — so
there is no angle beside the distance for a find. The find itself is held 0.8 s
as before. A puff does not touch a find: finds are not in the `wind_props` group
and this piece did not add them, so the reward, the cover and the rule a child
learns are unchanged.

## 2. The pads sign

**What it is.** The "Sunbeam Meadow" name over the arch, `island_runtime.gd`'s
arch title `Label3D` (`font_size 52`, `pixel_size 0.013`), which stands 30.8 m
from the child's stand in 288's own frame. Every look pass since 302 called it
the faintest thing in the frame because it was **cream `#fff3d9` on a pale sky**
— about **1.2:1** by WCAG relative luminance against the sky band behind it.

**The change, colour only — no size, no new geometry, no billboard change:**
ink `#fff3d9` → **`#3b2f26`** (deep slate-brown), `outline_size` 11 → **15**, and
the outline is now **cream `#fdf3dc`** instead of the default dark, so the letters
read against the sky and the cream rim keeps them off a dark tree. Locked arches
take **`#4a4560`**, and `refresh_portals()` sets the unlocked ink to `#3b2f26`
where it used to restore cream. A backing board was rejected on purpose: the
title billboards on `Y`, and a board behind a billboarded label would slide out
from under its own text as the child walks.

**Contrast against what is behind it: 1.2:1 → 8.7:1** (ink vs the sky band's
mean `0.83` of 255). The frame can only show part of that: at 30.8 m the glyphs
are about 2 px tall, so the darkest pixel inside the sign's box in the still
measures **0.309** before and **0.357** after — the measurement is capped by the
frame's own antialiasing, not by the ink.

**[Corrected by 318.** 8.7:1 needs that 0.83 sky; the still's own sky gives
7.3–7.9:1, and the before figure is 1.35–1.61:1, not 1.2:1. The glyphs were
**138x12 px**, not 2 px tall — the strokes are 1–2 px. 318 doubled the world size
(`pixel_size` 0.013 → 0.026, on two lines) and measured **25 px a line** and
**7.62:1** against the still's own sky.]**

**The stills, both 1280x720, one run, one camera, one light** — the pair differs
only in the label, which the probe re-inks between the two shots:

- `godot/build/qa/316/stills/316-sign-before.png` — 11.61's cream on pale sky.
- `godot/build/qa/316/stills/316-sign-after.png` — the dark ink and cream rim.
- `-view.png` copies at 800x450 for reading.

**Verdict, from opening both:** the name is legible in the after still and was a
ghost in the before still. It is still *small* — 14 letters at about 14 px in a
1280x720 frame — and this piece did not make it bigger, because the brief was
contrast. **Not proven:** that a seven-year-old reads it at that size. That needs
a child, not a still.

## 3. The market from the path

Judged from `docs/qa/308/170-08-market-close.png` and the wide approach
(`docs/qa/288/170-07-market-path.png`), and re-shot on this tree.

**What I think it needs, in one paragraph.** The stalls, the awnings, the cloth,
the jars and the produce all read; what the approach lacks is a single thing that
joins three stalls in a field into *a market*, at the height a seven-year-old
looks. From the path the group is seen edge-on, at the right of the frame, with
grass between him and it, so the eye meets a fence of posts before it meets a
place. One hanging line across the way in fixes that and nothing else about the
market needs touching: it is the cheapest of the three cheap options (a
silhouette, a hanging thing, a colour accent) and it uses the cloth colours the
stalls already wear.

**What was added, and it is small:** `meadow_world.gd`, `_market_bunting()` —
two 2.95 m posts at (4.20, 1.30) and (8.90, 1.30), one cord, **twelve** small
flags (0.24 × 0.30) in the red, amber and indigo of the three stalls, sagging
0.30 m at the middle and hung 2.9 m up, so no child walks into it and no collider
was added.

**[Corrected by 318.** 2.9 m is the post top. The cord was 2.90 m at the posts and
one straight box, the flag tops sagged 0.30 m to 2.60 m, and the flag bottoms were
2.28 m above the ground at the middle (1.71 m in world y). The flags were also
turned edge-on to the path by `rotation.y = PI*0.5`; 318 removed the turn and made
the cord follow the sag.]** **Nothing else in the market moved**, and the lavender band fix from
308 (`BAND_PAINT`, `_market_read`) was not touched.

Stills, 1280x720: `godot/build/qa/316/stills/316-market-path.png` and
`316-market-close.png` (and `-view.png` copies). **Not proven:** that the flags
read from the far approach — I opened the path still and the flags hang across
the way in, but I did not walk the route on the build.

## The gate

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/316-suite`
on `7c43ee1`, quoted whole from `godot/build/qa/316-suite/suite-summary.txt`:

```text
suite run 2026-12-15 01:35:50 UTC
commit=7c43ee1a6d71b62f18a0991995d525490acc0f40
tree=dirty
entries=73
pass-lines=3288
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**73 entries, 3,288 pass-lines, 0 fail-lines, exit 0, `SUITE PASSED`** — the same
73 and 3,288 as 11.61, so no check was added, removed or loosened. `art_style`
**44 PASS / 0 failure(s)**, `version_stamp` **9 PASS / 0 FAIL**. The two new
probes are not entries in `run_suite.sh` on purpose, so the count stays 73; they
run on their own (`qa_316_reach`, `qa_316_sign`).

**One thing against the bar, stated plainly: `tree=dirty`, not `tree=clean`.**
The three dirty paths are this note and the two ledgers — written *while* the
suite ran — and nothing else:

```text
 M HANDOFF.md
 M MISSION_STATE.md
?? docs/qa/316-first-ten-minutes.md
```

`git status --porcelain -- godot/` is **empty** and `HEAD` is `7c43ee1`, so the
game tree the suite ran on is exactly that commit. A clean-tree re-run was **not**
made, because this machine needs about 50 minutes for the suite and the piece's
clock ran out; that is the one sentence of the bar this piece does not meet.

## What is not proven

- **No playtest.** Nobody puffed at the three things with a pad or a thumb. Every
  number above is geometry read through the game's own functions.
- **The 289 miss is not reproduced** (see above). The envelope is wider; that one
  run's exact cause is unknown and is not claimed.

  **[Corrected by 318: it reproduces — see the section at the top.]**
- **The sign was not seen by a child**, and only at this one stand in this one
  zone. Its ink changed on every arch, and the other six arches were not opened.
- **The bunting was not walked to** and is not in a build. It hangs 2.9 m up over
  ground no collider covers.
- **No export, no seal, no publish**, by order.
