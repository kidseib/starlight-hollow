# Roadmap

Ordered by what most helps a five-to-ten-year-old play on their own. Milestones
and their acceptance criteria live in this file; item detail is in
`docs/BACKLOG.md`. Updated at the end of every milestone.

## Mission mode — the road to Beta 1

The product is the native Godot 4.7.2 adventure on `godot-development`,
Windows-first. `MISSION_STATE.md` is the live checkpoint and `AGENTS.md` §14 is
the operating contract. Alpha 8 and Alpha 9 are closed history; **Alpha 11.3 is
open with five of ten slices shipped, and Alpha 11.4 is open with its first three
character slices.** The 11.3 first slice is annotated tag `godot-alpha.11.3`
(object `df94d11`) at `00a640e` (5 December 2026); the second is on
`godot-development` at `fcecd25`, the third at `df37f31`, the fourth at
`22cb51e` (source `ac8e64f`) and the fifth at `a5c9320` (initial `04074be`,
hardening `dbf5d21`), with no new tag. **Honey's Nest** is the first 11.4
character beat at `ed5695d`: an ordinary-ray discovery at the Star Tree, one
baked line, one Codex Story page rather than a treasure, a persistent warm
light and page, and a measured **13.0-call** prop delta. **Wick's Almost-Works
Bench** is the second at `447a330` (feature `ac4898a`): a crank bench beside the Falls mill, a real
**ALMOST → WORKS*** sign, a baked line in Wick's voice, a persistent working
state, 18 new focused checks, native capture 53/0 in 85 s with a real
arrival walk, rebuild and fresh boot, and native campaign
108/0 in 366 s. **Page Puff's Choose the Next Page** is the third at
`fe43a46` (feature `d66a331`): a two-card sleepy/daring ending choice beside
Page Puff in Letterleaf Grove, each ending a baked `af_sky` line and a
persistent framed page/tableau, exactly one Codex Story page, an inert unchosen
card, reduced-motion hold, and a stand placed outside the nearby lesson's
10.5 m prompt so Page Puff's line cannot be cut. Audit hardening also adds one
`chosen` signal/writer, a hostile two-ending repair and a named Codex ending.
37 new focused checks, a 45/0 native capture in 94 s with a real arrival walk,
rebuild, reload and fresh boot, a separate Godot process 9/0 in 3 s, and a
measured **40.0-call** stand delta. The Grove
storybook, Tallybrook Falls mill wheel, Pattern Peaks pattern tower, Pebblecount
Cove lighthouse and Words puppet stage are all hand-authored Blender landmarks,
with the night-only **Moonribbon**, the dusk/night **Last Drop**, the dusk/night
**Cloud Button**, the low-tide **Tide Mail** and the dusk/night **Curtain Call**
as return reasons. The fifth slice's gate is **32/0 suite + 108/0 campaign in
614 s** (suite 215 s, campaign 396 s, 505 turn / 51 pitch, 0/0 fallbacks),
capture **32/0 in 58 s** with a measured **11.0-call** stage delta and
**5.89/7.31 ms** p95 at 1920×1010, `island_hours` **193/193**. The Words scene
is 373.0 calls. The **W-13 first slice** now ships at `d8cfd7e` + `f8b13a1` + `73aee29` + `f87b0a1`: the Cove's
authored stage/lesson/friend/beachcomber/curio groups merge by exact material and
the same native scene measures **690.0 authored → 408.0 batched calls** at
1920×1010 VSync off, saving **282.0 (40.9%)** and clearing the 450 target by
**42 calls** for that scene sample. The packaged Windows EXE now exists and
runs; its persistent-HUD-visible 1920×1010 Cove sample measures **620 → 350 calls**
(**270 saved, 43.5%**) with **728.5 MiB** peak process working set. An agreed
memory ceiling and next-busiest-scene samples remain. `godot-alpha.11.2` remains at `fea35f6`,
`godot-alpha.11.1` at `f7dbaf1` and `godot-alpha.11.0` at `c4a263e`; none moved.
Six of W-09's ten recorded placeholder targets are replaced; four remain. 11.15 replaces the repeated portal arch. The Lantern Hollow moon observatory is a bonus sixth landmark kind outside the recorded ten and is not counted.

