# 451 — Zone friends and voices: design and evidence plan

19 December 2026. Branch `godot-development`. Base = origin `a8b3514` (the
worktree was created at `b9ebcf3`, then moved to `a8b3514` after origin moved on
piece 450). Version `godot-alpha.11.75`; no build cut. Docs only: this file is
the only change, no game code, probe, asset or threshold is changed here.

All paths below are relative to `godot/` unless they start with `docs/`.

## 1. Verdict

- The game has **20 generic "Puff" zone friends** across 7 zones. All 20 are the
  same 15-primitive ball with a recoloured body: 2,260 triangles, 15 meshes, 15
  materials and no texture each. They are built by no script in the repo and are
  not in `ASSET_CREDITS.md`. This is the "look so basic" cast.
- The named characters around them are much heavier and inconsistent:
  Mossy Puff is a 42,232-triangle, 8-mesh sculpt (`mossy_alpha10.glb`); the Grove
  Guardian is 53,314 triangles; the Falls mill wheel is 28,168 triangles in 11
  meshes and 7 materials; Honey is 17,016 triangles in 28 meshes and 9 materials.
- **Tally**, **the Paper Boat**, **the Eater** and **Moss** have no character
  body in the files. Tally is a voice tied to the Falls wheel landmark; the Paper
  Boat is a voice plus two small secret-find boat props; the Eater is only a
  procedural hum; Moss is a voice only. The brief's description of the Eater as
  "dark body, shadow, eyes" is not in the repo.
- The plan is: rebuild Mossy Puff first, then Tally's mill wheel, then the 20
  Puffs zone by zone, with the Paper Boat finds and the Eater (gated on an owner
  decision) after them. Every rebuilt model gets one atlas, one mesh, one
  material and one surface where possible, 1,500–5,000 triangles for a friend,
  and keeps the existing Friend node names, positions, colliders and interaction
  code. The Eater must not be built until the owner says whether it may be seen,
  because the current story record and sound code say it never is.

## 2. Story spine and the lines a model must not contradict

- **One dark lantern per zone.** `island_runtime.gd:78-117` (`ZONE_LANTERNS`) and
  `world/adventure/zone_lantern.gd` (lines 4-11, 21-23, 66-80): seven standing
  lanterns, one per zone, lit by holding the zap 1.1 s. Lighting writes
  `lantern-<zone>` and opens the next zone. A line plays from Moss, Tally or the
  Paper Boat when the lantern is lit and once when the child first leaves that
  zone (`docs/qa/175-story.md:18-25, 29-53`). The current zone's lantern state
  also drives the Eater hum (`zone_lantern.gd:19, 80`).
- **Voices.** `docs/VOICE.md:240-247` lists Narrator (`af_heart`), Honey
  (`af_sky`), Moss (`am_fenrir`), Tally (`af_bella`), Paper Boat (`bm_lewis`)
  and Grove's Bramble (`bm_george`). `honey_lines.json` adds Wick (`am_puck`, 6
  lines) and Admiral Pinch (`bm_george`, 9 lines). There is **no Eater voice
  row and no Eater clip**; the Eater is only a low two-tone hum
  (`world/adventure/adventure_sound.gd:17-21, 130-157`; `docs/qa/175-story.md:24-25`).
  `docs/VOICE.md:249-251` says "the spine asks for four voices" about Moss being
  given a separate voice from the narrator, not about the Eater speaking.
- **The child is new to the Hollow.** Opening lines are Moss's
  `story-open-one` … `story-open-five` and `story-first-wick`
  (`docs/VOICE.md:218-223`; `content.json:745-748, 785-805`); play starts in
  Sunbeam Meadow (`world/meadow.gd`; `tests/opening_smoke.gd:23-27`).
- **What the files say about the starlight.** Seven lanterns are going out
  (`story-open-two`), the child is told "Take what the light leaves"
  (`story-open-five`), and lighting each lantern lifts fog and ambient a little
  (`docs/qa/175-story.md:65-72`). No line names the Eater or says it eats
  starlight; `moss-light-hollow` only says "the wind has a hum in it"
  (`island_runtime.gd:114`). Treat "starlight being eaten" as the brief's
  framing, not as quoted text.

**Lines that name a look (a new model must not contradict these):**

| Speaker / line | What it fixes |
| --- | --- |
| `creature-intro-*` facts (all 20, table below) | Each Puff's species name, colour or habit (e.g. Violet, Mint, Snow, Lantern Moth, Tidepool shell, Comma, Dewdrop). |
| `MOSSY_CAPTION`: "This is a Mossy Puff. A Mossy Puff eats sunbeams for breakfast. Munch munch!" (`meadow.gd:12`) | A mossy, round Puff with a visible mouth; sunbeam/sneeze gag. |
| `opening-mossy-7e6e3a7f`, `opening-rescue-7a2c914e`, `opening-one-21bd69ea` (`content.json:749-756, 773-776`) | Mossy Puff is a "round friend" tangled in vines; sneezes out a sunbeam. |
| `story-grove-bramble-nap` / `-repeat` (`character_beat.gd:13-24`; `docs/VOICE.md:247`) | Bramble Puff has eyelids and naps in the quiet dell behind the bramble. |
| `story-peaks-warm-inside` / `-repeat` (`character_beat.gd:25-37`) | Snow Puff is cold outside, warm inside, with tea. |
| `tally-light-falls`, `tally-leave-falls` (`island_runtime.gd:94-95`) | Tally's place is a mill with a wheel that turns: "The mill can turn tonight", "The wheel is turning. That is thanks, from the mill." |
| `moss-light-grove` (`island_runtime.gd:89`) | Tally is a person who "will pretend she did not notice". |
| `tally-light-peaks`, `tally-leave-peaks` (`island_runtime.gd:99-100`) | Tally speaks at Peaks too ("Do not look down. I looked down." / "I will watch the sky."), with no Tally object in Peaks. |
| `boat-light-words`, `boat-leave-words`, `boat-light-cove`, `boat-leave-cove` (`island_runtime.gd:104-110`) | Paper Boat speaks of reading the dark, the Cove door and the tide; it never describes its own body. |
| `secret-words-paper-boat` (`content.json:6214-6227`; `docs/qa/443-words-lines.md:15, 39-45`) | Words boat is in tall grass; "Somebody wrote a wish on the sail." The old "under the gate step" text was removed in 443. |
| `hollow-found-boat` (`content.json:7593-7606`) | Moon Paper Boat: "folded it from a page of moonlight and set it sailing on the grass." |
| `moss-light-hollow`, `moss-leave-hollow` (`island_runtime.gd:114-115`) | The wind has a hum; the wind walks with the child. |
| Page Puff lines `story-page-mossy`, `story-page-starry` (`page_puff_story.gd:13-21`) | Two endings, "THE SLEEPY ENDING" (moth gets the pillow) and "THE DARING ENDING" (kite gets the moon). |

## 3. What exists now (from files)

### 3.1 The 20 zone Puffs — shared system and per-zone data

**Loading and behaviour** (`world/adventure/island_runtime.gd`):

- `_add_friends` lines 4012-4028: loads
  `res://assets/models/<zone>-friends.glb`, finds the child named `spec.id`,
  sets `friend.position = spec.at`, adds `ZapTarget(2, 1.7, 2)` at `y = 0.7`,
  connects `zapped` to `_greet(index, spec.fact)`, calls `_decorate_friend`,
  adds a blob shadow `(0.72, 0.24)`, adds `_keep_out`, and stores the node in
  `friends` / `friends_by_id`, with a hop slot in `friend_hops`.
- `_decorate_friend` lines 4030-4044 adds runtime primitives: one mouth orb
  (ink `#25283d` at `(0, 0.47, 0.60)`), two cheek orbs (blush `#ff9fb2` at
  `(±0.33, 0.55, 0.51)`), two shoe orbs (`#6c5b7b` at `(±0.22, 0.08, 0.28)`),
  and a tuft `PrismMesh` (0.28 × 0.36 × 0.20 at `(0, 1.30, 0.08)`, rotated PI).
- `_keep_out` lines 4047-4058: one `StaticBody3D` on layer 1, cylinder radius
  0.78 m, height 1.5 m, centred at `y = 0.75`. Layer 1 is the walking body's
  mask; the zap target is layer 2 and ray-only (`world/zap_target.gd:6-19`).
- Tick lines 723-729: every friend turns to face the explorer each frame
  (`rotation.y = atan2(...)`), idles with `0.07 * abs(sin(time * 2.2 + i))`
  metres of bob, and hops when zapped (`0.7 * sin(PI * friend_hops[i])`,
  decay 1.45/s at line 725).
- `_greet` lines 4061-4065: raises the hop, calls `honey.react("greet")`, emits
  the friend's `fact` recording on the narrator channel. There is no speech
  policy wrapper here.
- Batching: lines 328-337 call `StaticBatch.merge_group(friend)` for every
  friend. The comment at line 334 says the Meadow's one friend is 22 meshes
  before batching. `world/static_geometry_batch.gd:42-...` returns without
  setting `static_batch_nodes` when fewer than 2 mergeable mesh sources exist
  (see risks).
- Content placement: the `friends` blocks are `content.json:382` (meadow), `971`
  (grove), `1738` (falls), `2933` (peaks), `3647` (words), `6301` (cove), `7045`
  (hollow). Each entry carries `id`, `at`, and `fact` = `[clip_id, text]`.

**Model files.** Every `<zone>-friends.glb` contains one node per friend, named
`Friend0`…`FriendN`, each with 15 mesh children, 15 materials, 0 textures,
0 images, 0 animations. Stats read from the GLBs at the base commit:

| Zone GLB | Bytes | Friends | Total tris | Per-friend tris / verts / meshes / mats |
| --- | ---: | ---: | ---: | --- |
| `meadow-friends.glb` | 66,552 | 1 (`Friend1`) | 2,260 | 2,260 / 1,560 / 15 / 15 |
| `grove-friends.glb` | 216,492 | 4 (`Friend0`–`3`) | 9,040 | same |
| `falls-friends.glb` | 166,464 | 3 (`Friend0`–`2`) | 6,780 | same |
| `peaks-friends.glb` | 166,432 | 3 (`Friend0`–`2`) | 6,780 | same |
| `words-friends.glb` | 166,432 | 3 (`Friend0`–`2`) | 6,780 | same |
| `cove-friends.glb` | 216,452 | 4 (`Friend0`–`3`) | 9,040 | same |
| `hollow-friends.glb` | 116,368 | 2 (`Friend0`–`1`) | 4,520 | same |

There is no builder for these files in `godot/tools/` (searched; only
`island_runtime.gd:4013` references the pattern) and no credit row for them in
`ASSET_CREDITS.md`.

**One Puff's 15 primitives** (dumped from `meadow-friends.glb`, world bounds
computed through the node matrices): body ellipsoid 1.04 wide × 0.96 high
centred at y 0.62 (600 tris); belly sphere 0.68 (352); two eyes, each a 0.34
white (216), 0.17 pupil (140), 0.06 glint (48), 0.20 pink cheek (80); two
upright arm stalks 0.06 × 0.34 orange-brown (20 each) with 0.15 hand orbs
(140 each) at ±0.18/±0.27 up to y 1.36; one flat 1.04 ground shadow quad
(20 tris, alpha blend). World bounds are 1.04 × 1.33 × 1.09 m (lo
`(-0.52, 0.03, -0.52)`, hi `(0.52, 1.36, 0.57)`); the runtime tuft reaches to
about 1.48 m. Front is +Z. Body colours are baked per friend in the GLB:

