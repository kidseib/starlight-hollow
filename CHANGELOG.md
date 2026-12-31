# Changelog

Child-visible changes, newest first. Development detail lives in
`docs/iterations/` (iteration 34 onward) and `DEVELOPMENT_LOG.md` + `docs/ITERATIONS.md`
(iterations 1–33, kept as the archive).

Release notes for every build are generated from this file by
`scripts/release-notes.mjs`, so a feature commit should add its entry under
`## Unreleased` while the work is fresh.

> The file was restructured in iteration 34 (0.1.5-beta.5): the long-form 0.1.x
> entries remain verbatim on each release page and in git history at tag
> `v0.1.5-beta.3`. New entries stay short and player-facing.

## Unreleased

- **The Whispering Words glade is more open, with less clutter along the way and around the story stops.** The dark rocks, extra straw clumps, bushes and orb lanterns no longer crowd the lane or glade; the stone trail and the single string of bunting stay, and every story stop has open ground around it, so the theatre arch and stage read clearly when you arrive.
- **Pattern Peaks has a clear path to the spire and less clutter along the way.** The arrival lane is open from the first step: the small pink crystal spikes and loose ground clutter no longer crowd it, and the eight pink star crystals are bigger and stand to the sides and outer edges, so the spire is the one landmark ahead.
- **The Grove stone stand's lit ring is a warm gold glow at night, and the ring rests on a stone base ring and two small stone posts.** The ring used to go flat white at night and hang in the air; now it has a bright top and a softer edge, and you can see what holds it up.
- **The Grove's stone table stand has a wide gold ring that hangs above the child's head, and you can see it as soon as you arrive in the Grove.** Push the rolling stone to the ring: the ring lights up, the gate opens and the stone settles in the table. The ring is wide and sits high enough that the child can stand at the hold ring under it without it touching her, and it clears the rails and the far end stop. One tree on the right of the arrival view moved a step aside so the ring shows from where you start. The ring is still a light with no collider, so a jump can pass through it.
- **Closing the game right after the stone settles no longer loses the seat.** If the window is closed, the developer console quits, or the game closes through its own close path within 1.5 s of seating the stone, the saved seat is written before the game exits.
- **Moss has a little keeper beside the story lantern in the Meadow, Grove and Hollow.** A small moss-cloaked lantern-keeper stands beside the lantern in all three places where she speaks, off the path and facing you as you arrive, with a drooping leaf hood, a gold star, a cream face and a warm paper lantern held at her chest. She sways slowly and breathes a little; she is only a presence and adds no prompt, collider, light or new voice.
- **The two paper boats are real folded paper boats now.** The Words paper boat has a folded hull with pointed ends, a creased sail with a little wish written on it, a mast stub and a tiny hanging lantern; the Moon Paper Boat in the Hollow is the same shape in cool moonlit paper with a pale rim.
- **The Cove is now a real coast.** Bright shallow turquoise water and a pale foam line ring the Cove where the ground meets the sea, with a timber jetty on the north shore, a rowboat pulled up and a row of net poles beside the lighthouse, and rock shelves, sea rocks, driftwood, kelp and shells along the shore. The lighthouse stays where it was and stays the tallest thing.
- **The Grove's far pickup is clear and its trees and clouds are back.** A tree no longer stands beside the far Grove pickup, and the Grove's random trees, far hills and clouds return to their old places while the storybook shrine, violet storycaps and mossy edge stones stay.
- **The Grove has its own storybook landmark.** A giant open storybook with a tall quill stands on a mossy dais in the open glade beside the arrival path, with big violet storycap mushrooms around it and the pale path blocks turned deep moss-green stone. The little repeated red-cap mushrooms and petal scatter are left out of the Grove, so the Grove reads as its own storybook place instead of another green field.
- **The bridge entrance has one pair of lantern posts, not two.** The old extra pair beside the new posts is gone, so two tall lit posts and a line of flags mark one doorway onto the bridge. The stone bridge also draws with about a third fewer triangles.
- **The bridge is a place to cross, not just a way through.** Two tall lantern posts and a line of flags mark the near bank, with a stone step onto the deck. The stone sides are now open rails, so you see the water below as you cross. The far gate is taller, with bigger flags and a bright orb, so you know where the bridge takes you.
- **The market looks ready to buy from, the arch sign is clearer, and the far lantern is a solid glowing tower.** The stalls have striped cloth fronts, trays of produce on the counters, baskets at their feet and cloth and lanterns hanging from the eaves. A worn path leads through the square, and the bell is a proper bronze bell. The sign over the arch keeps the same words and is bigger and easier to read. The tall lantern in the Words glade now has a clear glowing top and a strong base instead of a pale, vague column.
- **The market looks like a market and the bridge invites you across.** All four stalls have cloth fronts and trays of colourful produce; a tall striped canopy marks the middle with swaying lanterns, fruit and cloth strips. The pond bridge now has a full pale stone deck with rails and ramps, lamps at its entry, a bright banner and flags on the far gate, and red chevrons on the deck pointing across. One lamp no longer stands in front of the bridge.
- **A line that comes late still shows at once.** When someone speaks after the picture has already been drawn, the words and their box now appear together, at the right size, and the little prompt stays out of their band.
- **An empty line takes no room.** A line with nothing in it no longer leaves an empty box on the screen, so the prompt comes back at once instead of waiting behind nothing.
- **The pad's B closes the Codex.** B closes the book the same way it closes every other panel, and your hand goes back to the child. Escape, C and the Close button still work.
- **Build 11.56 is the first build with these three fixes.**
- **Build 11.55 is the first build where you walk up to the mill gate, and the edge of the Falls and the Cove holds at every angle.**
- **The edge holds whichever way you walk at it.** The invisible edge under the lip of the Falls and of the Cove now reaches far below the ground all the way round, so there is no gap at its base at any point. Nothing new is drawn: the edge still looks like the ground ending.
- **You can walk up to the mill gate.** The little plank ramp by the mill used to start a step above the ground, so you had to jump onto it. It now meets the grass at its foot and the deck at its top, so you walk up to the gate, and through it when the gate is open.
- **The edge of the Falls and the Cove holds all the way round.** Under the low shelf at the Falls, the invisible edge had a hand's width of daylight at its base. It now reaches well below the ground, so there is nowhere to slip under it. Nothing new is drawn.
- **The mill gate has to be opened, not jumped.** The gate by the mill wheel is as tall as its frame now, so you cannot hop over it or float past it while it is shut. Open the handle and you walk through.
- **You cannot walk off the edge of the Falls or the Cove.** The ground stops where it looks like it stops: at the lip, a jump and a sail hold you on the walkable ground instead of dropping you and snapping you back to the start. Nothing new is drawn — the edge looks the same.
- **You can float down on a paper sail.** Jump, then keep holding the jump button: a little paper-boat sail opens in your free hand, you lean into the drift, and you come down slowly instead of falling. A gentle press steers you where you want to go, sharper in the air than on the ground. The first time you have room to try it, one short line tells you. The sail closes the moment you touch the ground.
- **There is a small thing to find in every place.** Hold your hand on it for a moment and it lifts, with a warm glow that climbs while you hold it, a soft chime, and a little burst of light. A stone with a hole behind a rock in the Meadow, a honey drop behind a crate at the market, a tin bell at a cairn on the Peaks, a paper bird under a leaning board in the Words, sea glass in a stone pool on the Cove shore, and a wind shell on a Falls ledge you can only reach by floating down on your sail. Six things, no counter and no list: a child who finds none still finishes the game.
- **Build 11.54 is the first build with the sail and the six things to find.**
- **The market looks like a market.** The three stalls now carry cloth awnings and cloth over their counters, with goods set out along the front, and a small brass bell on its own frame rings once as you walk into the square. A barrel and a stack of crates stand beside the counters.
- **The far bank of the bridge has something to walk to.** A pale stone gate with a lit lantern under its lintel stands across the bridge, so the way over leads to a warm doorway instead of a hedge.
- **There is a cloth bundle on a bench in the Meadow.** Hold your hand on it and it lifts, with a warm glow that climbs as you hold; it stays found when you come back.
- **The touch hint shows up when it should.** With spoken captions turned off, the little line that tells you what you can hold could stay hidden behind a caption that was never drawn; it now appears with the thing it names.
- **Build 11.53 is the first build with all of this.**

- **Build 11.52 takes a half-second freeze out of the Words glade.** Walking south-east across the glade and turning back toward the middle used to stop the picture for about half a second, once, while the far view was drawn for the first time. That view is now drawn while the glade loads, where you cannot see it, so the walk runs without the freeze. Entering the glade for the first time takes about half a second longer.
- **Build 11.52 is the first build with that fix in it.**

- **Build 11.51 plays exactly like 11.50.** Nothing a child sees, hears or presses is different: no screen, no line, no sound, no control and no save changed in this build. Only the test tools inside the project grew, and those do not ship to a player.
- **Build 11.51 is the first build with no player-facing change in it.**

- **The puzzle-help choice is four rows you can see at once.** The grown-up corner used to hide the values in a little list that opened on top of itself; now Auto, Gentle, Normal and Stretch stand as four rows. The d-pad walks them, A chooses, and a thumb taps one.
- **The keys screen lets you out with B.** Choose a key and change your mind: B stops the wait, the old key stays, and nothing is bound. B again closes the screen and puts you back on the button that opened it, so a player with a pad and no keyboard is never stuck.
- **Build 11.50 is the first build with both of these.**

- **The market stands in the open now.** The stalls moved out from behind the Star Tree and their counters face the path, so from the path you see three counters with goods on them and the tree frames the left of the square instead of hiding it. The pennants and the warm pool moved with them.
- **There is something to find past the pond bridge.** A small paper lantern on the far bank lights when you point at it, and it stays lit when you come back another day.
- **The square has a voice.** A soft bell rings once as you walk into the market. It does not repeat while you stand there.
- **Build 11.49 is the first build with all of this.** It is also the first build where both paper lanterns are made by the same builder, so a change to one is a change to the other.

- **Evening light has a second colour.** The warm sun still lights everything it can see, and the sides it cannot see now take a soft cool blue-green instead of turning muddy brown. The greens read greener, the cream stone and the lantern glow stay warm, and the pink evening sky is unchanged. Every island is a little richer: the Words glade alone shows seven more distinct colours in the same frame.
- **Build 11.48 is the first build with the new evening light**, and with the paved way into Tallybrook Falls, the flagstone walk in, the re-stoned shelf, the extra blooms in the Words glade and the soft cool fill.