**Alpha 11.5 is open as a cross-cutting gameplay and presentation slice at
`ca33d8a`, without closing 11.4.** The held Starbolt visibility bug is fixed
(it was forced invisible in the scene and both activation paths); repeated
rows remix safe numeric/shape pictures and swap in place after a wrong tap;
every solved board is a replay button with a gold ring that pays no second
reward; the Star Tree hub shape lesson replays too. The same pass adds a
teal muzzle emitter, landing dust, surface footsteps, bird/cave-drip/water
ambience and a solve bell. Native capture 37/0 in 40 s; held-tool sample
447.0 mean draws and 9.72 ms p95 against a 437.0 baseline (10.0-call delta).
This is a polish slice, not a claim of AAA completion; the remaining model,
environment, loudness, controller/touch and draw-call work stays on W-09,
W-11, W-12, W-13 and W-18.

**Playtest proportions and spike audit (7 Dec 2026, `2318b11`; no new tag).** The
stamped build is `builds/2026-12-06_1714_e3e5f40/StarlightHollow.exe`
(212,183,128 bytes, SHA-256 `4e151e6d…b261a6`, `godot-alpha.11.3`). The
playtest report that the blaster's scale against the Leafwhisk was wrong was
correct and the direction was **too small**: camera projection put the held
Starbolt at ≈18% of screen height against the Leafwhisk's drawn body ≈35%, so the
scene scale moved 0.48 → 0.64 and the hold 0.92 → 0.84 m, now ≈26%. Three
packaged `-NoPrewarm` route runs passed 46/0/0 with **139.3 / 139.5 / 138.9 fps
mean, p95 10.88–10.96 ms, worst 13.33 / 15.34 / 14.69 ms**; **7 / 44 / 21 frames
over 12 ms (0.1–0.8%), 0 / 1 / 0 over 15 ms, none over the 22.2 ms budget**.
No spike ships. The slowest frames repeat in the first-sunbeam window
(12.8–15.5 s) and at the sampling boundary but stay 7–9 ms under budget; the
gate now fails above three over-budget frames. **Closed at `godot-alpha.11.7`:** audit 3 reproduced **133.79 ms at the golden
bud** on 11.6 and found that `Hud._draw` returned before the glyph warm, so the
fix had never painted. The warm now sits above the guard, covers `☀◎Ⅱ`, and
turns 8 yaws × 3 pitches from the approach spot. Five packaged runs, the first
cold run included, are 46/46 with **0 frames over 22.2 ms**; golden bud
**11.11–13.24 ms**, second-pass ring **11.67–13.99**, arch **10.42–10.61**,
lesson arrival **9.59–12.09**, lesson solve **6.66–9.76**, practice carry
**10.46–12.45**. Remaining: the 14–17 ms startup/first-control draw cost and
broad-hardware review. The worst-frame gate is now mean ≥75 fps, p95 ≤22.2 ms and at most three over-budget frames.

**Packaged first-five checkpoint (6 Dec 2026, `e010c53`; no new tag).** The
stamped Windows build is `builds/2026-12-06_2025_e010c53/StarlightHollow.exe`
(212,182,264 bytes, SHA-256 `5ad422c6…18a30`, `godot-alpha.11.3`, built 20:46
UTC). The EXE itself drove the complete route with the real Play button: **46
checks, 0 failures, 0 soft locks**, with the expected cold-open lines/cues,
walking onto both answer stones, first/practice/replay lesson states, unchanged
reward counts, an applied on-disk save and reloaded solved state, and **0
fallbacks**. The no-QA-prewarm interaction slice is **5,461 frames / 38.974 s,
140.1 fps mean, 7.14 ms mean, 10.61 ms p95, 11.23 ms p99, 14.15 ms worst (70.7
fps)**, 195 mean / 1,044 max draws, 9.16 / 4.02 ms process/physics; the explicit
save/reload transition is 47 ms and excluded. The 130–150 ms success-frame
stalls are fixed at product causes (first-use GPU particle pipeline, per-solve
chime generation, per-line narration file reopen). A covered product first-view
warmup now runs after the cold open and before control, so the final report does
not rely on the QA visual warmup. This is **automated evidence**, not human,
child, controller, touch or broad-hardware proof. Full suite 34/0. Next:
Falls/Hollow draw calls and human review.