| Zone | Friend | Name | `at` (x, y, z) | Body hex | Fact clip and text |
| --- | --- | --- | --- | --- | --- |
| meadow | Friend1 | Bumble Puff | 21, -0.627, 6 | `#ffdf89` | `creature-intro-d1fe1d55` — "This is a Bumble Puff. Bumble Puffs hum when they are happy. Hmmmm!" |
| grove | Friend0 | Leaf Puff | -16, -0.1395, 28 | `#a5f29f` | `creature-intro-df8afb45` — "This is a Leaf Puff. Leaf Puffs sleep inside flowers. Shhh!" |
| grove | Friend1 | Fuzzle Puff | 22, -0.033, 26 | `#ffe8a7` | `creature-intro-afaab6a1` — "This is a Fuzzle Puff. Fuzzle Puffs copy the sounds they hear. Try saying hello!" |
| grove | Friend2 | Violet Puff | 6, -0.289, -30 | `#d2b7ff` | `creature-intro-678e40c5` — "This is a Violet Puff. Violet Puffs can bounce higher than a tree!" |
| grove | Friend3 | Bramble Puff | 43.2, -0.224, 19.4 | `#c8f089` | `creature-intro-7297db9c` — "This is a Bramble Puff. A Bramble Puff naps in the quiet dell behind the bramble. It says hello to anyone who reads the word!" |
| falls | Friend0 | Splash Puff | -18, 0.6117, 30 | `#a7e7ff` | `creature-intro-7b103cac` — "This is a Splash Puff. Splash Puffs sneeze sparkly bubbles. Aaachoo!" |
| falls | Friend1 | Pebble Puff | 24, 0.296, 24 | `#d7d1c3` | `creature-intro-42857801` — "This is a Pebble Puff. Pebble Puffs count their pebbles every morning. One, two, three!" |
| falls | Friend2 | Mint Puff | 0, 0.283, -32 | `#b5ffdf` | `creature-intro-468f7289` — "This is a Mint Puff. Mint Puffs smell like peppermint candy. Sniff sniff!" |
| peaks | Friend0 | Snow Puff | -16, -0.599, 29.5 | `#e9f6ff` | `creature-intro-a214b56f` — "This is a Snow Puff. Snow Puffs are cold on the outside and warm on the inside." |
| peaks | Friend1 | Star Puff | 22, -0.638, 30 | `#ffe8a7` | `creature-intro-9afea539` — "This is a Star Puff. Star Puffs twinkle when they are sleepy. Twinkle, twinkle!" |
| peaks | Friend2 | Dream Puff | 2, -0.803, -32 | `#c8b7ff` | `creature-intro-ce806536` — "This is a Dream Puff. Dream Puffs hum lullabies to the flowers." |
| words | Friend0 | Song Puff | -38, -0.586, -20 | `#ffdf89` | `creature-intro-64c0c53f` — "This is a Song Puff. Song Puffs hum the letters of their name. Hmmm hmmm!" |
| words | Friend1 | Page Puff | 24, 0.095, 26 | `#fff6e5` | `creature-intro-17c5f3c7` — "This is a Page Puff. Page Puffs love listening to stories. Tell them one!" |
| words | Friend2 | Comma Puff | 6, 0.220, -20 | `#c8f0ff` | `creature-intro-1c3e2802` — "This is a Comma Puff. Comma Puffs like to pause and take a little rest. Whew!" |
| cove | Friend0 | Pebble Puff | -26, 0.815, 6 | `#ffd89f` | `creature-intro-58c3d549` — "This is a Pebble Puff. Pebble Puffs stack little stones into towers. Count them with me!" |
| cove | Friend1 | Shell Puff | 24, 1.212, 26 | `#b5fff0` | `creature-intro-8ff3cd8d` — "This is a Shell Puff. Shell Puffs can hear the sea inside their tummy. Whoosh!" |
| cove | Friend2 | Bubble Puff | 4, 0.942, -20 | `#c8e7ff` | `creature-intro-6a950aed` — "This is a Bubble Puff. Bubble Puffs blow numbers out of bubbles. Pop pop pop!" |
| cove | Friend3 | Tidepool Puff | 36.4, 1.326, 6.4 | `#b5fff0` | `creature-intro-de96d91b` — "This is a Tidepool Puff. A Tidepool Puff counts the pearls in its shell every night. One, two, three, four!" |
| hollow | Friend0 | Lantern Moth | -15, -0.531, -4 | `#ffd89f` | `creature-intro-228580c0` — "This is a Lantern Moth. A Lantern Moth carries a little light in its fluff, so it never gets lost." |
| hollow | Friend1 | Dewdrop Puff | 16, -1.212, 13 | `#a7f0df` | `creature-intro-23a70c56` — "This is a Dewdrop Puff. Dewdrop Puffs sip the evening fog through their fur. Slurp!" |

**Named Puff residents with extra beats:**