- The half-second freeze on the first camera turn is gone. Nothing on screen moves differently: the game now draws the small glowing sprites it was going to show during the opening cover, so the turn no longer waits for them.
- Build 11.47 is the first build with that fix in it.
- **The opening hands you the controls sooner.** The game used to wait until the world had finished drawing before it let you move; now you move first and the last pictures finish a moment later.
- **The game starts at the same speed on a busy computer.** The opening no longer waits for the world to finish drawing before it hands you the controls: you get them first, and the last pictures finish a moment later. On a quiet machine you control the child about three quarters of a second sooner than before.
- **The lantern no longer stutters when it catches.** The warm pool of light is ready before you light it, so the moment of the relight runs at the same speed as the rest of the game.
- **Moss sounds like Moss.** The keeper now has her own voice, warm and a little worried, separate from the narrator. Nothing else about her lines changed.
- **A lit lantern now shows you its light.** When a lantern catches, its glow swells and a warm pool of light spreads across the ground around it over about a second, then settles. The night behind it pulls back as before.
- **The game hands you control in about seven seconds.** The black opening still shows wind and one star and Moss still tells you the lanterns are going out, but the world behind the cover now warms only the few hidden props near the spawn, so the picture is ready while the star is still up. The opening's lines also show as text over the black, the Hollow's keeper says one line as you leave, and every spoken line now has its text on screen.
- **The game now says what is wrong, in three short lines.** The black opening plays wind and one star, Moss tells you the lanterns are going out and the way north is shut, and you have the controls while he finishes the job. No menu, no card to dismiss.
- **One dark lantern in every zone, and its light opens the next way.** Walk out of a zone's path and a standing lantern waits, unlit. Aim at it and hold the zap until it catches: the night thins a little, the hum under the wind stops, the zone's keeper says one short line, and the next zone's arch in the Meadow opens. Leaving a lit zone for the first time earns one more line.
- **The way into Tallybrook Falls is paved.** A landing of worn flagstones now lies either side of the worn way where it opens into the middle of the island, so the walk in leads your eye up to the steps. It is 54 flags in one batched draw (the Falls dress is 8 draws and 532 pieces now), with no collider, and nothing on a leaf pad's bed: 0 dress vertices stand inside 1.6 m of any bed. The zone's look score moved 0.130 to 0.135 with the colour count held at 112, and the frame with the whole dress shown costs 12.55-12.76 ms (78.4-79.7 fps). Three other ideas (a reed belt, a stone face on the bank, rush stands) were tried, measured and taken out again because they did not earn their cost.
- **The two leaf pads beside the stone shelf now put you on top by themselves.** Stand on either one, touch nothing, and the bounce comes down on the shelf's flat top, close to its middle. The throw is a little lower and flatter than before, so it still goes about a metre over any jump. If you hold jump on the way up, it still lands you there.
- **The islands are dressed.** Tallybrook Falls has grass drifts, leafy clumps, boulders and a kerb of set stones along the worn way; the Peaks has its own field dressing; the Words glade has straw tussocks and coral bushes down both sides of the path. Each zone's dress is a handful of batched draws (7 in the Falls, 8 in the Words) with no colliders and nothing planted on a leaf pad's bed or on the walking line.
- **Two new ways to move, in the Falls.** A springy leaf pad throws you about 5 m up — higher than any jump — with a squash-and-pop, a boing and a ring of leaf bits; three of them stand by the stone shelf, and the two beside it put you on top without the climb. A column of swirling air and rising leaves lifts your glide, so you climb instead of sinking, up to a stone perch you cannot reach any other way. Run speed, jump height and the glide are unchanged.

- **You can see the explorer now.** The game starts behind a chase camera that shows the whole child — cape, arms and hair — and the body runs, jumps, glides, catches the Falls ledge and pulls up. Press **V**, the pad's **RB**, the Comfort screen's **View** button or the touch **◉** to switch between the wide view and the old first-person eye; first person keeps the Starbolt in hand. Jump, glide and ledge numbers did not change.
- **The Meadow's path now answers you.** Dim gold embers float over the worn stones; run over one and it wakes with a rising note, and lighting the whole line makes the beacon flare and send a ring up its post. The line dims by itself after ten seconds, so you can run it again. The path also bends around the pond now instead of running into the water. Chapter 1 and chapter 2 are unchanged.
- **The arch now ends the run on a want, and the Grove answers it.** Finish the worn line and the beacon sends a gold hoop of light through the gate; it settles upright on the Grove side with a lamp on the grass and a low three-note call, visible from where you stand. Walk through the arch and the same hoop is waiting where you land; walk to it and it swells and chimes. No prompt, no card, no new key. Chapter 1 and chapter 2 are unchanged.

- **The Meadow now tells you where to go.** A tall brass beacon with a breathing amber light stands on the Grove arch and is visible from the spawn gate, a worn path of flat stones runs from the gate straight to it, and the view opens up at a late crest on the walk. The path reads from a child's eye height; you can see the light the whole way. Chapter 1's route and chapter 2's beat are unchanged.

- **Chapter 2 is no longer a second zap.** The little return lantern now breathes as you approach, wants a *held* hand rather than a tap, brightens while you hold it, and then sends its flame across eighty metres to wake the first sleeper where it lands. Chapter 1 is untouched.

- **11.22 retires the draw-attribution hunt.** Cold runs span a 12,594–17,418 ms veil (1.38×), and the two runs with a group hidden printed no confirmation the switch applied, so no group was attributed; the line of attack is retired rather than given another cut. A run with a warm AMD driver cache measured 5,439 ms and a 14.68 ms, zero-over-budget frame with no `golden_bud` spike — not a cold start, but the first lever to move both numbers, so the next pass controls that cache deliberately. Added `--qa-hide=<group>` and `QA_SHOT_DIR` for re-runnable measurement, plus the missing veil/control stills (`screenshots/veil.png`, `control.png`). The chapter 2 want-chain was not attempted: a spoken ask needs baked clips this machine cannot record; its scope is in the note. Gate unchanged and red (2,500 / 22,000). Automated evidence only.

- **11.23 shares the Meadow's primitives and lowers the handoff gate to what a child would accept.** The inventory found 1,722 mesh instances owning 1,589 separate mesh resources (530 spheres, 285 cylinders); `Scenery` now shares primitives by parameter, so there are **867**. The look is unchanged (same camera still, only particle phase differs), and so is the wait: veil **12,594 / 12,731 ms** and press-to-control **34,732 / 34,863 ms** against 11.22b's 12,595 / 12,744 and 34,765 / 34,927 — no measured change, reported as such. Materials were counted (575 for 264 colours) but deliberately not shared, because several systems mutate a material after receiving it. `golden_bud` is unchanged at **137.50 / 142.54 ms**, two frames each. `WARMUP_BUDGET_MS` is now **2,500** and `CONTROL_BUDGET_MS` **22,000**, so both cold runs fail the handoff check on purpose. Payoff **17.47 ms**, 23/23. Next lever is draw calls (1,722 per warm frame), not resource count. Automated evidence only.

- **11.22b shortens the wait before play and makes it a gate.** The near-black veil after the cinematic was 14.6 s and nothing measured it; it is **12.6 s** now, and pressing Play reaches control in **34.8 s** instead of 36.7 s. Deleted: the golden-bud orbit and pitch sweep (56 frames that never moved the stall they targeted), the crown and Star-Tree warm frames, and the particle-burst warm; cut: the pose ring to two sides and the path sweep to 12 frames; vsync is off during the covered warm. A 160×90 offscreen viewport was tried and rejected with numbers (22.4 s, worse). The rest is the Meadow's own first-draw GPU cost and needs fewer merged meshes, not a scheduler trick. A warm shader cache already brings it to 9.6 s. The first-five probe now records and gates the veil (`WARMUP_BUDGET_MS = 13000`) and press-to-control (`CONTROL_BUDGET_MS = 35000`), so a regression fails a run. Cold first five **137.98 / 140.02 ms**, two `golden_bud` frames each, **47/47 checks** (the new handoff check included), 0 failures, 0 soft locks, `performance_pass: false`; payoff **17.50 / 16.46 ms**, 23/23. The record's `beat_stage_max_ms` is now the per-stage map its name promised. No content, caption or save change. Automated evidence only.
- **11.22 removes the lantern’s 600 ms reveal freeze and narrows the golden-bud stall.** The payoff was music synthesis, not rendering: the zone change built a 19.2 s theme and a 7 s ambience in GDScript on the reveal frame (583.8 ms measured). Both are now prewarmed behind the first-view veil and cached, so the payoff measures 17.95 / 17.08 ms with 23/23 checks. The prewarm runs after one frame so the veil has painted, and only `wishing-lights` is prewarmed (all three zones cost ~2 s of handoff). The hidden warmup now prints its own cost: 13.9–15.6 s. The lit materials and the Words plinth are also created before the reveal. `golden_bud` stays red at 143.17 / 127.11 ms even with the Star Tree model, crown orb and HUD hidden, and script on the frame is under 2 ms. `Performance.TIME_PROCESS` was found to lag several frames, so earlier attributions from it are withdrawn. Cold first-five 46/46 checks, 0 failures, 0 soft locks, `performance_pass: false` in both. The probe's beat list now covers `mossy_vines` and `second_pass_bud` after the audit found a 77/49 ms rescue pair reported as a pass; that pair is open and undiagnosed. Suite 48/48. Dev stamp: the opening performance gate still fails. Automated evidence only.

- **The two cold-start opening stalls are now measured, and both remain red.**
  The packaged first-five spike records **15.99 ms process**, **5.53 ms physics**
  and **329 draws**; a contradictory **365.53 ms** deferred process sample
  follows. Two cold runs measured **143.85 ms** and **136.70 ms**. The lit payoff measured **578.25
  ms** and **595.74 ms** cold, with only 121 ms of setup and 9 ms of process
  time; a supported plinth/sky warmup lowered the first run from 602.29 ms. The
  opening probe is now **23 checks / 1 failure**. Neither stall is fixed; the
  gate was not relaxed. The unproven sky-only warmup and unrelated lesson cache
  were removed, a cold +5 s hand-off still now shows the exact caption, and the
  full suite passed 48/48. Automated evidence only; no human or child playtest.

- **The opening lantern is centred at spawn, and the next want survives the
  payoff.** The first view now aims at the Starlight Lantern body instead of the
  clipped sky corner; its destination reads at **(616,323)** in 1280×720, with
  Grove and Words still on **`(362,97)`** and **`(362,98)`**. At payoff +5 s the
  existing next-want line is protected from ambient quips for **12 s**, two
  sleeping return lanterns are visible in the same sky, and Honey turns toward
  the Words arch. A cold harness confirms the exact caption and a next-want
  point on camera; the new payoff frame probe currently fails at **728.0 ms**
  (renderer-side), and the separate `golden_bud` stall remains. Automated
  evidence only; no human or child playtest.

