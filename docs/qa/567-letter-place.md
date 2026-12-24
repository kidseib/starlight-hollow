# 567 — the Sun Arch letter place (O6) settled by hand, and the rest of the Grove walked

24 December 2026. Branch `godot-development`, start HEAD `eefafa4` (the 566
record, tree clean). Docs and stills only: **no game code, guard, data, scene,
test or build changed**, and no build made. Played in the sealed EXE from the
Desktop folder `StarlightHollow-11.94-2026-12-23`, scratch copy at
`C:\Users\error\freebuff\build\qa\567-scratch` (EXE SHA-256
`b35c61cb4829d93beefea8f6ec377170aca4f192617e82ed3d3dbdcb4345d909`, equal to
the 562 and 566 records; `godot/VERSION` stays `godot-alpha.11.75`). Windowed
D3D12 1200x690, third person, real mouse and keys through the same helpers as
566 (`act551.ps1`, `mouselook.ps1`); dev console `inspect` and `report` are
read-only. Fixture `data/walk/grove-567.json` (copy of the 563-scratch
`grove-566` fixture: Grove arrival, opening arc off, letters S/U/N not
rescued, no `grove-letter-*`, no `star-shard`, festival high-water state).
Runs: 20:44–21:12 UTC (run 1, walk) and 21:19–21:26 UTC (run 2, clean S
reproduction and the facing-away probe). `report` samples in
`docs/qa/567/reports.txt`; final save snapshots in `docs/qa/567/saves/`.

**STATUS: O6 is NOT a real defect.** The place works the way the pill says:
`Q` (stow the Leafwhisk), then one click places the letter. The `E` press in
566 3.2 **did** place the letter S; the record misread the state after the
press. Cause of the misread: (1) the pill that shows after a place is the
empty-hand arch pill `✦  Bring a lost letter to the Sun Arch` — it means only
"carrying is empty and the quest is not complete", it is not a refusal; and
(2) the place was written to the other save slot (the game writes revision N
to slot N % 2), so the slot read after the press held the state before it.
566's own still `11-grove-arch-stowed.png` / `12-grove-arch-after-E.png`
shows the card already reading "Find 3 letters and open the Sun Arch /
Letters 1/3" with the pill `✦  Bring a lost letter to the Sun Arch` — that
card only reads 1/3 after a place. **No code change and no guard** (brief step
4); the suite was not re-run because nothing in the tree changed (566 ran it
on this commit: 98 / 4,624 / 0, exit 0).

## 1. What O6 claimed (566, section 3.2 and 5)

Fresh fixture save, third person: S freed from the vines (Q + held E, card
"Carry the letter S to the Sun Arch / Letters 1/3", `rescue-grove-letter-s`,
rev 963). At the Sun Arch the pill read `Q  Stow the Leafwhisk  •  then
Click: place the letter S`. After `Q` and the stow caption the pill read
`✦  Bring a lost letter to the Sun Arch`; an `E` did nothing (the "S" no
longer beside the child; save had no `grove-letter-s` in `quest_items`).
566 guessed the letter had been "dropped" between the stow and the press, and
logged it as an observation, not a defect.

## 2. Reproduction by hand, run 1 (walk run)

Fixture `grove-567` loaded at (0, 32) yaw 0, rev 961; card "Find 3 letters and
open the Sun Arch / Letters 0/3", ✦16. Walked to the vines; the letter S is
in the vines at (-19, 9).

| # | stand / aim | pill or caption on screen | save after (slot) |
|---|---|---|---|
| 1 | (-17.41, 11.35) yaw 33.9 pitch -17.6, whisk out (Q) | `Q  Leafwhisk  •  then Click: free the letter S` | — |
| 2 | held `E` 0.9 s | S freed; card "Carry the letter S to the Sun Arch / Letters 1/3", carried S icon | slot 1 rev 969, story adds `rescue-grove-letter-s` |
| 3 | (0.33, 21.60) yaw 0.6 pitch -15.6, 3.6 m from the arch, whisk out | `Q  Stow the Leafwhisk  •  then Click: place the letter S` (`01`, `05`) | slot 1 rev 969 |
| 4 | real mouse LMB, whisk still out | whisk swing only; pill unchanged; nothing placed (`02`) | **unchanged** (rev 969 both slots, no `grove-letter-s`) |
| 5 | `Q` (stow) | caption "The Starbolt. Zap a sign, a friend or a crystal." covers the pill band; card and carried S unchanged (`03`) | unchanged |
| 6 | one `E` press (150 ms) | **S placed**: card "Find 3 letters and open the Sun Arch / Letters 1/3", first socket ring green with the S, carried icon gone, pill `✦  Bring a lost letter to the Sun Arch` (`04`) | **slot 0 rev 970, `quest_items` adds `grove-letter-s`** |