- **Bramble Puff** (grove Friend3): voice `bm_george` for
  `story-grove-bramble-nap` ("I was not asleep. I was inspecting the inside of
  my eyelids. Very thorough.") and the repeat line; page id
  `grove-bramble-nap` (`world/adventure/character_beat.gd:12-24`). Its prop
  stands at friend position + `(-3.2, 0, -6.4)`
  (`island_runtime.gd:3971-3995`); the beat gives the friend a 1.35 hop
  (`island_runtime.gd:4004-4007`).
- **Snow Puff** (peaks Friend0): voice `bm_george` for `story-peaks-warm-inside`
  ("Cold outside, warm inside. That is me. Also the tea. Mostly me.") and the
  repeat line; page id `peaks-warm-inside`; prop at friend position +
  `(-3.2 - 3.0, 0, -6.4)` (`island_runtime.gd:3977-3979`; `character_beat.gd:25-37`).
- **Page Puff** (words Friend1): `PagePuffStory` stand at friend position +
  `(-4.5, 0, 2.8)`, two cards "THE SLEEPY ENDING" / "THE DARING ENDING"
  (`page_puff_story.gd:13-22`; `island_runtime.gd:3916-3941`). Choosing a card
  pays one page and calls `page_puff_friend.react("excited", 4.0)` only if the
  node has a `react` method (`island_runtime.gd:3954-3955`) — the plain friend
  node has none today, so this call does nothing.
- **Lantern Moth** (hollow Friend0): named as a moth and said to carry a light;
  currently it uses the same Puff ball and has no glow, no light and no wings.

### 3.2 Mossy Puff (the Meadow's first friend)

- **Where and how it stands.** `content.json:685-694` places the first sunbeam
  `meadow-sunbeam-mossy` (`kind: "mossy"`) at `(-7.8, 0, 15.2)`. In
  `world/meadow.gd`: the visible creature is `mossy_creature =
  StorybookCreature.new()` with `setup("mossy")` (lines 300-307) placed at the
  old `Mossy` node's ground spot near the first sunbeam, facing +Z rotated PI
  (lines 294-306). The scene node `Mossy` from `meadow.tscn` (old
  `mossy_alpha8.glb`) is hidden at line 299 and only supplies that position;
  lines 209-211 scale it 1.65 then line 297 sets 1.05. If the save has
  `mossy-home`, it starts at home `(4.6, ground, 9.4)` (lines 303-310).
- **Model.** `world/adventure/creature.gd:19-22` maps kind `"mossy"` to
  `mossy_alpha10.glb`; `creature.gd:25-35` gives height 1.06 m, body `#b3d78a`,
  belly `#f7f8e2`, accent `#7fae57`, eye scale 0.135, tuft true, brow vector.
  `mossy_alpha10.glb`: 1,004,660 bytes, 8 mesh nodes (Body 32,872 tris, Belly
  1,520, ArmL, ArmR, FootL, FootR, Tail 960 each, Tuft 3,040 = 42,232 tris,
  23,245 verts), 1 material (`Clay`), 0 textures, 0 animations; local bounds
  y -0.32..0.75, xz 0.65 × 0.63. The rig builds eyes, brows, glints, cheeks and
  a five-segment mouth at runtime (`creature.gd:132-167`) and overrides the
  sculpt's parts with flat palette materials; `scale_factor = height / 1.06`
  (line 122), so 1.0 for Mossy. Glow: `OmniLight3D` colour `#fff0c2`, range 1.9,
  at `(0, 0.52, 0.24)` (lines 191-198), energy 0.12 calm / 0.34 happy / 0
  SCARED (line 432). It has blink, breathe, hop, greet, look-at and moods
  (CALM/CURIOUS/SCARED/HAPPY/SAD/SLEEPY).
- **Movement and interaction.** Opening: three sleepy vines hold it; holding
  the Leafwhisk frees it (`tests/opening_smoke.gd:110-119`,
  `qa_388_grove_speech.gd:254`). It then gets `puff_target = ZapTarget(2, 1.65,
  2)`, layer 2 (`tests/opening_smoke.gd:120`); zapping speaks `MOSSY_FACT`
  (`creature-intro-44a7651a.ogg`, `meadow.gd:11`) with caption `MOSSY_CAPTION`
  (`meadow.gd:12`) and pays `meadow-sunbeam-mossy` (`meadow.gd:324-326`). The
  opening text is in `content.json:749-776`: "Mossy Puff is free! Zap your round
  friend to wake the first sunbeam." / "One sunbeam! Mossy Puff sneezed it out.
  Two more to find!" / "Mossy Puff is tangled in sleepy vines! Hold the Leafwhisk
  near a vine to tickle it free." (Prompt strings in `opening_quest.gd:473-500`.)
  Tick: `meadow.gd:2577-2586` looks at the child and greets within 3.4 m with
  an 11 s cooldown. `meadow.gd:2046-2047` keeps it looking at the explorer.
- **Old asset.** `mossy_alpha8.glb`: 5,836 tris, 34 meshes, 7 materials, no
  textures, built by `tools/build_mossy.py`; credited at
  `ASSET_CREDITS.md:268-270`. Only the hidden scene node uses it.
- **Voice.** `creature-intro-44a7651a` is one of the 20 fact clips (not in the
  `docs/VOICE.md` speaker table and not in `preload.txt`; see §3.8).
- **Probes.** `tests/opening_smoke.gd:27, 110-126`; `qa_388_grove_speech.gd:254,
  265`; `qa_alpha10_characters.gd:26-28, 60-95` (faces kind `mossy`, asserts
  body bound and exactly two eyes); `qa_character_studio.gd:9` (KINDS includes
  `mossy`); `fun_pass.gd:723-740` builds a second `mossy` creature
  "BonkBuddy" scaled 0.72 with a `1.25 × 1.2 × 1.25` target, so any change to
  `mossy_alpha10.glb` changes it too.

### 3.3 Tally — the wheel and the mill

- **Where it stands.** There is no Tally node, model, collider or target in
  code. Tally exists only as four lines in `ZONE_LANTERNS`
  (`island_runtime.gd:92-101`), spoken with `af_bella` (`docs/VOICE.md:226-227,
  233-234, 245`), and one mention in `moss-light-grove` (line 89). The only
  object she is tied to is the Falls landmark:
  `content.json:2870-2882`: `"kind": "wheel"`, `"at": [0, 0, 14]`, `"yaw": 0`,
  wonder line `["landmark-falls", "This wheel once counted every drop of the
  falls. Listen to it turn."]`. The Falls zone lantern is at `[6, 0, 27]`
  (`content.json:2882`), the spawn at `[0, 0.36, 32]`.
- **What the wheel is now.** `world/adventure/landmark_art.gd`: model constant
  `FALLS_WHEEL_MODEL` line 12; KINDS `"wheel"` lines 56-61 (target size
  `[3.8, 0.7, 0.65]` at `[0, 2.72, 0.03]`, `rotor_rest: 0.18`); `_wheel` builder
  lines 183-253 loads `falls-wheel.glb`, names it `FallsWheel`, finds
  `WheelRotor` and applies the authored rest angle through
  `expose_rotor`/`configure_rotor` (lines 65-117), builds six collision boxes
  (`WheelPlinth`, `WheelPierL/R`, `WheelGantryL/R`, `WheelDisc`, lines 213-222),
  three water boxes in a `flow` group shown only after the counting-wheel quest
  is complete (lines 225-232), and two OmniLights: lamp `#ffc98a` energy 3.2
  range 11.0 at `(2.12, 1.92, 0.30)`, spill `#ffcf92` energy 1.35 range 9.0 at
  `(0, 2.25, 1.35)` (lines 240-253). The fallback frame is built from primitives
  if the GLB is missing (lines 201-209).
- **Wheel file.** `falls-wheel.glb`: 1,624,508 bytes, 12 nodes, 11 meshes,
  28,168 tris, 45,116 verts, 7 materials (Brass fittings, Mill oak, Sawn paddle,
  Wet iron, Mill stone, Lamp glass, River moss), 0 textures, 0 animations;
  bounds y -2.30..1.48, xz 6.73 × 3.32; nodes `WheelRotor` plus six
  `Frame_<material>` nodes. Built by `tools/build_falls_wheel.py` (docstring
  lines 1-16: stone plinth, braced oak frame, iron-banded twin rims, twelve
  paddles, brass hub, small mill lantern; local footprint about 4.7 × 1.5 m,
  3.3 m tall before the landmark's 1.35 scale). Credited at
  `ASSET_CREDITS.md:271-275` with 11 meshes, 28,168 tris, 1,624,508 bytes and
  SHA-256 `0e26937...`.
- **The mill around it.** `MillSluice` (`world/adventure/falls_sluice.gd`) is the
  side crossing opened after the counting-wheel quest; the Falls dress builds
  mill stones, steps to the mill door and a dry flume/pool
  (`island_runtime.gd:1617, 1655, 1715, 2044-2056`). Wick and his bench stand
  beside the wheel (see §3.7).
- **Movement.** `island_runtime.gd:1330-1339`: `landmark_rotor.rotation.z`
  advances at 0.55 rad/s only when the wheel quest is complete and reduced
  motion is off; otherwise it holds the authored rest angle 0.18; the water flow
  group is visible only when the quest is complete. Wonder line emits on the
  landmark target with an 8 s cooldown (`island_runtime.gd:1297-1304`).
- **Probes.** `qa_366_falls_check.gd:26, 266-285, 294-295` (wheel stays at
  (0, 14), `FallsWheel` + `WheelRotor` exist, the six wheel collision bodies
  named, wonder target/text, Falls keeps 3 friends and 158 island colliders);
  `qa_falls_wheel_capture.gd:15-44` (authored wheel, rotor, `wheel_meshes == 11`,
  at least 6 wheel collision bodies, post-row collision, Wick's bench target,
  line, page, walk route), `81+` (Last Drop secret lines);
  `qa_175_story.gd:14-19, 39-91` (Tally lines load, are ≤ 12 words, and the
  lantern/hum state); `qa_404_story_protection.gd`, `qa_406_story_gaps.gd`,
  `qa_408_parked_clip_guard.gd` (speech protection on story clips).

### 3.4 The Paper Boat

- **Voice.** Spoken by `bm_lewis` (`docs/VOICE.md:228-229, 235-236, 246`),
  four lines in `island_runtime.gd:102-111`; no body, no voice-player object.
  The words name "the dark", "the Cove door", "the tide", "the door's name" —
  never the boat.
- **Physical finds.** Two secret finds use the `"boat"` trophy:
  - `words-paper-boat` ("Paper Boat") at `[5.6, 0.12, 28.9]`, colour integer
    16434263, reward 10, `second_run: true`, `gate: null`, found line
    `["secret-words-paper-boat", "A paper boat in the tall grass. Somebody
    wrote a wish on the sail."]` (`content.json:6214-6231`). Because
    `second_run` is true it is skipped until the Words star is earned
    (`island_runtime.gd:343-350`). The 443 record measures 64 tall-grass clumps
    within 6 m, 16 within 2 m, nearest 0.80 m, ground height 0.11 at the boat
    (`docs/qa/443-words-lines.md:33, 37`).
  - `hollow-paper-boat` ("Moon Paper Boat") at `[30, -1.344, 22]`, colour
    integer 11071712, reward 12, `gate: null`, found line
    `["hollow-found-boat", "A Moon Paper Boat! Someone folded it from a page of
    moonlight and set it sailing on the grass."]` (`content.json:7593-7608`).
- **Geometry now.** `_add_discovery` lines 4068-4175 puts the trophy at
  `spec.at + Vector3.UP * 0.68` (line 4071) and builds `"boat"` at lines
  4112-4124: hull box 0.72 × 0.12 × 0.30 at y -0.08 rotated z 0.04, port and
  starboard boxes 0.64 × 0.11 × 0.06 at y 0.01 z ±0.14 tilted x ∓0.24 (three
  boxes share the `shiny` material made from the spec colour, line 4072), a
  brown mast column radius 0.026 height 0.54 `#b3855a` at (0.02, 0.28, 0), and
  a cream `PrismMesh` sail 0.38 × 0.46 × 0.035 `#fff4de` at (0.20, 0.34, 0)
  rotated z -0.12. That is 5 mesh nodes and 3 materials per boat. No
  `ZapTarget` or `StaticBody3D` is added in `_add_discovery`; the find is
  collected by the island's discovery logic.
- **The child's sail is separate.** `player/paper_sail.gd`: a `PaperSail`
  shown in the child's free left hand while gliding, built from three shared
  primitives — a stick column 0.012 × 0.44 (`#b0895c`), a triangular
  `PrismMesh` sail 0.34 × 0.28 × 0.012 (`#fff4de`), and a pennant 0.105 × 0.05
  × 0.008 (`#ffd489`); all shadows off (lines 47-68). Do not change it in the
  Paper Boat pieces.
- **Probes.** `qa_443_words_landmarks.gd:18-21, 57-89` (at least 178 Words lines,
  manifest text parity, every named landmark exists, including the tall grass
  for the boat line); `qa_find_line.gd:13` (Words paper boat approached from
  `(2.4, 0.12, 31.4)`, phrase "paper boat"); `tests/voice_preload_smoke.gd:14`
  (`hollow-found-boat` in the Hollow preload list, all preload clips exist);
  `qa_362_words_check.gd:144` (Words keeps 5 secrets).

### 3.5 The Eater

- **No body exists.** Searches of the tracked tree found no Eater model, mesh,
  scene node, transform, size, glow, collider, target, clip or caption. The only
  Eater implementation is audio:
  - `world/adventure/adventure_sound.gd:17-21`: "The Eater is never seen: it is
    a low hum under the wind, one layer deep, and it stops when the zone's
    lantern is lit." Constants `EATER_DARK_DB := -26.0`, `EATER_LIT_DB := -80.0`;
    `eater` player created/started in `_ready` (lines 22-23, 127).
  - `_eater_stream()` lines 130-150: a 7 s loop of 47 Hz + 63 Hz + a slow
    94 Hz swell at 0.11 Hz, never explained.
  - `set_eater(dark)` lines 153-157; the zone's lantern emits
    `eater_state(not is_lit)` (`zone_lantern.gd:19, 80`).
- **The story record says never seen.** `docs/qa/175-story.md:24-25` ("The Eater
  is only a low hum under the wind (-26 dB), never seen"), line 70 ("The Eater
  hum -26.0 → -68.6 dB in 2.2 s, then to its floor of -80"), and
  `adventure_sound.gd:130-131` ("never explained"). The brief's "dark body,
  shadow, eyes" is not in the files.
- **Probes.** `qa_175_story.gd:65-86`: hum above -40 dB while dark, drops when
  the Meadow lantern is paid; no geometry test. `qa_366_falls_check.gd`,
  `qa_362_words_check.gd`, `qa_364_peaks_check.gd` count zone colliders and
  friends.

### 3.6 Moss (voice)

- **No body.** Moss is a speaking voice only: `am_fenrir` since piece 177
  (`docs/VOICE.md:208-225, 244, 249-251`; rebaked because she had shared
  `af_heart` with the narrator). Lines: `story-open-one` … `story-open-five`,
  `story-first-wick`, `moss-light-meadow`, `moss-light-grove`,
  `moss-light-hollow`, `moss-leave-meadow`, `moss-leave-grove`,
  `moss-leave-hollow` (`island_runtime.gd:81-117`; `docs/qa/175-story.md:29-49`).
  One content line at `content.json:1466`: "Moss! You read the word, and the
  bramble curled away. The path is open!" No model, position, glow, collider,
  target or probe of her own; no line describes her look. Her lines are protected
  by the speech probes (`qa_404_story_protection.gd:314`,
  `qa_406_story_gaps.gd:364`, `qa_408_parked_clip_guard.gd:37, 292`).

### 3.7 Other characters found

- **Honey** (`world/honey.gd`) — guide/companion, voice `af_sky`. Uses
  `honey_sculpt.glb` (preload line 4; 400,172 bytes, 28 meshes, 17,016 tris,
  11,222 verts, 9 materials, 0 textures, bounds y -0.37..0.45, xz 1.40 × 1.04),
  scaled 0.72 (line 64, about 0.6 m tall and 1 m wide). Runtime face rig, eyes,
  antennae, heart, trail, `pet_target` (layer 0, lines 169-176) and a glow
  `OmniLight3D` `#ffd27a` energy 0.7 range 2.8 (lines 177-181). Follows the
  child at local offset `(1.2, 1.58, -5.4)` (lines 194-197), lerps to the desired
  point (line 385), flaps detached wing pivots (lines 123-126, 399-406). Voice
  pools live in `world/adventure/honey_lines.json` (99 lines across the 26
  pools in `pools`). Probes: `qa_honey_emotes.gd`, `qa_honey_faces.gd`,
  `tests/honey_personality_smoke.gd`, `tests/character_beats_smoke.gd` (nest
  page). Not a zone friend and not one of the four story voices; rebuild only if
  the owner extends the pass.
- **Grove Guardian** (`world/adventure/grove_story.gd:121-148`) — a
  `StorybookCreature` kind `"guardian"` using `guardian_alpha10.glb`
  (1,273,324 bytes, 8 meshes, 53,314 tris, 29,563 verts, 1 material `Clay`,
  0 textures; KINDS `creature.gd:36-49`: height 1.78 m, body `#5d8a52`, belly
  `#e8e2c0`, accent `#3b5f39`, eyes 0.105, staff true). Stands at
  `_arch_position() + (-5.2, 0, 4.4)` (line 123), yaw 0.28, mood SAD, looks at
  the child; adds a separate primitive staff at `at + (0.62, 0, 0.18)` (lines
  135-148): wood column 0.055 × 2.05 `#6a4630`, glowing orb 0.20 `#ffd987`,
  ring, OmniLight `#ffd18a` energy 0.8 range 4.2. No voice lines found. Reacts
  hop/celebrate, follows the child with its look (`grove_story.gd:497-538,
  666-671`). Probes: `qa_alpha10_characters.gd:35-37`,
  `qa_character_studio.gd:9`, grove quest smokes.
- **Letterlings** (`grove_story.gd:12-16, 151-175`) — three rescued letters,
  `StorybookCreature.setup("letterling", tint)` with tints `#d9c8ff`,
  `#bfe6ff`, `#ffd3bd`; primitive kind in `creature.gd:50-59` (height 0.62 m,
  body `#bfe3ff`, accent `#7aa7d8`, wings true, eyes 0.105). `setup("starling")`
  exists in `creature.gd:60-69` but no call was found in world code; only the
  save reference `opening.starling` (`adventure_save.gd:120-121`).
- **Wick** (`world/adventure/inventor.gd`, `FallsInventor`) — Falls inventor
  built from `Scenery` primitives: flared long coat `#5a6f8c`, skin `#e8b98f`,
  hair `#d8d2c4`, metal `#9aa3ad`, glass `#9fd9e8`, three wild hair tufts and
  a stray strand, oversized goggles, moustache, nose, two arms, a spanner
  (lines 42-80). Stands at `landmark.position + (-3.4, 0, 2.6)`, yawed toward
  the mill yard (`island_runtime.gd:984-997`). Own lines in `honey_lines.json`
  npc `wick`: voice `am_puck`, speed 1.0, 6 lines (first: "Welcome! Do not
  touch the lever. I have touched the lever for you."). His bench `WickBench`
  is at `landmark.position + (-5.65, 0, 3.35)` and pays page `wick-bench`
  (`island_runtime.gd:999-1026`). Probes: `qa_falls_wheel_capture.gd:42-65`,
  `tests/character_beats_smoke.gd:76-84`.
- **Admiral Pinch** (`world/adventure/beachcomber.gd`, `Beachcomber`) — Cove
  harbourmaster, a hermit crab in a brass bucket built from `Scenery` primitives
  (bucket, rims, band, handle, pennant pole 1.63 m, crab shell `#d4705c`, six
  legs, eye stalks + monocle, navy hat with flaps, two claws; lines 47-128).
  Glow OmniLight `#ffcf8a` energy 0.55 range 4.2 (lines 130-135); zap target
  1.5 × 1.7 × 1.3 at y 0.72 (lines 137-140). Placed at Cove centre +
  `(-5.4, 0, -4.0)`, nudged by `oddities.clear_spot`
  (`island_runtime.gd:869-882`). Own lines in `honey_lines.json` npc `pinch`:
  voice `bm_george`, speed 0.98, 9 lines, tide-gated reviews with
  `REVIEW_RANGE 14.0`; a returned post-game boot is built at lines 216-232.
  Batching: `island_runtime.gd:487-494`; test `island_hours_smoke.gd:778`.
- **Watchers** (`world/adventure/watcher.gd`) — harmless stones with eyes,
  scale 1.8 (line 24), primitive body/cap/eyes with lids, look at and blink at
  the child, sink when the child is within 3.8 m; no collider, prompt, dialogue
  or audio. Four in total: grove at `(-7.5, 0, 3.5)` and `(8.0, 0, -5.0)`,
  hollow at `(-9.0, 0, 5.5)` and `(6.5, 0, -8.0)`
  (`island_runtime.gd:827-830, 956-967`). No probe specific to them found.
- **Pip** — `pip.glb` (58,544 bytes, 10 meshes, 1,652 tris, 5 materials, 0
  textures); node `Pip` in `meadow.tscn`, hidden at `meadow.gd:212`
  (`pip.visible = false`), though the script still moves and scales it (lines
  328, 2042-2053, 2315). No voice; legacy/disabled follower.
- **BonkBuddy** — a second `mossy`-kind `StorybookCreature` in
  `world/fun_pass.gd:723-740` (scaled 0.72, own small zap target). Shares the
  Mossy mission model.
- **Page Puff stand props, CharacterBeat props, WickBench, the falls sluice,
  the zone lanterns, finale echoes** — props tied to the friends/voices, built
  from primitives (`character_beat.gd`, `page_puff_story.gd`, `falls_sluice.gd`,
  `zone_lantern.gd`); `content.json.finale.echoes[3]` carries a `"kind":
  "mossy"` entry at Words `(2, 0, 5.6)` but `wishing_lights.gd:166, 207-208`
  uses only its colour and kind as a light echo, not a creature model.

### 3.8 What could not be determined from the files

- **How the `*-friends.glb` files were built.** No tool or script generates
  them; no credit row names them.
- **Who voices the `creature-intro-*` fact clips.** They are not in the
  `docs/VOICE.md:240-247` speaker table and not in
  `assets/adventure_voice/preload.txt`; the only records found are captions and
  loudness tables (`docs/qa/audio/caption-coverage.json:371`,
  `docs/qa/161-audio-mix.md:130+`).
- **Live draw calls and frame cost at a fixed stand** for any friend, the
  wheel, Mossy or the Guardian. This worktree is docs-only and no capture probe
  was run. The counts in this plan are object, mesh and material counts read
  from the files and code.
- **Any Eater look** (body, shadow, eyes, size, place, glow): none exists.
- **Any Tally body or Peaks object; any Paper Boat body at the lanterns; any
  Moss body.** None exists and no line describes one.
- **"The Halves."** No system, save key, prop or document entity called "the
  Halves" exists in the tracked files (searched whole tree; "halves" appears
  only in unrelated prose about split edits/props). The owner must say what
  this means before anyone lists dependencies on it.

## 4. Plan, one section per friend

Common rules for every rebuilt asset in this pass:

- One atlas and one material/mesh/surface per character where the shape allows.
  Follow the 448/450 conventions: generator script in `godot/tools/`, data
  accumulator mesh build, 512 × 512 atlas for large characters (256 for named
  friends, 128 for the 20 Puffs), atlas PNG + `.import` committed alongside the
  GLB (see `docs/qa/448-child-model.md:60-94`; `docs/qa/450-hero-tools.md:1-38`).
- Approved CC0 bases only under `C:/Users/error/freebuff/tools/cc0/`: KayKit
  Adventurers 2.0 FREE (6 characters + 31 prop glTFs: mug, smokebomb,
  spellbook, shield, staff, weapons, etc.), KayKit Forest Nature Pack 1.0 FREE
  (bushes, grass, rocks, trees, 105 glTF), Quaternius Stylized Nature MegaKit
  FREE (68 models: Bush, Clover, Fern, Flower 3/4, Mushroom Common/Laetiporus,
  Pebble Round/Square 1–6, Petal 1–5, Plant 1/1_Big/7/7_Big, Rock_Medium,
  RockPath, trees, grass). These packs contain no animal or round creature; the
  Puff bodies are modelled fresh and a pack piece supplies the recognisable
  species part (cap, leaf, petal, pebble, page, hood), reshaped and recoloured,
  never shipped as it comes (the 450 builder does the same with
  `Mushroom_Common`, `Fern_1`, `mug_empty`, `smokebomb`).
- Presentation palette proposals, drawn from colours already in the game:
  deep teal `#2f6f73`, sea teal `#5dbdd0`, cream `#fff4de`, paper cream
  `#fff8e8`, sun gold `#ffd36e`, brass `#c39a52`, starlight aqua `#bff4ff`,
  warm lamp `#ffc98a`, ink `#25283d`, blush `#ff9fb2`; for the Eater only,
  shadow ink `#141826`, shadow rim `#2c3347`, eye starlight `#dff6ff`.
- Every friend keeps the existing origin at ground level, front +Z, node names
  (`Friend0`…), scene root name, `friends` ordering and `content.json.at`
  position. Nothing renames an id or a clip.

### 4.1 Mossy Puff

- **Now:** `StorybookCreature` kind `mossy`, `mossy_alpha10.glb` 42,232 tris
  in 8 meshes, 1 material, 256k-vertex-scale heft; hidden legacy
  `mossy_alpha8.glb` node in `meadow.tscn`; 1.06 m; runtime face rig and glow;
  rescue + zap story in Meadow; also cloned as BonkBuddy in FunPass.
- **Story job and lesson:** the first friend the new child can help. Lesson:
  a trapped friend can be freed with the tool you were given, and a happy
  friend pays you back (the first sunbeam) — kindness first, then the light.
  It is also the first "Munch munch!" giggle.
- **One thing at chase distance:** it reads as a round moss-green seedling with
  a cream belly, a big two-leaf sprout on its head and a wide open mouth — not
  a plain ball with a cone on top.
- **Look:** round 1.05 m body, short pear shape (slightly narrower at the top),
  moss green `#b3d78a` with a darker leaf-green back mantle, cream `#f7f8e2`
  belly panel with a small sun-gold `#ffd36e` seed mark, two unequal leaf
  sprout leaves (one large, one small) in accent `#7fae57` with a teal shadow
  side, small stubby feet and tiny rounded arms, rosy cheeks and a joyful
  open-mouth face. No clothing or props that contradict "eats sunbeams for
  breakfast". Pack base: reshape Quaternius `Plant_7` leaves into the two
  sprout leaves and `Bush_Common_Flowers` into the back moss mantle; the body,
  belly, arms and feet are modelled fresh. Face: keep the existing runtime
  rig's proportions (eye scale 0.135, small brows, five-segment mouth) or bake
  the same face into the mesh/atlas if the rig is updated in the same piece.
  Do not add wings or a staff (KINDS says false). Size 1.06 m slot (do not
  change `creature.gd` height). Glow unchanged: `#fff0c2` energy 0/0.12/0.34,
  range 1.9, at (0, 0.52, 0.24).
- **Budget:** 4,000–5,000 tris (down from 42,232), one 256 × 256 atlas, one
  body mesh, one surface, one material, one draw for the body; the existing
  runtime face rig (eyes/brows/glints/cheeks/mouth primitives) stays and its
  small meshes/materials are counted separately unless the owner accepts the
  later rig change to fold expressions into the atlas; one existing glow light;
  no new light.
- **Movement and presence:** keep `StorybookCreature` as is: mood faces,
  blink, breathe, hop, greet, look-at, glow response, the 3.4 m / 11 s greeting
  in Meadow, the vine rescue and `puff_target`. No new systems. If the sculpt's
  part names (Body, Belly, ArmL, ArmR, FootL, FootR, Tuft, Tail) are kept on
  one mesh's sub-surfaces or separate child nodes sharing the atlas, the rig's
  tint and lookup code keeps working; if parts merge into one mesh, the tint
  path in `creature.gd` must read the baked atlas instead of overriding
  materials (one small code change in that piece, not a new system).
- **Probes:** existing `tests/opening_smoke.gd:27, 110-126`;
  `qa_388_grove_speech.gd:254, 265`; `qa_alpha10_characters.gd:26-28, 60-95`;
  `qa_character_studio.gd:9`; `tests/character_beats_smoke.gd` (Page Puff
  `story-page-mossy` line only, no model check); FunPass BonkBuddy via
  `fun_pass.gd:723-740`. New guarded probe should assert: `mossy_alpha10.glb`
  (or its replacement) has 4,000–5,000 tris, ≤ 1 material for the body, 0
  embedded textures, one 256 atlas, bounds 0.95–1.15 m tall, origin at soles;
  `StorybookCreature` kind `mossy` still binds body + two eyes; glow energy
  values 0/0.12/0.34 and range 1.9; `meadow` hides the old `Mossy` node; the
  same mesh is still used by BonkBuddy without exceeding its 1.25 m target.
  Old checks needing re-baseline: `qa_alpha10_characters.gd` and
  `qa_character_studio.gd` are capture/screenshot probes — re-capture stills
  (no numeric threshold found); any test comparing body part node names or
  mesh count; if the rig tint path changes, re-run opening/grove speech smokes.
- **Risks and dependencies:** frozen clip `creature-intro-44a7651a` and
  `MOSSY_CAPTION`; opening lines/prompt strings in `content.json` and
  `opening_quest.gd`; save keys `meadow-sunbeam-mossy`, `mossy-home`,
  `opening` sunbeam flags; `fun_pass` BonkBuddy shares the model; the hidden
  `mossy_alpha8.glb` and `tools/build_mossy.py` should be retired with a
  credit update, not left contradicting the new model; credits row and hash
  need adding (`ASSET_CREDITS.md:268-270`); `godot/tools/qa/windows/
  pack_allowlist.txt` needs any new atlas `.ctex`/.import entries (450
  precedent, `docs/qa/450-hero-tools.md:30-33`).

### 4.2 Tally — the wheel and the mill

- **Now:** a voice only (`tally-*` clips, `af_bella`) plus the Falls wheel
  landmark `falls-wheel.glb`: 28,168 tris, 11 meshes, 7 materials, 0 textures,
  at `(0, 0, 14)`, scale 1.35, two warm lights, six collision boxes, water flow
  shown after the quest, rotor turning only when the counting-wheel quest is
  complete. Tally has no other object; Peaks has Tally lines and no Tally prop.
- **Story job and lesson:** the mill's voice for the counting zone; dry, proud,
  never says thank you directly — the wheel turning is her thanks. The lesson
  is that help can come from someone who grumbles while accepting it. In Peaks
  she is the reluctant lookout ("I looked down." / "I will watch the sky.").
- **One thing at chase distance:** a big oak-and-iron overshot wheel with a
  bright brass hub and a warm mill lantern; when the quest is done the wheel
  turns and the flume flows. Tally's "face" is the hub dial and the lamp.
- **Look:** keep the existing landmark silhouette (stone plinth, braced oak
  frame, twin rims, twelve paddles, brass hub, small mill lantern; footprint
  and height unchanged at 1.35 scale). Mill oak `#7a5236`, cream/stone
  `#b9aa92`, dark wet iron `#4a3b35` with a cold rim, brass `#a67c46`/`#c39a52`,
  warm lamp glass `#ffd08a`, river moss green, water teal `#5dbdd0`. Add two
  readable details so the mill feels like a character without becoming a
  creature: (1) the brass hub becomes a round counter dial with a gold star
  pointer (starlight `#bff4ff` tiny centre stud) that turns with the rotor;
  (2) a teal `#2f6f73` painted band across the two frame beams with a cream
  star stamp, echoing the child's lantern-keeper palette. Pack base: no pack
  wheel exists, so keep/reshape the hand-authored geometry; use Quaternius
  `TwistedTree_3` root reshaped for curved frame braces and KayKit Forest
  `Rock_2_A` stones for plinth blocks (reshaped, recoloured) so the approved
  packs contribute real timber/stone shapes. Faces/eyes: none on the wheel;
  only the dial pointer. Size unchanged (local 4.7 × 1.5 m footprint, 3.3 m
  tall before 1.35 scale). Glow: keep exactly the two existing OmniLights
  (`#ffc98a` 3.2/11.0 m at (2.12, 1.92, 0.30), `#ffcf92` 1.35/9.0 m at
  (0, 2.25, 1.35)); do not add or move lights.
- **Budget:** 14,000–16,000 tris (from 28,168), one 512 × 512 atlas, two meshes
  (static frame/mill and `WheelRotor`) sharing one material and one surface
  each, so 2 draws instead of the current 11 meshes / 7 materials. This is a
  proposed budget, not an existing threshold.
- **Movement and presence:** reuse the existing rotor contract exactly:
  `WheelRotor` node name, `rotor_rest` 0.18, `expose_rotor`/`configure_rotor`
  guard, rotation only when `quest.complete`, hold under reduced motion, water
  hidden until completion, wonder text and 8 s cooldown, six collision boxes
  with the same names and boxes (`WheelPlinth`, `WheelPierL/R`,
  `WheelGantryL/R`, `WheelDisc`) so the route and probe stay valid. Do not add
  a Tally body or a new zap target in this pass; Tally speaks only through the
  zone lantern lines. If the owner wants her to have a visible presence, a
  separate piece can decide that (but not by turning the mill into a face
  without sign-off).
- **Probes:** existing `qa_366_falls_check.gd:26, 266-295`;
  `qa_falls_wheel_capture.gd:15-44, 81+`; `qa_175_story.gd:14-19, 39-91`;
  `qa_404/406/408` story protection. New guarded probe should assert:
  `FallsWheel` at (0, 14), `WheelRotor` exposed, rest z 0.18, water hidden
  until quest complete and turning only after, two meshes, one material, one
  atlas, tris ≤ 16,000, 0 extra textures, the six collision box names and
  boxes unchanged, the ray target `(3.8, 0.7, 0.65)` at `(0, 2.72, 0.03)`, the
  wonder line string unchanged, and both lamp positions/energies unchanged.
  Old checks to re-baseline: `qa_falls_wheel_capture.gd:21`
  (`wheel_meshes == 11` → new count 2, or whatever the final mesh count is);
  `qa_366_falls_check.gd:270-295` only if collision boxes/collider count
  change; `ASSET_CREDITS.md:271-275` row (mesh count, tri count, bytes, hash)
  and `tools/build_falls_wheel.py` docstring/script rewritten; any stored
  Falls stills re-captured.
- **Risks and dependencies:** no Tally body exists and no line names her look;
  a new Tally creature would invent story content — owner decision; Tally
  lines exist at Peaks without any object; wheel node names are load-bearing
  (`FallsWheel`, `WheelRotor`, `find_child`), as are the rest-angle contract,
  collision names, collider count 158 in `qa_366_falls_check.gd:294-295`, the
  `landmark-falls` wonder text, the `landslide`/`MillSluice` route tests, and
  the two light counts; `lantern-falls`/`lantern-peaks`, `lantern_ways` and
  `lantern-ways-*` style save flags must stay untouched; the counting-wheel
  quest completion gates rotor/water; `falls-lastdrop` secret line is checked
  in `qa_falls_wheel_capture.gd:81+`.

### 4.3 Paper Boat

- **Now:** voice lines `boat-light/leave-words/cove` (`bm_lewis`), no body;
  two secret-find trophies from primitives (5 meshes, 3 materials each): Words
  `words-paper-boat` at `(5.6, 0.12, 28.9)` (second run only) and Hollow
  `hollow-paper-boat` at `(30, -1.344, 22)`; plus the child's separate
  `PaperSail` glide prop.
- **Story job and lesson:** the voice of the Word/Tide zones — short, strange
  boat-like lines about reading the dark, the door, and what the tide keeps.
  The physical boats are its anchors: a wish written on a sail, and a boat
  folded from moonlight. Lesson: words carry wishes, and what you read opens
  the way. One thing at chase distance: a folded cream paper boat with a crisp
  triangular sail bearing an ink wish-mark, sitting up out of the tall grass
  (Words); on Hollow's grass, the same folded shape in moonlit blue-white with
  a starlight fold edge and a crescent mark.
- **Look:** true origami silhouette, not stacked boxes: a shallow folded hull
  with pointed bow and stern and a central fold peak, a single crisp triangular
  sail with a visible ink wish scribble (a short wavy line and a dot, no real
  letters needed) plus a small gold star stamp on the Words boat; the Moon
  boat has pale blue-white paper `#e8f6ff` with a cream-blue shaded fold,
  starlight `#bff4ff` edge trim, a small crescent mark on the sail and cool
  teal crease shadows. Words boat: paper cream `#fff4de`, teal `#2f6f73` crease
  shadow, warm mast `#b3855a`, gold `#ffd36e` star stamp. Both keep a hint of
  their find colour as a thin band on the hull (Words colour reads warm gold /
  Hollow colour reads cool moon-blue) instead of the old glossy `shiny` tint.
  Pack base: reshape `KayKit Adventurers spellbook_open.gltf` page leaves into
  the sail and hull sheets; model the folds, bow/stern and mast fresh. Size:
  hull about 0.72 m long × 0.34 m wide; sail 0.46 m tall; total about 0.7 m
  above the find origin, so it still clears the tall grass (nearest clumps
  0.80 m per 443 record). No face; the wish mark and star are the character.
  Glow: none currently; keep no OmniLight — use emissive atlas pixels only
  (gold star on Words; starlight fold edge/crescent on Moon).
- **Budget:** 1,500–2,000 tris each (within the 1,500–5,000 friend band; a find
  needs no more), one 128 × 128 atlas each, 1 mesh, 1 surface, 1 material,
  1 draw each (down from 5 meshes / 3 materials). No collision, no zap target.
- **Movement and presence:** static like today; do not add bobbing or a
  speaking boat at the lanterns. Keep both at `spec.at + UP * 0.68`, keep
  `spec.id`, found lines, colours/rewards, `second_run` gating on the Words
  boat. The Paper Boat voice stays on the existing zone lantern lines with
  the same clip ids; the player's `PaperSail` must stay unchanged so the
  child's hand prop is not mixed into the find rebuild.
- **Probes:** existing `qa_443_words_landmarks.gd:18-21, 57-89`;
  `qa_find_line.gd:13, 86`; `tests/voice_preload_smoke.gd:14`;
  `qa_362_words_check.gd:144`; `qa_238_secrets.gd` (if it checks the generic
  find list). New guarded probe should assert: both find nodes exist at
  `at + 0.68`, 1 mesh/1 surface/1 material/1 atlas, tris 1,500–2,000, 0
  embedded textures, bounds ≤ 0.8 × 0.5 × 0.85 m, no `ZapTarget` or
  collision shape under the treasure, Words boat absent before the Words star
  and present after, neither found line/id/text changed, and `qa_443`
  manifest parity still passes. Old checks to re-baseline: none expected if
  position/id/text stay; re-run `qa_find_line` walk and `qa_443_words_landmarks`
  after the model swap; re-capture the 443 tall-grass still if one exists.
- **Risks and dependencies:** `secret-words-paper-boat` was re-voiced in 443
  and its caption is locked to "wish on the sail" — the new sail must keep a
  visible wish mark; the Words find is second-run gated, so a first-run probe
  will not see it; positions anchor 443's tall-grass checks (nearest clump
  0.80 m); `hollow-found-boat` is in the Hollow preload; do not change the
  `paper_sail.gd` held prop in the same piece; no save-key rename
  (`words-paper-boat`, `hollow-paper-boat`); credit/build script rows needed
  for the two models and atlases.

### 4.4 The Eater

- **Now:** no model, no shape, no size, no position, no voice clip. Only a
  procedural low hum under the wind (`adventure_sound.gd:17-21, 130-157`),
  keyed to the current zone's dark lantern (`zone_lantern.gd:19, 80`), measured
  `-26 dB` dark to `-68.6 dB` then `-80 dB` floor after a lantern is lit
  (`docs/qa/175-story.md:70`). The story record says "never seen"
  (`docs/qa/175-story.md:24-25`). The brief's "dark body, shadow, eyes" is new
  design input, not current content.
- **Story job and lesson:** the fear that lives in the dark zones while the
  lanterns are out. It never fights, never speaks, never needs defeating; each
  lantern lit makes it quieter. Lesson: courage is lighting the next small
  light, not fighting the dark. One thing at chase distance (only if the owner
  approves a body): a tall, soft, half-seen shadow at the edge of the view
  with two pale starlight eyes, gone once the zone's lantern catches. A child
  should feel "something is out there", never "a monster is coming".
- **Look (proposal, owner-gated):** a tall hooded shadow silhouette about
  2.0 m high, narrow at the top and tapering into a wispy hem with no legs or
  feet, no mouth, no props. Shadow ink `#141826` with a cooler rim `#2c3347`
  and slightly ragged edge; only the two narrow eyes are bright, starlight
  `#dff6ff`, unlit/emissive, no pupils or glints. No OmniLight (no new light
  cost). Pack base: reshape the hood and cloak outline of `KayKit Adventurers
  Rogue_Hooded.glb` into the smooth shadow cloak, and Quaternius `DeadTree_1`
  root wisps into the torn hem; discard all humanoid limbs, face and gear;
  model the shadow body fresh. Size 2.0 m (taller than the 1.6–1.85 m child by
  `docs/qa/448-child-model.md:123`). If the owner wants it smaller or less
  humanoid, that changes only the silhouette scale.
- **Budget (if approved):** 2,500–4,000 tris, one 256 × 256 atlas, 1 mesh,
  1 surface, 1 material, 1 draw, 0 embedded textures, 0 new voices, 0 new
  lights. No collision bodies, no ZapTarget.
- **Movement and presence (if approved):** it must hang off the existing
  `zone_lantern.eater_state(dark)` signal and `adventure_sound.set_eater`
  state, not a new save key. Visible only while the current zone's lantern is
  dark; fades out over the same 2.2 s window the hum takes to quiet
  (`docs/qa/175-story.md:70`); hidden when the zone lantern is lit or in zones
  without a dark lantern; placed far from lantern/portal paths (at least
  15 m from the zone lantern and out of reach), never moving toward the child,
  no follow/turn logic beyond a slow blink. Default if the owner says nothing:
  **do not build it**; the Eater stays a hum and this section stays a design
  option.
- **Probes:** existing `qa_175_story.gd:65-86` (hum threshold); no geometry
  probe. New guarded probe (if approved) must assert: no Eater node in any lit
  zone, Eater node has 0 collision bodies on layers 1/2, no ZapTarget, no
  OmniLight, never appears in any voiced line or caption, never has an
  `id` in the 175 line list, the hum still drops on lantern payment, zone
  collider counts in `qa_366/362/364` unchanged, and a still at a dark lantern
  stand shows the eyes only at distance. Old checks needing re-baseline:
  `docs/qa/175-story.md:24-25` and `adventure_sound.gd:130-131` statements
  ("never seen"/"never explained") must be rewritten in the same piece; any
  zone collider or target count test only if a body adds one (it must not).
- **Risks and dependencies:** this is the highest-risk item because it
  contradicts current written story and QA; it needs explicit owner sign-off,
  and the brief calls the Eater one of "four voices" although there is no
  Eater voice clip or speaker row — decide whether it stays a hum (default, no
  bake) or gains lines (new text, bake, manifest/preload, 12-word limit,
  runtime/preload tests); "dark body, shadow, eyes" is the owner's brief, not
  existing code; the Eater must not become a monster/boss/zap target; any
  geometry in zones touches collider counts, save-flag gating and possibly
  child-facing scare level; `wishing_lights.gd` colour echoes and Watchers are
  separate and must not be confused with it.

### 4.5 Moss (voice)

- **Now:** `am_fenrir` voice only; 13 clips listed in `docs/VOICE.md:218-225,
  230-232`; opening lines, first-wick line, six zone lantern lines. No body,
  place, glow, collider or probe of her own.
- **Story job and lesson:** the first voice the new child hears; she sets the
  rule ("Light it and the path opens. That is all.") and frames the lanterns
  going out. Lesson: invitation and trust — someone believed a newcomer would
  come. She is never named as a creature and never describes herself.
- **One thing at chase distance:** not applicable — she has no visible body.
  Keep her as a voice over the black cover, the wind and the lanterns; do not
  add a body unless the owner asks. If a body were ever requested, no line
  constrains its look, which makes it a pure owner decision.
- **Look / budget / movement:** none; no atlas, no triangles, no material, no
  draw cost, no animation, no save keys.
- **Probes:** existing `qa_175_story.gd:14-19, 39-57` (lines load, ≤ 12 words),
  `qa_404_story_protection.gd:314`, `qa_406_story_gaps.gd:364`,
  `qa_408_parked_clip_guard.gd:37, 292` (speech protection uses
  `story-open-four` and `moss-light-meadow`); `docs/qa/175-story.md` and
  `docs/VOICE.md` equality/parity checks. New guarded probe: no new work needed;
  the model pass must not change any Moss clip id, text, speaker or timing.
- **Risks and dependencies:** all six Moss lantern lines are shared with the
  lantern story and the `lantern-<zone>`/`lantern_ways` save flow; don't touch
  `ZONE_LANTERNS` text or speaker; never rename `moss-*` ids; any speech
  probe changes are out of scope for this pass.

### 4.6 The 20 zone Puffs

**Shared findings and shared plan.**

- **Now:** all 20 are the 15-primitive, 2,260-tri, 15-material, untextured ball
  described in §3.1, with runtime mouth/cheeks/shoes/tuft added by
  `_decorate_friend`, a hidden shadow quad in the GLB, and a blob shadow added
  at runtime. Each has one `creature-intro-*` recording that plays on zap,
  idle bob, per-frame turn to the child, a zap hop, a layer-1 cylinder collider
  (r 0.78, h 1.5) and a layer-2 `2 × 1.7 × 2` zap target at y 0.7. Named Puffs
  with extra beats: Bramble (grove 3), Snow (peaks 0), Page (words 1).
- **Story job and lesson:** each is a small "hello, this is my kind" fact in
  its zone, an optional friendly distraction that rewards curiosity with one
  spoken fact and a hop; they are not gates and pay no progress (except the
  Named Puff beats and Page Puff's page). The lesson varies with the fact:
  sleep, copying, bouncing, smells, counting, hearing the sea, carrying light.
  A model must make the fact's noun/verb visible at a glance.
- **One thing at chase distance:** each Puff gets a single silhouette feature
  from its fact (leaf, petals, ears, pebbles, shell, pages, fur, petals, wings,
  nightcap) plus its zone colour; no two zones should read as the same ball.
  The table below fixes that one feature per friend.
- **Look, palette, size:** all use the shared Puff body (round, 0.95–1.10 m
  tall, 0.9–1.05 m wide, short feet, cream belly, ink `#25283d` eyes with
  white glints, rosy `#ff9fb2` cheeks, small smile or mood mouth), wrapped in
  the 448/450 palette (teal, cream, gold, starlight) while keeping each
  friend's existing species hue for its main body so facts ("Violet Puff",
  "Mint Puff", "Snow Puff", "Bramble Puff") stay true. No Puff gets strong
  armour or humanoid clothing; accessories are nature/prop shapes from the
  packs, reshaped down to toy scale. Eyes: two clean oval eyes with glints
  (current eye design is already readable); species-specific eyelids for
  sleepy Leaf, Star, Bramble, Comma, Dream. Glow: none except Lantern Moth
  (owner question: emissive-only fluff is the default; a real OmniLight is an
  extra light in Hollow). Size stays in the 0.95–1.10 m body range (Lantern
  Moth 0.85 m body with ~1.15 m wingspan), origin at feet, front +Z.
- **Budget each:** 1,800–3,200 tris (inside the 1,500–5,000 band; the current
  model is 2,260), one 128 × 128 atlas, 1 mesh, 1 surface, 1 material, 1 draw
  (plus the existing runtime blob shadow if the code keeps it), 0 embedded
  textures, 0 animations. Remove the GLB's built-in shadow quad and the six
  runtime decoration meshes by baking mouth/cheeks/shoes/tuft into the mesh
  and atlas; keep the runtime blob shadow as the single shadow. That changes
  each friend from 15 unique GLB materials + 3 runtime decoration materials
  and up to 22 mesh nodes to 1 material, 1 mesh, 1 draw. Zone totals then:
  Meadow 1 draw, Grove 4, Falls 3, Peaks 3, Words 3, Cove 4, Hollow 2 (plus
  existing blob shadows/lights). Current scene counts before batching:
  22 mesh nodes for Meadow, 88 for Grove and Cove, 66 for Falls, Peaks and
  Words, 44 for Hollow (22 × friends per zone per the comment at
  `island_runtime.gd:334`).
- **Pack base rule:** every Puff starts from one or two approved pack pieces
  for its species shape; the round body is modelled fresh so it is our
  character, not a pack mesh. The table names the piece and what is reshaped.

**Per-friend sections** (each: one thing noticed / look and pack base / palette
and glow; budget is 1,800–3,200 tris, one 128 atlas, 1 mesh/material unless
noted):

*Sunbeam Meadow*

- **Bumble Puff** (`Friend1`, at 21, -0.627, 6): **one thing:** two little
  upright fuzzy antennae and a bright honey body that hums. **Look/base:**
  honey-gold `#ffb84d`/`#ffdf89` body, cream belly with two dark honey stripes,
  ink `#25283d` eyes, small smile; reshape Quaternius `Petal_2` into two soft
  back wing-petals and `Plant_1` stem tips into the two antennae with gold
  bobbles; add tiny teal shoes. No glow. Keep the shape round and bumbly, not a
  realistic bee.

*Letterleaf Grove*

- **Leaf Puff** (`Friend0`, -16, -0.1395, 28): **one thing:** a sleepy green
  Puff curled in a flower-petal hood. **Look/base:** leaf-green `#a5f29f`
  body, cream belly, closed/half-lidded eyes and a tiny yawn mouth; reshape
  Quaternius `Flower_4_Single` petals into a four-petal hood/base blanket and
  `Fern_1` into a leaf blanket fold; gold flower centre bead at the hood; no
  glow.
- **Fuzzle Puff** (`Friend1`, 22, -0.033, 26): **one thing:** two oversized
  round listening ears. **Look/base:** warm cream-yellow `#ffe8a7` body, cream
  belly, big teal inner ears, wide open "copying" mouth; reshape Quaternius
  `Petal_1` ×2 into large round ears and `Petal_4` into a small tail tuft;
  gold ear rims; no glow.
- **Violet Puff** (`Friend2`, 6, -0.289, -30): **one thing:** a tall springy
  body on big feet with violet petal ears. **Look/base:** violet `#d2b7ff`
  body, cream belly, teal leaf collar, big soft shoes; reshape Quaternius
  `Petal_3` into two upright violet ear-petals and `Fern_1` into a little
  spring-coil tail at the back; gold star on the chest; no glow.
- **Bramble Puff** (`Friend3`, 43.2, -0.224, 19.4; own voice and beat): **one
  thing:** a sleepy Puff wearing a twiggy bramble crown with clear eyelids.
  **Look/base:** olive `#c8f089` body, cream belly, half-lidded eyes, tiny
  freckles; reshape KayKit Forest `Tree_Bare_1` twig tips into a small bramble
  crown and Quaternius `Plant_7` leaves into a leaf collar; ink `#25283d`
  brows tilted down in a sleepy frown, pink nose; no glow. Must read beside
  the `CharacterBeat` board and its "eyelids" line.

*Tallybrook Falls*

- **Splash Puff** (`Friend0`, -18, 0.6117, 30): **one thing:** a water-drop
  tuft and bubble cheeks. **Look/base:** aqua `#a7e7ff` body, cream belly,
  teal `#2f6f73` crest, open sneeze-ready mouth; reshape Quaternius `Petal_5`
  into a droplet-shaped head fin and `Pebble_Round_5` into two cheek bubbles;
  starlight `#bff4ff` bubble dots in the atlas (no light); small gold splash
  ring collar.
- **Pebble Puff** (`Friend1`, 24, 0.296, 24): **one thing:** a stone-grey body
  with three gold counting pebbles on its belly. **Look/base:** cool stone
  `#d7d1c3` body reshaped from Quaternius `Pebble_Round_3` as the outer shell
  around a cream face, moss collar from `Bush_Common`, three gold pebble beads
  on the belly and a tiny pile of two pebbles at its feet; small dark eyes;
  no glow. Distinct from the Cove Pebble Puff (sand-coloured, stacking pebble
  hat).
- **Mint Puff** (`Friend2`, 0, 0.283, -32): **one thing:** a mint-leaf swirl
  on top and candy stripes. **Look/base:** mint `#b5ffdf` body, cream belly
  with thin teal stripes, mint leaf sprig; reshape Quaternius
  `Flower_3_Single` into a mint-leaf hat/curl and `Fern_1` as the tail leaf;
  gold candy bead; no glow.

*Pattern Peaks*

- **Snow Puff** (`Friend0`, -16, -0.599, 29.5; own voice and tea beat): **one
  thing:** a white snow-cap with a warm amber scarf, visibly cold outside and
  warm inside. **Look/base:** white `#e9f6ff` body with teal-blue shaded
  underside, cream belly, calm smile; reshape Quaternius `Bush_Common`
  (rounded clump) into a snow cap and `Mushroom_Common` cap into a small
  snow-mound hat brim; add a modelled warm scarf `#ffcf8a` with gold fringe
  and a tiny gold star pin. No light; the warm inner glow is drawn in the
  atlas belly/chest. Must read beside the "WARM INSIDE" board and its tea line.
- **Star Puff** (`Friend1`, 22, -0.638, 30): **one thing:** a twinkling
  five-point gold star tuft and sleepy eyes. **Look/base:** pale gold
  `#ffe8a7` body, cream belly, half-lidded eyes; reshape KayKit Adventurers
  `shield_badge.gltf` into a small five-point star badge/tuft (recoloured
  gold) and Quaternius `Petal_1` into a tiny star-tail; starlight `#fff3b0`
  sparkle dots in the atlas; no OmniLight.
- **Dream Puff** (`Friend2`, 2, -0.803, -32): **one thing:** a drooping
  nightcap with starlight dots and closed eyes. **Look/base:** violet-cream
  `#c8b7ff` body, cream belly, closed sleeping eyes, tiny lullaby mouth;
  reshape Quaternius `Mushroom_Common` cap into a soft drooping nightcap with
  a gold pom and `Petal_2` into a small pillow-shaped back tuft; starlight
  dots in the atlas; no OmniLight.

*Storysong Glade*

- **Song Puff** (`Friend0`, -38, -0.586, -20): **one thing:** a music-note
  line across its belly and a leafy quiff. **Look/base:** gold `#ffdf89`
  body, cream belly with three simple ink letter/note strokes (A-B-C-like
  marks, no real text needed), teal leaf collar; reshape Quaternius `Plant_1`
  into a quiff stem with two leaf tips and `Plant_7` into a leaf collar; gold
  note bead; no glow.
- **Page Puff** (`Friend1`, 24, 0.095, 26; PagePuffStory): **one thing:**
  folded paper bookmark ears and a page-white body. **Look/base:** paper cream
  `#fff6e5` body, cream belly, ink eyes, small library-page corner fold;
  reshape KayKit Adventurers `spellbook_open.gltf` page leaves into two
  folded bookmark/page ear pieces and a small page tail; teal cover-colour
  collar, gold corner caps; a tiny folded page tucked at the hip (part of the
  mesh/atlas); no glow. The PagePuffStory card stand and two cards are
  separate props and are not changed here.
- **Comma Puff** (`Friend2`, 6, 0.220, -20): **one thing:** a curled
  comma-shaped tail and a restful half-lidded face. **Look/base:** pale aqua
  `#c8f0ff` body, cream belly, drooping eyelids; reshape Quaternius `Petal_3`
  into a curled comma tail and `Petal_2` into a small rest mat under it; teal
  comma stroke on the belly; no glow.

*Pebblecount Cove*

- **Pebble Puff** (`Friend0`, -26, 0.815, 6): **one thing:** a balanced tower
  of three flat pebbles on its head. **Look/base:** warm sand `#ffd89f` body,
  cream belly, cheerful eyes; reshape Quaternius `Pebble_Round_1` and
  `Pebble_Square_1` into a three-stone balancing hat (round, flat, small
  square) and `Bush_Common` into a little sand-coloured fluff; teal painted
  band on the belly; no glow. Distinct from the Falls Pebble Puff.
- **Shell Puff** (`Friend1`, 24, 1.212, 26): **one thing:** a round scallop
  shell on its back and a listening tilt. **Look/base:** mint-aqua `#b5fff0`
  body, cream belly with a teal sea-swirl, big ears that read as listening;
  reshape KayKit Adventurers `shield_round.gltf` into a domed scallop shell
  on the back (recoloured rose-cream `#ffe3d0` with teal ridges) and
  `Petal_4` into a small fin tail; gold shell hinge bead; no glow, no audio.
- **Bubble Puff** (`Friend2`, 4, 0.942, -20): **one thing:** a ring of
  shimmering bubbles around its cheeks with little numerals. **Look/base:**
  pale blue `#c8e7ff` body, cream belly, round open "pop" mouth; reshape
  KayKit Adventurers `smokebomb.gltf` (round glass form) into one large
  bubble blower / ring and Quaternius `Pebble_Round_2` into two cheek bubbles;
  starlight bubble orbs with tiny ink 1-2-3 marks in the atlas; teal collar;
  no OmniLight.
- **Tidepool Puff** (`Friend3`, 36.4, 1.326, 6.4): **one thing:** a shallow
  tidepool shell on its back holding one bright pearl. **Look/base:**
  mint `#b5fff0` body, cream belly, gentle sleepy eyes; reshape Quaternius
  `Mushroom_Laetiporus` shelf cap into a shallow tidepool bowl/shell and
  `Pebble_Round_3` into its rim; teal water disc with a starlight
  `#bff4ff` pearl in the atlas, gold rim star; no glow (pearl is emissive
  colour only). Must read as having a shell and pearls.

*Lantern Hollow*

- **Lantern Moth** (`Friend0`, -15, -0.531, -4): **one thing:** it is a small
  moth with two big fluffy wings and a glowing fluff tuft, not a round Puff.
  **Look/base:** slim 0.85 m furry body, cream belly, teal `#2f6f73` and
  cream fluffy ruff, two large wings with teal/gold eye-spots, two feathered
  antennae, big dark eyes with white glints; reshape Quaternius `Petal_2` ×2
  into the two wing shapes (scaled to ~1.15 m span) and `Petal_1`/`Fern_1`
  into the fluffy ruff; starlight `#fff3b0` glowing fluff tuft in the atlas
  and gold star on the forehead. Glow: default emissive-only (no new light);
  a real `OmniLight` #ffe6a6 energy 0.35 range 2.4 is an owner question.
- **Dewdrop Puff** (`Friend1`, 16, -1.212, 13): **one thing:** floppy dewy fur
  tufts with a clear dewdrop on top and big shiny eyes. **Look/base:** mint
  `#a7f0df` body, cream belly, three drooping fur tufts, small sipping
  mouth; reshape Quaternius `Fern_1`/`Plant_7` into soft fur tufts and
  `Petal_1` into a dewdrop head bead with starlight `#bff4ff` highlight;
  teal leaf collar; no OmniLight (dewdrop dots emissive in atlas only).

**Movement and presence (all Puffs):** the code already provides idle bob
(0.07 m), turn to the explorer every frame, hop on zap (0.7 m, decays 1.45/s),
`honey.react("greet")` and the fact clip. Keep exactly that; the new model is
a single static mesh under the existing `FriendN` root, so the bob/turn/hop
still work with no rig. No follow movement, no skeletal animation, no new
systems. The only proposed code touch is in the friend rebuild piece:
`_decorate_friend` must stop adding its six primitives (they are baked into
the mesh/atlas), and the friend batching path/test must accept a one-mesh
friend (see §5). Bramble, Snow and Page keep their existing `CharacterBeat` /
`PagePuffStory` props, hops and page flags; their friend nodes must stay
where content places them.

**Probes (all Puffs):** existing probes that touch them — `qa_444_look_cuts_2.gd`
(axis checks for grove Friend0, peaks Friend0, falls Friend0; node position,
lines 38, 64-74, 203-207, 239-243, 264-271); `qa_356_cove_positions.gd:177-192`
(Cove friend count/positions/def_y, beachcomber position; header diffs against
`f2750c8`); `qa_356_cove_check.gd`; `qa_366_falls_check.gd:285` (3 Falls
friends); `qa_364_peaks_check.gd:183-184, 214-215`; `qa_362_words_check.gd:144-145,
168-169`; `qa_212_words_walk.gd:119-120`; `qa_playthrough_b.gd:33-41` (each
zone's friends answer a zap); `tests/island_hours_smoke.gd:773-777` (every Cove
friend keeps its animated root and batches its pieces);
`qa_character_conversion_capture.gd:106-119, 146-148` (frames Grove Friend3 and
Peaks Friend0, hides friends for resident shots);
`tests/character_beats_smoke.gd` (Bramble and Snow beats, Page Puff cards,
seven page ids); `qa_443_words_landmarks.gd` (Words lines/landmarks) for Page
Puff's stand. New guarded probe `qa_451_zone_friends.gd` should assert:
- Each `<zone>-friends.glb` has the right `FriendN` set (counts 1/4/3/3/3/4/2)
  and every friend has 1 mesh, 1 surface, 1 material, 1 atlas (≥ 128 × 128),
  0 embedded textures, 0 animations, 1,800–3,200 tris (Lantern Moth up to
  3,800 if wings need it), bounds within 0.9–1.3 m wide and 0.85–1.35 m tall,
  origin at feet (min y between -0.06 and 0.02), front +Z.
- `content.json` friend ids, positions and fact text/clip ids unchanged; every
  zone's `friends.size()` and `friends_by_id` entries match; e2e zap of every
  friend emits its `creature-intro-*` clip (no missing clip) and sets the hop;
  each friend still has `_keep_out` cylinder layer 1, r 0.78, h 1.5, and a
  layer-2 `ZapTarget` 2 × 1.7 × 2 at y 0.7.
- `_decorate_friend` no longer adds mesh nodes (or the final mesh node count per
  friend equals 1 + blob shadow) and the model's own shadow quad is gone; face
  features exist in the mesh/atlas (eyes present in capture).
- The batching rule is consistent: for each friend, either
  `has_meta("static_batch_nodes")` is true and it has ≤ 2 visual mesh nodes,
  or the probe explicitly accepts a one-mesh friend with no meta (the old check
  must be updated in the same piece).
- Bramble and Snow beats still place their props at the expected offsets, the
  Snow beat is still 3 m further off the lane, and Page Puff's card stand is
  still at friend + (-4.5, 0, 2.8) and pays one page each.
Old checks needing re-baseline for Puffs: `island_hours_smoke.gd:773-777`
(`static_batch_nodes` meta disappears when a friend is a single mesh because
`world/static_geometry_batch.gd:42-...` returns early when sources < 2);
any probe that counts friend meshes/materials; `qa_356_cove_positions.gd` if
the collider shape/pose changes (it should not); `qa_character_conversion_capture`
re-capture; `qa_444_look_cuts_2.gd` should pass unchanged if roots/positions
stay; `qa_playthrough_b.gd` friend greetings unchanged.

**Risks and dependencies (all Puffs):** 20 `creature-intro-*` clips and their
captions are frozen; `content.json` friend blocks must not be edited; friend
nodes are indexed (`friends`, `friend_hops`) and the `CharacterBeat` /
`PagePuffStory` code looks up `friends_by_id["Friend3"]` (grove),
`friends_by_id["Friend0"]` (peaks), `friends_by_id["Friend1"]` (words); page
save ids `grove-bramble-nap`, `peaks-warm-inside`, `grove-mossy`,
`grove-starry`; `tests/character_beats_smoke.gd:56-60` expects exactly seven
beat/page ids; `qa_444` positions are fixed; `friend` root y placement uses
`definition.friends[i].at[1]` (`island_runtime.gd:726`), so the GLB must stay
origin-at-feet with no baked offset; `island_hours_smoke.gd:773-777` batching
check needs the one-mesh fix; `playthrough_b` zaps every friend and expects an
answer; no credits rows exist today for the seven `*-friends.glb` files or
their atlases — add a credits section with builder script, tri counts, bytes
and hashes; `pack_allowlist.txt` needs atlas cache entries as in 450; the 20
new 128 atlases add PNG/import files but each replaces 15 materials; old
`*-friends.glb` files are overwritten in place, so no allowlist removal is
needed for the GLBs themselves.

### 4.7 Other characters found — scope call

These are not the four voices and not the 20 zone Puffs. Recommend keeping them
out of the core pass and doing them only if the owner widens scope; list order
in §7. If included, use the same one-atlas rules:

- **Grove Guardian** — largest single job (53,314 tris, 8 meshes, 1 material,
  plus runtime face and staff): target 6,000–8,000 tris, one 256 atlas, 1 mesh,
  1 material; pack base `KayKit Adventurers Mage.glb` robe/hood reshaped with
  Quaternius `DeadTree_2` bark/root pauldrons; keep the staff/lantern primitives
  and glow, keep `guardian` kind, height 1.78 m, rig eyes/brows, `qa_alpha10`
  capture. Risks: `qa_alpha10_characters.gd:35-37`, `qa_character_studio.gd`,
  grove quest/story captures, `ASSET_CREDITS.md` hash row.
- **Honey** — already a sculpt (17,016 tris, 28 meshes, 9 materials): optional
  later atlas-rebake to 1 atlas/1 material and ~6,000–8,000 tris, keeping the
  wing pivots (`Left`/`Right`), face rig, pet target and glow. Not part of the
  zone-friends plan; do not change her in the Puff pieces.
- **Wick / Admiral Pinch** — primitive-built voiced residents. Optional later
  rebuilds from packs: Wick from `KayKit Adventurers Mage`/`Ranger` coat & hat
  shapes; Pinch from Quaternius `Mushroom_Laetiporus` as his shell bucket and
  a modelled brass bucket. Both have `honey_lines.json` lines, `am_puck` /
  `bm_george` voices, and Pinch has `island_hours_smoke.gd:778` batching; a
  rebuild must keep their line triggers and batching meta. Not required by the
  brief.
- **Letterlings (3), Watchers (4), Pip** — primitive/legacy; no rebuild
  proposed. Keep letterling tints and height 0.62 m; Watchers are a good
  styling reference for eyes in dark, nothing more; Pip stays hidden and
  legacy.
- **BonkBuddy** — not a separate asset; it shares Mossy Puff and must be
  re-tested when Mossy changes.

## 5. Probes

### 5.1 Existing probes that must keep passing (with what they pin)

- `tests/opening_smoke.gd:23-27, 110-126`: new explorer in Meadow, three
  sunbeams, HUD count, Honey points at Mossy, three vines, Leafwhisk rescue,
  `puff_target` layer 2, first sunbeam.
- `qa_388_grove_speech.gd:215-428`: opening control, spark, Leafwhisk switch,
  Mossy free, sunbeam route, lantern, Grove portal, story lines whole.
- `qa_alpha10_characters.gd:26-46, 60-95`: captures `mossy`, `guardian`,
  `letterling`; asserts body bound and 2 eyes.
- `qa_character_studio.gd:9`: studio KINDS `mossy`, `guardian`, `letterling`.
- `qa_175_story.gd:14-19, 39-91`: 7 zone lanterns, 19 line ids load, ≤ 12
  words, hum starts dark and drops on relight, `moss-light-meadow` plays,
  leaving line plays once.
- `qa_404_story_protection.gd:310-314`, `qa_406_story_gaps.gd:361-364`,
  `qa_408_parked_clip_guard.gd:36-37, 292, 463, 499-502`: speech protection and
  parked-clip rules using `story-open-four`, `moss-light-meadow`,
  `opening-lantern-words`.
- `qa_443_words_landmarks.gd:18-21, 57-89`: Words line floor, manifest parity,
  scene landmarks (arch, stage, lanterns, flags, stones, tall grass, flowers).
- `qa_find_line.gd:13, 86`: paper boat approach and other find lines.
- `tests/voice_preload_smoke.gd:14`: `hollow-found-boat` preloaded and present.
- `qa_444_look_cuts_2.gd:38, 64-74, 203-207, 239-243, 264-271`: Grove Friend0
  (-16, 28), Peaks Friend0 (-16, 29.5), Falls Friend0 (-18, 30), axis ≥ 15°,
  Falls node position.
- `qa_356_cove_positions.gd:177-192`: Cove friends (4) and beachcomber
  positions and friend collider shape check (`line 77`).
- `qa_366_falls_check.gd:26, 233-247, 266-295`: no new colliders/lights/zaps
  for read-364 props, wheel at (0,14), `FallsWheel` + `WheelRotor`, 6 named
  collision bodies, ray target/wonder, zone counts (3 friends), collider count
  158.
- `qa_falls_wheel_capture.gd:15-44, 54-65, 81+`: wheel node, rotor, 11 meshes,
  6 collision bodies, Wick bench target/line/page/walk, Last Drop secret.
- `qa_364_peaks_check.gd:183-184, 214-215`, `qa_362_words_check.gd:144-145,
  168-169`, `qa_212_words_walk.gd:119-120`: zone friend counts and target
  positions.
- `qa_playthrough_b.gd:33-41`: every zone's friends answer a zap and the zone
  has friends to meet.
- `tests/island_hours_smoke.gd:773-777`: every Cove friend keeps its animated
  root and batches its pieces; line 778 Admiral Pinch's bucket parts batched.
- `tests/character_beats_smoke.gd`: seven beat/page ids, Honey nest, Wick
  bench, Page Puff two cards/pay once, Bramble and Snow beats real approach
  aim E and pay once.
- `qa_character_conversion_capture.gd:62, 68, 106-119, 146-148`: Grove Friend3
  and Peaks Friend0 resident shots and hides friends for capture.

### 5.2 New guarded probe: `qa_451_zone_friends.gd` (to be added in the first model piece, not here)

Put it in `run_suite.sh` before `guard_fixture` (as 448/450 did,
`docs/qa/448-child-model.md:121-132`). It should read the GLBs and run the
game at the friend stand, and assert:

- **Cast files:** counts and ids per zone unchanged (20 friends); every friend
  1 mesh, 1 surface, 1 material, 1 atlas ≥ 128 × 128 (named/Mossy 256, wheel
  512), 0 embedded textures/images, 0 animations; Puffs 1,800–3,200 tris
  (Lantern Moth up to 3,800), Mossy 4,000–5,000, wheel ≤ 16,000, Paper Boats
  1,500–2,000; origin at feet and +Z front; size bands per model.
- **Runtime contract:** `_add_friends` still places each friend at
  `content.json.at`, turns/bobs/hops, and corresponds to the same `FriendN`;
  `_decorate_friend` adds no mesh; the GLB shadow quad is gone; `_keep_out`
  and `ZapTarget` unchanged; every `creature-intro-*` clip resolves and zapping
  emits the exact caption; `friends_by_id` has the named Puff ids; Bramble/Snow
  beat offsets, Page Puff stand offset and page payments unchanged;
  `StaticBatch.merge_group` outcome matches the updated batching rule.
- **Mossy:** `mossy_alpha10.glb` (or new file) meets budget; `StorybookCreature`
  kind `mossy` binds body + two eyes; glow energy 0/0.12/0.34 and range 1.9;
  the hidden `Mossy` scene node is hidden; BonkBuddy still builds and zaps.
- **Tally/wheel:** `FallsWheel` at (0,14), `WheelRotor` exposed, rest z 0.18,
  two meshes/one atlas/one material, six collision boxes with the same names
  and sizes, target and wonder line unchanged, both lights unchanged, rotor
  turns only when the quest is complete and holds under reduced motion.
- **Paper Boat:** both finds at `at + 0.68`, 1 mesh/1 surface/1 material,
  no collider/ZapTarget, Words boat gated on the Words star, found lines and
  ids unchanged.
- **Eater (only if approved):** no geometry when the zone lantern is lit, no
  collider/ZapTarget/light, never named in a line/caption, hum behavior
  unchanged, zone collider counts unchanged. If not approved, assert no node
  named Eater exists anywhere.
- **Voice freeze:** no clip id, caption text, speaker, manifest or preload list
  changed by any model piece.

The probe should run with negative controls (as 448's probe does: feed a fake
old model and expect failure) so it is a guard, not a screenshot.

### 5.3 Old checks that need re-baselining when the models change

- `qa_falls_wheel_capture.gd:21`: `wheel_meshes == 11` → new wheel mesh count.
- `island_hours_smoke.gd:773-777`: batching meta check for one-mesh friends.
- `qa_366_falls_check.gd:282, 294-295`: only if the six wheel box sizes or the
  Falls collider count (158) change; they must not change.
- `qa_356_cove_positions.gd:77`: only if the friend collider shape changes; it
  should not.
- `qa_alpha10_characters.gd:89-93` / `qa_character_studio.gd`: re-capture
  stills for a new Mossy/Guardian; no numeric thresholds found beyond body/eyes.
- `qa_443_words_landmarks.gd` / `qa_find_line.gd`: re-run after Paper Boat
  models; text/positions must stay so no line baseline changes.
- `qa_character_conversion_capture.gd`: re-capture Grove Friend3 / Peaks
  Friend0 stills.
- `ASSET_CREDITS.md`: add/update rows for every new or rebuilt GLB and atlas
  (builder script, tri count, verts, bytes, SHA-256); retire old rows
  (`mossy_alpha10.glb`, `mossy_alpha8.glb`, `falls-wheel.glb` 11-mesh hash,
  `pip.glb` if touched); update `docs/licence-audit.md` if it lists the same
  files.
- `godot/tools/qa/windows/pack_allowlist.txt`: add new atlas `.ctex`/`.import`
  lines per the 450 precedent; remove old atlas lines only if an asset is
  deleted (same path GLBs keep their `.scn` lines).
- `godot/tools/qa/run_suite.sh`: one new entry for `qa_451_zone_friends`
  (suite count +1) in the first model piece.
- Export/release manifest: if a later release build is cut, update
  `scripts/asset-manifest.mjs` / hashes; this piece cuts no build.

## 6. Risks and dependencies (cross-cutting)

- **Voiced lines are frozen assets.** All friend facts (`creature-intro-*`),
  Moss/Tally/Paper Boat/Bramble/Snow lantern and beat clips, and Wick/Pinch
  lines must keep their ids, text, speaker and preload state. A new model may
  illustrate a line better, but must not make a line false (e.g. Tidepool Puff
  must have a shell and pearls; Tidepool/Shell/Pebbles; Lantern Moth must glow;
  Paper Boat sail must carry a wish mark; Moon boat must read as folded from
  moonlight; Bramble must have eyelids; Snow must read warm-inside).
- **Save keys and story gates to leave untouched:** `lantern-<zone>`,
  `lantern_ways[<zone>]`, `island_unlocked`, `mossy-home`,
  `meadow-sunbeam-mossy` (and other opening sunbeam discoveries),
  `words-paper-boat`, `hollow-paper-boat`, page ids `grove-bramble-nap`,
  `peaks-warm-inside`, `grove-mossy`, `grove-starry`, `wick-bench`, and the
  `story` / `story_pages` / `discoveries` / `quest_items` dictionaries. The
  Words boat is second-run (needs the Words star); the wheel and its water are
  gated on the counting-wheel quest; Page Puff's choice is one-time; the
  Hollow return lantern/keepsake gates are not touched by this pass.
- **"The Halves":** not found anywhere in the tracked files; cannot list its
  dependencies until the owner identifies it. If it refers to a split in save
  keys, story acts or child tiers, name it and it will be added to this list;
  nothing in the friends/voices code uses that word.
- **Batching and draw cost:** the current Puff cast is 300 GLB meshes/materials
  total (15 per friend) before runtime decoration. `StaticBatch.merge_group`
  groups by material signature and skips transparent materials and groups with
  fewer than 2 mergeable sources (`world/static_geometry_batch.gd:42-...`). A
  one-mesh/one-material friend therefore gets no `static_batch_nodes` meta and
  trips `island_hours_smoke.gd:773-777`; update that assertion in the first Puff
  piece. Current mesh-node counts per zone are 22 (Meadow), 44 (Hollow), 66
  (Falls/Peaks/Words), 88 (Grove/Cove); after rebuild plan on 1 mesh per friend
  plus the existing blob shadow and no extra lights except Lantern Moth if
  approved. No live draw-call measurement exists for these stands in this
  worktree.
- **Probe fragility:** `qa_falls_wheel_capture.gd:21` hard-codes 11 wheel
  meshes; `qa_366_falls_check.gd` hard-codes 6 wheel collision names and island
  collider count 158; `qa_444_look_cuts_2.gd` checks friend positions; the
  `character_beats_smoke` beat offsets and seven page ids; `qa_alpha10_
  characters.gd` needs body + two eyes; `qa_playthrough_b.gd` zaps every
  friend. None of these may be weakened silently; any re-baseline must be in
  the same commit as the asset and noted in its record.
- **Hidden/legacy assets:** `mossy_alpha8.glb` remains instanced hidden in
  `meadow.tscn`; `tools/build_mossy.py` names only the alpha 8 file; Pip is
  hidden in Meadow yet still ticked. Retire or document them so credits and
  future builders do not resurrect the old look.
- **Credits/licences:** approved CC0 packs are CC0 (PACKS-439.txt). Reshaped
  pack pieces belong in the credits as CC0 bases (as 448/450 do); new project
  models need rows with hashes. No third-party mesh should ship unchanged.
- **Atlas/import details:** 448/450 commit the atlas PNG and `.import` because
  Godot extracts textures from the GLB and the `.import` references external
  resources (`docs/qa/448-child-model.md:17-22`, `docs/qa/450-hero-tools.md:18-22`).
  New GLBs must follow the same one-atlas convention and pass the allowlist
  handling on a Windows pack; none of this is done in this docs-only piece.
- **Language/performance:** keep material count 1, no OmniLight except the
  proposed Lantern Moth question and the existing wheel/Mossy/Honey lights;
  no particle systems added to friends; the rebuild should reduce, not
  increase, per-frame mesh count.

## 7. Order and size — pieces that each fit one chat turn

Order: largest first, one commit per piece, each with its own worktree/import
cache and its own guarded probe update. Sizes are current measured values vs
proposed targets.

| Turn | Piece | Scope and main files | Now → target | Why this order |
| --- | --- | --- | --- | --- |
| 1 | **Mossy Puff** | `godot/tools/build_mossy_451.py` (or replacement), `mossy_alpha10.glb` + 256 atlas, `creature.gd` tint path if needed, `meadow.tscn` hidden node cleanup (optional), new `qa_451_zone_friends.gd` start, credits; re-test opening, grove speech, alpha10 captures, FunPass BonkBuddy | 42,232 tris / 8 meshes / 1 mat → 4,000–5,000 tris / 1 body mesh + existing rig / 256 atlas | Biggest current friend model and shared rig; establishes the atlas/probe pattern. |
| 2 | **Tally wheel and mill** | `godot/tools/build_falls_wheel.py` or a new builder, `falls-wheel.glb` + 512 atlas, keep `FallsWheel`/`WheelRotor`/colliders/target/lights; re-baseline `qa_falls_wheel_capture.gd:21`, credits | 28,168 tris / 11 meshes / 7 mats → ≤16,000 tris / 2 meshes / 1 mat / 1 atlas | Second biggest; gives Tally its only body safely; no new Tally creature. |
| 3 | **Puffs — Grove cast** (4 friends, incl. Bramble beat) | `grove-friends.glb` + 4× 128 atlases, builder script, `_decorate_friend`/batching fix, `qa_451_zone_friends` updates, `island_hours_smoke` batching rule, credits; keep Bramble beat offset and 3 friends count | 9,040 tris / 60 meshes / 60 mats → 4 meshes / 4 mats / 4 atlases | Largest Puff cast (4); also carries the first CharacterBeat friend. |
| 4 | **Puffs — Cove cast** (4 friends, incl. Tidepool/Shell/Bubble/Pebble) | `cove-friends.glb` + 4× 128 atlases; keep positions/colliders/4 friends, Pinch untouched; `qa_356_cove_positions` re-run | 9,040 tris / 60 meshes / 60 mats → 4 meshes / 4 mats | Second 4-friend zone; validate the system in the busiest zone. |
| 5 | **Puffs — Falls cast** (3 friends) | `falls-friends.glb` + 3× 128 atlases; keep `qa_366` 3 friends and 158 colliders | 6,780 tris / 45 meshes / 45 mats → 3 meshes / 3 mats | Equal-sized trio zone, after the wheel piece so Tally/wheel and Falls friends are tested together. |
| 6 | **Puffs — Peaks cast** (3 friends, incl. Snow beat) | `peaks-friends.glb` + 3× 128 atlases; keep Snow beat offset and Friend0 (-16, 29.5) axis | 6,780 tris / 45 meshes / 45 mats → 3 meshes / 3 mats | Same size; Snow beat is the second extra beat. |
| 7 | **Puffs — Words cast** (3 friends, incl. Page Puff story) | `words-friends.glb` + 3× 128 atlases; keep Page Puff stand/card props, `qa_443` lines, 3 friends | 6,780 tris / 45 meshes / 45 mats → 3 meshes / 3 mats | Same size; Page Puff's story table stays separate. |
| 8 | **Puffs — Hollow cast** (2 friends, Lantern Moth glow) | `hollow-friends.glb` + 2× 128 atlases; Lantern Moth wing span/emissive glow (and optional approved OmniLight); keep 2 friends | 4,520 tris / 30 meshes / 30 mats → 2 meshes / 2 mats | Smaller cast; carries the one glow decision. |
| 9 | **Puffs — Meadow cast** (1 friend, Bumble) + Paper Boat finds | `meadow-friends.glb` + 1× 128 atlas; `build_paper_boat.py` for Words/Hollow boat trophies + two 128 atlases; `_add_discovery` "boat" branch swap; keep ids/positions/found lines | 2,260 tris / 15 meshes → 1 mesh; boats 5 meshes/3 mats each → 1 mesh/1 mat/1 atlas each | Smallest friends; boats fit in the same turn. |
| 10 | **The Eater (owner-gated)** | Optional new model/builder + 256 atlas, zone hookup via `zone_lantern.eater_state`, doc/QA rewrite of "never seen/never explained", new guarded checks | none → 2,500–4,000 tris / 1 mesh / 1 atlas / no light / no voice | Only after the owner answers §8; do not start otherwise. |
| 11+ | **Others (only if owner widens scope)** | Guardian (53,314 tris / 8 meshes → 6,000–8,000 / 1 mesh / 256 atlas), then Honey (17,016 tris / 28 meshes / 9 mats → 6,000–8,000 / 1 mesh / 256 atlas), then Wick and Pinch, then any Watchers/Pip cleanup | largest first: Guardian, Honey, Wick, Pinch | Out of the four-voice brief; list here so sizes are known. |

Each turn is docs+code+assets+probe in one commit or two (code first, record
second), never mixing two zones of Puffs in one commit, so a failed probe points
at one cast. No turn cuts a release build.

## 8. Where the plan is, headlines, and owner questions

**Where the plan is:** `docs/plans/451-zone-friends-plan.md` (this file), the
only file added by piece 451. Base `a8b3514` (origin at the time of writing),
version `godot-alpha.11.75`.

**Headlines:**

- **Mossy Puff** — biggest sculpt by far (42,232 tris, 8 meshes); rebuild first
  as a 4,000–5,000-tri, 256-atlas, one-body-mesh friend with the existing face
  rig/glow and the same rescue, voice and BonkBuddy contract; the first piece
  also adds the guarded probe and retires the hidden `mossy_alpha8` legacy.
- **Tally** — no body exists; she is the Falls mill wheel landmark and voice.
  Rebuild the wheel from 28,168 tris / 11 meshes / 7 materials to ≤16,000 tris
  in two meshes (static + `WheelRotor`) sharing one 512 atlas, add a brass
  counter dial with a gold star pointer, keep all six colliders, the rest angle
  0.18, both lights, the wonder line and the rotor/water quest gate; do not
  invent a creature Tally.
- **Paper Boat** — a voice plus two hidden find trophies; rebuild the Words
  boat (wish on the sail) and Moon Paper Boat (folded from moonlight) from
  `spellbook_open` page shapes into 1,500–2,000-tri, one-128-atlas, one-mesh
  origami boats with ink wish marks and starlight trim; no collider, no body at
  the lanterns, no change to the child's `PaperSail`.
- **The Eater** — no geometry, no voice clip, only a hum; current story/QA says
  "never seen/never explained". If the owner approves "dark body, shadow,
  eyes", build a 2,500–4,000-tri, one-256-atlas hooded shadow with two
  starlight eyes, no light/collider/target, keyed only to the existing dark
  lantern signal; otherwise leave it unseen.
- **Moss** — voice only (`am_fenrir`); no body, no model work, keep all lines
  and guards untouched.
- **20 zone Puffs** — all currently the same 2,260-tri, 15-mesh, 15-material,
  untextured ball; rebuild each zone cast (Grove 4, Cove 4, Falls 3, Peaks 3,
  Words 3, Hollow 2, Meadow 1) to 1,800–3,200 tris, one 128 atlas, one mesh,
  one material, with one fact-specific pack-based feature each, keeping ids,
  positions, colliders, fact clips, idle/turn/hop, and the named beats.
- **Others found** — Honey (17,016 tris), Grove Guardian (53,314 tris), three
  letterlings, Wick, Admiral Pinch, four Watchers, hidden Pip and FunPass
  BonkBuddy; not in this pass unless scope is widened, with Guardian the next
  largest.

**Open questions only the owner can answer:**

1. **The Eater:** may it be seen at all? If yes, does "never seen/never
   explained" get rewritten, where and how close does it appear (one per dark
   zone? following the child? only at the dark lantern?), and is "dark body,
   shadow, eyes" the final look? Does it ever speak (new lines/bake) or stay a
   hum only?
2. **Tally:** does Tally stay the mill/wheel and voice only, or do you want a
   visible Tally character? If a character, what and where (Falls only? what
   about the Peaks Tally lines with no prop)? Is a brass dial/star pointer on
   the wheel acceptable, or must the mill stay a pure machine?
3. **Paper Boat:** is the Paper Boat only a voice plus two finds, or do you
   want a visible Paper Boat character (e.g. on Cove water or at the Words
   lantern)? Should the Moon Paper Boat be a distinct moonlit-colour model or
   the same shape recoloured?
4. **Moss:** keep voice-only (plan default), or do you want a visual presence?
   No line describes her look.
5. **"The Halves":** what does this refer to? No system, save key, prop or
   document entity with that name is in the tracked files.
6. **Scope:** are Honey, Grove Guardian, Wick, Admiral Pinch, Watchers,
   letterlings and Pip in this pass or a later one? If included, the order is
   Guardian first (53,314 tris), then Honey (17,016).
7. **Puff art direction:** is the existing per-friend species colour scheme
   kept (as planned: Bumble gold, Leaf green, Violet violet, Snow white, Mint
   mint, etc.) while teal/cream/gold become the trim palette, or should all
   Puffs be pulled harder into teal/cream/gold? Is one 128 × 128 atlas per Puff
   fine, or do you want one shared zone atlas?
8. **Lantern Moth:** may it carry a real small OmniLight in Hollow, or is
   emissive-only fluff the right default (my plan default: no new light)?
9. **Named Puff beats:** Bramble and Snow already have voices; Page Puff has a
   choice card. Should any other Puff get a second line or beat, or keep one
   fact line each?
10. **Paper Boat's words find:** keep it second-run only (requires the Words
    star) as it is today, or should the new boat also be visible on a first
    visit?