**Previous packaged handoff checkpoint (6 Dec 2026, `0fdad48`; test follow-up
`eb8bd63`).** The Windows build is
`builds/2026-12-06_1848_0fdad48/StarlightHollow.exe` (212,152,320 bytes,
SHA-256 `ea331111…d3e9cd`). It boots into gameplay at **76.0 fps mean /
13.16 ms mean / 14.29 ms p95 / 23.99 ms worst (41.7 fps)** at 1920×1010 with
976 draws and **118** startup voice clips proven cached in the PCK. The former 146.85 ms sample was a cinematic line cue and is not re-measured
here; the first-use Honey clip load is fixed, and the remaining 22–24 ms spike
also appears with Dummy audio (22.75 ms), so it is not one audio driver. **The 45 fps
worst-frame floor is still open**, as are human listening, child pacing,
controller/touch and the Falls/Hollow draw-call pass. Next: profile that rare
frame, then those remaining W-13/W-18 items.

Development is continuous. A milestone, release or audit is a checkpoint, not an
ending: after verifying it, take the next highest-impact unblocked item. Every
milestone ships one defining feature, the coherence fixes it exposes, and one
quality slice so lighting, audio and performance do not starve. A version ships
when its feature and gates are done, not on a date.

Alpha 11.0 is **released** as tag `godot-alpha.11.0` at `c4a263e`. The First
Spark is in, the cold-open humour beat now plays before the first control
(snoring tree, falling leaf, “sunbeams first, manners later”), and the post-Cove
QA route follows the real Meadow path instead of reloading the island. A
continuous native capture is `godot/build/qa/first-fifteen-full-release/`:
**25 checks, 0 failures, 76 s**, with the 19-check route at **33 s**; that is a
**scripted route with perfect input and three capture waits**, not a child's
pace. Full suite 31/0; `opening_smoke` 50/50; `cinematic_smoke` 13/13. The
release campaign on `c4a263e` is **103/0 in 357 s**. The Windows export and
packaged smoke both report `godot-alpha.11.0`; the smoke passes at 116.4 FPS
mean / 8.33 ms p95. The tag points at release code `c4a263e`; the records
checkpoints follow. Tags are immutable and were not moved, so a tag
checkout shows the earlier pre-release records; HEAD is authoritative.

**Alpha 11.1 released** as annotated tag `godot-alpha.11.1` at code `f7dbaf1`.
Every island owns one authored hour and a findable hourglass; zapping it cycles
all seven hours and saves the child's choice. The release gate on `f7dbaf1`
passed **SUITE PASSED then CAMPAIGN PASSED: 32 scripts / 0 failures and 103
campaign checks / 0 failures in 382 s**; `opening` 53/53, `island_hours`
**80/80**, progression 23/23. A forced-unfocused campaign passed **103/0 in
374 s with 504 turn / 49 pitch injections**; the old direct yaw/pitch fallback
is gone. The tagged package is **192,954,392 bytes**; two smoke runs report
**`godot-alpha.11.1` at 116.4/116.7 FPS mean / 8.33 ms median / 8.34/8.33 ms
p95 / 634 mean draw calls / 129.7 MB video memory**. `det == 0` is fixed at its
real source: a Grove letter tween now ends at `0.01`, not zero, and the raycast
and creature inverses are guarded. **Alpha 11.2 is open with two playable
slices:** the night-only **Moon Kettle** and its daylight **Sun Teacup** in the
Meadow, plus the Grove's **Between Bell**, shared hour windows and the corrected
Codex ledger (post-tag `d42baf7`; `island_hours` **110/110**). Human/child listening,
child-paced play, controller, touch and a human visual review remain open
evidence.