- **The opening now has a destination.** A huge dark sky lantern hangs over the
  Words glade with a long gold shaft that is visible from the first second of
  control and stays on the horizon through Meadow, Grove and Words. Honey asks
  the child to find its little star wick in the Grove storybook; her line
  changes while the wick is carried and again at the Words plinth. Lighting the
  lantern is permanent: the sky lantern, halo and beam stay awake, a warm chime
  and music lift mark the arrival, and Honey ends on the other sleeping
  lanterns. The opening HUD objective card is hidden, all 14 opening stations
  demonstrate with a warm prop instead of a lesson prompt, and the old “Zap a
  sign” reminder is gone. A cold-start harness from a new save walks the real
  route with injected input and no teleports: **88.9 s**, **12 interactions**,
  **8.1 interactions/min**, destination on screen at spawn, one third and two
  thirds, payoff saved and reloadable. Stills in `docs/screenshots/11.19-before/`
  and `11.19-after/`. Automated evidence only; no human or child playtest.

- **Lantern Hollow is now a full final chapter, and the festival has a last key.** Four new station lessons (lantern pattern, four-wish carry, moon word, two-plus-one lantern count), two new staged puzzles (the Bell Choir and the Moth Word), two new finds (the Wishing Starwell and the Moon Paper Boat) and a spoken Moon Observatory wonder; 19 baked Kokoro lines. The three festival bells now send the child to the lantern pattern, and the wish stays dark until it is solved, so the new lesson is part of the chapter rather than a side stop. The lantern rows, bell posts, moth and both finds are authored code props. Counts are **33 stations / 29 physical**, and **20 staged: 11 body-verb, 3 page, 1 rhythm, 5 Falls crossing**; nine quiz-shaped stops of 53. The packaged Hollow finale walks the real Meadow arch, lights the welcome lantern, rings all three bells, steps the lantern pattern, completes the wish, reloads with no second wish and opens the celebration book (**39/39**); the Grove/Peaks route earns both resident beats (**32/32**), the first-five gate is **46/46 at 146.0 fps**, the suite is **41/41** and the parse gate is **152 scripts**. Small and completed 11.16-era saves both load without inventing Hollow progress or paying again; the known one-key `words-cat` count is documented. Stamp `builds/2026-12-07_0549_11.17-final/`. Automated evidence only.

- **Seven character beats are now in the world, and only nine quiz-shaped learning stops remain.** Bramble Puff's Quiet Dell in Letterleaf Grove and Snow Puff's Warm Spot on Pattern Peaks are authored walk-up-and-zap beats in each resident's own corner, with baked lines, one Story page each, a persistent warm/steam change and one payout only. That completes the shipped character-beat inventory at 7/7. Separately, 8 of the remaining 12 station rows became body verbs: the Peaks patterns and shape pick and Storysong Glade's sound, rhyme, syllable and word-building rows now carry or step; the four demonstrated memory rows keep their answer cards because a labelled choice would destroy the memory objective. Nine staged rows also converted, leaving **25 physical / 4 quiz stations** and **13 physical / 5 quiz staged rows** — nine quiz-shaped stops of 47 in total. The five survivors are the Falls rising-bridge family, where the answer row raises the authored crossing. All teaching content, prompts, hints, signs, rewards, ids and saves are unchanged. Before/after stills are in `docs/screenshots/11.16-character/`, and the inventory reasons are in `docs/education-inventory.md`. Automated evidence only.

- **Two more placeholder landmarks are now authored set pieces.** Lantern Hollow's moon is no longer a flat disc inside a plain ring: it sits in a stone observatory with a carved base, eight orbit piers, a full ring of carved blocks, lanterns and a finial, while the glow and seven orbiters still turn. Every island portal is now a timber arch with a sun-medallion keystone, leaf brackets, hanging lanterns and planters instead of the old procedural vault. Both are original Blender models (seven material surfaces for the moon face, six for the arch), credited in `docs/ASSET_CREDITS.md` and pre-warmed under the loading veil. The portal arch moves W-09 to **6/10**; the moon is a bonus sixth landmark kind outside the recorded ten. Before/after stills and the W-09 smoke/capture are in `docs/screenshots/11.15-w09/` and `docs/qa/11.15-w09/`. Automated evidence only.

- **Tallybrook Falls and Pebblecount Cove now teach by carrying and stepping, not tapping a row of cards.** Ten existing stations were converted to the shared physical bodies: Falls counting, addition, more and subtraction are carry-and-place; Falls number order is four step pads; Cove counting, addition, take-away, matching and more are carry-and-place. The teaching content, spoken prompts, signs, rewards, ids and saves are unchanged, and the total is now 12 quiz-shaped / 17 physical stations. `cove-memory` stays a row because its objective is remembering a demonstrated sequence. Each zone also has a post-star return beat: Wick's test flight and Admiral Pinch's review stand appear only on a later visit, move the resident there, and pay one Story page; both beats are voiced, and both models are drawn once under the loading veil. Before/after stills and the QA logs are in `docs/screenshots/11.15-zone-lift/` and `docs/qa/11.15-zone-lift/`. Automated evidence only.

- **The first cold launch no longer hitches on the opening marker or the Grove trail.** A true cold launch (Godot shader cache and AMD OpenGL driver cache cleared) used to compile the opening marker on its first close view and the Grove trail on the frame it appeared, producing 129–150 ms frames. Those views, plus Honey's nest and the shape signpost, are now drawn under the existing loading veil. Three stored cold runs on the final build report 46/46 checks, 0 failures, **0 frames over 22.2 ms**, max 13.12–15.14 ms; the 17 s beat measured 13.12 ms. Gameplay and visuals are unchanged. Automated evidence only; no human or controller review.

- **The four first-use story beats no longer hitch.** The golden bud's burst,
the gate bloom, the lesson's answer sparkle and its feedback tones are built
once at load and reused; the Meadow's voice lines are decoded at boot; the
warmup now stops every one-shot before the veil lifts and draws every HUD
glyph at its real size, and it warms the up-look at the bud from eye height.
Gameplay, copy and visuals are unchanged. Four packaged runs of the first-five
route (each also walking back over the bud and replaying the ring) report
46/46 checks, 0 failures, 0 teleports, 0 fallbacks, 128.9–131.6 fps mean, p95
11.67–12.12 ms and **0 frames over 22.2 ms**; the worst gated beat frame is the
second-pass ring at 13.99 ms, golden bud at 13.24 ms, arch at 10.61 ms, lesson
arrival at 12.09 ms and lesson solve at 9.76 ms. The third audit caught the
previous build still stalling 133.79 ms at the golden bud because the HUD glyph
warm was gated behind `explorer.active`; the warm now paints above that guard
and covers `☀◎Ⅱ`. A seven-stage beat gate fails any run where one of those
crosses 22.2 ms. Full headless suite: 34 scripts, no failing script.

## The Starbolt matches the Leafwhisk — 7 December 2026 (godot-development)

**The first tool you hold no longer looks like a toy next to the second one.** No new tag.

- Run `builds/2026-12-06_1714_e3e5f40/StarlightHollow.exe` (212,183,128 bytes, SHA-256 `4e151e6d…b261a6`, `godot-alpha.11.3`). No installer or account.
- The Starbolt was **too small**. Camera projection put it at roughly 18% of screen height while the Leafwhisk's drawn body covered about 35%; it is now scaled from 0.48 to 0.64 and held slightly closer (about 26%), so both tools read at the same visual weight and the Leafwhisk is still the larger, two-handed one.
- The packaged first-five route was driven three times end to end: **46 checks, 0 failures, 0 soft locks, 0 teleports** each, **139–140 fps mean, p95 10.88–10.96 ms, worst frame 13.33–15.34 ms**. Only 7–44 frames out of ~5,500 (0.1–0.8%) cross 12 ms, at most one crosses 15 ms, and **none crosses the 22.2 ms budget**, so there is no hitch at a story beat or on a cadence in those runs. One later run of the same exe on a loaded host hit a single 141.78 ms frame at the golden bud; that beat is recorded open, and the route now counts over-12, over-15 and over-budget frames and fails above three over budget.
- Automated evidence only: no human, child, controller or touch review.

## Packaged first-five route and frame floor — 6 December 2026 (godot-development)

**The first five minutes now have a packaged proof, and the success-frame stalls are gone.** No new tag.

- Run `builds/2026-12-06_2025_e010c53/StarlightHollow.exe` (212,182,264 bytes, SHA-256 `5ad422c6…18a30`, `godot-alpha.11.3`, built 20:46 UTC). It needs no installer or account.
- The EXE itself drove the real route with a real Play click from title through the cold open, control, walking, zapping, the Meadow physical colour lesson, its replay ring and a disk save/reload: **46 checks, 0 failures, 0 soft locks**, **0 look / 0 move fallbacks**. Cold-open lines and cues, walking onto both answer stones, first/practice/replay lesson states, unchanged reward counts, the applied save and reloaded solved state all passed.
- The no-QA-prewarm interaction slice measures **140.1 fps mean, 7.14 ms mean, 6.94 ms median, 10.61 ms p95, 11.23 ms p99, 14.15 ms worst (70.7 fps)** over 5,461 frames / 38.974 s, with 195 mean / 1,044 max draws. The explicit save/reload transition is 47 ms and reported separately.
- Fixed the real stalls: the first celebration was compiling a fresh GPU particle pipeline (130–150 ms), the solve bell was regenerating 12,480 samples in GDScript (47 ms), and the narration diagnostic log reopened its file for every line. The celebration is now one persistent CPU emitter, the bell is generated once per process, and the log keeps one append-only handle.
- A covered **product** first-view warmup now runs after the cold open and before control, then restores hidden/visible state and the player camera. The final proof disables the QA visual warmup, so it no longer depends on a benchmark-only path.
- This is automated evidence. No human, child, controller, touch or broad-hardware validation was done, and the 45 fps floor is not claimed for every machine.

## Packaged Windows handoff — 6 December 2026 (godot-development)

**There is a Windows build to hand over today.** No new tag.

- Run `builds/2026-12-06_1848_0fdad48/StarlightHollow.exe` (212,152,320 bytes, SHA-256 `ea331111…d3e9cd`). It boots into the cold open and the first meadow, with no installer or account.
- The first-use file-load hitch is fixed: the exported PCK now carries an explicit 118-clip opening/Honey manifest, proven cached at boot, so the opening and Honey's first guidance no longer load a voice resource mid-scene. The former 146.85 ms sample was a cinematic cue; the cinematic playback path was not re-measured and is not claimed smooth.
- Packaged gameplay at 1920×1010 measures **76.0 fps mean, 13.16 ms mean, 14.29 ms p95, 23.99 ms worst (41.7 fps)** with 976 draws and 124.5 MB video. The 45 fps worst-frame floor is not fully met; the remaining 22–24 ms spike also appears with Dummy audio and is open work.
- The first five minutes are the classroom slice: snoring Star Tree, Honey's sunbeam scheme, Mossy Puff, the Leafwhisk, three sunbeams and the Grove gate. Every solved station replays without paying twice.

