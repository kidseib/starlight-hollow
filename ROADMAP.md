# Roadmap

Ordered by what most helps a five-to-ten-year-old play on their own. Milestones
and their acceptance criteria live in this file; item detail is in
`docs/BACKLOG.md`. Updated at the end of every milestone.

## Mission mode — the road to Beta 1

The product is the native Godot 4.7.2 adventure on `godot-development`,
Windows-first. `MISSION_STATE.md` is the live checkpoint and `AGENTS.md` §14 is
the operating contract. Alpha 8 and Alpha 9 are closed history; Alpha 11.0 (tag
`godot-alpha.11.0` at `c4a263e`, released 5 December 2026) is the current
published build. Alpha 11.1 is **in progress** on the branch and is not tagged.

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

**Alpha 11.1 campaign-green, not released** on code `0da9c25` (following
`3f0c65a`). Every island owns one authored hour and a findable hourglass;
zapping it cycles all seven hours and saves the child's choice. The seven moods
are captured in `godot/build/qa/hours-111-final4/`. The final suite is **32/0**
with `opening` 53/53, `island_hours` **74/74** and progression 23/23; native
hours are **30/0 in 67 s**. The final versioned package is **192,915,720 bytes**
and two packaged smoke runs report **`godot-alpha.11.1`** at **117.2/117.5 FPS
mean / 8.33 ms median and p95 / 741/742 mean draw calls / 129.6 MB video
memory** (the +10% draw-call envelope is 814). The native full campaign is
**green: 103/0 in 400 s**. The measured mechanism behind the variable pre-fix
stops is the native window's look state (visible mouse, ignored injected
yaw/pitch), not a fixed collider; the five historical points were not each
separately re-instrumented. The harness now falls back deterministically when
the mouse is not captured. A forced-unfocused diagnostic passed 100/103 and
missed only the optional Ferny nook chain. Human/child listening, child-paced play, controller,
touch and a human visual review remain open evidence. No 11.1 tag or release
exists.

### Milestones

| # | Milestone | Defining work | Done when |
|---|---|---|---|
| **10.9** | Learning by Doing | Replace the first quiz-shaped lessons with physical verbs; make the lesson-verb budget measurable | Meadow and Grove converted; pick count down; suite, campaign QA, native capture and Windows export green |
| **11.0** | The First Fifteen Minutes | Cold open with humour, mystery and a discovery before the first gate | **Released** as `godot-alpha.11.0` at `c4a263e`: cold open, 19/33 s scripted route, 25/0 full capture, 50/0 opening, 31/0 suite, 103/0 release campaign, versioned Windows export + packaged smoke. Human/child evidence open |
| **11.1** | Every Island Has an Hour | Per-island lighting, atmosphere and environmental storytelling | **Campaign gate green on `0da9c25`, not tagged**: seven moods captured; final suite 32/0 (`island_hours` 74/74), native hours 30/0, native campaign **103/0 in 400 s**, packaged smoke 117.2/117.5 FPS / 8.33 ms median and p95 / 741/742 mean draw calls (814 envelope). Human evidence remains open |
| **11.2** | Secrets Worth Telling | Exploration, collectibles, replayability, postgame returns | Ten new finds; three return reasons; collection ledger; no dead ends |
| **11.3** | Faces and Places | Original Blender landmarks, props and expressive animation | Ten most visible placeholders replaced; sources, hashes and credits recorded; captures |
| **11.4** | Honey and the Others | Relationships, visual comedy, supernatural encounters | A character beat on every island; two hauntings; postgame relationships evolve |
| **11.5** | Sound That Carries | Music, ambience, SFX and voice balance | Loudness map across four voices; ambience beds; no overlapping lines in a capture audit |
| **11.6** | Hands and Eyes | Movement, camera, targeting, controller, UI, accessibility | All four inputs on every core action; remap; caption scale; camera never traps |
| **11.7** | Forty Frames of Headroom | Draw calls, memory and frame pacing on the ROG Ally Z1 | ≤450 mean draw calls; p95 ≤16.6 ms at 1080p; memory measured and bounded |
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
| W2 | First 15 minutes | 2 — 11.0 | Released as `godot-alpha.11.0` at `c4a263e`: First Spark, cold-open beat, post-Cove path fix, 25/0 full capture, 103/0 release campaign and versioned export; next 11.1 |
| W3 | Exploration, secrets, collectibles, replay | 3 — 11.2 | A second layer of finds that rewards curiosity, then three postgame returns |
| W4 | Lighting, scenery, atmosphere, storytelling | 4 — 11.1 | **Campaign-green:** seven island hours, hourglasses, stars/fireflies/fog/lamps, seven captures and saved choices; final campaign 103/0; see `0da9c25` |
| W5 | Original Blender assets and animation | 5 — 11.3 | Replace the ten most visible placeholders; add expressive idles |
| W6 | Honey, NPCs, comedy, supernatural | 6 — 11.4 | Give Honey a running scheme and the others opinions; stage two hauntings |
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
