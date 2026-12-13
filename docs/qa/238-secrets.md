# 238 — something to find

Piece 238 gives the child six small things to find, one in each place: Meadow,
Falls, Peaks, Words, Cove and the market. Five are found by looking. One sits on
a ledge a plain jump cannot reach, and only a glide gets her there.

State before: `HEAD = origin = 4d8dd8d7b27b435d6a4ed8ba29112bc7d763b56a`,
branch `godot-development`, tree clean — checked before anything was written.

Every number below comes from a log or a still this piece wrote; the file is
named beside each table.

**Correction (audit 239, 13 December 2026).** Three sentences in this note were
wrong when it was written. They are fixed where they stand, wording only; no
code, save or build changed. The finds use **three** shared materials, not two;
the find body is scaled **1.25 against the bundle's 1.30** and so is slightly
smaller, not 1.25× it; and still `238-01` hides its ring behind the rock. Audit
detail: `docs/qa/239-audit-237-238.md`.

## 1. The six, where each one is, and why a child looks there

One prop class, `godot/world/adventure/found_secret.gd`, and six spots. Each
prop is built from `Scenery` primitives — no model file, no Blender, no texture
— and each is built from **three** shared materials minted once on the class
(`_stone`, `_cream`, `_warm`), so all six cost the same **three** shader programs
(224's rule) and no per-prop material.

| Where | The thing | The cover it hides behind | Why a child looks there |
| --- | --- | --- | --- |
| Meadow | a round stone with a hole worn through it, warm in the middle | a low grey rock with a broken face, beside the trail that runs east toward the arch | the trail bends round the rock and the glow shows over its far side |
| Market | a honey drop wrapped in a cream fold | a small cream crate tipped at the counter's right-hand end | she walks round the counter's end to read the jars from the side |
| Falls | a wind shell with a warm bead inside | the mossy top of the wind ledge | it is the one place her eye goes when the wind lifts her |
| Peaks | a tin bell on a crown ring | a four-slab cairn on the scree off the side path | a cairn reads as "someone else stopped here", and the side path is the way round |
| Words | a folded paper bird, wing lifted | two timber boards leaning together in the shade | it is off the page-stone path, where the shade is |
| Cove | a piece of sea glass in a ring of pale stone | five grey stones round a shallow pool on the open shore | the stones are the only shape on that stretch of shore |

Sizes: the prop body is scaled **1.25**, just under the bundle's **1.30**; a find
much smaller than the bundle is grass with a dot on it. In the stills the find
measures **61–81 px of 1050** at ten metres from the chase camera (probe line
`S238_SIZE`), which is bigger than 229's bundle read at its still distance.

The glow is the tell: a warm ring on the ground (radius 0.50, tube 0.09), a
spark at 0.36 m, and one `OmniLight3D` at 0.72 energy over 3.7 m, breathing
±0.16. The first pass was 1.05 energy at 4.2 m and the market still came back
with a white blowout where the ring was; 0.78 emission is what the stills show.

## 2. Nothing blocks the story, nothing counts, nothing is text

- **No counter, no menu, no pop-up, no achievement.** There is no HUD element
  for a find at all: `hud.gd` was not touched by this piece.
- **Nothing the child needs is behind a find.** All six stand in space that was
  already empty, and none gates a portal, a bar, a gap, a collider or a route.
  The probe's own route runs (section 6) never touch one.
- **The hold is the bundle's.** `explorer.zap_held()` — the same read 229 uses —
  for `HOLD_TIME = 0.8 s` inside `REACH = 2.2 m`, so keyboard, pad and touch work
  with no new input and no new action.
- **The prompt is four words**: `"✦  Hold to look"`, with the pad's own X in
  place of the ✦. It is drawn only inside 2.2 m, and only while nothing else
  owns the prompt.

## 3. The answer is the chime, and why there is no line

The brief allows silence if the chime alone reads better. **This piece chose
silence, deliberately.**

Every finded thing in this tree so far answers with a bespoke baked clip
(`meadow-bundle-open` and the rest, `godot/assets/adventure_voice/`). A new line
id would find no clip, and the tree's fallback for a missing clip puts the words
on screen while nothing says them — text a child reads but never hears, which is
the one thing this game does not do and which 230's speech policy exists to keep
straight. This piece cannot bake a voice clip (there is no voice actor in the
loop, and a synthetic one would be the first in the game), so a spoken line here
would be a silent caption, not speech.

What the find gives instead, and all it gives:

| What | Where | Measured |
| --- | --- | --- |
| a two-note chime, 783.99 → 1046.5 Hz | `adventure_sound.gd`, clip `"find"`, `_tone([783.99, 1046.5], 0.55, 0.16)` | `playing=true length=0.55` on the frame it takes, all six finds (`S238_CHIME`) |
| a warm light that climbs while the hand is down | `found_secret.gd` `_tick`, 0.72 → ~2.0 energy | the ring and the light are in every still |
| one short burst of light, and the prop leaves the ground | `_pop()`, skipped under `reduced_motion` | `visible=false` 0.6 s after the lift |

Four words on screen, one chime, one light. That is the whole answer.

## 4. The glide-only find, with numbers

The Falls find stands on its own ledge in the Falls, `FIND_LEDGE = (24, 36.2)`,
6.0 × 7.5 m, its top 1.3 m under the wind perch's own top. The take-off is the
perch's rim, which is where a child already stands.

The probe (`qa_238_secrets.gd`, mode `STARLIGHT_QA_MEASURE=1`) jumps from that
rim with the jump action held and not held, and watches which of three lines she
crosses — `top` (the ledge's own height), `near` (its near edge) and `far` (its
far edge) — and where she lands.

```
S238_GLIDE top=5.37 near=10.47 far=17.97 release=13.85
  | plain cross=9.38 land_y=0.43 glided=false
  | sail  cross=21.46 land_y=4.55
  | sail_landed_on=true
```

| | plain jump | glide |
| --- | --- | --- |
| how far she crosses the ledge's height (`top=5.37`) | **9.38 m** — 1.09 m short of the near edge at 10.47 | **21.46 m**, past the ledge's far edge |
| where she lands | **y = 0.43**, on the Falls floor, **4.94 m under the top** | y = 4.55, on the floor's own shelf |
| can she stand on it | **no** | **yes**, when she lets go above it: releasing at **13.85 m** lands her at **y = 5.39** with `on_ledge=true`, on a top of 5.37 |

So a plain jump from the nearest standing spot falls short by **1.09 m of reach
and 4.94 m of height**, and a glide crosses the whole ledge. The probe checks all
seven of those facts (`PASS: A plain jump crosses the ledge height 1.10 m short
of its near edge`, and six more).

**The honest caveat, and it matters:** the sail still floats 5.37 m above the
ledge's top when it crosses the near edge, so the glide case **lets go above the
ledge** — the same release that ends every glide. The sail does not land her by
itself; it carries her over the ledge and she lands on it. That is the move 237
built, used the way a child uses it.

Geometry note: the drop from the perch to the ledge sets both reaches, and it is
tuned. A plain jump does not reach (9.38 < 10.47) and the sail overshoots
(21.46 > 17.97), so there is no stand-and-jump answer and no glide that falls
short. The earlier 2.0 m drop let the jump land on the ledge at 12.7 m, which is
why it is 1.3 m.

## 5. The save: one key per find, written, quit, read back

Six keys, added to `adventure_save.gd`'s `story_ids` allowlist beside
`meadow-bundle-open`, and written the same way that key is written —
`save.story[flag] = true; save.write()` on the lift, never before:

`find-meadow-rock`, `find-market-stall`, `find-falls-wind`, `find-peaks-cairn`,
`find-words-shade`, `find-cove-pool`.

The probe proves the write three ways in one run — the node's own `taken`, the
live save, and the file on disk (`_disk_has`, which reads both `-0.json` and
`-1.json` because the save alternates slots) — and the run then **quits**, and a
**second process** boots from the same base with `STARLIGHT_QA_RESUME=1`:

```
S238_SAVE base=user://qa-1797150133-82927 tag=run5
S238_RESUME flag=find-meadow-rock  kept=true node=true  gone=true
S238_RESUME flag=find-market-stall kept=true node=true  gone=true
S238_RESUME flag=find-falls-wind   kept=true node=false gone=true
S238_RESUME flag=find-peaks-cairn  kept=true node=false gone=true
S238_RESUME flag=find-words-shade  kept=true node=false gone=true
S238_RESUME flag=find-cove-pool    kept=true node=false gone=true
PASS: All six finds survive the quit and the relaunch
```

`node=true` on the two Meadow finds is because those two are built with the
Meadow's own world and the probe finds the node still in the tree; `gone=true`
is the one that matters and it is measured on the node's visibility, so a
resumed save shows no find standing on the ground in any of the six places.
Twelve checks, twelve passes.

## 6. The prompt follows the card, not the caption timer

232's rule, proved the same way 232 proved it: **pixels counted in the badge's
own rectangle**, not a flag read. The case is 232's worst one — captions turned
off in Comfort settings, so `caption_time` runs while no card is painted.

```
S238_DRAW tag=blocked  caption_time=3.27 card=false px=14148 drawn=true
S238_DRAW tag=card_up  caption_time=3.28 card=true  px=0     drawn=false
S238_DRAW tag=drained  caption_time=0.00 card=false px=14148 drawn=true
```

| case | caption timer | card on screen | prompt pixels |
| --- | --- | --- | --- |
| blocked (captions off) | 3.27 s | no | **14,148 — drawn** |
| a real card is up | 3.28 s | yes | **0 — held down** |
| the card is gone | 0.00 s | no | **14,148 — drawn again** |

The prompt is drawn at 14,148 px while the timer runs and no card is painted,
which is exactly the state that used to hold every prompt in the game down, and
a card that is really up still holds the badge (on purpose: the badge is wider
than the card and sits inside its band). No piece of HUD code was changed by
238: this reproduces 232's rule on a new prompt.

The probe also holds the still `238-07-prompt-card-run3.png`? No — the prompt
stills were taken from the run that measured them; the six stills below are the
places.

## 7. The six stills, and what is in each frame

1920×1050, from the chase camera, the child standing 5.5 m from the find on the
ground she would walk on, aimed at it (`godot/build/qa/238-stills/`). **All six
were looked at.** The caption is what is in the frame, not what was meant:

| File | What the frame shows |
| --- | --- |
| `238-01-meadow-rock-final.png` | dark grass, fireflies, a tree with a lantern; a pale stone with a broken top and a **gold bead with a warm glow at its left flank** — the ring is behind the rock from this side, as §12 says; the trail runs away on the right. The child is small, centre-bottom, facing it. |
| `238-02-market-drop-final.png` | the market square: a stall with a blue awning on the left, a round counter with a **pumpkin** on it to the right, hanging lights and a paper sign; a **small cream crate with a gold ball of light beside it** ahead of the child, between the two. |
| `238-03-falls-ledge-final.png` | the child standing on the wind ledge itself — a moss-green square with a pale cream lip, hanging over a **teal valley far below**; the warm ring and shell are two steps in front of her, and the HUD names `The Counting Falls • Tallybrook Falls`. |
| `238-04-peaks-cairn-final.png` | grey scree with pale flowers, a tall dark pattern board on the left, a sun-dial frame behind; **a four-slab cairn with a bright warm pool of light round its foot**, the child walking up the sunbeam toward it. |
| `238-05-words-shade-final.png` | dusk-orange sky over the glade; page stones lead away to the word post with its letters; **two cream boards leaning together with a pale page under them**, just off the path, the child on the grass before them. |
| `238-06-cove-pool-final.png` | a sandy-green shore with the trail on the left and a dock on the right; **a ring of five grey stones round a shallow pale pool** in the middle distance, a faint warm glow in it, the child on the shore below it. |

Two stills had to be re-shot, and the note keeps the reason. The first Meadow
still showed **a pale block standing in blue water**: the spot tried first,
`(-20, 6)`, is the pond. The stone moved to the open grass east of it, `(16,
-16)`. The first pass also put the find *inside* its cover, and the rock's
middle box was written against a node that did not exist yet — in the editor it
survived and the still showed a stone with a piece missing; **in the exported
build it was a segfault** (section 8). Both are fixed.

## 8. The exported build

`godot/build/windows-11.53e-turn/StarlightHollow.exe`, 208,499,776 B, version
`godot-alpha.11.53` (not bumped, as the brief asked), from
`godot/tools/qa/windows/build.ps1` with the 11.52 recipe. **Not sealed**: no
zip, no `SHA256SUMS`, and `windows-11.53-turn/`, `windows-11.53b-turn/`,
`windows-11.53d-turn/`, `windows-11.53-final/` and the 11.52 pack and zip were
not written to.

| Run on the shipped EXE | Result |
| --- | --- |
| 170 check probe, headless, three runs | rc **0**, `ok=true checks=37 failures=0`, **0** ERROR lines, every run |
| 170 check probe, window 1920×1050 | rc **0**, **122** lines, **0** ERROR lines, `ok=true checks=38 failures=0`, nine stills |
| travel-then-quit close test (`--qa-219-entry --qa-zone=falls --qa-rounds=1`), five runs | rc **0** every run, `ENTRY219 ok=true`, `CACHE234 drop cached=1` |

**The close test is not spotless and the note says so.** Two of those five runs
printed one ERROR line at exit: `ERROR: 2 resources still in use at exit`. 234
recorded the same line as a normal shutdown complaint of the entry probe — it
appears with the zone cache switched off and it does not stop the exit code
being 0 — so it is old and not this piece. Three of the five runs were clean.

**One real defect was found and fixed here, and only the EXE could have found
it.** The first export of this piece segfaulted on every boot (rc 139), before
the first frame, with the log ending on the Meadow's build. The cause: the rock
cover's first box was written against the find's own node, which is created
later, so it was a null parent. The editor build survived it — the still from
that build shows the stone with its middle box missing — and the exported build
did not. `_build()` now makes the find's node first; the rebuilt EXE boots,
checks and closes as the table says.

## 9. Cached returns, all six zones

`--qa-219-entry --qa-zone=<id> --qa-rounds=3`, two runs per zone, twelve runs on
the shipped EXE, `STARLIGHT_QA_ENTRY_LOG=1`, `godot/build/qa/238-cache/`. Rounds
2 and 3 are the cached returns.

| Zone | first entry (not cached) | cached return, worst frame | frame over 100 ms |
| --- | --- | --- | --- |
| meadow | 23.4 / 31.4 ms build, 0 over 100 | 6.9 / 6.9 ms | 0 |
| falls | 801.4 / 770.5 ms build, 2 over 100 | 6.9 / 6.9 ms | 0 |
| words | 740.0 / 709.0 ms build, 2 over 100 | 6.9 / 6.9 ms | 0 |
| peaks | 698.6 / 709.6 ms build, 2 over 100 | 6.9 / 6.9 ms | 0 |
| grove | 700.2 / 784.7 ms build, 2 over 100 | 6.9 / 6.9 ms | 0 |
| cove | 913.1 / 885.8 ms build, 2 over 100 | 6.9 / 8.2 ms | 0 |

**Twenty-four cached visits, and no frame over 100 ms.** Worst cached frame
**8.2 ms**. The first entry of each island is still 0.70–0.91 s of build with two
frames over 100 ms behind the entry veil, the same kind as 234's. The three
Meadow visits are the hub, which is never cached, and they are 23–34 ms because
they build nothing new.

## 10. Route, with no secret touched

`qa_215_words_route.gd`, `QA_QUALITY=low`, 1920×1080, three runs, no find in
reach at any point on the walk:

| run | slow seconds (of 60) | `ms_max` | frames over 45 fps | fps mean |
| --- | --- | --- | --- | --- |
| 1 | **0** | **137.0 ms** | 6 | 90.2 |
| 2 | **0** | **191.2 ms** | 8 | 89.8 |
| 3 | **0** | **201.2 ms** | 9 | 89.8 |

Beside 232's `0 / 0 / 0` slow seconds with `ms_max` 128.0 / 215.7 / 207.5, and
237's 135.4 / 135.6 / 204.7: the same shape, inside the same spread. The worst
frame is the probe's own creep-yield frame (215's `yield=1` flag), not a new one.