## Alpha 11.5 gameplay and polish slice — 6 December 2026 (godot-development)

**The Starbolt is back in your hand, and solved lessons want another go.** No new tag.

- The blaster was actually invisible: the scene and both activation paths forced it hidden. It now stays on screen with a teal muzzle glow, recoil, sway and a warm charge spark, so every zap has a source.
- Repeated lessons no longer show the same row forever. Wrong pictures and card order remix around the same spoken question and the same correct picture; the safe countable and shape cards can change, while custom scenes and the word-sound trap keep their authored art.
- A wrong tap now swaps the pictures after a short thinking beat, so rapid-fire tapping cannot clear a row by position.
- Every solved board is a replay button. Zap the gold-ringed sign to play a fresh practice round; it asks the question again but never pays a second page, star or berry. The Meadow shape lesson replays too.
- The replay board was also physically blocked by the middle card's oversized hitbox; the board and cards now have clean separate hitboxes.
- Added jump, landing, tool, hit and five surface footstep clips, speed-aware step cadence, bird/cave-drip/water ambience, a landing puff and a rising bell when a lesson is solved.
- Verified: movement 17/0, lesson retry 18/0, puzzle variety 465/0, physical lessons 23/0, adventure 149/0, island hours 288/0, native Alpha 11.5 capture 38/0 in 38 s. The held Starbolt costs 10.0 draw calls with a 9.70 ms p95 at 1920×1010. Full suite 33/0 with 1,872 PASS lines; native campaign 108/0 in 489 s (505 turn / 49 pitch, 0/0 fallbacks); Windows export 212,145,688 bytes at `godot-alpha.11.3`. Packaged boot smoke and the stamped handoff folder are recorded in `docs/iterations/84-alpha11.5-starbolt-replay.md`.

## Alpha 11.4 third slice — 6 December 2026 (godot-development)

**Page Puff has two endings. You only get to pick one. Obviously.** No new tag.

- Letterleaf Grove now has Page Puff's little story stand. Two pictures hang on it: **MOSSY**, the sleepy ending, and **STARRY**, the daring one. Zap either with the ordinary ray and Page Puff acts out that ending.
- The chosen ending opens a big framed page with its own picture, changes the shelf tableau and warms the lamp. The other card disappears for good, so the story you chose stays your story.
- Each ending has Page Puff's exact baked line: “Ooh, a sleepy ending! The moth gets the pillow. Obviously.” or “A daring ending! The kite gets the moon. Obviously.” It earns one Codex Story page, never a treasure, and retelling never pays twice.
- The chosen page survives island rebuilds, saves and fresh boots. Reduced motion holds the mobile, kite and moth still while keeping the earned page and light. The page is a real front-facing illustrated page, not a tiny card on a shelf.
- The stand sits clear of the nearby Storykeeper lesson, so its instruction cannot cut Page Puff's line, and the Codex names the ending you chose. A damaged save that somehow holds both endings is repaired to one.
- Verified: `island_hours` 287/0 (37 new checks), suite 32/0 with 1,390 PASS lines, native story capture 45/0 in 94 s with a real Words-arrival walk, exact line/caption, Codex total and ending, rebuild, disk reload and fresh boot, a separate Godot OS process 9/0 in 3 s, and a measured 40.0-call stand delta. Native campaign 108/0 in 431 s (550 turn / 49 pitch, 0 look / 1 move fallback); Windows EXE 212,131,144 bytes; packaged smoke 116.3 fps / 8.60 ms mean / 644 mean draws / 129.8 MB.

## Alpha 11.4 second slice — 6 December 2026 (godot-development)

**Wick's Almost-Works Bench finally works. Mostly.** No new tag.

- Tallybrook Falls now has a crank bench beside Wick's mill. Zap the brass crank with the ordinary ray and the gear turns, the tin bird springs up, the lamp warms, a Story page appears, and the sign flips from **ALMOST** to **WORKS***.
- Wick's baked line (2,750 ms, 24,416 bytes) plays with the exact caption “It works! ... For a given value of works.” It earns one Codex Story page, not a treasure, and re-zapping never pays twice.
- The bench stays working across island rebuilds, saves and fresh boots. Reduced motion holds the gear and bird still while keeping the earned light, sign and page.
- The first still exposed the gear covering the sign and Wick outside the frame; both were corrected. Verified: `island_hours` 250/0 (18 new checks), suite 32/0, native Falls capture 53/0 in 85 s with a real arrival walk, rebuild and fresh boot, native campaign 108/0 in 366 s, Windows export 212,044,880 bytes and packaged smoke 116.5 fps / 8.59 ms mean / 645 mean draw calls / 129.8 MB.

## Packaged W-13 verification — 6 December 2026 (godot-development)

**The Windows build exists, runs, and proves the Cove win with the persistent HUD visible.** No new tag.

- Fixed the Windows export race: the build now exports to a staging file, waits for a stable artifact, then moves it into place. The old script reported success before the `.exe` was renamed and left a large `.tmp`.
- The packaged EXE is 212,008,448 bytes, reports `godot-alpha.11.3`, and runs at 1920×1010. In the same packaged Cove world and camera, with the persistent HUD visible, draw calls fall from **620 to 350**, saving **270 (43.5%)**.
- Peak packaged process working set is **728.5 MiB**; video memory is 161.5 MiB. The release build's static-memory monitor reports zero, so the process peak is the recorded memory evidence.
- Opened authored/merged stills keep the lighthouse, stalls/signs 4/5/6, foliage, shore/water, HUD task card and control legend; the transient caption/prompt is hidden in both. 390 of 1,939,200 pixels differ above the 12/765 threshold (bbox x 0–1524, y 602–704), all in the bottom grass/shore band.
- Verified: packaged benchmark 959 frames / 119.8 fps mean; suite 32/0; `island_hours` 232/0; headless quest campaign 207/0; native campaign 108/0 in 413 s. A memory ceiling and next-busiest-scene samples remain open.

## W-13 first slice — 5 December 2026 (godot-development)

**The Cove draws less; every prop stays.** No new tag; `godot-alpha.11.3` stays the first-slice release.

- The Cove's authored puzzle stalls, lesson wood, friends, Admiral Pinch's bucket parts and curios now draw as a handful of merged meshes sharing exact authored materials. Every original prop is still there; its source is hidden, not deleted.
- At 1920×1010 with VSync off, the same close-lighthouse scene and camera measured **690.0 draw calls authored and 408.0 batched**, saving **282.0 (40.9%)**. Against the previous **688.0** baseline the saving is **280.0 (40.7%)**; the 450 target now has **42 calls of headroom** for this scene sample. HUD was hidden in both states, matching the 688.0 baseline condition.
- Opened before/after stills and the right-stall crop keep the lighthouse, all stalls and signs (including 4 / 5 / 6), posts, foliage, shoreline, water, clouds, colours and silhouettes. Only bottom grass/shore pixels differ at the 12/765 threshold; no visible content is hidden, dropped or repainted.
- Verified at code `d8cfd7e` + audit fixes `f8b13a1`, `73aee29` and `f87b0a1`: suite 32/0, headless quest campaign 207/0, `island_hours` 232/0 with new batching/no-content-lost/reduced-motion/material assertions, native Cove capture 36/0 in 62 s. Windows export was not yet verified at that checkpoint; it is verified in the 6 December packaged entry above.

## Alpha 11.4 first slice — 5 December 2026 (godot-development)

**Honey's Nest.** No new tag; `godot-alpha.11.3` stays the first-slice release.

- Honey has a private twig nest tucked under a Star Tree bough in Sunbeam Meadow. Walk up and zap it with the ordinary ray to hear her line: “That's my nest. I built it out of warm things. Do not make it weird.”
- The first look earns one **Story page** in the Codex, not a treasure. The nest stays warm and lit, a cream page rises out of the bowl, and warm motes drift from it; reduced motion holds the light and page still. Re-zapping replays the line without paying twice, and the page survives a rebuild and reload.
- The nest is one MultiMesh twig batch plus a few small props: it adds **13 measured draw calls** and stays in the Meadow hub's visibility contract. It is a character prop, not a landmark: no sixth landmark branch, and the rotor seam is unchanged.
- Verified at code `ed5695d`: suite 32/0 (193 s), native campaign 108/0 in 360 s (505 turn / 49 pitch, 0 look / 0 move fallback), `island_hours` 212/0, native nest capture 29/0 in 72 s with exact voice/caption, Codex Story pages 1, hidden-on-other-islands, rebuild and a fresh game boot from the save. The separate Cove scene remains 688.0 calls against 681.0, so the 450-call Cove pass stays W-13.

## Alpha 11.3 fifth slice — 5 December 2026 (godot-development)

**The Storysong Stage and Curtain Call.** No new tag; `godot-alpha.11.3` stays the first-slice release.

- The Words landmark's procedural curtain box is now a hand-authored puppet theatre: a red proscenium and gold arch, two curtains, a dark backdrop, a painted sun/moon/leaf triptych, four footlights, an apron and a wind-turning pennant. The station signs still sit in front, where the lesson puts them.
- At dusk and night a **Curtain Call** mask waits beside the right footlight. Walk into it, hear Honey's line, and the Codex treasure count goes to **23**; it stays found after a reload. The porcelain face has a gold rim, dark eyes, a brow and red ribbons, and holds front-on instead of spinning edge-on.
- The stage is 11 material-merged meshes (14,804 triangles, 701,284 bytes), built through the same landmark registry as the previous four. It adds 11.0 measured draw calls; the Words view is 373.0 calls, inside the 450-call target.
- A missing authored `StagePennant` now reports loudly instead of silently losing the wind animation; the rotor refusal remains tested.
- One new spoken line brings the voice set to 170.
- Verified at code `a5c9320`: suite 32/0 (215 s), native campaign 108/0 in 396 s, `island_hours` 193/0, continuous stage/mask capture 32/0 in 58 s with codex 1/23 and save-reload. The separate Cove scene remains 688.0 calls, so the 450-call Cove pass stays a W-13 item.

## Alpha 11.3 fourth slice — 5 December 2026 (godot-development)

**The Lighthouse Keeper's Mail.** No new tag; `godot-alpha.11.3` stays the first-slice release.