### Milestones

| # | Milestone | Defining work | Done when |
|---|---|---|---|
| **10.9** | Learning by Doing | Replace the first quiz-shaped lessons with physical verbs; make the lesson-verb budget measurable | Meadow and Grove converted; pick count down; suite, campaign QA, native capture and Windows export green |
| **11.0** | The First Fifteen Minutes | Cold open with humour, mystery and a discovery before the first gate | **Released** as `godot-alpha.11.0` at `c4a263e`: cold open, 19/33 s scripted route, 25/0 full capture, 50/0 opening, 31/0 suite, 103/0 release campaign, versioned Windows export + packaged smoke. Human/child evidence open |
| **11.1** | Every Island Has an Hour | Per-island lighting, atmosphere and environmental storytelling | **Released** as `godot-alpha.11.1` at `f7dbaf1`: release gate 32/0 suite + 103/0 campaign in 382 s; `island_hours` 80/80; forced-unfocused 103/0 with 504/49 injected steps; packaged smoke 116.4/116.7 FPS / 634 mean draw calls; det warnings fixed. Human evidence open |
| **11.2** | Secrets Worth Telling | Exploration, collectibles, replayability, postgame returns | **Released** as `godot-alpha.11.2` at `fea35f6`: Moon Kettle, Sun Teacup, Between Bell, shared hour windows, corrected Codex ledger; gate 32/0 suite + 103/0 campaign in 449 s, native three-find capture 34/0 in 46 s, `island_hours` 110/110. Human evidence open |
| **11.3** | Faces and Places | Original Blender landmarks, props and expressive animation | **In progress (6/10).** Grove storybook and Moonribbon tagged at `00a640e`; Falls mill wheel and Last Drop at `fcecd25`; Peaks pattern tower and Cloud Button at `df37f31`; Cove lighthouse and Tide Mail at `22cb51e`; Words puppet stage and Curtain Call at `a5c9320` (no new tag). Final gate 32/0 + 108/0 in 614 s, `island_hours` 193/193, capture 32/0 in 58 s with measured 11.0-call delta and 373.0-call Words scene; the separate Cove scene is 688.0 calls, so the absolute 450-call pass remains W-13. Four recorded targets and character idles remain |
| **11.4** | Honey and the Others | Relationships, visual comedy, supernatural encounters | **7/7 character beats shipped; depth and postgame arcs open.** Honey's Nest ships at `ed5695d`: a hidden Star Tree discovery, one baked line, one Codex Story page, a persistent warm world change, and 212/0 focused checks, 29/0 capture in 79 s, 32/0 suite in 193 s and a final 108/0 campaign in 360 s. Wick's Almost-Works Bench ships at `447a330` (feature `ac4898a`): an ordinary-ray crank bench beside the Falls mill, a real ALMOST → WORKS* sign, a baked `story-wick-bench` line, one Codex Story page, persistent gear/bird/lamp state, reduced-motion hold, 250/0 focused checks, native capture 53/0 in 85 s with a real arrival walk, rebuild and fresh boot, suite 32/0, campaign 108/0 in 366 s and a green Windows export/smoke. Page Puff's Choose the Next Page ships at `fe43a46` (feature `d66a331`): a two-card sleepy/daring choice beside Page Puff in Letterleaf Grove, two baked `af_sky` lines with exact captions, one allow-listed Codex Story page, a persistent framed page/tableau/lamp, an inert unchosen card, reduced-motion hold, a hostile two-ending repair, a named Codex ending, and a stand placed outside the nearby lesson's 10.5 m prompt, 287/0 focused checks (37 new), native capture 45/0 in 94 s with a real arrival walk, rebuild, reload and fresh boot, a separate Godot process 9/0, suite 32/0, and a measured 40.0-call stand delta. Character beats on Grove, Peaks, Cove and Hollow, two hauntings and postgame relationship evolution remain. **Seam exception:** all three beats deliberately use the existing Scenery/ZapTarget/save/voice/Codex seams, not a sixth `landmark_art.gd` landmark; the registry and rotor seam are untouched |
| **11.5** | Sound That Carries | Music, ambience, SFX and voice balance | Loudness map across four voices; ambience beds; no overlapping lines in a capture audit |
| **11.6** | Hands and Eyes | Movement, camera, targeting, controller, UI, accessibility | All four inputs on every core action; remap; caption scale; camera never traps |
| **11.7** | Forty Frames of Headroom | Draw calls, memory and frame pacing on the ROG Ally Z1 | **In progress (packaged Cove slice).** `d8cfd7e` + `f8b13a1` + `73aee29` + `f87b0a1` merges Cove static art by exact material and measures **690.0 → 408.0** calls in the hidden-HUD native world at 1920×1010 VSync off (**282.0 saved, 40.9%**). The packaged EXE is now built and launched; its **persistent-HUD-visible** 1920×1010 Cove sample measures **620 → 350** calls (**270 saved, 43.5%**) with **728.5 MiB** peak process working set. The packaged first-five route at `e010c53` then measured **140.1 fps mean / 7.14 ms mean / 14.15 ms worst (70.7 fps)** with 195 mean / 1,044 max draws and **0 input fallbacks**, clearing the 45 fps floor with the product warmup in place. An agreed memory ceiling and next-busiest-scene samples remain |
| **12.0** | The Whole Story | Campaign, mystery, finale and postgame refinement | Three fresh packaged saves (both endings and an unusual order); pacing |
| **12.1** | The Save Matrix | Every published save, both endings, unusual orders, hostile saves, accessibility settings | Matrix green on packaged builds; no lost progress |
| **12.2** | Release Candidate Validation | Offline, controller, touch, installer, hardware matrix, docs | RC checklist green; fix-only from here |
| **Beta 1 RC** | Content complete, fix-only | No P0/P1; hardware matrix; offline verification; accessibility; release checklist |
| **1.0** | Stable promotion, owner-gated | Fix-only hardening; zero known P0/P1; hardware and accessibility matrix signed; owner decides |
| **After 1.0** | Post-launch seasons | New places, secrets and activities from player evidence; roadmap expanded before the queue empties |