Ray at the arch stand (dev `inspect`, whisk out and again stowed):

```
hit=StaticBody3D
path=/root/SunbeamMeadow/@Node3D@3894/@Node3D@4831/QuestTarget/@StaticBody3D@4845
script=res://world/zap_target.gd layer=2 mask=0 shape=BoxShape3D
point=(0.863997, 2.044474, 18.65) normal=(0.0, 0.0, 1.0)
```

That is the Sun Arch quest target (the `target_zap` of the letters quest), not
another prop. `inspect` uses all layers, so when the reticle is off the arch it
shows the ground (`Walkable_col`, layer 5) — the click still resolves to the
arch because the pill names it (section 4).

## 3. Verdict and cause

**Verdict: O6 is not a real defect a player would hit. Nothing to fix.** The
letter places with the pill's own order (stow, then click) in one click; the
letter is never dropped or hidden by the stow.

Against the four causes the brief listed:

- **The stow putting the letter away:** no. `Q` calls `_switch_tool()`
  (`explorer.gd` 1616-1622), which only flips `using_whisk` and clears the
  pending press. Nothing in that path touches the quest's `carrying`; the
  carried S icon and the card "Carry the letter S" stay on screen through the
  stow (`03`, `23`).
- **The arch needing a different order:** no. Stow then click is the pill's
  order and it works (row 6 above; and again in run 2, section 4). A click
  with the whisk **out** only swings — the pill says so in its first line.
- **A ray hitting another prop:** no. The ray hits the arch `ZapTarget` (block
  above); and even with the reticle on the grass beside the arch the named
  click places (run 2).
- **A prompt naming the wrong thing:** no. Before the stow the pill names the
  stow and the letter; after the stow it names the click and the letter; after
  the place it is the empty-hand arch pill.

**What the 566 record actually saw.** In 566 the `E` was pressed and S was
placed; then the state was read:

1. `island_quest.gd 183-194`: once `carrying` is empty and the quest is not
   complete, `nearby_prompt()` returns `✦  Bring a lost letter to the Sun
   Arch`. That is the same pill as before any letter is carried; it is the
   post-place state, not a failed place. 566 read it as "the place did not
   take" and concluded the carrying slot had been cleared.
2. `AdventureSave.write()` (`world/adventure/adventure_save.gd` 212-216,
   396-397) writes revision N to `_slot_path(N % 2)`. The rescue (rev 969 in
   run 1; rev 963 in run 2) went to one slot, the place to the other (rev 970
   / rev 964). A check that reads only the slot that held the rescue's
   revision shows the state before the place, with `rescue-grove-letter-s`
   still the only grove flag and no `grove-letter-s` in `quest_items`.
3. 566's own still `docs/qa/566/stills/12-grove-arch-after-E.png` shows the
   card "Find 3 letters and open the Sun Arch / Letters 1/3". That card
   (`meadow.gd` guide) only reads 1/3 after a placed letter, and the "S" was
   no longer beside the child because it is in the first socket.

The ordered-letter rule and the named-target prompt were already covered by
`qa_523_grove_clarity` and `qa_552_d8_third_person_prompt` (green in the 566
suite); no guard is added here because no behaviour changed.

## 4. The on-pill play that works — run 2, clean S only, with a facing-away probe

Fresh fixture again (`grove-567`), rev 961. S freed at (-18.34, 9.54) yaw 76.6
pitch -16.9, Q then held `E` 0.9 s: card "Carry the letter S to the Sun Arch /
Letters 1/3"; save slot 1 rev 963 adds `rescue-grove-letter-s` (`29`).