- Pebblecount Cove's lighthouse is now a hand-authored whitewashed tower with coral tide-bands, a blue door, two lit windows, a brass-railed gallery and a copper vent. It keeps the same path, beacon and wonder.
- At low tide, a **Tide Mail** bottle waits by the path. Walk into it to hear Honey read the note: “Wish you were here. Bring chips.” The Codex treasure count goes to 22 and stays found after a reload.
- The lighthouse is 7 material-merged meshes (8,112 triangles), built through the same landmark registry as the Grove book, Falls wheel and Peaks tower. It adds 3.6 measured draw calls.
- The rotor seam now refuses a missing rest-angle declaration instead of silently using zero; a focused test drives the builder guard and checks the real wheel's 0.18.
- One new spoken line brings the voice set to 169.
- Verified at code `22cb51e`: suite 32/0, native campaign 108/0 in 372 s, `island_hours` 176/0, continuous lighthouse/Tide Mail capture 33/0 in 58 s (second run 56 s). The absolute Cove scene is 688.0 draw calls against a 681.0 baseline, so the 450-call budget remains a W-13 item.

## Alpha 11.3 third slice — 5 December 2026 (godot-development)

**The Pattern Tower.** No new tag; `godot-alpha.11.3` stays the first-slice release.

- Pattern Peaks' landmark is now a real pattern tower: a tapered slate shaft on a stone plinth, copper bands and a copper needle, red banners, Sun/Star/Leaf medallions, a glass belfry with a warm lamp, and a weather vane that turns in the wind.
- Zap it from the normal path to hear its wonder, or just walk up: the vane keeps turning until calm motion is turned on, then holds still where it is.
- At dusk and night a **Cloud Button** waits near the tower. Walk into it, hear Honey's line, and the Codex treasure count goes to 21; it stays found after a reload.
- The tower is 12 material-merged nodes, down from 17, and its measured share of the frame is about 14 draw calls. A new capture measures both day and night against a hidden-tower baseline.
- One new spoken line brings the voice set to 168.
- Verified at code `df37f31`: full suite 32/0 and native campaign 108/0 in 451 s (649 s including the suite); `island_hours` 158/0; native tower/Cloud Button capture 37/0 in 54 s; a simulated dropped-input capture is 37/0 in 57 s with 1 look / 4 move recoveries.

## Alpha 11.3 second slice — 5 December 2026 (godot-development)

**The Mill Turns.** No new tag; `godot-alpha.11.3` stays the first-slice release.

- Tallybrook Falls' mill has a real wheel now: a braced oak frame, twelve buckets, iron tyres, a brass hub and a small lantern. It starts turning once the counting wheel is repaired, and stops turning if calm motion is on.
- At dusk and night a **Last Drop** waits at the mill's foot. Walk into it, hear Honey's line, and the Codex treasure count goes to 20; it stays found after a reload.
- All six landmark kinds now share one art builder, so the next eight placeholder props can be authored without growing the runtime.
- One new spoken line brings the voice set to 167.
- Verified at code `fcecd25` plus the repair pass: full suite 32/0 and native campaign 105/0 in 351 s (547 s including the suite); `island_hours` 140/0; native wheel/Last Drop capture 39/0 in 55 s, including the real paddle repair, the repaired turning wheel and a real island rebuild.

## Godot Alpha 11.3 — 5 December 2026

**The Storybook Wakes.** Tag `godot-alpha.11.3`.

- Letterleaf Grove's storybook is now a hand-authored landmark: dark green leather boards with gold corners, a fanned page block, a rounded spine with gold bands, a ribbon, and leaves that breathe in the wind.
- At night a **Moonribbon** slips out of the book and waits at the foot of the plinth. Walk into it, hear Honey's line, and the Codex treasure count goes up; it stays found after a reload.
- A soft reading light in front of the pages so the book reads at night without brightening the whole island.
- One new spoken line brings the voice set to 166.
- Verified on the tagged tree: the full suite is 32/0 and the complete native campaign is 103/0 in 355 s (579 s including the suite); `island_hours` is 122/0 and the native Moonribbon capture is 16/0 in 35 s.


## Godot Alpha 11.2 — 5 December 2026

**Secrets Worth Telling.** Tag `godot-alpha.11.2`.

- The Meadow's night-only **Moon Kettle** now has a daylight neighbour: the **Sun Teacup** appears at dawn and green noon. They take turns being warm.
- Letterleaf Grove has a **Between Bell** that only rings at dawn and dusk, when the day is changing its mind.
- Honey's Codex now counts every treasure you have found, keeps the thirteen shelf keepsakes separate, and gives a gentle hint when something is still hidden.
- Two new spoken lines bring the voice set to 165.
- Verified on the tagged tree: the full suite is 32/0 and the complete native campaign is 103/0 in 449 s; a native capture walks into the Sun Teacup, Moon Kettle and Between Bell and passes 34/0 in 46 s, with every find captioned, removed and kept after a reload.


## Godot Alpha 11.1 — 5 December 2026

**Every Island Has an Hour.** Tag `godot-alpha.11.1` at `f7dbaf1`.

- Every island now has a little hourglass. Zap it and the whole island tries a different time of day: dawn, green noon, mist, golden hour, dusk, low tide or night. The sky, sun, fog, stars, fireflies and lamps all change together, and the island remembers the hour you chose.
- The hourglass gives one gentle hint when you first walk near it, and waits its turn if Honey or the story is already talking.
- The opening's timing now has one owner and the cinematic captions are held privately, so the story cannot fall out of step with its own clock.
- The full native campaign now passes end to end: **103 checks, 0 failures, 382 s**, including the hint queue, every optional discovery, all five stars and the postgame lantern. A forced-unfocused run also passes 103/0 with 504 injected turns and 49 pitch steps.
- A new night-only find is hiding in Sunbeam Meadow: the **Moon Kettle**. It only appears after the island's hourglass reaches night, and it whistles a lullaby when you walk up to it.
- Walking turns now use the same look input even when the native window does not keep the mouse captured; the old direct rotation fallback is gone.
- The `det == 0` warnings are fixed at their cause: a Grove letter no longer shrinks through an exact zero scale, and the look/raycast transforms guard singular bases.
- `island_hours_smoke` proves the Moon Kettle's night gate, its discovery and its removal, and still proves that Meadow's spoken hour hint queues behind existing speech instead of interrupting it. Hour validity has one owner in `HourRules`.
- Release gate: 32/0 suite and 103/0 campaign in 382 s on `f7dbaf1`; forced-unfocused 103/0 with 504/49 injected look steps; tagged package 192,954,392 bytes.


## Godot Alpha 11.0 — 5 December 2026

**The First Fifteen Minutes.** Tag `godot-alpha.11.0` at `c4a263e`.

- Before you take control, Honey tries to wake the Star Tree. It snores at her, a leaf drifts down, and she decides: sunbeams first, manners later.
- The opening film now shows its captions while it plays, so a reader can follow the story before the first control.
- A little spark is caught in a little sapling on the way to the first sunbeam. Honey points it out, you zap it free, and it sneezes up to the Star Tree. It is saved as a discovery and never blocks the sunbeam path.
- The open gate no longer gets answered by stale “one sunbeam / two sunbeams” progress: queued progress is dropped, while the optional spark payoff can still follow.


## Godot Alpha 10.9 — 5 December 2026

- Sunbeam Meadow and Letterleaf Grove now teach by doing. Pick up a rune stone and carry it to the hollow, or step the stones in the right order; the answer cards are gone from the opening path. A wrong stone comes back with a hint instead of costing anything.
- The shape lesson's three stones sit on the ground with their shapes drawn on them, so you can walk to the triangle instead of zapping a card.
- Walking back over a letter you already placed checks your work; it does not undo the word.
- The Grove's B practice stones sit west of the Sun Arch path now, so walking to the S letterling cannot pick up the B stone by accident.

## Godot Alpha 10.8 — 5 December 2026

- The Star Tree's last scene has Honey in it: she brings the key of starlight to a lock on the trunk, says why she kept it (and admits the boot), and you turn the key yourself. The tree wakes when the sentence finishes.
- Admiral Pinch gets the other boot back after the tree wakes, with a note that says sorry, it was shiny, and reviews the pair at nine out of ten.
- Honey is different after the ending: new things to say about empty nests, temporary collecting, and shiny objects she is not going to keep.
- Wick's first word after the ending is about the ending. He invented a machine that predicted it.
- Pebblecount Cove has a harbourmaster: a hermit crab in a brass bucket who reviews whatever the tide leaves behind, out loud, in a voice of his own.
- Wick and Honey have an argument beside the boiler once you have made it pop. It ends with her asking you not to tell the tree she noticed.
- Wick no longer talks over the narrator mid-sentence.
- Stones on every island are proper rounded boulders now, with mossy tops and pebbles around them, instead of the same flat pale disc repeated everywhere.
- The Falls puzzle platforms are cut stone with a ring of set stones, not stacked grey slabs floating at the rim.
- The horizon is warm again: the ground keeps the colour each island was painted with, so the pale grey band and the light-and-dark wedges on the grass are gone.
- The Windows build can measure its own smoothness on a real graphics card, and the automated checks now run on Windows too.

## Godot Alpha 8.3 — 3 December 2026

- Sunbeam Meadow is covered in grass again; the old grass was invisible because the model was a thousand times too small.
- Every island now has a worn trail from where you arrive, past the landmark, out to each learning station, so you always know where to walk.
- Island grass is finer and denser, and the ground has gentle colour variation instead of one flat green.

## Godot Alpha 8.1 — 3 December 2026

- The Star Tree and Mossy Puff have new hand-built shapes, with a softer Mossy and a warmer, rounder tree crown.
- Answer stones stay targetable after travelling away from the meadow and coming home.
- Windows installs keep their own settings and progress beside the game, so separate folders no longer share a save.
- A developer console can be enabled for playtests without exposing it to children.
- The hub waits for the three meadow sunbeams before the station, market, workshop, garden, Sun Clock and grove trail appear.
- Hidden hub objects stop their collision, triggers, processing and audio together, and return correctly when the meadow comes back.
- The meadow jump works again after a scaled-tree collision fix.

## Godot Alpha 7 — 3 December 2026

- Signs are easier to read: wooden posts, a wooden frame and a warm cream face replace the pale floating cards.
- Letterleaf Grove's storybook now stands upright like an open book, and Tallybrook Falls' counting wheel has a wooden frame.
- Island light is calmer: no bloom or heavy screen-space effects, softer ambient fill and simple contact shadows under signs, friends and landmarks.
- The ground carries a subtle grass detail texture, so the islands no longer depend on flat neon colour.
- Aiming answers back: the reticle pulses over a target and a short hit marker confirms every zap.
- Tallybrook Falls and Pebblecount Cove now drift their answer stones, so children practise tracking a moving target while keeping every choice forgiving.
- Every island now has its own optional adventure: rescue the grove's lost letters, repair the falls counting wheel, step the peaks remembering stones, stage the glade's missing story, and fill the cove's tidewreck chest. Each pays sparkles, speaks every step, and never punishes a wrong try.
- The counting wheel returns a skipped paddle instead of taking it, so a child can always try the next number.
- New hand-built 3D pieces (letterling, paddle, rune stone, story page, chest and shell) and a warmer, composed melody for each island.
- The cove shells now respond to the Leafwhisk itself, so the tool shown in the prompt is the tool that works.
- A normal-campaign test walks the arches, solves the signs, completes all five quests with real zaps, whisking and stepping, and reloads every completion without paying twice.