### The ten workstreams

| ID | Workstream | Priority | First action |
|---|---|---|---|
| W1 | Education as physical play | 1 — 10.9 | Done: inventory, seven conversions and the budget gate. Next: convert Falls and Peaks with the wheel, sluice and song-stones; lower the budget |
| W2 | First 15 minutes | 2 — 11.0 | Released as `godot-alpha.11.0` at `c4a263e`: First Spark, cold-open beat, post-Cove path fix, 25/0 full capture, 103/0 release campaign and versioned export |
| W3 | Exploration, secrets, collectibles, replay | 3 — 11.2 | **Released in `godot-alpha.11.2` at `fea35f6`:** Moon Kettle, Sun Teacup, Between Bell, hour windows, Codex ledger and a three-find native capture; next three postgame return reasons per island |
| W4 | Lighting, scenery, atmosphere, storytelling | 4 — 11.1 | **Released in `godot-alpha.11.1` at `f7dbaf1`:** seven island hours, hourglasses, stars/fireflies/fog/lamps, saved choices, 32/0 suite and 103/0 release campaign |
| W5 | Original Blender assets and animation | 5 — 11.3 | Five of ten replaced (Grove book, Falls wheel, Peaks tower, Cove lighthouse, Words stage); five and the expressive-idle pass remain |
| W6 | Honey, NPCs, comedy, supernatural | 6 — 11.4 | **Three slices:** Honey's private Star Tree nest (`ed5695d`), Wick's Almost-Works Bench beside the Falls mill (`447a330`, feature `ac4898a`) and Page Puff's picture-ending choice in Letterleaf Grove (`fe43a46`, feature `d66a331`), each an optional ordinary-ray character page. Next: Grove, Peaks, Cove and Hollow beats, then two hauntings and postgame relationships |
| W7 | Music, ambience, SFX, voice balance | 7 — 11.5 | Measure loudness; add ambience beds; verify ducking |
| W8 | Movement, camera, targeting, controller, UI, accessibility | 8 — 11.6 | Controller glyphs and remap; camera collision; caption scale |
| W9 | Performance for the Ally | 9 — 11.7 | Profile the busiest scene; cut draw calls; measure memory |
| W10 | Campaign, mystery, finale, postgame | 10 — 12.0 | Full-campaign save matrix and pacing; refine both endings and the postgame loop |