## 11. Suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/238-suite`, read from
`godot/build/qa/238-suite/suite-summary.txt`:

```
suite run 2026-12-13 09:17:04 UTC
commit=4d238cd088d9bc2846cf5d15dddd2cfba5718ba5
tree=clean
entries=71
pass-lines=3245
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**71 entries, 3,245 pass-lines, 0 fail-lines, exit 0, `tree=clean`, SUITE
PASSED**, on `4d238cd`. Beside 237's 70 / 3,162 and 232's 68 / 3,094: one entry
more, and 83 more pass lines, which is this piece's probe.

The new entry is `finds|window|tools/qa/qa_238_secrets.gd` — **windowed on
purpose**, because its prompt proof counts pixels and the headless renderer never
presents a frame (the first suite run of this piece hung there for ten minutes
before it was stopped; `_grab()` now returns null under `DisplayServer`
`headless`, so a headless start fails loudly instead of hanging). Inside the
suite it ran **83 checks, 0 failures, 124 s** at 1280×720:

```
S238_DRAW tag=blocked  caption_time=3.28 card=false px=6722 drawn=true
S238_DRAW tag=card_up  caption_time=3.30 card=true  px=0    drawn=false
S238_DRAW tag=drained  caption_time=0.00 card=false px=6722 drawn=true
```

675 px becomes 6,722 at the window's smaller size and the same three answers hold,
which is what makes it a pixel count rather than a flag.

## 12. What is still not proven

- **Nobody has played this build.** No child, no pad, no touch, no speaker. The
  hold is proven through the action `zap_held()` reads, not through a thumb.
- **The chime is proven as a clip that plays for 0.55 s**, not as a sound anyone
  heard: every run drove `--audio-driver Dummy`.
- **No line was written, so "everything spoken" is not tested by this piece** —
  it is the reason there is no line, and a later piece with a voice actor could
  add one without touching anything here.
- **The six stills are aimed by the probe**, from a stand it chose by level
  ground, not by a child. A child may spot the Peaks cairn from a different
  angle, and the Words find reads faintest of the six.
- **One machine, one adapter** (AMD Radeon Graphics), one window size, and the
  cached returns are synthetic entries, not walks.
- **The `2 resources still in use at exit` line is still unexplained.** Three of
  five close-test runs were clean; 234 could not trace it either, and it is not
  the zone cache.
- **The Meadow stone's ring is clipped by its rock** in the still (the glow reads
  as an arc, not a ring, from that side). It reads as a warm thing beside a
  stone, which is the point, but a better stand would show the whole ring.