## Godot Alpha 6 — 3 December 2026


- Each island landmark now answers a zap with its own spoken wonder: the grove storybook, the falls wheel, the peaks spire, the words stage and the cove lighthouse. Five new recordings ship with the game.
- Island lighting is a little deeper and less washed out, so flowers, signs and landmarks stay readable in bright sun.
- A ground-level walk check now proves the explorer crosses the meadow without leaving the floor.

## Godot Alpha 5 — 3 December 2026

### Windows and Android

- Every island now has its own chapter title and a spoken arrival and completion line, and the end of each chapter teases the next island by name, so the journey reads as one story.
- Letterleaf Grove, Tallybrook Falls, Pattern Peaks, Storysong Glade, Pebblecount Cove and Lantern Hollow each have a distinct landmark that can be seen from the island landing.
- After the Star Tree wakes, each island leaves a return lantern to find and light. Lighting all five makes the meadow festival lights appear and gives the story a warm postgame home.
- Jumping, landing, the Leafwhisk and every successful zap now have clearer sound and light feedback. Island ambience plays continuously and softens under speech.
- Walking and jumping feel steadier: the explorer keeps contact with slopes, touch jumps can be held for height, and the camera pitch is clamped on every device.
- Returning all five Starberries now blooms the Star Tree with five island lights and a spoken finale.
- The pond bridge and its edge rocks can now be walked on instead of through. The pond edge, the moon landmark and the return lantern are solid, and every island is checked for solid trees, rocks, curios, signs, landmarks and boundaries. The leaf drift at Tallybrook Falls moved out from under the wheel so it can be found and gathered.

### Godot Alpha 4 (Windows and Android)

- Starlight Hollow opens with a short, skippable story: the Star Tree lost its light, Honey has been looking for an explorer, and the first sunbeams are waiting in Sunbeam Meadow.
- The title screen now uses the storybook typefaces, a warm card and one large **Play** button, with Grown-ups and Comfort settings kept below it.
- Honey has a clearer face and wings, a heart reaction and a calmer place beside the child during the opening.
- Mossy Puff is larger and turns to greet the child, so the first rescue is easier to see and understand.
- Sunbeam Meadow now uses authored trees, shrubs, rocks and flowers, warmer light, path lanterns and a decorated Star Tree.
- The opening remains fully spoken and picture-led; nothing can be lost, and every step can be skipped.

### Godot Alpha 3 (Windows and Android)

- Sunbeam Meadow now opens with a short adventure: meet Honey, free Mossy Puff from sleepy vines with the Leafwhisk, gather three sunbeams, and wake the first golden branch of the Star Tree.
- The HUD prompt shows the next small action in pictures and words; every step is spoken and nothing can be lost.
- The shape lesson cards sit higher and the meadow's first lesson is spaced away from the opening glade.
- Honey is now the single visible guide, with a new spoken welcome, rescue line, and sunbeam guide.

### Godot Alpha 2 (Windows and Android)

- The title card now has a picture-only Grown-ups gate before the grown-up corner and beta import.
- Islands open in story order; each locked arch wears a thicket and speaks guidance until its Starberry is earned.
- A new Honey bee companion follows and cheers, a three-page picture codex opens with `C`, and answer signs narrow one wrong choice after two misses without ever taking away the right one.
- The meadow goal now names the next island and Starberry count after the two meadow signs are solved.
- The meadow opens with a picture-clear action: **Zap the triangle to wake up your blaster**, and the blaster practice is one triangle in front of the child.
- Honey greets the child with a heart, follows with softer wings, and chirps through its own little voice; a pause now stops both music and narration.
- Retry help is gentler: the first wrong choice says “Almost”, the second names the right choice, and every choice stays zappable. The child can walk away and come back to the same next step.
- Grass, flowers, shrubs, mushrooms, petals, rolling hills and puffy clouds now fill every island, with flower beds around the signs and a clearer horizon.
- The Windows build embeds its resource pack; the Android preview APK is produced by GitHub Actions. The 536 authored voice clips all decode and every referenced line has a clip.

## 0.1.5-beta.48 — 1 December 2026

**The Sun Clock.**

- A carved sundial now stands in Sunbeam Meadow, facing the landing path. Pip
  names **sunrise**, **midday** and **sunset**; hold the spark on the golden
  handle and sweep the shadow to the sun being asked for. There is no timer and
  no way to lose a turn: stop halfway, walk away or miss the sun and the hint
  comes back.
- Finding all three suns opens a sun gate beside the dial onto a sunlit terrace.
  The **Sunstone** there is the discovery, and the completed clock pays the
  existing **8 sparkles** once. The terrace stays open, and the clock can be
  played again for the joy of it without paying a second reward.
- The new **Time** strand joins the grown-up corner's six per-subject records;
  old saves gain it automatically.

## 0.1.5-beta.47 — 1 December 2026

**The Storykeeper's Library.**

- A second Storykeeper's Tree has opened in Storysong Glade: **The
  Storykeeper's Library**. Its standing book holds **27 pages in three little
  books**, and every page lights another lantern on the same nine-lamp bough. It
  finishes the curriculum the first tree began instead of repeating it.
- **All remaining set 4–7 graphemes** now have a page: **e, u, r, b, f, l**, then
  **ck, ss, ff**, then **j, v, w, y, z**, then **ch, th, ng**. Together with the
  first tree's **h, ll, x, sh**, every grapheme in the sets is taught once, by
  sound, with a real word the child can hear.
- **All eight sight words** are now asked as whole printed words: the, and, I,
  to, go, see, my, you. Each is spoken as a word, never sounded out letter by
  letter.
- **Four more number pages:** 9 + 11 and 15 + 5 make twenty, and one ten plus
  two/seven ones makes 12/17. No fractions. Every answer stays at or below
  twenty, and every page can be checked by counting the painted frame.
- The three books end on real sentences (“Book one is finished…”, “Book two is
  finished…”, “Every book is open!”), so a child reaches a stopping place every
  nine pages. Progress saves between pages; walking away or pausing never loses
  a lantern. A wrong stone speaks a gentle correction, keeps every lantern, and
  the answer never dims.
- The same aim-and-zap path works with keyboard, mouse, controller and
  touchscreen. The full 27-page Library was completed on each path; the keyboard
  run included a deliberate wrong answer that kept its page and a second
  in-place reopen after the tree was solved.
- **Fixed while reviewing the script:** four earlier success lines printed bare
  letters (“H!”, “x”) that Kokoro would read as letter names rather than sounds.
  They now name the sound itself, and a regression test rejects bare letter
  names in phonics successes.
- **Fixed while wiring the Library:** page narrowing read the first tree's page
  answers for every lesson. The Library now narrows against its own page, so a
  wrong stone on page 10 can never dim the current answer.
- **Fixed while playing:** two wandering creatures sat in the Library's front
  aim cone and could steal a shot from the stones. They now wander clear of it,
  with a regression test that keeps the approach open.
- **Fixed while playing:** a child could walk under the Library's open-book
  cover and fill the camera with its underside. The Library now stops at the
  stone line, where the page and all four answer stones are in view.
- Every new page, success, book ending and the Library's first instruction is
  one bundled Kokoro clip. The voice library is **749 clips**; none of the new
  lines falls through to the device voice.

## 0.1.5-beta.46 — 30 November 2026

**Nine pages, one lantern tree.**

- The Storykeeper's Tree is a new story puzzle in Storysong Glade. Its standing
  book shows one page at a time: a sound, a sight word, a pair of firefly groups
  making twenty, or a bundle of ten pebbles and four more. Aim at the stone that
  answers the page and zap it. Every correct page turns the page, lights another
  lantern and brings the whole tree closer to its star.
- The nine pages cover one grapheme from each phonics set 4–7 (**h**, **ll**,
  **x**, **sh**), the sight words **the** and **and**, bonds to twenty
  (10 + 10 and 12 + 8) and place value (one ten and four ones). The words and
  numbers are spoken as whole ideas; nothing asks a child to read a question.
  There are no fractions.
- A wrong stone speaks a gentle correction and keeps every lantern already lit.
  After three misses the wrong stones fade, but the answer never disappears.
  Walking away, pausing or coming back to a half-finished tree keeps the pages
  already turned.
- The same aim-and-zap path works with a mouse, a tap, the arrow keys plus
  Enter/Space, and a controller's d-pad or stick plus A/RT. The tree was
  completed on all four input paths in a browser; the keyboard path also walked
  the hub to the tree instead of teleporting.
- **Found while playing:** after a correct page, a pending hint from the
  previous page could replace the new page's caption. The next page's line now
  owns the caption immediately.
- **Found while checking the baked script:** the travel clip repeated “Follow
  Pip to The Storykeeper's Tree.” twice. The invitation is now one clean
  sentence, with a regression test. The voice library is **686 clips**; the new
  questions, successes and sight words are each one bundled Kokoro clip.

## 0.1.5-beta.45 — 30 November 2026

**Write a letter in the sky.**

- The Sky Writer is a new puzzle on the Pattern Peaks sky shelf. A glowing
  slate shows a capital **L** being drawn stroke by stroke: start at the star,
  straight down, then across to the right. The child copies it with the
  reticle, then writes a capital **T**: across the top first, then down the
  middle. The sky shelf lights when both letters are written.
- This is drawing, not another answer pad. Hold the trigger and move the
  reticle along the glowing path; lift between strokes. Mouse, tap, keyboard
  (E or Enter), and a controller's RT or X all use the same held trigger and the
  same camera ray. Nothing asks the child to read: the slate shows the stroke
  order with numbered stars and arrows while Pip says the direction aloud.
- A wrong start or a stroke drawn backwards never removes work, never counts a
  miss and never costs a sparkle. It only brings the spoken hint back and
  flashes the slate's edge. A partly drawn stroke can be resumed after a pause
  or a walk away, and the start star is still there when the child returns.
- Each stroke lands with its own pen sound, each letter ends with a warm chime,
  and the finished slate opens the Sky Writer's star medallions. The four-chip
  HUD, saves, progression, offline play and the existing aim path are unchanged.
- **Found while playing:** after the demonstration, the first stroke had no
  glowing start star because the slate treated "no live stroke" as "nothing to
  show". The active stroke now stays lit until it is earned, including after a
  walk-away.
- **Found while playing:** at a phone-sized viewport the grown-up pause panel
  was taller than the screen and centred, pushing Continue above the top edge.
  The panel now scrolls from the top while it is taller than the viewport, and
  Continue returns keyboard focus to the game instead of leaving it on a hidden
  button.