| # | stand / aim | pill or caption | click | save after |
|---|---|---|---|---|
| 1 | (-3.72, 19.46) yaw -79.6 pitch -15.4, 4.0 m from the arch centre (0, 18), whisk out | `Q  Stow the Leafwhisk  •  then Click: place the letter S` (`22`) | — | slot 0 rev 962 / slot 1 rev 963 |
| 2 | `Q` | caption "The Starbolt. Zap a sign, a friend or a crystal." (`23`); when it clears: `Click  place the letter S in the Sun Arch` (`24`), reticle on the grass (inspect: `Walkable_col`, layer 5, point (-6.80, 17.75)) | — | unchanged |
| 3 | turned 180° to yaw 114.2, arch behind the child | pill **still** `Click  place the letter S in the Sun Arch` (`25`) | one real LMB | **nothing placed**: card still "Carry the letter S", carried icon still there (`26`); slots unchanged (962 / 963) |
| 4 | turned back to the arch, yaw -64.9 | `Click  place the letter S in the Sun Arch` (`27`) | one real LMB | **S placed**: card "Find 3 letters and open the Sun Arch / Letters 1/3", first socket green with S, carried icon gone, pill `✦  Bring a lost letter to the Sun Arch` (`28`); **slot 0 rev 964 adds `grove-letter-s`**; slot 1 stays rev 963 |

Row 4 is the on-pill play: stow, face the arch, click once — placed, with the
reticle not on the arch at all (the pill names the arch: `prompt_target =
target_zap` in `nearby_prompt`, resolved by `_named_target_ok`,
`explorer.gd` 1138-1151 and 1651-1685). Row 3 is a new observation (O8 below),
not O6: the click was sent with the child's back turned, and the pill was
still on screen.

## 5. Guard and suite

- **No code change** (`git diff eefafa4 -- godot/` is empty).
- **No guard added** (brief step 4: walker misread, no code change, no guard).
  No red→green numbers exist for this piece.
- **Suite not re-run**: the tree at start was `eefafa4`, and 566 ran the full
  suite there (`docs/qa/566/suite-summary.txt`): entries=98, pass-lines=4,624,
  fail-lines=0, exit=0, SUITE PASSED, tree=clean. This piece adds only
  `docs/qa/567-letter-place.md`, `docs/qa/567/` stills, reports and save
  snapshots, so those numbers still stand for the code.

## 6. The rest of the Grove, walked by hand (run 1)

All third person, sealed EXE, fixture `grove-567`. Positions are the child's
(`report`), yaw/pitch from the aim.

### 6.1 Letter U — the log lever

- Walked east to the lever at (24, 19). Report at (26.32, 18.60): the lever
  ring with the U on it ahead; the lever's oddity caption "Something under
  the ground just said my name. Politely, at least." covered the pill band at
  first; on turning to it the pill read `↓  Step on the wooden lever: free
  the letter U` (`08`).
- Walked onto the treadle at (24.14, 21.32) → **U freed**: card "Carry the
  letter U to the Sun Arch / Letters 2/3", carried U icon; slot 1 rev 971
  adds `rescue-grove-letter-u` (`09`).