These ten rows are the owner's priority index; `docs/BACKLOG.md` breaks them
into W-01…W-17 tasks, which own the scope. A milestone ships when its tasks and
gates are done.

Standing rules: Windows-first delivery, portable storage beside the EXE,
offline play, no failure or loss, all four inputs, every objective spoken and
pictured, no reading required, and the autonomous gates (full suite, campaign
smoke, native capture, exported-pack boot) as the release gate. Owner
playtesting is welcome but is not a dependency.

## Done

- **Godot Alpha 11.1 — Every Island Has an Hour** (5 December 2026,
  `godot-alpha.11.1` at `f7dbaf1`): seven hour moods, saved hourglass choices,
  release gate 32/0 suite + 103/0 campaign in 382 s, forced-unfocused 103/0 in
  374 s with 504/49 injected look steps, tagged package 192,954,392 bytes and
  116.4/116.7 FPS mean smoke. The first 11.2 slice, the night-only Moon Kettle,
  ships in the same tag. Human/child/controller/touch evidence stays open.
- **Godot Alpha 10.9 — Learning by Doing** (5 December 2026,
  `godot-alpha.10.9`): both Meadow and all five Grove stations teach by carrying
  a rune stone to a hollow or stepping the stones in order; no answer row is
  left on the opening path. The shape tutorial's stones are physical, the carry
  ring cannot auto-deliver, stepping back over a placed letter is neutral, and
  `docs/education-inventory.md` + `lesson_budget_smoke.gd` hold the remaining
  quiz count at 22 stations / 14 staged puzzles. Full suite 31/0, campaign 103/0,
  Windows export and packaged smoke green. Published as a pre-release on
  5 December 2026 (run 47482547824, 62 assets). Note:
  `docs/iterations/70-alpha10.9-learning-by-doing.md`.
- **Godot Alpha 8.5 → 10.8** (3–5 December 2026): the five-island campaign,
  both story endings, the Star Tree finale and the persistent postgame, ending
  at `godot-alpha.10.8` (tag `1b15127`). Detail in `ALPHA9_PROGRESS.md` and
  `docs/iterations/`; the 10.8 note is `docs/iterations/68-alpha10.8-the-key-comes-home.md`.
- **Godot Alpha 7** (3 December 2026, `godot-alpha.7`): five optional island
  quests with real pickup, carrying, placement and stepping verbs; six
  hand-built quest props; composed themes for every island; spoken quest
  guidance and Honey reactions; a normal-campaign control test; and Windows and
  Android builds with screenshots, checksums and credits. This is the playtest
  checkpoint before the next production milestone.
- **Godot Alpha 6** (3 December 2026, `godot-alpha.6`): a spoken wonder on every
  island landmark, deeper island lighting, HUD-visible screenshots, a
  ground-level meadow walk check and a real landmark zap check. Published with
  Windows x64, Android arm64, eight screenshots and checksums.
- **Godot Alpha 5** (3 December 2026, `godot-alpha.5`): five spoken chapters and
  landmarks, Star Tree finale, return lanterns, steadier movement and touch
  jump hold, solid scenery/curios/pond edges/island boundaries, 140-check
  adventure smoke, 97-check collision smoke, Windows PE32+ export and an Android
  arm64 APK. Published with eight 1280×720 screenshots including the ending.

## Done — earlier

- **Web track, 0.1.0 → 0.1.5-beta.48** — the archived Electron/Three.js game
  (270 tests, 767 clips, Windows and Android packages). Its full milestone,
  acceptance and known-issue history is in `docs/archive/ROADMAP-web.md`; it is
  not active work.