- **Also found while playing:** the Pattern Peaks objective used a sentence
  assembled at runtime, so it fell through to the device voice and showed the
  "Speech is unavailable" warning. It is now one fixed baked sentence; the goal
  pips still show how many signs are waiting. The voice library is **655
  clips**; every new Sky Writer instruction, hint, round call, correction,
  success line and the fixed objective line is one bundled Kokoro clip.

## 0.1.5-beta.44 — 30 November 2026

**A glade that claps back.**

- The Clapping Glade in Storysong Glade is a two-round call-and-response drum
  circle. Pip says a word — *Starberry*, then *Starlight Hollow* — and plays one
  beat for each part of the word on three painted drums: a hand clap, a boot
  stomp and a little woodblock tap. The child listens to the rhythm and copies
  it back in the same order.
- The first rhythm is three parts, the second is four, and the second is only
  offered after the first is copied. Every beat lights its own carved tile on
  the beat ribbon, every drum has its own sound, and the whole pattern is played
  again slowly whenever the child asks.
- A wrong drum never clears a beat already copied and never costs a sparkle.
  Tapping during Pip's demonstration is ignored, not counted as a miss, so an
  eager child is never punished for joining in early. After the last part the
  glade wakes: lanterns light and the painted flowers open around the bandstand.
- The same aim-and-zap path works with a mouse, a tap, the arrow keys plus
  Enter/Space, and a controller's d-pad/stick plus A or RT. No reading is needed:
  every drum carries a painted face and the spoken line names the word and its
  parts.
- Eight new lines are baked through the same bundled Kokoro voice; the library
  is now 641 clips. Every instruction, hint, round call, correction and success
  line is one clip, so a slow tap cannot scramble a sentence.
- **Found while playing:** at 390×844 the goal chip cut its objective off at
  “Try the g…”. The phone HUD now wraps that one sentence onto a second line
  instead of ellipsizing it; the four-chip invariant and the rest of the layout
  are unchanged.
- **Also found while playing:** the second rhythm could begin while the caption
  still showed the previous miss, and starting play left keyboard focus on the
  hidden Play button. The new call is now named the moment the first row is
  copied, and starting play returns focus to the game.
- The four-chip HUD, saves, progression, offline play and the no-reading input
  path stay exactly as they were.

## 0.1.5-beta.43 — 30 November 2026

**A bridge that asks you to measure.**

- The Broken Span in Pattern Peaks has two gaps. The near gap is three glowing
  steps wide; the far gap is five. Three loose planks carry two, three and five
  painted footprints, so the length is a picture a child can count, not a label
  to read.
- Zap the matching plank and that span becomes a real walkable bridge. A wrong
  plank never removes a span that already fits; the first plank stays seated
  while the remaining stones re-arm for the far gap. Three misses narrow the
  choices instead of shuffling a finished span back into the pile.
- Every plank names its length when tapped, every seated plank is heard landing,
  and Pip's demonstration pulses the glowing rungs before asking for the first
  measurement. The same aim-and-zap path works with mouse, tap, arrow keys plus
  Enter/Space, and a controller's d-pad/stick plus A or RT.
- **Found while playing:** the first version of the bridge sat flush with the
  ground and read as a flat dock; it also left a half-step seam between the near
  bank and the first plank that dropped a child into the finished crossing. The
  banks and spans now rise above a framed black ravine, the near bank overlaps
  the plank, and the far lookout has moved out of the walking line.
- The seated-plank line now also updates the caption instead of leaving the old
  objective on screen while Pip speaks. The four-chip HUD, saves, progression,
  offline play and no-reading input stay exactly as they were.
- Nine new lines are baked through the same bundled Kokoro voice; the library is
  now 633 clips. Each plank length and each spoken instruction is one clip, so a
  slow zap cannot scramble a sentence.

## 0.1.5-beta.42 — 30 November 2026

**A purchase now needs counting.**

- Zap a jar once to hear its price, then zap it again and Momo opens a wooden
  coin bowl. The coins are big painted 10s, 20s and 50s, and the only ones in the
  bowl are coins that fit in the purse.
- Tap coins into the bowl and the total climbs. The purchase settles the moment
  the coins reach the price; there is no wrong coin and no way to lose sparkles.
  The purse is charged the real price, never the coins poured in.
- If the child overpays, Momo counts the change back coin by coin and says the
  amount. “Ten sparkles back.” The change lands in the purse, so the numbers add
  up in the world as well as on the screen.
- Every coin names its value when tapped, every total is spoken, and the last
  coin is followed by the jar's lid popping. A child can count along without
  reading a single word.
- The same aim-and-zap path works with a mouse, a tap, the arrow keys plus
  Enter/Space, or a controller's d-pad/stick plus A or RT. Back or Escape puts
  the coins away and returns the aim to the jar that was being paid for.
- Twelve new lines are spoken through the bundled Kokoro voice — the library is
  now 624 clips. The payment, each coin value, each running total and the change
  are separate clips, so a slow tap can never scramble the sentence.
- **Found while playing:** after one jar was paid for, the next jar's bowl
  opened with every coin still disabled, so a second purchase was impossible in
  the same visit. The bowl now arms its coins from the purse each time it opens.
- Four-chip HUD, saves, progression, offline play and the no-reading market all
  stay exactly as they were.

## 0.1.5-beta.40 — 30 November 2026

**Momo's market speaks, and you buy with two zaps.**

- The market is no longer a grid of name-and-price cards. It is a wooden shelf
of four big glass jars, with only the painted gift inside each one. No names, no
blurbs and no price text are drawn on the shelf.
- Zap a jar once and Momo says its name and exact price in words — “Star Magnet.
forty sparkles. Zap it again to buy it.” Zap the same jar again to buy it. Zap a
different jar and she quotes that one instead, so a child can never spend
sparkles on a jar they have only just met.
- A gold halo marks the jars the child can afford; jars still being saved for
soften and wait. Bought jars pop their lid and wear a star, so the shelf itself
remembers the collection.
- The same aim-and-zap path works with a mouse, a tap, the arrow keys plus
Enter/Space, or a controller's d-pad/stick plus A or RT. Start or Escape leaves
the market. Nothing is timed and a miss never costs anything.
- Four new price lines are spoken by Momo through the bundled Kokoro voice — the
library is now 612 clips. Each line is one clip, so the price and the “zap again”
instruction cannot play out of order.
- The purse stays a plain number, and the market needs no captions: every word a
child needs is spoken.

## 0.1.5-beta.39 — 30 November 2026

**The play screen is four things, and it fills up as you play.**

- The play HUD now shows at most four chips: sparkles, discoveries, the tool in
your paw, and one goal. When Pip hands you the Starberry basket it takes the tool
chip's place and gives it back afterwards — the basket is never a fifth chip.
- The goal chip says what to do and shows progress as little growing objects
instead of `0/13`: a berry, a sign or an ornament lights up each time the child
finds one. The fractions and emoji prefixes are gone from every goal.
- **Found while playing:** the old HUD was still drawing six chips even after the
four-chip budget, because the chip's `display` rule overrode the `hidden` class.
The HUD now truly renders four in every state — idle, carrying the basket, in a
station and back in the meadow.
- The sparkle chip and the goal's "say it again" speaker are painted by the game
instead of an emoji, so they look the same on Windows, Android and the web.
- No new spoken dialogue. The two goal labels that the voice compiler collects
lost their emoji prefixes and were re-cut, so the library is still 608 clips;
every guidance line B-08 triggers was already in the library.

## 0.1.5-beta.38 — 30 November 2026

**The title shows you how to play, out loud.**

- Pip now stands on the title in a little meadow and demonstrates the three
things a first minute needs: walking on the round pad, looking with the big eye,
and zapping with the whisk. The demonstration plays by itself, hands off, in a
three-second loop.
- Touch anything, press any key, or press a button on a controller, and Pip's
voice wakes up and names each pose as it repeats: “Look! This is how I walk.”
“And this is how I look around.” “This is my whisk. Zap! It tickles.” Then a
bouncing arrow points at the one big glowing button: “When you are ready, press
the big glowing button. I will wait right here.”
- The card of key names is gone from the title. Nothing on the way into the game
asks a child to read.
- Play is one giant button, and every input path reaches it: mouse, tap, Enter,
Space, W A S D, the arrow keys, or a controller's A or Start. Mute and “say it
again” can never start the game by accident.
- Four new lines are spoken by Pip through the same bundled voice as every other
line: 608 clips in the library.

## 0.1.5-beta.37 — 30 November 2026

**Every picture on every pad is painted by hand.**

- The moon, sun, leaf, hat, sock and watching eyes now come from the game's own
brush, like the animals before them. So do the star, flower, apple, strawberry,
wave, ball, palette, sparkle, balance and number tiles. No pad in the game
borrows the platform emoji font any more: the same moon appears on Windows,
Android and the web.
- Counting groups are painted too. Three fish, five ladybugs, seven crabs are
drawn one by one, so a child counts the same picture she can see and name.
- The Counting Cairn's spiral stair is rebuilt as five solid stone steps with
warm sandstone tops and dark edges. They stand on the grass beside the cairn
instead of sinking into it, so the stair reads from the approach and can be
climbed.
- Every new picture keeps an ink outline and one bright accent, so it holds up at
pad distance on a phone in daylight as well as on a desktop.

## 0.1.5-beta.36 — 30 November 2026

**The animals are painted by hand.**

- Every animal picture on a pad is now drawn by the game's own brush: the frog,
chick and owl on the Listening Path, the memory friends (dog, cat, bee,
butterfly, ladybug, fish, turtle, crab) and the station signs. No platform emoji
font, so the same frog appears on Windows, Android and the web.
- Teen numbers no longer carry counting dots. Nine dots under "16" could teach
the wrong number, so dots now appear only under 1–9.
- The Counting Cairn moved onto the flat shelf west of the falls lip. Its six
stones now ring the cairn in a fan, so all of them stand on even ground and the
cairn shows between them; before, the last two sank below the crest and twenty
hid behind nineteen.

## 0.1.5-beta.35 — 30 November 2026

**The cairn that counts with you.**

- New at Tallybrook Falls: a stack of worn stones plays a counting game. Pip says
a number, and the child zaps the stone carrying the number that comes next —
fifteen, sixteen, seventeen, eighteen, nineteen, twenty.
- Every stone shows a numeral and says its own number when tapped. Each right
answer lifts one more slab into a spiral stair; at twenty the cairn's lantern
lights and the stair is whole to climb.
- A wrong stone never takes a step away: Pip repeats the question, then offers a
hint that counts up one at a time.
- New spoken prompts: one sentence per round (“Sixteen. Which stone comes
next?”), so the number and the question arrive in one breath.
- Published as beta.35: the beta.34 pipeline run stopped at the bundle-budget
gate (the baked clip manifest measured 1,053 kB against a 1,050 kB ceiling) and
never published, so no beta.34 release exists.