- Carried U back to the Sun Arch. First click at (-1.80, 18.14) yaw 83.0
  (child facing west, **away** from the arch at (0, 18)): pill `Click  place
  the letter U in the Sun Arch`, reticle on the far grove; one real LMB did
  **nothing** (card still "Carry the letter U", saves unchanged) — the O8
  case. Turned to face the arch (yaw -83.3, 1.8 m from the centre): pill
  `Click  place   the letter U in the Sun Arch`; dev `inspect` there hit the arch pillar's
  `CameraOccluder` (`.../QuestTarget/@MeshInstance3D@4832/CameraOccluder`,
  script none, layer 128, ConcavePolygonShape3D, point (-1.383, 1.538, 18.15)),
  not the `ZapTarget` (`11`); one real LMB → **U placed**: card "Find 3
  letters and open the Sun Arch / Letters 2/3", second ring lit, pill `✦
  Bring a lost letter to the Sun Arch` (`12`); slot 0 rev 972 adds
  `grove-letter-u`. Standing that close under the arch the chase camera
  sat against the pillar and the pillar filled the view (`12`); the pill was
  readable and the click placed.

### 6.2 Letter N — the spring cap

- Walked to the mushroom ring at (3, -9) (reports (9.23, -6.75) then (3.92,
  -7.80)). Stood on the spring cap at (4.14, -7.76) (the cap is at (4.55,
  -7.65)). At the ring the oddity caption "The letter runs away. Letters are
  not supposed to have legs, or opinions." took the pill band (`13`).
- Two `Space` jumps on the cap → **N freed**: card "Carry the letter N to the
  Sun Arch / Letters 3/3", carried N icon; slot 1 rev 975 adds
  `rescue-grove-letter-n` (`14`). The pill text for the hop was not
  photographed by hand in this run (covered by the oddity caption); the text
  in code is `↑  Hop onto the spring cap: free the letter N` and 552's still
  `10-letter-n-spring-prompt.png` shows it.
- Carried N to the arch, stood at (-0.37, 13.49) yaw 172.7 facing it: pill
  `Click  place the letter N in the Sun Arch` (`15`); one real LMB → **N
  placed**: card "Find the Star Seed beyond the Sun Arch / Letters 3/3", the
  three rings S U N lit, caption "The grove is singing again! One Starberry is
  yours.", ✦17 (`16`); slot 1 rev 977, `quests` adds `grove-lost-letters`
  (complete). The Sun Arch opened (curtain down, the glade gate gone).

### 6.3 The glade and the Grove Star Seed on foot

- Walked through the opened Sun Arch into the glade. Card "Find the Star Seed
  beyond the Sun Arch / Letters 3/3" with its arrow. The Star Seed glows on
  the pedestal at (0, 7.4). **No prompt pill appears at the seed** (see O9).
- Stood at (-0.26, 10.10); aimed down at the seed. Dev `inspect`:

```
hit=StaticBody3D
path=/root/SunbeamMeadow/@Node3D@3894/@Node3D@4858/@Node3D@5188/@Node3D@5242/@Node3D@5245/@StaticBody3D@5252
script=res://world/zap_target.gd layer=2 mask=0 shape=BoxShape3D
point=(0.118392, 1.870784, 7.142594) normal=(0.0, 1.0, 0.0)
```

  (the Star Seed target; pitch -19.7, yaw 3.7, `18`).
- One real LMB → **Star Seed taken**: caption "You found the Star Seed! Take
  it through the meadow arch and plant it by the Star Tree.", card "Return
  through the Sunbeam Meadow arch / Letters 3/3", the pedestal empty (`19`);
  slot 0 rev 978 adds `star-shard`.

### 6.4 The Grove exit (there is no Grove → Falls arch)

- `content.json` `zones.grove.portals` has **one** entry:
  `{"to":"meadow","at":[0,-0.5307611216765369,46],"yaw":3.141592653589793,"title":"Sunbeam Meadow","color":16765286,"needs":""}`.
  There is no Grove → Falls arch in the build; the Grove's only arch is the
  Sunbeam Meadow arch at (0, 46). The "Grove → Falls arch" asked for in the
  brief does not exist, so the Grove → Sunbeam Meadow arch was walked instead.
- Walked south out through the Sun Arch (open) and down the south path to
  (-1.10, 40.06): the "Meadow" arch ahead, card "Return through the Sunbeam
  Meadow arch / Letters 3/3" (`20`). Walked into it → **arrived in Sunbeam
  Meadow** at (-25.76, -1.02, -13.74), card "SUNBEAM MEADOW / Plant the Star
  Seed at the Star Tree / Star Seed 1/1", ✦19, caption "You found the Star
  Seed! Take it through the meadow arch and plant it by the Star Tree."
  (`21`); slot 1 rev 979, zone `meadow`, `star-shard` still held.
- **Clip / camera slip / wrong prompt / repeatable stutter in the Grove: none
  seen.** The only camera note is the chase camera sitting against the Sun
  Arch pillar when standing 1.8 m from the arch centre (6.1); from 3.6–4.0 m
  in front the view is clean, and the camera did not go inside the pillar.

## 7. Observations (no defect, no fix)

- **O6 — refuted** (sections 2-3): the place works; 566 misread the
  post-place pill and the save slot.
- **O8 (new, minor prompt gap): the Sun Arch place pill is shown by distance
  only.** `island_quest.gd` 183-194 returns `Click  place the letter X in the
  Sun Arch` whenever a letter is carried, the whisk is stowed and the child
  is within 5.0 m of the arch target, whatever the child is facing. The click
  resolves to the arch only when the named-target test passes
  (`explorer.gd` 1651-1685): the arch within 5.0 m, the child facing within
  60° of the arch (`NAMED_CHILD_FACING_COS 0.5`, explorer.gd 119), the camera
  within 30° of it (`NAMED_PROMPT_COS 0.866`, explorer.gd 118) and in line of
  sight. Seen twice by hand: S at (-3.72, 19.46) yaw 114.2 (back turned),
  pill on screen, one click placed nothing (saves unchanged, `25`, `26`); U
  at (-1.80, 18.14) yaw 83.0 (back turned), same. Facing the arch, one click
  placed with the reticle on the grass beside it. Not fixed here: a player
  walking up to the arch faces it (60° is wide), the cost of the edge is one
  wasted click, and it is not O6. The owner may decide whether the pill
  should hide while the arch is behind the child.
- **O9: the Grove Star Seed has no prompt pill.** With `grove-lost-letters`
  complete `nearby_prompt()` returns `""` (`island_quest.gd` 165-166), and
  the Grove seed has no prompt of its own: standing 2.7 m from the glowing
  seed the pill band is empty; the card "Find the Star Seed beyond the Sun
  Arch" and its arrow point at it, and one click with the reticle on the seed
  takes it. 552's record listed a `Click` + star pill at the seed; not seen in
  11.94. Not a defect (no wrong prompt; the seed is named by the card and
  taken on one click), recorded because 552 and 11.94 differ.
- **O10: at the N site the oddity caption takes the pill band.** "The letter
  runs away. Letters are not supposed to have legs, or opinions." is shown
  when standing on the spring cap, so the hop pill is not visible for that
  moment; the jump still freed N. Not a defect (a caption, timed).
- **O11: chase camera at the arch pillar.** Standing 1.8 m from the arch
  centre (inside the arch) the camera sits hard against the east pillar and
  the pillar fills the view (`12`); the pill stays readable and the click
  placed. Outside 3.5 m the view is clean. No geometry clip seen.

## 8. Frames (`report` samples, `docs/qa/567/reports.txt`)

`report` prints instant values (fps, process ms for the frame, physics ms,
draw calls, objects) at the moment it runs; 88 samples in this scratch log
(meadow before the walk, run 1, run 2).

| run / zone | samples | fps | process ms | physics ms | draws | objects |
|---|---|---|---|---|---|---|
| run 1, Grove (entry → seed → exit) | 59 | 59.0–120.0 | 8.27–17.00 | 0.30–2.48 | 45–518 | 350–976 |
| run 1, Meadow (the two arrivals) | 9 | 60.0 | 16.50–16.79 | 0.82–1.65 | 108–874 | 274–1451 |
| run 2, Grove (S rescue → arch → place) | 20 | 60.0–61.0 | 16.51–16.81 | 0.38–2.56 | 81–498 | 346–919 |

- The 120.0 fps reads are five Grove samples where the view looked down or at
  a short draw list (45–54 draws, 8.3–8.4 ms process) — the same read-rate
  variation the 563-566 records note, not a dip.
- Two Grove samples read 59.0 fps: arrival stand (0, 27.26) with 444 draws,
  and the arch approach (0.33, 21.60) with 389 draws. All other Grove samples
  read 60.0–61.0 fps (16.5–17.0 ms).
- No repeatable stutter was seen in the Grove paths walked (the walk, the
  lever, the spring cap, the glade, the exit). A one-off spike cannot be
  ruled in or out from these discrete samples; no external frame-time capture
  was made.

## 9. What could not be proven

- **Stutter** beyond the hand feel and the 88 discrete `report` samples: no
  external frame-time capture was made, so a single dropped frame would not
  show.
- **The N hop pill by hand**: it was covered by the oddity caption when the
  jump was made (O10). N was freed by two jumps on the cap; the pill text is
  taken from the code and 552's still.
- **The 566 stale-slot read** is reconstructed from the code
  (`AdventureSave.write()` writes to slot `revision % 2`) and this piece's
  save observations; 566's own scratch files were not kept. 566's still
  `12-grove-arch-after-E.png` (card "Find 3 letters and open the Sun Arch /
  Letters 1/3") is the direct evidence that the place took.
- **Grove → Falls arch**: does not exist in 11.94 (`grove.portals` has only
  the meadow arch); nothing to walk there.
- **O9 and O8 in normal play**: both were seen by hand at chosen stands; how
  often a player meets O8 (turning the back inside 5 m) was not measured, and
  whether O9 should gain a pill is a design choice, not tested.
- **The glade walk and seed take** were done once by hand (run 1, after N
  completed the quest); the full fresh-save route through the whole island to
  the Grove was not walked (fixture save, as in 566).
- **Sound** was not heard (the "Following in the storm…" subtitle line was
  the only audio cue seen); gamepad, touch, ultrawide, other resolutions and
  other languages were not tested.

## 10. Stills (`docs/qa/567/stills/`, 29 PNGs, 1222x746)

| still | shows |
|---|---|
| `01-arch-whisk-out-pill.png` | run 1, (0.33, 21.60): pill `Q Stow the Leafwhisk • then Click: place the letter S`, card "Carry the letter S / Letters 1/3", carried S |
| `02-arch-whisk-click-no-place.png` | after a real LMB with the whisk out: whisk swing only, nothing placed |
| `03-arch-after-Q-stow-caption.png` | after Q: caption "The Starbolt. Zap a sign, a friend or a crystal.", card and carried S unchanged |
| `04-arch-after-E-placed.png` | after one E: card "Find 3 letters and open the Sun Arch / Letters 1/3", first socket green with S, pill `✦ Bring a lost letter to the Sun Arch` |
| `05-arch-inspect-target.png` | dev `inspect` at the arch: hit `QuestTarget/@StaticBody3D@4845`, `zap_target.gd`, layer 2, BoxShape3D, point (0.86, 2.04, 18.65) |
| `06-s-vines-pill.png` | the S in the vines, pill `Q Leafwhisk • then Click: free the letter S` |
| `07-s-freed.png` | after held E: S freed, card "Carry the letter S to the Sun Arch / Letters 1/3" |
| `08-u-lever-pill.png` | (26.32, 18.60): pill `↓ Step on the wooden lever: free the letter U` |
| `09-u-freed.png` | after stepping on the treadle (24.14, 21.32): card "Carry the letter U / Letters 2/3" |
| `10-arch-u-stowed-pill.png` | at the arch with U: card "Carry the letter U", caption "Leaves are just trees being dramatic about the weather." over the pill band |
| `11-arch-u-inspect-target.png` | dev `inspect` at the arch with U from the pillar-side stand: hit the pillar's `CameraOccluder` (layer 128), not the `ZapTarget`; the named click still placed |
| `12-arch-u-placed.png` | after the facing-arch click: U placed, card "Find 3 letters / Letters 2/3", pill `✦ Bring a lost letter to the Sun Arch`; camera against the arch pillar |
| `13-n-cap-oddity-caption.png` | the spring cap at the N ring: oddity caption "The letter runs away. Letters are not supposed to have legs, or opinions." over the pill band |
| `14-n-freed.png` | after two jumps on the cap: card "Carry the letter N / Letters 3/3" |
| `15-arch-n-pill.png` | (-0.37, 13.49): pill `Click place the letter N in the Sun Arch` |
| `16-word-sun-glade-open.png` | after N placed: card "Find the Star Seed beyond the Sun Arch / Letters 3/3", rings S U N lit, caption "The grove is singing again! One Starberry is yours." |
| `17-glade-seed.png` | the glade: the Star Seed glowing on the pedestal at (0, 7.4), no pill |
| `18-seed-inspect-target.png` | dev `inspect` on the seed: `StaticBody3D@5252`, `zap_target.gd`, layer 2, point (0.118, 1.871, 7.143) |
| `19-seed-taken.png` | after one LMB: caption "You found the Star Seed!…", card "Return through the Sunbeam Meadow arch / Letters 3/3", pedestal empty |
| `20-meadow-arch-ahead.png` | (-1.10, 40.06): the "Meadow" arch ahead, card "Return through the Sunbeam Meadow arch" |
| `21-arrive-meadow.png` | arrived in Sunbeam Meadow (-25.76, -1.02, -13.74): card "Plant the Star Seed at the Star Tree / Star Seed 1/1", ✦19 |
| `22-fresh2-arch-whisk-out-pill.png` | run 2, (-3.72, 19.46): pill `Q Stow the Leafwhisk • then Click: place the letter S` |
| `23-fresh2-after-Q-caption.png` | after Q: caption "The Starbolt…" |
| `24-fresh2-stowed-pill-S.png` | after the caption cleared: pill `Click place the letter S in the Sun Arch` (reticle on the grass) |
| `25-fresh2-facing-away-pill.png` | turned 180° (yaw 114.2), arch behind: pill still `Click place the letter S in the Sun Arch` |
| `26-fresh2-facing-away-click-nothing.png` | after one LMB facing away: card still "Carry the letter S", carried icon still there, nothing placed |
| `27-fresh2-facing-arch.png` | turned back to the arch: pill `Click place the letter S in the Sun Arch` |
| `28-fresh2-after-one-click-placed-S.png` | after one LMB: S placed, card "Find 3 letters and open the Sun Arch / Letters 1/3", first socket green with S, pill `✦ Bring a lost letter to the Sun Arch` |
| `29-fresh2-s-freed.png` | run 2: S freed at the vines, card "Carry the letter S to the Sun Arch / Letters 1/3" |