## 0.1.5-beta.33 — 30 November 2026

**A tide pool that wakes up when you build its word.**

- New at Pebblecount Cove: three shells, three sounds. Zap fff, ih and shh in
  order and the sleeping pool brims over — a little fish pops up and swims a
  happy circle.
- `sh` is the first sound made of two letters, so children who know sun and cat
  meet a digraph by listening, not by reading.
- Pip says the sounds, repeats them as a hint, and celebrates when the word is
  whole, like the other two word stations.

## 0.1.5-beta.32 — 30 November 2026

Artifact-only build of the same code, published while the beta.33 notes were
prepared; the pipeline had no CHANGELOG section for it.

## 0.1.5-beta.31 — 30 November 2026

**Count all the way to twenty, and a lighter hub.**

- Five stones at the falls now carry the teen numbers. Count with Pip: sixteen,
  seventeen, eighteen, nineteen, twenty. The 13 stone is a decoy, never a step.
- Pip says the whole count aloud after explaining, the way blends and fives
  already did, so nobody has to guess the order.
- Sixteen to twenty joined the spoken numbers.
- The hub draws about 140 fewer separate pieces, so the walk stays smooth on a
  phone.

## 0.1.5-beta.30 — 29 November 2026

Artifact-only rebuild published while the beta.31 notes were prepared; the
pipeline had no CHANGELOG section for it. Same code as beta.31.

## 0.1.5-beta.28 — 29 November 2026

**A quieter screen, hand-drawn signs, and a lighter world.**

- The play screen keeps four things in view: where to go, your sparkles, your
  treasures and your tool. The rest waits in the pause screen.
- Treasures show as little buds that grow and glow as you find them, instead of
  a number to read.
- Every answer sign now sits on a painted stone slab, and market cards use the
  same hand-drawn pictures as the world.
- The hub draws far fewer little pieces, so the world stays smooth on a phone.

## 0.1.5-beta.24 — 29 November 2026

**The Crate Ferry: count in fives across the water.**

- A little ferry waits at the falls with a crane and a raft. Listen: five,
  ten, fifteen! Zap the number stones in fives and each group loads five
  crates aboard.
- Fill the ferry and the far bank lanterns light up.
- A wrong number never unloads a crate; Pip counts in fives again and points
  at the next group.

## 0.1.5-beta.22 — 29 November 2026

**The Twin Spouts: count by twos and wake the falls.**

- Five spouts sleep on the cliff above a wooden flume. Listen: two, four,
  six, eight, ten! Zap the number stones in twos and each spout pours.
- Count every spout awake and the streams join, the flume fills, and a
  little lantern boat sails down into a glowing pool.
- A wrong number never closes a spout; Pip counts by twos again and points
  at the next one.

## 0.1.5-beta.21 — 29 November 2026

**The Hollow Word Tree: a word hides inside an old tree.**

- A new old tree stands in the whispering woods with three glass panes above
  its door. Listen: kuh, ah, tuh! Zap those three sound stones in order and
  the panes light up one letter at a time.
- Build the whole word and the tree’s door creaks open on a warm,
  firefly-lit hollow you can walk into.
- A wrong sound never takes a pane back; Pip repeats the sounds and points at
  the next one.

## 0.1.5-beta.20 — 29 November 2026

**The Counting Steps: count your way across the brook.**

- A new crossing at Tallybrook Falls is asleep under the water. Pip counts
  with you: one, two, three, four, five. Zap the number stones in counting
  order and each right number lifts a real stepping stone out of the brook.
- Every number you touch says its own name, so you can hear what you are
  counting. A number that is not next never takes back the steps you built.
- Count all five and the whole path rises: walk across on the stones you made.
- The game can now say every number from zero to ten.

## 0.1.5-beta.15 — 29 November 2026

**The Sound Arch: hear a word, then build it.**

- A new arch in Letterleaf Grove is waiting for its word. Three stones each carry
  a sound — sss, uhh, nnn. Tap them in the order you hear them, and the arch
  paints the word into its empty sockets as it fills with light.
- Every sound in the game can now be spoken: 44 sounds, from sss and mmm to shh
  and ay, plus ten little words to build with them.
- Tap a stone and it says its own sound, so you can try sounds until the word
  comes together. A sound that is not next never takes away the ones you built.
- Finishing the word lifts a little sky shelf that was out of reach: the place
  changes, not just the score.

## 0.1.5-beta.14 — 29 November 2026

**Pip, Momo and the little creatures say everything themselves now.**

- Every sentence in the game is spoken by a warm recorded voice: the sign
  questions, hints, puzzle instructions, praise, secret reveals, the market, the
  gifts, the moon and the Star Tree. It works with no voice installed and no
  internet.
- Momo the snail has her own voice in the market and the garden, and each little
  creature introduces itself in a bright visitor's voice.
- A line sounds the same on a phone and on a computer, every time, because it is
  the same clip. Your device's own voice is only used for a sentence the game
  has never said before.
- The Windows download now really contains all 476 clips. An earlier Windows
  package (0.1.5-beta.11) shipped without them, so the game would have spoken in
  the computer's voice there; this build fixes that, and the build now refuses to
  hand over a Windows package with no voice in it.

## 0.1.5-beta.9 — 29 November 2026

**Pip has a real voice, and your adventure stays safe.**

- Pip now speaks in a warm, real voice made just for the game. It works with no
  voice to install and no internet needed. Listen for the difference when you
  press Play.
- A phone call, the home button or a closed laptop no longer costs progress:
  the game saves exactly where you were, and the music and Pip's voice come back
  when you do.
- Grown-ups can copy a save code from the pause screen and use it to move the
  whole adventure to another device.
- A save that fails to write is now spotted and repaired instead of quietly
  taking the old one with it.

> The published notes for beta.9 were generated from the entry above while it
> still described only the save work; the voice library shipped in the same
> build and is recorded here and in `docs/iterations/36-voice.md`.

## 0.1.5-beta.5 — 29 November 2026

**A build you can trust, and a plan worth following.**

- The game now publishes itself. Every green change to `main` builds the Windows
  package and the Android APK from the same commit, runs the whole test suite, a
  size budget and a real browser boot test, then publishes a prerelease with
  SHA-256 checksums and notes.
- Every download is checked twice: once when it is built, once by re-downloading
  the published file and comparing its hash.
- Nothing about the game itself changed in this update. Saves, progression and
the seven places are exactly as they were in 0.1.5-beta.3.
- The Android build number is now derived from the version and can never go
  backwards, so each new APK installs straight over the last one.

## Release index

Full notes for each of these are on its release page.

| Version | Date | Headline |
|---|---|---|
| [0.1.5-beta.44](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.44) | 2026-11-30 | B-13: The Clapping Glade copies Starberry in three beats and Starlight Hollow in four; 641 clips |
| [0.1.5-beta.43](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.43) | 2026-11-30 | B-17: The Broken Span needs planks of three then five painted steps; matching planks become real walkable spans; 633 clips |
| [0.1.5-beta.42](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.42) | 2026-11-30 | B-16: count painted coins into Momo's bowl, hear every value and total, and get change back; 624 clips |
| [0.1.5-beta.24](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.24) | 2026-11-29 | The Crate Ferry: count in fives (5, 10, 15) to load a raft with crates; the far-bank lanterns light when it is full; 575 clips |
| [0.1.5-beta.22](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.22) | 2026-11-29 | The Twin Spouts: count by twos to wake five water spouts, sending a lantern boat down the flume; 564 clips |
| [0.1.5-beta.21](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.21) | 2026-11-29 | The Hollow Word Tree: a second blending gate where three panes light one letter at a time and the door opens onto a walk-in hollow; 558 clips |
| [0.1.5-beta.20](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.20) | 2026-11-29 | The Counting Steps: only the next number is accepted and every count raises a real stone you can walk on; 11 baked number words among 552 clips, and a smaller manifest that keeps the bundle in budget |
| [0.1.5-beta.15](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.15) | 2026-11-29 | The Sound Arch: a child blends real phonemes into a word and the world changes; 44 spoken sounds and ten words baked (535 clips shipped) |
| [0.1.5-beta.14](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.14) | 2026-11-29 | Every spoken line in the game is a baked clip, on Windows and Android: 476 clips, 76 of them call-site lines that used to fall back to the device voice |
| [0.1.5-beta.13](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.13) | 2026-11-29 | Voice library coverage, superseded by beta.14 |
| [0.1.5-beta.9](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.9) | 2026-11-29 | Pip's real baked voice ships on Windows and Android; verified saves and lifecycle |
| [0.1.5-beta.6](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.6) | 2026-11-29 | Saves verified and repaired; save codes; backgrounding no longer costs progress |
| [0.1.5-beta.5](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.5) | 2026-11-29 | Automated releases: every green change publishes checked, verified Windows and Android builds |
| [0.1.5-beta.4](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.4) | 2026-11-29 | First pipeline-built release; identical game, Android build number too low — use later |
| [0.1.5-beta.3](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.3) | 2026-11-28 | Pip speaks the next step; choices reshuffle after three misses; Android native speech and a steadier render buffer |
| [0.1.5-beta.2](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.2) | 2026-11-28 | Android offline speech, quieter ambience, speech-aware music, sound test |
| [0.1.5-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.1) | 2026-11-28 | Static batching (203 → 61 draw calls), six knowledge gates, first Android APK |
| [0.1.4-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.4-beta.1) | 2026-11-27 | The Star Tree Workshop: find shards, hang ornaments, decorate the tree |
| [0.1.3-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.3-beta.1) | 2026-11-27 | Momo's Wisp Market and its permanent gifts |
| [0.1.2-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.2-beta.1) | 2026-11-27 | Gentler second chances; finished islands marked |
| [0.1.1-beta.1](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.1-beta.1) | 2026-11-27 | Repeat controls; safer saves |
| [0.1.0](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.0) | 2026-11-27 | First public Windows beta |

- **11.22, later still: chapter 2 is measured.** From a cold boot on the Meadow spawn the ask shows at **11.9 s**, the escalating hint at **20.1–20.6 s** and the payoff at **21.3–21.8 s** — 4 interactions at **11.0 per minute**, payoff frame **19.4–20.8 ms across three runs with none over budget**; a returning child who already finished chapter 1 gets the ask on arrival and the payoff at 16.5–17.0 s (chapter 1: 86.5 s, 13 interactions, 9.0/min, 14.22 ms). The probe proves the gate too: standing at the lantern before chapter 1 is done gives no ask and no zap target, and a reloaded lantern arrives lit, quiet and unzappable. The veil's count: **22 distinct material keys for 1,018 mesh instances**, so no variant cut was justified.
