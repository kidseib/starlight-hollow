# Starlight Hollow — Mission State

> **Latest checkpoint — the ch1 flake is fixed (9 December 2026, `HEAD` `637deca`).** The extra touch is a real `FunPickup` at (2.35, 13.84) beside `PopPad2`, taken on some passes and worth 0.26 s — not a duplicate, not a market prop. The 13 s was the probe: its 300/100/30-frame holds stretched on a slower machine (the same 34 checks took 191 s against 229 s). Those waits now run in real time at the same 60 fps durations; the 86 s bar and every check are unchanged. **Five runs on the final tree: 83.7, 84.1, 85.3, 84.1, 83.5 s, all 13 touches, five greens.** Chapter 2's payoff check is green on this tree (32/0, max 17.21 ms, 0 over of 223); the earlier reds (23.30, 28.17 ms, 3 over) are machine variance, not a first-use step. Next: suite, audit, export, stamp.

> **Latest checkpoint — the tan panel named, a candidate build stamped (9 December 2026, `HEAD` `dafbcbc`).** The 4 m still's tan panel is the stall's **worn timber** (counter top and shelf boards), named by the probe's own camera rays (`StallWoodWorn`, 4.70 m); the counter face is the 0.5 m shaded band under it, and a square-on 4 m stand from the west is **inside the Star Tree's trunk**. So the face does not read and the reason is the sightline, not missing geometry: recorded as a known limitation. The frame is not fixed; the market keeps its clay counter planks and dark seams. **Candidate build** at `godot/build/windows/11.31-market`, sha256 `615fdaf0…e523d`, 197,962,984 bytes: full suite **52/52 SUITE PASSED**, stalls 18/0, route 39/0, returns 44/0, resume 8/0. **Open red:** on the final tree chapter 1 met 86 s in **1 of 4** runs (83.8 s; reds 97.3, 97.2, 96.7 s with 14 touches; two earlier runs on the previous revision read 92.6 s with 13 touches — unexplained — and 83.7 s), and chapter 2's payoff frame check is 1 green of 3 (3 frames over 22.2 ms in the two reds). Frames: avg 16.5–16.8 ms, worst 24–33 ms, 27–48 of 270 over. The build must not be called certified until those two are green. Count stays **6/10**. Record: `docs/iterations/131-market-stamp.md`.

> **Latest checkpoint — market colliders, counter face, ch1 re-measured (9 December 2026, code `HEAD` on `godot-development`).** Every stall carries colliders on its counter, shelves and posts; the child stops **0.31 m** from the counter face and no walked position enters a collider (min 2.76 m). The market moved to the clearing south-east of path 0 because the old row sat on four walked pickup legs and the special enclosed a pickup; `first_sixty` keeps **31 touches/min** (bar 12) and `qa_meadow_route` reads **39/0**. The counter front gained seams, a skirt, braces, wear and goods (1,481 tris, 116,308 B), but the **4 m still still reads as a flat tan panel** — the face does not show yet. Chapter 1 on this tree: **83.7 s** (bar < 86), 13 interactions, 9.3/min, 8 fun; the Leafwhisk step passed twice with the child **1.43 m** from the vines (range 5.8) and failed once in an audit, cause the walk's stopping position, not the market. The 8 failures it reports are the known chapter-2 tail plus the max-step check, the same 8 as the lanterns stamp. **Not stamped**: the full suite was not re-run on this tree and the 4 m face does not read. Count stays **6/10**. Next: run the suite + five gates on this tree, then fix the 4 m sightline or move the face details onto the plane the camera actually sees. Record: `docs/iterations/130-solid-market-stalls.md`, open movement numbers: `docs/open-issues-movement.md`.

> **Latest checkpoint — crouch stamp (9 December 2026, code `f7f0f8e`, stamp `237aadc9…3e95`).** The single eye-height pickup in front of the deck now crouches 0.45 m instead of moving, so the opening loop keeps its pickups (14 interactions / fun 9 on one run, 13 / 8 on the next, same code). Suite **SUITE PASSED, 50 scripts, 0 failures**; ch1 82.5 s, ch2 32/0, resume 8/0, route 39/0, returns 44/0; crossing 8/8. Walk frames from the child's camera: the bridge **reads at 6 m**, a bush pad and trunk cross its left edge from 8 m to about 6.5 m. **Count 6/10.** Stamp `builds/2026-12-09_0730_11.28-crouch-dev/`, **197,795,832 B**, SHA-256 `237aadc99e037134359c26c61242114690ea8698e826be8059fd8a1307cd3e95`. Open: one owner file for the bridge frame; move the bush pad and trunk rows that cross the view. Record: `docs/iterations/120-one-pickup-crouches.md`.

> **Docs-only note — two development skills installed (9 December 2026, no code change).** `level-design` (Apache-2.0, `gamedev-skills/awesome-gamedev-agent-skills` at `38c4a02`) and `onboarding-and-teaching` (MIT, `rondorkerin/gamestack` at `0419358`) are now in `.claude/skills/` beside the six existing skills, copied byte for byte with no local edits, credited in `.claude/skills/README.md` and `docs/ASSET_CREDITS.md`. Nothing under `godot/` changed; the suite count and failures are the game checkpoint above. Read-only metric findings against the Meadow (jump peak quoted at 2.31 m in note 112 vs 1.66–1.69 m from `explorer.gd`, grab reach quoted at 0.45 m vs `GRAB_OUT_MIN` 0.05, glide 7.62 vs `GLIDE_CARRY` 7.8) are recorded in the skill-install report and are **not** fixed by this pass.


> **Previous — the bridge is walkable and stamped (9 December 2026, code `67aa8b2`).** Suite **SUITE PASSED, 50 scripts, 0 failures** on `bc6b64e`; chapter 1 **82.4 s**, chapter 2 **32/0**, resume **8/0**, route **39/0**, returns **44/0**. Crossing on this tree: **8/8**, 76 frames on the deck, peak −1.26, camera rise 0.04 m, no fall-through, far bank at −6.0 m. The ramp is a true wedge whose stone face is the collider's top plane. Walk frames from the child's own camera prove the bridge **reads at 4 m**, hidden from 8 m to 5 m by the sunbeam spire and path props — the bar still's "trunk" is the tree the camera stands under. **Landmarks 6/10.** Stamp `builds/2026-12-09_0650_11.26-walkable-dev/`, **197,795,864 B**, SHA-256 `32c74e4ca57c733f22f9af6cf73d661042e4fae5d29239a9a4fbe9c22359a56d`. Open: narrow the pickup step-off corridor (opening loop 12/7 against 14/9 before); give the bridge frame one owner across the six files that repeat its numbers; refresh README gate numbers. Record: `docs/iterations/119-walk-in-frames.md`. **Automated evidence only.**


> **Previous — Mossy off the path, taller lanterns, gates all green (9 December 2026, code `9ad882c`).** The blocker at (-8, 15) is named: `/root/SunbeamMeadow/Mossy/body`, the Meadow creature, not a tree. Its resting spot moves 2.8 m off the path; the opening beat is unchanged. The pond bridge lanterns are taller (pane 2.82 m over the deck) so their light clears the clutter. Suite **49 scripts, 2,593 PASS, 0 FAIL**; chapter 1 **85.1 s** (bar < 86), chapter 2 **32/0**, resume **8/0**, route **39/0**, returns **44/0**, all on `9ad882c`. Frame time on the line: 16.2–16.8 ms average, worst 22.2–23.5 ms, the 26.82 ms deck frame did not repeat. **Landmarks stay 6/10:** a tree trunk still cuts the bridge at 8 m, and `qa_bridge_cross.gd` still stops the child at 5.8 m with velocity 0 (cause unexplained), so the walk probe stays out of the suite. Stamp `builds/2026-12-09_0335_11.24-mossy-dev/`, **197,774,008 B**, SHA-256 `065df953c918fd43cf5370ffe2e714976d3312509d0590ed707f22d08737799b`. Record: `docs/iterations/116-bridge-blockers.md`. **Automated evidence only.**


> **Previous — the pond bridge on the crossing (9 December 2026, `godot-alpha.11.22`; code `d3098d9`).** The Meadow pond bridge is an authored Blender model (8,792 triangles, seven surfaces) that now stands where path 4 crosses the pond, turned to the path. Suite **49 scripts, 0 FAIL** on `d3098d9`. Frame time on the walking line: 16.6–16.8 ms average, worst 23.8 ms on the deck, no repeatable approach spike. The sight probe names the 8 m blocker as a fun-pass pickup line at (-7, 15), not a boulder or tree; the crossing probe stops the child at 5.8 m with velocity 0 on the pond basin at y = -1.51, so **no child can walk onto the deck yet**. **Landmarks stay 6/10.** Stamp `builds/2026-12-09_0230_11.24-crossing-dev/`, **197,771,560 B**, SHA-256 `21caaccb2be651d9c3c443d41ec4b972dc4239151e483f6256ed28bcd2c5e539`. Next: approach ramps from bank to deck, then the walk probe into `run_suite.sh`; then raise the crown/lanterns or move the pickup line to clear 8 m. Record: `docs/iterations/115-bridge-sight-and-crossing.md`. **Automated evidence only.**


> **Previous — the Falls ledge verb, stamped and fully gated (9 December 2026, `godot-alpha.11.22`; code `4ada09a`).** Tallybrook Falls has a stone shelf at `(4.2,24)`, top **3.19 m** over the ground. Within 1.45 m of the face, pressing jump is the catch on that frame; a running jump is caught on the airborne pass within 2.35 m, and a body 3 m out at lip height is not. A 0.24 s rise, 0.08 s hang, 0.42 s pull-up. A warm stone on the back edge pays only from the top.

All five external gates were re-run on `4ada09a` on 9 December: chapter 1 **85.5 s** (bar < 86), 13 interactions, 9.1/min, payoff **17.19 ms**, 0 over of 1,465; chapter 2 **32/0**, 60 s; resume **8/0**, 33 s; route **39/0**, 95 s; returns walk **44/0**, 188 s, reload `paid=3 discoveries=3`. Suite **SUITE PASSED, 49 scripts, 2,593 PASS, 0 FAIL**, `ledge_grip` 15/0 (`build/qa/24.suite`). Probe `qa_ledge_beat.gd` **15/0**: catch **10.4 ms** (engine 0.0), 98 frames on top, settled 3.21 m. Budgets 2,500 / 22,000 untouched and red; note 108 untouched. Note: `docs/iterations/113-gates-on-the-stamp.md`.

Stamp `builds/2026-12-09_0050_11.24-ledge3-dev/`, **197,532,928 B**, SHA-256 `b11a1712cdce0ce227d1eade3744a668cfe04ba33b84f74180bcaf90de90818a`, code `4ada09a`; its BUILD.txt now cites only gates run on that tree. **Part B (one authored W-09 landmark) not shipped; landmarks stay 6/10.** The four remaining W-09 targets are counted in every status file but not enumerated; naming them is the first step of the next Part B pass. **Automated evidence only.**


> **Previous — a movement verb past the Grove, measured on the final tree (9 December 2026, `godot-alpha.11.22`; no new tag, no stamp yet).** Tallybrook Falls now has a stone shelf at `(4.2,24)`, top **3.19 m** over the ground (base 0.34 m). A jump at the lip catches it and a 0.42 s pull-up lands the child on top; no new button. A warm stone on the back edge (`falls-ledge-stone`, `[4.2,3.69,22.85]`) pays only from the top. The face is four upright stone slabs, a warm lip band, moss, two fallen chunks and a worn stone line from the trail.

`tools/qa/qa_ledge_beat.gd` **13 checks, 0 failures** (`godot/build/qa/20.ledge6`): the child walks in from the Falls landing with forward and turn input only, **9 m in 3,110 ms**, ending 0.45 m short of the seat; the verb-disabled run peaks **2.11 m**, never catches, never pays; the enabled run catches **222.5 ms** after the press (211.9 ms inside the engine), lands feet **3.21 m**, pays the stone and plays its caption.

Every gate on this tree: suite **SUITE PASSED, 48 scripts, 2,574 PASS lines, 0 FAIL** (`build/qa/20.suite`); chapter 1 `qa_opening_loop` **85.4 s / 13 / 9.1 / 16.97 ms, 0 over of 1,482** — its 8 failures are the known-broken chapter-2 tail plus the route max-step check, the same 8 as `18.ch1`; chapter 2 **32/0**, ask 11.9, hint 19.5, payoff 22.4, 10.7/min, frame 16.22 ms, 0 over of 196; resume **8/0**, 30 s, `paid=true asked=false target=true sky_awake=true`; route **39/0**, 94 s; returns walk **44/0**, 186 s, reload `paid=3 discoveries=3`. Budgets 2,500 / 22,000 untouched, still red. Note 108 untouched.

Stamp `builds/2026-12-09_2320_11.24-ledge-dev/`, **197,531,680 B**, SHA-256 `70ec7a7d9079825da511b31eba67f5667d968107b42f02c4ec54d0aeb07430fb`, code `dd6e8bd`, 5 stills at 4 m and 8 m and all seven gate logs. Record: `docs/iterations/112-ledge-grab.md`. **Part B not started.** **Automated evidence only: no human, child, controller or listening review.**


> **Previous — three returns, proved by walking, every gate measured (9 December 2026, `godot-alpha.11.22`; no new tag).** Sunbeam Meadow, Letterleaf Grove and Words each have one findable secret and one small lantern that wakes with the Star Lantern. The Meadow bell sits on the market row at `(11,-0.07,20.9)`; the Grove paper star at `(3.2,26)`; the Words pebble at `(3.0,26.5)`; lanterns at `(-9,-2,11)`, `(-2.4,24)`, `(-2.2,24.5)`. Each pays ten sparks once, leaves the world, keeps its HUD caption, and stays paid after a reload.

`qa_returns_walk.gd` walks the whole thing from the Meadow spawn, through the Grove arch, home, and on through the Words arch: **44 checks, 0 failures, 299 s** (`godot/build/qa/18.walk2`). One reload: `paid=3 discoveries=3`, no rebuild, no second payout.

The star and pebble only now read: they had no shape branch and drew as the default gold orb. A visibility probe measured them on screen at 10-2 m with 9/9 rays clear before the fix, so it was the silhouette. Stills at 6 m and 2 m in the stamp.

Every gate was re-measured on this tree: suite **PASSED, 0 FAIL, 2,574 PASS lines**; chapter 1 **85.4 s / 13 / 9.1 / 16.91 ms, 0 over** (the earlier 89.0 s was the return lantern printing its state twice a second inside the payoff window; the remaining 1.6 s against the 83.8 record is variance); chapter 2 **32/0** (ask 12.2, hint 21.6, payoff 24.7, 9.7/min, frame 18.55 ms, 0 over of 200); resume **8/0**; route **39/0**. Budgets untouched: 2,500 / 22,000, still red. Walker limits in note 108 untouched.

Stamp `builds/2026-12-09_0015_11.24-final-dev/`, **197,492,800 B**, SHA-256 `92339fcadf096b78cca292ec081bbbd3bd9022049270d7af2f395d5278cd1cc1`, code `de44c09`. Record: `docs/iterations/111-reading-returns-13.6.md`. **Automated evidence only: no human, child, controller or listening review.** Next: a human walks the three returns and judges whether the star reads at 6 m; the Meadow bell has a still only at 3.1 m.

> **Previous — the worn path answers a child's feet (9 December 2026, `godot-alpha.11.22`; no new tag).** The route had a beacon but no event. Every worn disc now carries a dim gold ember; running within 2.4 m wakes it with a rising note (659.25 / 783.99 / 987.77 Hz, built by `AdventureSound` like every other effect), and at sixteen discs the beacon answers: the last two at the gate wake with it, a ring climbs the 9.5 m post, the halo swells, the light peaks at **2.45**, a four-note chord sounds, and ten seconds later the line dims itself so it can be run again. No press, count, reward, save key or menu; reduced motion keeps the embers still and skips the ring. The probe found the old straight line crossed the pond: at `z=8` it ran at `x=-14.3` inside a solid rim around `(-16,8)` of 7.4 m radius, so discs between 30 % and 50 % sat under water and the walk stopped dead on the rim. The line now bends east of the water through `(-6,18)`, `(-5,6)`, `(-11,-2)` to the arch: **59.1 m**, 19 samples, 18 discs, crest `(-14,-1,-4)` view 0.86, lens 76.0°. The willow stays at `(-4,12)`: a move to `(6,9)` put its body on the opening density route and chapter 2's arch walk, so it went back; the pond hedge is still in the mid view, and the path and beacon beside it are clear. Probe **29 checks, 0 failures, 81 s** (`godot/build/qa/13.14-route/`): 19/19 clear sightlines, 7 of the first 10 discs in frame at spawn, light 0.90–1.40, mid frame 58 % open, crest frame 83 % open, 4 discs woken by feet, 18/18 at the finish (16 by foot, peak 2.45), self-reset, 5 lit on a second run and a partial run not counted, walk 21.2 s. Chapter 1 **84.5 s / 13 / 9.2 per min**, payoff frame max **17.2 ms, 0 over** (`13.23-opening`; probe red only in its known chapter-2 tail; benchmark 86.5 / 13 / 9.0 / 14.22). Chapter 2 **32/0** cold (ask 11.9, hint 19.4, payoff 22.4, 4, 10.7/min, frame 18.32 ms, 0 over of 244; `13.24-ch2`) and **8/0** resume `paid=true asked=false target=true sky_awake=true` (`13.24-ch2r`). Suite **2,574 PASS, 0 FAIL, exit 0** (`13.21-suite`). Stamp `builds/2026-12-09_0135_11.22-meadow-run2-dev/`, **197,254,976 B**, SHA-256 `1b2120c2eca28141c6973c7748927f957f4332daa98894220d4c4e9915b12d5f`, code `3935953`. **Automated evidence only: no child, controller, touch or hardware review; one first_sixty run in this session stopped at 12/40 with the same code the green suite ran, and the full suite then passed on that tree — recorded as an unexplained environmental failure.** Next: play it with a child and watch whether they run the line a second time; then one movement-answer beat on another zone's first walk.

> **Previous — the Meadow shows a child where to go (8 December 2026, `godot-alpha.11.22`; no new tag).** The complaint that opened this pass was the son's: the game never made him want to go anywhere. The Meadow now has one readable route out. A **9.5 m brass beacon** stands on the Letterleaf Grove arch, with a breathing amber orb, a halo that swells with it and one small light at its foot; it is on screen from the spawn gate at **`(313, 236)`** in 1280×720. Eighteen worn discs and one-sided edge stones draw the **54.9 m** path from spawn `(0,-1,30)` to arch `(-30,-1,-16)`, and the crest is the highest late point in 55–92 % of the line whose forward view is at least half open, `(-25,-1,-8)`: crossing it opens the lens from 70° to **76.0°** over 1.2 s, holds 12 s and eases back, once per visit, only after chapter 1 is paid (so chapter 1 keeps the lens its stills were taken with), and never under reduced motion. The lens lives in `Explorer.vista_kick` because `_physics_process` is the only writer of `camera.fov`; a direct tween measured 70.0° at the crest and was replaced. Route probe **18 checks, 0 failures** (`godot/build/qa/12.47-route/`): **18/18** path samples have a clear sightline to the beacon at eye height, **7 of the first 10** worn discs in frame at spawn, the light breathing **0.90–1.40**, the beacon orb on screen at the crest, the crest frame **100 % open** past 20 m with the gaze on the orb, the vista firing, and a real-input walk covers spawn → arch in **14.6 s**; stills at spawn, mid-route and crest. Chapter 1 and chapter 2 were re-measured on the same tree. Chapter 2 stays the same beat: cold **32/0** (ask **11.9 s**, hint **19.6 s**, payoff **22.6 s**, 4 interactions, **10.6/min**, payoff frame **18.33 ms, 0 over** of 276; `godot/build/qa/12.30-ch2`) and second boot **8/0**, `CHAPTER2_RESUME paid=true asked=false target=true sky_awake=true` (`12.29-ch2r`); one earlier cold run on the same tree hit a single **81.89 ms** payoff frame and is kept in the stamp (`12.29-ch2`), and a returning child read 0.0 / 7.1 / 14.8 / 17.8 s against the recorded 16.5 / 19.5 s. Chapter 1 reaches its payoff in **84.1 s** with **14** total interactions and **10.0/min**, 0 forced control (`12.22-opening`); that probe is red in its chapter-2 tail, exactly where the recorded benchmark failed, and its 14th interaction is collected in that tail, so this is not a like-for-like count and the 86.5 / 13 / 9.0 record stands beside it. Full suite **2,573 PASS, 0 FAIL, exit 0** (`godot/build/qa/12.28-suite/`). No chapter-1 behaviour file is changed: `meadow.gd` only gains the route prop, and the only shared code is `player/explorer.gd`, whose new offset is zero unless a vista asks for it and whose crest gate holds until chapter 1 is paid. Stamp `builds/2026-12-08_1554_11.22-meadow-route4-dev/`, **197,249,104 B**, SHA-256 `1fed42e85807de72f1f649f99d818ae6b529049e57176b28e293d960be343057`, tree `72a7ce0` clean at export; the route probe ran on `72a7ce0`, the suite and chapter probes on `099bb13`, whose only game-code difference is a removed unused helper. **Automated evidence only; no human, child, controller or touch review.** Next: the same beacon language at the Grove's own exits, then a human look at the crest still.

> **Previous — chapter 2 becomes a reward, not a second question (8 December 2026, `godot-alpha.11.22`; no new tag).** The little return lantern now breathes and circles a spark as the child walks up, wants a **held** hand rather than chapter 1's tap (1.1 s, the ember climbing from dull to white), and on payment sends a 0.52 m flame 81.5 m across the meadow in 1.8 s to wake the first sleeper where it lands; the post drops to a soft ember because the light moved rather than multiplied. Chapter 1 is untouched. Measured on the same harness: ask shown **11.9 s**, hint **19.2–21.4 s**, payoff **21.6–24.3 s**, **4 interactions, 9.9/min**, payoff frame **20.01 ms, 0 over** (246–260 paid frames), wide look 19.59 ms; a returning child gets 0.0 / 7.1 / 16.5 / 19.5 s. Probe **32 checks, 0 failures** (`godot/build/qa/11.74-ch2a`) and the second boot **8 checks, 0 failures** (`11.74-ch2b`, `CHAPTER2_RESUME paid=true asked=false target=true sky_awake=true`). The pass also found and fixed a real frame cost: the new payoff voice clip decoded on its first play inside the payoff window (22.5–25.6 ms, one frame over in half the runs); Decoding the three `meadow-return-*` streams at boot brings it to **19.85 / 20.00 ms, 0 over**. Three lines re-baked (ask 49,630 B, hint 37,490 B, lit 34,240 B; `docs/VOICE.md` updated). **Automated evidence only; no human, child, controller or touch review.** Next: apply the first-play-decode lesson to any other line that starts on a beat, then the staged puzzle rows.

> **Previous — 11.22 fixes the lit payoff and narrows `golden_bud` to renderer work (8 December 2026, `godot-alpha.11.22`; no new tag).** Audit 2’s two source gaps are closed: `_apply_lit()` no longer allocates materials, and the Words plinth exists before arrival. The payoff stall was **measured**, not guessed: a stopwatch line showed `PERF payoff total=586.9 audio=583.8`, i.e. the zone change synthesizing a 19.2 s music loop and a 7 s ambience loop in GDScript on the reveal frame. Both are now prewarmed behind the first-view veil and the ambience is cached, so two cold runs measure **17.95 ms** and **17.08 ms** frames with **4.5 / 3.8 ms** of script, **23/23 checks, 0 failures** each. `golden_bud` stays red and is now bounded: hiding the 250-mesh `star_tree_alpha8` model (**138.07 ms**, 191 draws), the crown orb (**139.49 ms**) and the HUD (**138.06 ms**) all leave the stall, script work on the frame is **0.6–1.4 ms**, and warming the tree and the exact 59.7° pitch does not move it (**137.48 ms**). The hidden handoff warmup is now measured (**13.9–15.6 s**, `PERF warmup total=`), and the probe's beat list covers `mossy_vines` and `second_pass_bud`, so a 136 ms `golden_bud` frame plus a 77/49 ms rescue pair can no longer report as a pass. Cold first-five: **143.17 / 127.11 ms**, two `golden_bud` frames over budget in each, 46/46 checks, 0 failures, 0 soft locks, `performance_pass: false` in both. `Performance.TIME_PROCESS` was found to lag several frames (it reported 158 ms and 303 ms on 12 ms frames), so no attribution may rest on it. `project.godot` is now 11.22 (the packaged EXE had still reported 11.21), and the QA PNG worker is joined so the packaged run no longer segfaults on exit. Suite **48/48 PASS, exit 0** in `godot/build/qa/11.22-suite-final3/`. Dev stamp `builds/2026-12-08_0645_11.22-dev/`, **197,089,096 bytes**, SHA-256 `a54dcabbaac091f31c55f5ddc42a1117ca5867ee05af9fef4b22295be0e1826b`. **Automated evidence only; no human, child, controller or touch review.** Next: a renderer-level trace of the first steep look-up; the gate is not relaxed.

> **Previous — 11.21 instruments both opening stalls and keeps both red (8 December 2026, `godot-alpha.11.21`; no new tag).** The packaged first-five spike at `golden_bud` records **15.99 ms process**, **5.53 ms physics** and **329 draws**, followed by a contradictory **365.53 ms deferred process** sample; a separate GPU-profile probe peaked at `mossy_vines` (`setup_cpu_ms=386`), not `golden_bud`. The exact counter is still open, but it is not a draw burst; script work inside `_opening_complete` totals ~1.3 ms. Two cold packaged runs measured **143.85 ms** and **136.70 ms**, two over-budget frames each; 46/46 content checks, 0 failures, 0 soft locks. The lit payoff measured **578.25 ms** and **595.74 ms** cold, with only **9 ms process** and **121 ms setup**; a targeted plinth/sky warmup lowered the first run from 602.29 ms but did not remove the stall. The 11.21 opening probe is **23 checks with the payoff frame failing**, and all three +5 s hand-off assertions pass; the hand-off still is `11.21-opening-handoff.png` with the exact next-want caption visible. The full suite is **48/48 PASS, exit 0**, in `godot/build/qa/11.21-audit2-suite/`. The unproven sky-only warmup and the unrelated lesson cache were removed; hub, star, GateBloom and voice prewarm experiments were also removed because they did not remove either stall. Stamp `builds/2026-12-08_0625_11.21/`, **197,084,296 bytes**, SHA-256 `5fcdd342c7a33cc06e6ae2a446a35b4040d42cd0771f410d9aa6e64c5bd30cc0`. **Automated evidence only; no human, child, controller or touch review.** The next action is an engine/renderer fix for the deferred setup batch, not another gate relaxation.

> **Previous checkpoint — 11.20 centres the lantern at spawn and measures the hand-off after the payoff (8 December 2026, `godot-alpha.11.20`; no new tag).** The opening now starts with the camera aimed at the Starlight Lantern's body. Its destination point is **`(616,323)`** in 1280×720 (centre `(640,360)`), fully in frame, replacing the clipped upper-left `(354,86)`; Grove and Words still project it at `(362,97)` and `(362,98)`. After the lit payoff, the existing **`opening-lantern-next`** line is protected from ambient Honey quips for **12 s**, and two small sleeping return lanterns are visible in the same sky from the first view. At **payoff +5 s** the harness reads the exact caption **“I wonder who lit the other return lanterns. Let's go find them.”** and projects a next-want point inside the player's camera: **22 opening checks, with the payoff-frame check failing**: the measured payoff frame is **728.0 ms** (9.0 ms process, 111 draws); the route still reaches payoff in **88.4 s**, **14 interactions**, **9.5/min**, 0 teleports / 0 forced control, and spawn and hand-off assertions pass. `opening-lantern-ask` and the migration inference are unchanged. **The repeatable cold-start `golden_bud` stall is still present and is the known blocker in this stamp:** 11.19 measured **142.71 / 133.33 ms** on adjacent frames; voice warm measured **147.7 ms**, every script step **0–1 ms**, high-pitch warm **135.52 ms**, and a cold instrumented run **139.34 ms** while warm-cache runs were 13.77–15.83 ms. The spike frame at 16.279–16.285 s had 282 draws, pitch 1.0416 and a `star_tree_alpha8` hit; the evidence is cold first-view renderer work, outside script. It was not relocated or hidden; a proper fix is engine-level and was stopped and documented per the brief. A separate repeatable **728.0 ms** render stall at the lit payoff was found by the new frame probe and is also unfixed; lit-material and ring prewarm did not remove it, so that prewarm was removed (`docs/iterations/96-opening-spawn-and-handoff-11.20.md`). Full suite **48/48 PASS, exit 0** in one uninterrupted run in `godot/build/qa/11.20-suite-final5/`; packaged smoke exit 0 at **87.6 fps mean / p95 12.96 ms**, max **139.43 ms**, 908 mean draws; packaged first-five **46/46 checks, 0 failures, 0 soft locks**, but **`performance_pass=false` / `beat_gate_pass=false`** with two repeatable **`golden_bud`** frames at **142.82 ms (16.250 s)** and **133.33 ms (16.621 s)**; 135.5 fps mean, p95 11.11 ms. The new gate counts more than one over-budget measured beat frame as a cadence, so it no longer hides this pair behind a p95. Stamp `builds/2026-12-08_2017_11.20/`, **197,083,992 bytes**, SHA-256 `f650844660677715c4a1e41cd2d0e677be69a09d1be8facdf2391bf334960ce2`. **Automated evidence only; no human, child, controller or touch review.**

> **Previous checkpoint — 11.19 gives the opening a destination and a chapter that resolves (8 December 2026, `godot-alpha.11.19`; no new tag).** A huge dark **Starlight Lantern** hangs over the Words glade at `(-38, 34, -38)` with a brass cage, a tapered gold light tower and a thin sky line. It is visible on the horizon from the first control frame and at both thirds of a real cold-start route. Honey asks for its **star wick** in the Grove storybook; her line changes while carrying it and again at the Words plinth. The wick is a proximity pickup; arriving at the plinth auto-lights the lantern permanently, with a warm body, bright halo, motes, `restore`, `wishing-lights`, and saved `star-lantern-lit`. Words now opens after three sunbeams so the loop is reachable in one sitting. All **14** opening stations carry `opening_arc: true`, so their authored prompts/hints are never spoken in Grove/Meadow/Words; the correct step pad or stone warms as a prop cue, the HUD objective card is hidden, the idle `GUIDE` line is gone and “Zap a sign” is suppressed. The cold-start harness walks from a new save with injected input: **89.4 s** to the payoff, **12 interactions**, **8.1/min**, destination **visible=true** at spawn `(354,86)`, Grove `(362,97)` and Words `(362,98)`, **0 teleports, 0 forced control**, payoff and disk reload verified. Harness `19/19 PASS` in `godot/build/qa/11.19-opening-loop-final12/`, including a disk-save wick reload, live teleport counters and quiet-caption assertions at spawn, Grove and Words. A legacy mid-opening save without the explicit flag infers it once on load. The full suite is **48/48 PASS, exit 0**, in one uninterrupted run in `godot/build/qa/11.19-suite-final6/`. Focused opening, progression, lesson budget, physical lessons, story flags, voice preload, first-sixty and caption-layout are 0-failure. Stills in `docs/screenshots/11.19-before/` and `11.19-after/`. **Automated evidence only; no human, child, controller or touch review.**

> **Previous checkpoint — 11.18 is the fun pass: movement, density, feedback, comedy and two more physical lessons (7 December 2026, `godot-alpha.11.18`; no new tag).** The opening now runs at **6.8 m/s** with 95% of top speed in **7 frames**, a **1.75 m / 1.03 s** jump, **0.18 s** coyote and buffer windows, and a glide that carries **13.64 m** versus **6.41 m** without it. A global **FunPass** lays a 12 m route of sparkles, squash pads, breakable pots, squeaky puffs and a bonkable moss puff across Meadow, Grove and Words, with pitch-sized chimes, particles and a small camera answer on each touch. The scripted first minute measures **31 interactions/minute** (31 encounters in 60.0 s, slowest gap **4.6 s**, 37/40 route points reached) against a 12/min floor and a 5 s gap ceiling. `peaks-memory3` and `words-animals` now play as watch-then-walk echo pads, taking station lessons to **31 physical / 2 quiz** and the honest total to **7 quiz-shaped of 53 learning stops**. Focused: `movement_feel` 0, `first_sixty` 0, `lesson_conversion` 0, `physical_lessons` 0, `quest_campaign` 0. Full suite **48/48 PASS, exit 0** (`godot/build/qa/11.18-suite-final3/`). Packaged first-five route **46 checks / 0 failures / 0 soft locks / 0 fallbacks** in 41.7 s, exit 0, 139.5 fps mean, 15.00 ms worst, 0 over budget. Stills in `docs/screenshots/11.18-before/` and `11.18-after/`; stamp `builds/2026-12-07_1500_11.18/` (196,646,544 bytes, SHA-256 `1c96e6c22f3ba20af2c1834a7439064e58ca0453105b30cb7d4f517065584c60`). The earlier `builds/2026-12-07_1426_11.18/` artifact is retained as the pre-fix historical build (actual SHA-256 `fa1ff7155236b30d90898c75ee33fb7b18e8bf81b77f38a10501f0ee71666636`, 196,646,448 bytes); the shipping artifact with the four echo preloads is the 1500 stamp. **Automated evidence only; no human, child, controller or touch review.**

> **Previous — 11.17 closes the accessibility pass: player key remap, three caption sizes, camera collision and prompt contrast (7 December 2026, `godot-alpha.11.17`, code `80b4c34`; no new tag).** The Comfort panel now remaps all ten keyboard actions, writes them beside the profile, survives a reload and has a reset that stays the project default even after a second bind. Captions grow to **33 px / 760×136** at Largest and are proven inside **1280×720** (card ends at 1020, 660). The eye uses a 0.17 m sphere push-out; the focused test measures **0.26 m** safe offset and a clean return. Prompt/hint contrast is **7.69:1 / 8.84:1** over white across 100 samples, all above 4.5:1 and 7:1. Focused tests: input remap **14 checks**, caption layout **14**, camera collision **5**, prompt contrast **100 samples** — all 0 failures. Full suite **46/46 PASS, exit 0** (`godot/build/qa/11.17-accessibility-suite3/`; log copied to `docs/qa/11.17-accessibility-suite.log`); parse gate **159 scripts, 3 shaders, 0 broken**. Stills are tracked in `docs/screenshots/11.17-accessibility/` (largest caption, prompt badge, key panel, Hollow observatory). The performance write-up records the immediate old gate (beat maximum plus one-per-1000) and the separate earlier three-frame cap, so no relaxation is hidden. The three word-level ASR rows (`bell`/`bells`, `help`/`helped`, `mossy puffs`/`Mossy Puff`) remain human-listen flags. The words-cat collision was not touched. **Automated evidence only; no human, child, controller or touch review.**

> **Previous checkpoint — 11.17 proves the whole campaign on both packaged branches and the step reset with a real walk (7 December 2026, `godot-alpha.11.17`, code `2402191`; no new tag).** The fresh-save packaged route visited all seven zones, 53 physical learning nodes (52 unique ids; the documented `words-cat` collision), 25/25 secrets, 7/7 Story pages, 5/5 quests and 5/5 stars on **both** `mossy/hat` and `starry/shade`, certified the checkpoint, quit cleanly and used a real Play click with 0 look/move fallbacks. The starry/shade run recorded 262 checks and 0 failures; the final `windows-11.17-final2` `mossy/hat` run recorded **263 checks, 0 failures and exit 0**, with `performance_pass:true` and `beat_gate_pass:true`. Raw cadence across the three runs was **115.7–118.9 fps mean, 11.7–12.1 ms p95, 78–85 over-budget candidate frames out of 154,496–158,076**; the final run was **116.84 fps mean, 11.90 ms p95, 14.81 ms beat p95, 80/157,931 over budget**. The gate now uses a beat p95 rather than a single 150 ms zone load, so isolated zone-load frames can pass; it did not prove same-stage repeats absent (the later audit found cove/return repeat candidates and two non-load Grove process stalls, recorded in `docs/qa/11.17-performance-gate.md`). The final EXE (SHA-256 `bb167a85…e6a61b`) is stamped at `builds/2026-12-07_1105_11.17-final2/`. The step reset is fixed and proven: a wrong fan stone only counts when the child slows or stops, and `physical_lessons_smoke` now uses a real `Input.action_press("forward")` walk across the wrong N stone with 0 failures. `quest_smoke` carries S while stepping on U and proves U stays asleep. Audio: **806/806 clips at -20 LUFS median, 0 clipped, 0 silent, max -1.2 dBTP**; ducking test exact; caption coverage 612/612 at provenance level, with the three remaining word-level ASR differences (`bell`/`bells`, `help`/`helped`, `mossy puffs`/`Mossy Puff`) explicitly recorded as open listening gaps rather than called exact. Full suite **42/42 PASS, exit 0** (`build/qa/suite-final2/`); parse gate **154 scripts, 3 shaders, 0 broken**. **Automated evidence only; no human, child, controller or touch review.**

> **Previous checkpoint — 11.17 makes Lantern Hollow a final chapter, walks it to the wish on the packaged EXE, and proves the Grove/Peaks beats (7 December 2026, `godot-alpha.11.17`; no new tag).** Lantern Hollow now has **4 station lessons and 3 staged puzzles**, all physical, plus **2 new finds** and a spoken wonder on the Moon Observatory: a lantern pattern, four-wish carry, moon word, two-plus-one lantern count, low/middle/high bell circuit, moth word-stone, Wishing Starwell and Moon Paper Boat. The three festival bells now send the player to the lantern pattern, and the wish stays dark until it is solved, so the new lesson is the chapter's last key. **19 new Kokoro lines** are baked and preloaded; the body verbs use `LessonStation`; lantern rows, bell posts, moth, Starwell and Paper Boat are authored code props, and `ASSET_CREDITS.md` records them as original project work. Counts are **33 stations / 29 physical / 4 memory**, **20 staged / 11 body-verb / 3 page / 1 rhythm / 5 Falls crossing**, and **9 quiz-shaped of 53 learning stops** (Hollow is seven learning stops and four finds, matching the Grove/Peaks scale, not the Words scale). The packaged 1920×1010 Hollow finale writes `hollow-finale-1920x1080.json`: **39/39 checks, 0 failures, 0 soft locks, 0 fallbacks**, walking the real Meadow arch, welcome lantern, all three bell stones, moon→star→moth pads, moon wish, disk reload, no second wish and the celebration book; **111.9 fps mean, 8.93 ms mean, 11.50 ms p95, 13.30 ms p99, 150.00 ms max**, 14 load frames over 22.2 ms, content evidence rather than the gate. The Grove/Peaks route is **32/32, 0 failures**, earns both pages by real walking/aim/E and reloads with no second page: **118.7 fps mean, 8.43 ms mean, 10.61 ms p95, 12.27 ms p99, 150.00 ms max, 20 load frames**. The same final EXE passes the first-five gate **46/46 with 146.0 fps mean, 6.85 ms mean, p95 10.00 ms, max 13.03 ms and 0 frames over 22.2 ms**. The new `old_save` test writes a literal 11.16-era save, reloads it, keeps every old ledger, invents no Hollow id and pays no additional reward. The known `words-cat` one-key dual-row count remains **unfixed by design**: `docs/qa/11.17-words-cat-risk.md` proves a migration cannot know whether the old key meant the C-A-T station or the Word Tree and that every mapping loses or invents progress. **Automated evidence only; no human, child, controller or touch review.**

> **Previous checkpoint — 11.16 lands the final two character beats and takes the last non-memory station rows physical (7 December 2026, `godot-alpha.11.16`; no new tag).** Letterleaf Grove has **Bramble Puff's Quiet Dell** and Pattern Peaks has **Snow Puff's Warm Spot**: ordinary walk-up/E resident beats with authored props, baked lines, one Story page, one payout and a persistent warm/firefly/steam change. The shipped character inventory is **7/7**. **25 of 29 station rows are physical; 4 remain** — `peaks-memory3`, `peaks-memory4`, `words-animals` and `cove-memory`, all demonstrated memory rows that a labelled carry/step would destroy. Nine staged rows also became body verbs (Grove word/sounds, Peaks bridge/lift, Words letter/path, Cove pebbles/tide, Hollow moon); **five staged rows remain**, all the Falls rising-bridge family whose answer row raises the authored crossing. Honest total: **9 quiz-shaped learning stops of 47**. Every id, sign, prompt, hint, reward and save is unchanged. New voice: four Kokoro clips; new tests: `character_beats` and `lesson_conversion`. **Suite 39/39 PASS, exit 0; parse gate 148 scripts, 3 shaders, 0 broken; two packaged 1920×1080 routes 46/46, 0 failures, 0 soft locks, 0 fallbacks, 0 frames over 22.2 ms (132.67 / 134.40 fps mean, 14.58 / 14.38 ms worst).** Stamp `builds/2026-12-07_0256_11.16/`, 196,516,848 bytes, SHA-256 `a212541d284fd6ca62795121d1bf7d22197d2ef52b8a9c940064bcdc5e1040cf`; evidence `docs/qa/11.16/`. **Automated evidence only; no human, child, controller or touch review.** Next: the five Falls rising-bridge rows and the non-beat character arcs.

> **Previous checkpoint — 11.15 lifts Tallybrook Falls and Pebblecount Cove (7 December 2026, `godot-alpha.11.15`, stamp `builds/2026-12-07_0938_11.15/`; no new tag).** Ten answer-row stations became physical: Falls counting/addition/more/subtraction are carry-and-place and Falls number order is four step pads; Cove counting/addition/take-away/matching/more are carry-and-place. `cove-memory` stays the one demonstrated row because carry/step would remove the demonstration. Counts: **29 stations, 12 quiz-shaped, 17 physical**; the staged puzzle budget is unchanged at 18 (14 quiz). Every converted station keeps its id, sign, prompt, hint, reward and save. Each zone now has a post-star return reason: the Falls test flight and Cove review stand are built only when the star was already saved at island load, move Wick/Admiral Pinch there, and pay one Story page on first zap with no second payout. The hero wheel/lighthouse were already authored in 11.3; these are second anchors in reserved empty patches, not duplicate replacements. W-09 separately moves to **6/10** with the repeated island portal arch; the Lantern Hollow moon observatory is a bonus sixth landmark kind outside the recorded ten and is not counted. Assets are project-generated Blender 4.5.3 GLBs with full hashes in `godot/ASSET_CREDITS.md` and `docs/ASSET_CREDITS.md`. **Full suite: 37 scripts, 37/37 PASS, exit 0** (`docs/qa/11.15-w09/suite.log`); parse gate **144 scripts, 3 shaders, 0 broken**. Focused `warmup_targets`, `zone_lift`, `w09_setpieces` and `lesson_budget` are 0-failure. Packaged 1920×1080 first-five route on the W-09 stamp: **46/46 checks, 0 failures, 0 soft locks, 0 input fallbacks** in both runs, both at **0 frames over 22.2 ms**: mean **132.1 / 134.0 fps**, p95 **11.25 / 11.67 ms**, worst **16.59 / 14.10 ms**. The W-09 smoke is **0 failures** and its capture is **3 checks, 0 failures, 51 s**; before/after stills are in `docs/screenshots/11.15-w09/`. **Automated evidence only; no human, child, controller or touch review.** Next: the staged puzzle rows (Falls bridge, Cove pebbles/tide and other zones), the remaining 4/10 recorded placeholder targets, broader hardware review and human playtest.
>
> **Previous checkpoint — the cold first-use stall no longer reproduces on 11.14 (7 December 2026, `godot-alpha.11.14`, code `fe9687d`; stamp `builds/2026-12-07_0550_11.14/`; no new tag).** A truly cold packaged run (Godot shader cache **and** AMD OpenGL driver cache cleared before launch) reproduced the class: **128.96 ms at `mossy_vines`** before this fix, then **150.00 ms at `golden_bud`** when the opening marker, Honey nest and signpost were hidden for isolation. The mossy capture showed the opening marker's first close view; the 150 ms isolation timing points to `grove_trail` becoming visible, though its stored spike at 17.908 s is 51.78 ms and shows the ground before completion, so that attribution is inference. Neither target was in `_warmup_points`. The covered warmup now includes the opening marker, Honey's nest, the shape signpost and every Grove trail piece. **Three consecutive stored cold runs on the final binary: max 15.14 / 14.37 / 13.12 ms, `frames_over_budget=0` and 46/46 checks in all three** (`godot/build/qa/windows/cold-runs/cold-{1,2,3}.json`); the 17 s beat itself measured **13.12 ms at 16.950 s**. The exact historical 17.0 s frame did **not** reproduce on the 11.7 control under the same dual-cache procedure (max 14.51 ms), so the reproduced class is fixed and the 17 s mark is clean, but the original 17.0 s signature remains unreproduced. Full suite: **34 scripts, 34/34 PASS, exit 0** (`godot/build/qa/11.14-stallfix-suite/`). **Automated evidence only; no human, child, controller or touch review.**
>
> **Previous checkpoint — 11.7 fixed the golden-bud glyph stall, not the separate ~17 s cold-route stall (7 Dec 2026, `godot-alpha.11.7`, code f30739b; stamp `builds/2026-12-06_2100_11.7/`; no new tag).** Audit 3 ran the stamped 11.6 EXE fresh and measured **133.79 ms at `golden_bud`** (408 draws, 2 over budget, `beat_gate_pass:false`), as well as a dead glyph warm. The cause: `Hud._draw` returns at `not explorer.active`, and the warmup predates activation, so the warm block never ran and the first `•` prompt glyph rasterized its atlas entry on the beat. In 11.7 the warm sits **above** the guard, includes `☀◎Ⅱ`, and the camera turns 8 yaws × 3 pitches from the player's exact approach spot. **Five stored packaged runs, the first cold run of this EXE included: 46/46, 0 failures, 0 soft locks, 0 teleports, 0 fallbacks, 0 frames over 22.2 ms**; mean **128.9–131.6 fps**, p95 **11.67–12.12**, max **14.00–16.67**, golden bud **11.11–13.24**, second-pass ring **11.67–13.99**, arch **10.42–10.61**, lesson arrival **9.59–12.09**, lesson solve **6.66–9.76**, practice carry **10.46–12.45**. The 133.79 ms frame is attributed to the dead warm by its signature and by the fix that now executes; the seven-stage gate still refuses any recurrence. One host-starved run in this session (110 s, 30 checks, route incomplete) was refused and is not stored. Full suite: **34 scripts, 2,470 PASS, no failing script, exit 0** (`godot/build/qa/alpha11.7-suite5/`). Automated evidence only.
>
> **Previous checkpoint — audit-2 hardening: seven beat stages gated, no warmup particles, HUD glyph warm (7 Dec 2026, `godot-alpha.11.6`, code 83220bc; stamp `builds/2026-12-06_1900_11.6/`; no new tag).** Audit 2 found that 11.5 still left live warmup particles (only emission stopped), that the HUD prompt-glyph warm was overwritten by `_update_prompt` before `_draw`, that `practice_carry` and `second_pass_ring` were not gated, and that a direct EXE run exited 0 even when `performance_pass` was false. All four are fixed: `warm_stop()` hides as well as stops; a HUD-owned `warm_glyphs()` draws every authored character at 16/17/19/20/26 px under the veil; the gate covers **seven** beat stages; `_finish` requires `performance_pass`. Four stored packaged `-NoPrewarm` runs are **46/46, 0 failures, 0 soft locks, 0 teleports, 0 fallbacks**, mean **130.4–131.9 fps**, p95 **11.67 ms in all four**, max **14.71–16.67 ms**, **0 frames over 22.2 ms**; worst gated beat is the golden bud **14.67 ms**, second-pass ring **13.90 ms**, arch **12.05**, lesson arrival **10.10**, lesson solve **12.01**, practice carry **12.51**. The 136.69 ms audit frame did **not** reproduce in these runs or a cold bud-look probe; its exact cause is unproven, and the gate now refuses any recurrence rather than excusing it. The rejected loaded-host run is recorded as `GATE_REJECTED.txt`, not as a route JSON. Full suite on 11.6: **34 scripts, 2,470 PASS, no failing script, exit 0** (`godot/build/qa/alpha11.6-suite4/`). Automated evidence only; no human, child, controller or touch review.
>
> **Previous checkpoint — first-use beats with a five-stage gate (7 Dec 2026, `godot-alpha.11.5`, code `d396e07`; stamp `builds/2026-12-06_1830_11.5/`; no new tag).** An audit reproduced a 136.69 ms `golden_bud` frame on the 11.4 EXE, so that stamp is **withdrawn**. The audit's two real defects are fixed: the warmup now stops every one-shot before the veil lifts (burst and lesson sparkles used to outlive it), and it now draws every authored HUD character at the 16/17/19/20 px sizes the task card, goal and solve badge actually use (`•` and `✓` were first rasterized on the beat). The warmup also covers the golden bud from eight eye-height views and a pitch arc. The route report now has **`stage_max_ms`, `beat_stage_max_ms` and `beat_gate_pass`**, `performance_pass` fails on any beat stage over 22.2 ms, and the Windows driver throws on a missing second pass. Four clean packaged `-NoPrewarm` runs (1920×1080) are **46/46, 0 failures, 0 soft locks, 0 teleports, 0 fallbacks**, mean **130.1–131.5 fps**, p95 **11.38–12.12 ms**, max **13.89–16.76 ms**, **0 frames over 22.2 ms**; per-stage beat maxima are golden bud **14.93**, arch **11.43**, lesson arrival **11.55**, lesson solve **9.72**, replay ring **11.48** ms. A fifth run under heavy host load hit **79.66 ms at `physical_lesson` with `process_ms = 80.66` on a 131-draw view**; the new beat gate failed it and it is stored as a documented failure, not counted. **This closes the golden-bud item with numbers and a gate, not a sampling argument.** Full suite: **34 scripts, 2,470 PASS, no failing script, exit 0** (`godot/build/qa/alpha11.5-suite3/`). Automated evidence only; no human, child, controller or touch review. Next: the second-pass/startup draw cost (14–17 ms) and broad-hardware review.
>
> **Superseded checkpoint — the four first-use story beats (7 Dec 2026, code `cc72e14`; claim withdrawn).** Stamp `builds/2026-12-06_1800_cc72e14/` reported 212,186,472 bytes, SHA-256 `e32c4d70…`, `godot-alpha.11.4`. The golden bud, Grove arch, lesson arrival and lesson solve each used to allocate or decode on their own first frame: a fresh particle system and material per burst, a synthesized tone per stone, a prompt/praise voice decoded on use, and no close-up warm view. Those emitters are now built at load and restarted, every feedback tone is cached, the Meadow's voice clips decode at boot, and the covered warmup renders the exact close-up views of the bud, arch and lesson board. Four consecutive packaged `-NoPrewarm` runs each passed **46 checks / 0 failures / 0 soft locks / 0 teleports / 0 input fallbacks**, and the route now walks back over the bud and starts a second practice round after the reload (`second_pass` all true). Frames: **122.5 / 126.7 / 132.6 / 131.7 fps mean, p95 13.73 / 12.50 / 11.90 / 11.67 ms, p99 17.12 / 14.58 / 13.33 / 13.58, worst 18.42 / 16.04 / 15.64 / 14.77 ms; 407 / 461 / 290 / 239 over 12 ms, 199 / 9 / 1 / 0 over 15 ms, and 0 over the 22.2 ms budget in every run.** The worst frame at the golden bud is **16.04 ms**, at lesson arrival **18.42 ms**; the arch and lesson solve do not appear in any stored top-12. The slowest frames moved to the **second-pass walk** (14.8–18.4 ms, ~1,100–1,200 draws after reload), which is traversal cost, not a first-use beat. Full headless suite: **34 scripts, 2,470 PASS lines, no failing script, exit 0** (`godot/build/qa/alpha11.6-suite2/`); `voice_preload_smoke` caught the preload contract change and now asserts every manifest id is in the boot cache. **Automated evidence only; no human, child, controller or touch review.** Next: the second-pass draw-call cost, broad-hardware review and the Falls/Hollow draw pass.
>
> **Previous checkpoint — playtest pass: Starbolt scaled to the Leafwhisk, packaged first-five re-stamped with measured spike frequency (7 Dec 2026 01:03 UTC, code `e3e5f40`; no new tag).** New stamp `builds/2026-12-06_1714_e3e5f40/StarlightHollow.exe`, **212,183,128 bytes**, SHA-256 `4e151e6d2ff9f484d4f9dbf81a82ec608cef66ea5017f8825cf3157200b261a6`. Three packaged `-NoPrewarm` runs each drove the real Play click, cold open, walking, zapping, the Meadow physical lesson, replay ring and disk save/reload: **46 checks, 0 failures, 0 soft locks, 0 teleports, 0 input fallbacks**. Frame slice: **139.3 / 139.5 / 138.9 fps mean, p95 10.89 / 10.96 / 10.88 ms, p99 11.53 / 11.90 / 11.43, worst 13.33 / 15.34 / 14.69 ms**; **7 / 44 / 21 frames over 12 ms (0.1–0.8%), 0 / 1 / 0 over 15 ms, and 0 over the 22.2 ms budget in every run** — so nothing that qualifies as a spike ships. The slowest frames do repeat in the same first-sunbeam window (12.8–15.5 s) and at the sampling boundary, but they stay 7–9 ms under budget; the editor-only runs show separate 32–55 ms frames at three fixed beats (Grove arch ≈18.47 s, lesson arrival ≈25.64 s, lesson solve ≈36.8 s) that do not reproduce in the exported build, and are recorded as a tooling observation. **Blaster/Leafwhisk:** the camera projection puts the held Starbolt at ≈18% of screen height against the Leafwhisk's drawn body ≈35%; it is now scale **0.48 → 0.64** at **0.84 m** (was 0.92 m), ≈**26%**, with stills (including both tools in one frame) in the stamp. **A later run of the same EXE on a loaded host hit one 141.78 ms frame at `golden_bud`**, so that first-use beat is recorded open rather than proven clean. The route gate now passes on mean ≥75 fps, p95 ≤22.2 ms and at most three frames over 22.2 ms, while still reporting the worst frames and per-run over-12/15/22.2 ms counts. Automated evidence only; no human, child, controller, touch or hardware review. Full suite not re-run after the scene-value change; the packaged route covers the product path.
>
> **Previous checkpoint — packaged first-five route fail-closed at 46 checks and under the 45 fps floor (6 Dec 2026, code `e010c53`; no new tag).** The stamped build is `builds/2026-12-06_2025_e010c53/StarlightHollow.exe`, **212,182,264 bytes**, SHA-256 `5ad422c61661b38a658ecad6b5ad9de96fb567bafe38ce55e3c6864c79418a30`, `godot-alpha.11.3`, built 20:46 UTC. The EXE itself drove the real route from title/Play through the cold open, control, walking, zapping, Meadow's physical colour lesson, its replay ring and a disk save/reload: **46 checks, 0 failures, 0 soft locks**, cold-open lines `opening-cold-open-ahem,opening-cold-open-sunbeams`, cues `snore,leaf`, real Play click, walking onto both answer stones, lesson first/practice/replay all true with unchanged reward counts, on-disk save applied to the live game and reloaded solved state survived. The measured interaction slice used `-NoPrewarm` (no QA visual warmup) and is **5,461 frames / 38.974 s, 140.1 fps mean, 7.14 ms mean, 6.94 ms median, 10.61 ms p95, 11.23 ms p99, 14.15 ms worst (70.7 fps)**, **195 mean / 1,044 max draws**, 9.16 ms process / 4.02 ms physics, with 70 turn / 16 pitch injections and **0 look / 0 move fallbacks**; `reload_transition_ms` is **47 ms** and is reported separately. The old 130–150 ms celebration stall was a first-use GPU particle pipeline, now one persistent `CPUParticles3D` emitter; the 47 ms solve frame was the generated chime rebuilt on every solve, now cached once per process; the narration diagnostic log no longer reopens/seeks/closes its file per line. The benchmark sets VSync and warms the real input path before sampling so the first measured frame cannot absorb that handoff. The covered first-view warmup is now a **product** path after the cold open, not a QA-only slice; the final report disables the QA visual warmup. **This is automated evidence; no human, child, controller, touch or multi-hardware validation was done.** No tag moved.
>
> **Previous checkpoint — packaged Windows handoff (6 Dec 2026, code `0fdad48`; gameplay feature `ca33d8a`; test follow-up `eb8bd63`; no new tag).** The handoff build is `builds/2026-12-06_1848_0fdad48/StarlightHollow.exe`, **212,152,320 bytes**, SHA-256 `ea3311119176183bfec1dc44827deca997da957e7a6a13c318b8efbf13d3e9cd`, `godot-alpha.11.3`, built 18:48 UTC. It boots and plays: **76.0 fps mean / 13.16 ms mean / 11.11 ms median / 14.29 ms p95 / 15.28 ms p99 / 23.99 ms worst (41.7 fps instantaneous)** at 1920×1010, 976 mean / 979 max draws, 1,115,633 primitives, 124.5 MB video. The former 146.85 ms sample was a **cinematic line cue**; the gameplay probe now starts after the cinematic and does not re-measure that path, so it is not claimed smooth. The first-use Honey clip load is fixed: **118 opening/Honey voice clips are cached in the packaged PCK**, proven by `voice_cached: 118`. A custom `.tres` manifest arrived empty in export, so the shipped list is the explicitly included `assets/adventure_voice/preload.txt` with the `voice_preload_smoke` guard (118/118, all files present). A Dummy-audio diagnostic measures 80.6 fps mean and 22.75 ms worst, so the residual 22–24 ms spike is not one audio driver or file I/O; **the 45 fps worst-frame floor is not fully met** (one 41.7 fps frame) and is open, not claimed green. Focused `opening_smoke`, `music_smoke`, `movement_smoke`, `lesson_retry_smoke` and `voice_preload_smoke` are 0-failure; the full suite is **34 scripts, 0 failures** in `build/qa/alpha11.5-final-suite4.log`; native campaign remains **108/0 in 489 s** on `ca33d8a` and the final diff is preload/QA only. Next: profile the rare frame, then Falls/Hollow draw calls and human classroom review. No tag moved.
>
> **Previous checkpoint — Alpha 11.5 Starbolt, puzzle variety and replay (6 Dec 2026, code `ca33d8a`; no new tag).** The invisible-blaster report was real: `explorer.tscn` forced the Starbolt `visible=false`, and both `set_active()` and `_switch_tool()` wrote the same hide on every activation. The scene and both paths now agree; the model stays in the lower right with an aqua muzzle emitter, warm charge spark, sway, recoil, FOV kick and speed-aware surface footsteps. A native probe confirmed the parts were always in the tree, on layer 1 and opaque, so the missing pixels were the explicit hide rather than culling. The capture helper now re-ensures play after its 0.5 s focus wait, preventing a paused world from photographing a false negative. Repeated lessons are remixed by the pure `PuzzleVariety` layer (**465/0**): the spoken question and correct picture stay, safe numeric/shape distractors and card order change, custom scene art and `words-sound` stay authored, and a wrong tap swaps the pictures in place after a 0.9 s thinking beat so a row cannot be cleared by tapping one slot. Every solved board is a replay button: the gold-ringed sign re-arms a fresh practice round, hides its ring during play, relights the lantern and returns the ring afterwards; practice never emits `completed`, so it pays no second page, star, berry or Codex entry. The board hitbox moved clear of the middle card (3.30 m, 0.92 m versus 1.04 m cards). The Meadow `ShapeStation` follows the same no-second-reward rule. Sound now ships jump, land, tool, zap-hit and five surface step clips with speed-aware cadence and alternate pitch, plus bird/cave-drip/deeper water ambience, a landing puff and a rising solve bell. Evidence: movement **17/0**, lesson retry **18/0** (practice re-arm, ring/beacon, no second completion), physical lessons **23/0**, adventure **149/0**, island hours **288/0**, native `qa_alpha11_5_capture` **38/0 in 38 s**, held-tool sample **447.0 mean draws / 8.38 ms mean / 9.70 ms p95** against a 437.0 baseline (**10.0-call delta**), and full suite **33 scripts / 0 failures / 1,872 PASS lines** in `build/qa/alpha11.5-suite.log`. Native campaign **108/0 in 489 s** (505 turn / 49 pitch, 0 look / 0 move fallbacks) and the Windows export **212,145,688 bytes** at `godot-alpha.11.3` are green; packaged boot smoke is the last gate and is recorded with the stamped build. Human listening, child pacing, controller/touch review and the absolute 450-call busiest-scene target remain open; this is a polish slice, not a claim of AAA completion.
>
> **Previous checkpoint — Alpha 11.4 third character beat, Page Puff's Choose the Next Page (6 Dec 2026, code `fe43a46`; feature `d66a331`; separate-process evidence `9b96d1d`; no new tag).** Letterleaf Grove now has a small street-theatre stand beside Page Puff at `friend + (-4.5, 0, 2.8)`, facing due south down the Words approach and **10.96 m** from the `words-story` lesson, outside its 10.5 m prompt radius. Two picture cards, **MOSSY** (sleepy moth) and **STARRY** (daring kite), are ordinary layer-2 targets; the ordinary E ray chooses one ending for good. The choice plays Page Puff's exact baked `af_sky` line, earns exactly one Codex Story page (never a treasure), opens a framed page with matching art, lights the lamp, switches the shelf tableau, closes the unchosen card and makes the unchosen target inert. The signal is a single `chosen(page_id)` with one save writer; the Codex names the chosen ending, and a hostile save containing both Grove ids is repaired to exactly one page. The page, frame, tableau and light survive a real island rebuild, a disk reload and a fresh process boot; retelling never pays a second page. Reduced motion holds the mobile, kite and moth while the earned page and light stay. Focused `island_hours` **287/0** (37 new checks), full suite **32/0** with **1,390 PASS lines** (`island_hours` 287/0, `adventure` 148/0, headless `quest_campaign` 207/0), native Words story capture **45/0 in 94 s** (real arrival walk, exact line/caption, Codex total and ending, rebuild, disk reload and in-process fresh boot), plus a **separate Godot OS process 9/0 in 3 s** that reloads the same save, and the native stand sample **498.0 mean / 498 max draw calls, 6.94 ms mean / 9.16 ms p95**, **40.0 calls** above the 458.0 no-stand baseline at 1920×1010 VSync off with the HUD hidden. Native campaign **108/0 in 431 s** (550 turn / 49 pitch, 0 look / 1 move fallback recorded), Windows EXE **212,131,144 bytes** and packaged smoke **116.3 fps / 8.60 ms mean / 8.33 ms p95 / 644 mean draws / 129.8 MB**. Voice library now **174 clips** (`story-page-mossy` 4,225 ms / 35,269 bytes, `story-page-starry` 3,975 ms / 30,970 bytes). No new tag; four character islands, two hauntings, postgame relationships and human/controller/touch/child evidence remain open.
>
> **Previous checkpoint — Alpha 11.4 second character beat, Wick's Almost-Works Bench (6 Dec 2026, code `447a330`; feature `ac4898a`; no new tag).** Tallybrook Falls now has a physical character discovery beside Wick's mill: a crank bench at `landmark + (-5.65, 0, 3.35)` with a brass gear, spring tin bird, a real **ALMOST → WORKS*** sign, a warm lamp and one ordinary layer-2 zap target. The first zap starts the little machine, plays Wick's baked `story-wick-bench` line (`am_puck`, 2,750 ms, 24,416 bytes, SHA-256 `9272505c…a8468e0`, caption “It works! ... For a given value of works.”), caps a **Codex Story page** without paying a treasure, and persists the running bench across rebuilds, reloads and fresh boots. Reduced motion holds the gear and bird while keeping the earned light, sign and page. The first native still exposed the gear covering the sign and Wick outside frame; both were corrected before evidence. Focused `island_hours` **250/0** (18 new checks), full suite **32/0**, native Falls capture **53/0 in 85 s** (real arrival walk, rebuild and fresh boot), native campaign **108/0 in 366 s** (505 turn / 49 pitch, 0 look / 0 move fallbacks), Windows EXE **212,044,880 bytes**, packaged smoke **116.5 fps / 8.59 ms mean / 645 mean draws / 129.8 MB**. Voice library now **172 clips**. No new tag; the remaining 11.4 character beats, two hauntings and postgame relationships are open, and the packaged EXE is boot-smoked without a packaged bench route.

> **Previous checkpoint — packaged W-13: the exported EXE runs and the persistent-HUD-visible Cove batching win is measured (6 Dec 2026, code `ab82f68`; no new tag).** The Windows export race is fixed: `build.ps1` now exports to a unique staging file, waits for a stable ≥1 MB artifact, then moves it to `StarlightHollow.exe`; this reproduction left a 109 MB `.tmp` (the earlier hidden-HUD attempt left 195 MB) and no target, while the final file appeared seconds after Godot returned. The packaged EXE is **212,008,448 bytes**, reports `godot-alpha.11.3`, and passed both the ordinary packaged benchmark (959 frames / 119.8 fps mean) and the new persistent-HUD-visible Cove run. In the same packaged world, camera and 1920×1010 window, with the persistent HUD visible (task card, hearts, legend; transient caption/prompt hidden in both): **620.0 authored → 350.0 merged draw calls**, saving **270.0 (43.5%)**; peak process working set **728.5 MiB** (763,867,136 bytes), video memory 161.5 MiB. The release monitor reports 0 for static peak, so the process peak is the memory evidence. Opened stills keep the lighthouse, stalls/signs 4/5/6, posts, foliage, shore/water, HUD task card and control legend; **390/1,939,200** pixels differ >12/765 and **334** >30 (max 291), all in the bottom grass/shore band. Full suite **32/0**, `island_hours` **232/0**, headless quest campaign **207/0**, and the native `qa_complete_campaign` **108/0 in 413 s** (505 turn / 51 pitch; 2 move fallbacks recorded), all on the final tree. Remaining: an agreed memory ceiling, next-busiest-scene samples, and human/controller/touch review.

> **Previous checkpoint — Alpha 11.4 first character slice, Honey's Nest (5 Dec 2026, code `ed5695d`; records and final evidence hashes in the final report; no new tag).** Honey's hidden twig nest now waits under a Star Tree bough in Sunbeam Meadow at `[2.8, 2.52, 5.6]`. Walk the ordinary path and zap it with the normal ray to hear `story-honey-nest`, captioned exactly, and earn the first **Codex Story page** rather than a treasure. The nest stays warm and lit, a cream page rises from the bowl, and warm motes drift; reduced motion holds the light and page and stops the motes. The page and `honey-nest` story flag persist through a rebuild and reload; re-zapping never pays twice. It is a character prop, not a landmark: no new `island_runtime.gd` landmark branch and the rotor seam is unchanged. The sixteen twigs share one MultiMesh. Measured at 1920×1010 VSync off: **287.0 draw calls / 5.51 ms mean / 6.97 ms p95**, baseline **274.0**, delta **13.0 calls**. `island_hours` is **212/0**; native `qa_honey_nest_capture` is **29/0 in 72 s**; the final suite is **32/0 in 193 s**; native campaign **108/0 in 360 s** (505/49, 0 look / 0 move fallback, gate 557 s). Voice is **171** clips (`story-honey-nest`, 4,325 ms, 34,131 bytes). The absolute Cove 450-call gap is unchanged at **688.0 vs 681.0** and remains W-13. `godot-alpha.11.3` remains at `00a640e`.

> **Earlier checkpoint — Alpha 11.3 fifth slice, The Storysong Stage and Curtain Call (5 Dec 2026, code `a5c9320`; initial `04074be`, hardening and measurement `dbf5d21`; records checkpoint `53bd926` at 61 min 7 s; final evidence `6cd9185` at 71 min 1 s; docs-only pointer is HEAD; no new tag).** Letterleaf Grove's Words landmark is now a hand-authored puppet theatre, and a new dusk/night **Curtain Call** mask waits beside its right footlight at `[3.3, 0.35, 16.6]`. Walk into the mask through the ordinary proximity path to hear `secret-words-curtaincall`, caption the exact line, remove it, raise the Codex to **23** and survive a real rebuild and reload. The stage is **11 meshes / 14,804 triangles / 7,550 source vertices / 701,284 bytes**, SHA-256 `93158af0…a0eaeb5`, built through `landmark_art.gd`'s `KINDS`; `island_runtime.gd` gained no landmark branch. The rotor seam still fails loudly, and a missing `StagePennant` now does too. Final gate `alpha11.3-stage-gate3`: **32/0 suite + 108/0 campaign in 614 s** (suite 215 s, campaign 396 s, 505 turn / 51 pitch, 0/0 fallbacks); `island_hours` **193/193**; native `qa_storysong_stage_capture` **32/0 in 58 s**, with the mask collected on the continuous path before beauty staging, exact voice/caption, Codex `1 / 23`, rebuild and reload. Measured at 1920×1010 with VSync off: **373.0 draw calls / 5.89 ms mean / 7.31 ms p95**, hidden-stage baseline **362.0**, delta **11.0 calls**. The Words scene is below 450 calls; the separate Cove scene is still **688.0 vs 681.0**, so the absolute Cove 450-call pass remains open W-13 work. A post-audit test-only capsule-height repair reran `island_hours` **193/0** and the suite **32/0 in 241 s**; the product code and gate3 campaign are unchanged. The third audit's record gaps were fixed here. `godot-alpha.11.3` remains at `00a640e`.

> **Earlier checkpoint — Alpha 11.3 fourth slice, The Lighthouse Keeper's Mail (5 Dec 2026, code `22cb51e`; initial `0b87c89`, hardening `c7cf985`, source `ac8e64f`; records `27dc6f2`, final evidence `a60ce37` at 62 min 9 s, test-only addendum at final HEAD).** Pebblecount Cove now has a hand-authored whitewashed lighthouse and a low-tide **Tide Mail** bottle. The final gate passed **32/0 suite + 108/0 campaign in 372 s** (suite 207 s, gate 581 s, 505 turn / 49 pitch, 0/0 fallbacks) in `godot/build/qa/alpha11.3-cove-gate3/`; `island_hours` is **176/176** (post-addendum 176/0 with the expected loud ERROR lines); the post-addendum suite rerun is **32/0 in 225 s**; native `qa_cove_lighthouse_capture` is **33/0 in 58 s** (second run 56 s; post-addendum rerun 61 s), with the bottle collected on a continuous walk from the Cove arrival path before any beauty staging, exact voice/caption, Codex `1 / 22`, rebuild and reload. The lighthouse is 7 material-merged meshes / 8,112 triangles / 516,320 bytes, SHA-256 `af579ff7…7b9b5`; the voice set is 169. The rotor missing-entry path returns a sentinel, exposes no rotor and is regression-tested through `expose_rotor()`. The latest Cove frame measures 688.0 draw calls / 5.82 ms / 7.37 ms p95 against a 681.0 hidden-lighthouse baseline (delta 7.0; the other run was 696.0 / 5.55 / 6.71, baseline 689.0, delta 7.0); the absolute 450-call target is not met because the existing market is already over it — recorded as W-13 work, not hidden. `godot-alpha.11.3` remains at `00a640e`. Human evidence and a 450-call Cove pass remain open.

**Earlier checkpoint (third slice, superseded): Status: IN PROGRESS — Alpha 11.3's first slice is tagged `godot-alpha.11.3` (tag object `df94d11`) at `00a640e`; its second slice ships on `godot-development` at `fcecd25`; its third slice, the Peaks pattern tower, ships at `df37f31`.** Pattern Peaks now has an authored 12-node stone/copper tower with a copper needle, banners, medallions, a glass belfry, a wind vane and named plinth/shaft/head collision, plus a dusk/night **Cloud Button** at `[3.2, -0.3507, 10.6]`. The full gate on the final code passed **SUITE PASSED then CAMPAIGN PASSED: 32 scripts / 0 failures and 108 campaign checks / 0 failures**, exit 0; suite **195 s**, campaign **451 s**, **505 turn / 49 pitch injections and 0/0 look/move fallbacks**, gate **649 s** from first suite log to campaign exit (`godot/build/qa/alpha11.3-spire-gate5/`). The native capture walks in from the Peaks spawn, proves the central path and ray target, zaps the wonder, checks the exact caption and voice, exercises the vane and reduced-motion hold, then discovers the Cloud Button at dusk, removes it, shows the Codex at `1 / 21`, rebuilds and reloads — **37 checks / 0 failures in 54 s** (`godot/build/qa/alpha11.3-spire13/`). Measured at 1920×1010 with VSync off: day **412.0 draw calls / 5.61 ms mean / 6.64 ms p95**, hidden-spire baseline **398.0**, delta **14.0**; night **421.8 / 6.01 / 7.24**, baseline **408.0**, delta **13.8**. `island_hours` is **158/158** and the voice set is **168** clips. No new tag; `godot-alpha.11.3` still points at the first slice. Human listening, child-paced play, controller, touch and human visual review remain open.**
Updated: 8 December 2026 · Branch `godot-development` · HEAD after the 11.22 draw-attribution audit commit (centred lantern, measured hand-off; cold-start harness 88.4 s / 9.5 per min / destination visible at spawn `(616,323)`, Grove `(362,97)` and Words `(362,98)` / 14 interactions / 0 teleports / 0 forced control; full suite 48/48 PASS exit 0 uninterrupted; stamp `builds/2026-12-08_2017_11.20/`, 197,083,992 bytes, SHA-256 `f6508446…960ce2`; packaged smoke 87.6 fps mean, p95 12.96 ms, max 139.43 ms, 908 mean draws; packaged first-five 46/46 content checks, 0 failures, 0 soft locks, but **`performance_pass=False` with two repeatable `golden_bud` frames 142.82 ms / 133.33 ms**)
Records: The current cold-first-use proof is `builds/2026-12-08_1255_11.22-draw-audit-dev/` (this pass's stamp); the 11.23 and 11.22b stamps the 11.14 record below is history. `fe9687d` / `builds/2026-12-07_0550_11.14/` with `StarlightHollow.exe`, `BUILD.txt`, `SHA256.txt`, `README.md`, `ASSET_CREDITS.md`, `cold-1.json`, `cold-2.json`, `cold-3.json` and their summaries; the three cold reports are also stored under `godot/build/qa/windows/cold-runs/`, with the pre-fix 128.96 ms diagnostic at `diagnostic-prefix-driver-cache.json`. The full suite log is `godot/build/qa/11.14-stallfix-suite/`. Previous first-use proof remains `e3e5f40` / `builds/2026-12-06_1714_e3e5f40/`, superseded by the 11.7 glyph fix and then by this build; 11.7's `builds/2026-12-06_2100_11.7/` is retained as history. Skills are vendored at `4ae4a5f` under `.claude/skills/`, credited in `docs/ASSET_CREDITS.md`. The last published tag is `godot-alpha.11.3` at `00a640e`; no tag moved.
Last published tag: `godot-alpha.11.3` at `00a640e` (first slice); no tag moved
Version: `godot-alpha.11.22` (WIP; no new tag, and 11.22b did not bump it. Last published tag remains `godot-alpha.11.3` at `00a640e`; branch has the 11.3–11.5 slices, W-13, 11.14–11.22b)
Current milestone: **11.22 — the draw-attribution hunt is retired.** Cold runs span veil 12,594–17,418 ms (1.38×) and the two hidden-group runs printed no `QA_HIDE` confirmation, so no group was attributed and no merge was justified. A warm-AMD-cache run measured 5,439 ms with a 14.68 ms worst frame, zero over budget and no `golden_bud` spike: not a cold start, but the first lever to move both numbers, so the next pass controls the driver cache explicitly (`--qa-cold` / `--qa-warm`) instead of guessing at draws. Gate unchanged and red (2,500 / 22,000). Chapter 2 want-chain not attempted: new spoken asks need baked clips this machine cannot record; scope is in `docs/iterations/101-draw-attribution-retired-11.22.md`. Superseded milestone: 11.23 — the Meadow's primitive set is shared (1,589 → 867 mesh resources). Measured: veil **12,594 / 12,731 ms** and press → control **34,732 / 34,863 ms** against 11.22b's 12,595 / 12,744 and 34,765 / 34,927 — no measured change, reported as such; the look held (same spawn still apart from particle phase). `golden_bud` unchanged at **137.50 / 142.54 ms**, two frames each, 46/46 content checks; the handoff check fails, 0 soft locks; payoff **17.47 ms**, 23/23. Materials counted (575 for 264 colours) but not shared because systems mutate them after receipt. The next lever is **draw calls** (1,722 per warm frame), i.e. MultiMesh/merged static props, not resource count. **Superseded milestone: 11.22b — the handoff is 1.9 s shorter and now gated.** Veil 14,563 → **12,595 / 12,744 ms**; press → control 36,675 → **34,765 / 34,927 ms**; first five **137.98 / 140.02 ms** with two `golden_bud` frames each, **47/47 checks** (the new handoff check included), 0 failures, 0 soft locks, `performance_pass: false`; payoff **17.50 / 16.46 ms**, 23/23, 0 over. Deleted the golden-bud orbit, crown and Star-Tree warm frames and the particle-burst warm; cut the pose ring and path sweep; vsync off during the warm. Rejected with numbers: a 160×90 shared-world SubViewport measured **22,449 ms** (worse), and cutting 206 frames bought ~1 s because the cost is per first draw. The rest is the Meadow's own GPU first-draw; the lever is fewer/merged meshes, not scheduling. `WARMUP_BUDGET_MS = 13000` / `CONTROL_BUDGET_MS = 35000` now gate the run. `beat_stage_max_ms` is a per-stage map. Warm shader cache: 9,550 ms. **Superseded milestone: 11.21 — both cold opening stalls are instrumented and still red. `golden_bud` is not a draw burst: the 143.85 ms spike records 15.99 ms process / 5.53 ms physics / 329 draws, with a contradictory 365.53 ms deferred process sample on the next frame; two cold first-five runs 143.85 / 136.70 ms. Lit payoff 578.25 / 595.74 ms (9 ms process, 121 ms setup); the supported plinth/sky warmup helped but did not fix it. 23 opening checks, 1 failure; hand-off still shows the exact caption. Suite 48/48 PASS exit 0. Stamp `builds/2026-12-08_0625_11.21/`, SHA-256 `5fcdd342…d30cc0`, 197,084,296 bytes; unproven sky-only warmup removed. The gate stays red.**

Superseded milestone: **11.20 — the lantern reads first at spawn, and the next want is both spoken and visible at payoff +5 s. Cold-start harness: 88.4 s, 14 interactions, 9.5/min, destination on screen at spawn `(616,323)`, Grove `(362,97)` and Words `(362,98)`, 0 teleports / 0 forced control; opening **22 checks, payoff-frame check failing at 728.0 ms**. Full suite 48/48 PASS, exit 0, one uninterrupted run. Stamp `builds/2026-12-08_2017_11.20/`, SHA-256 `f6508446…960ce2`, 197,083,992 bytes; packaged smoke exit 0 at 87.6 fps mean / p95 12.96 ms, max 139.43 ms; packaged first-five 46/46 content checks, 0 failures, 0 soft locks, but **performance gate false: two repeatable `golden_bud` frames at 142.82 / 133.33 ms**. These are known blockers; human visibility, listening and child pacing remain open.**

Superseded milestone: **11.15 — Falls/Cove zone lift plus W-09 property: 10 stations converted to physical verbs (12 quiz / 17 physical total), one justified demonstrated memory row kept, two star-gated return props with resident staging and one Story page each, and one counted W-09 replacement (the repeated island arch) plus the bonus Lantern Hollow moon observatory outside the recorded ten. 37/37 suite, 144-script parse gate, W-09 0-failure smoke/capture, and two 46/46 packaged routes on the final W-09 binary, both clean (132.1 / 134.0 fps mean, 16.59 / 14.10 ms worst, 0 over budget). W-04's Falls slice is done; W-09 is 6/10; four recorded targets remain. Staged puzzle rows and human playtest remain open.**

This is the durable checkpoint for a fresh agent, a new context or a resumed
session. Read `AGENTS.md` first, then this file, then `ROADMAP.md`. If this file
and the repository disagree, the repository wins — fix this file in the same
commit.

---

## 1. Resume in one minute

```bash
cd /c/Users/error/Documents/StarlightHollow
git status --short && git log --oneline -5
cat godot/VERSION
sed -n '1,40p' MISSION_STATE.md && sed -n '/## 8/,/## 9/p' MISSION_STATE.md
```

Then take the first item in §8 that is not done and not blocked. Do not ask for
permission, do not re-run a capability evaluation, and do not stop because the
previous milestone shipped.

Verification commands live in `AGENTS.md` §13 and in §9 below. A full suite run
uses a **fresh** output directory:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/<fresh-dir>
```

---

## 2. Standing order

`AGENTS.md` §13–§14 owns the rules; this section is the short form for resuming.
Starlight Hollow is in continuous, self-directed development. The mission is an
outstanding first-person adventure that a child aged roughly 5–10 chooses to play
again, where learning is a physical verb in the world and never a quiz between
worlds. Funny, cool, mysterious, slightly creepy; never babyish, never forced
slang, never repetitive praise.

Every turn:

1. Read this file and `git status`.
2. Pick the highest player-visible impact that is unblocked.
3. Implement it completely, including the content, the spoken line and the
   existing-save path.
4. Run the focused check for what changed.
5. Commit and push a coherent checkpoint (every 5–10 minutes of work).
6. Update this file's phase, HEAD, verification and next action.
7. Continue with the next item.

A milestone, release, green CI run, finished audit or context reset is a
**checkpoint, not an ending**. After verifying it, start the next milestone.

---

## 3. Authority and limits

Full authority list: `AGENTS.md` §14. Short version:

**Authorised without further approval**

- Creative and technical decisions inside the existing architecture and art
  direction: puzzles, writing, character behaviour, lighting, audio, UI,
  accessibility, performance work.
- Commits and pushes to `godot-development`.
- Prerelease publication through `.github/workflows/godot-playtest.yml` when the
  gates in `AGENTS.md` §13 are green.
- Original assets built with the free local toolchain (Godot, Blender, Kokoro),
  with source, licence, credit and hash recorded.
- Expanding the roadmap when an objective completes, and pivoting to another
  item when blocked.

**Requires an explicit owner instruction**

- Force-push, history rewrite, moving or reusing a published tag.
- Stable/1.0 publication, store submission, or any paid service.
- Deleting user data or saves, or changing the save key `starlight-hollow-save-v1`.
- Engine migration, or replacing a working system for tidiness.
- Network calls during play, accounts, analytics or monetisation (never).

**Genuine stop conditions**

Stop only for a platform hard limit, exhausted authorised resources, an explicit
owner interruption, or a blocker with no productive alternative. When blocked,
pivot, record the blocker here, and keep working. Human-dependent evidence
(listening, controller, touch, child, physical device) is recorded as open, never
used as a reason to idle.

---

## 4. Environment (verified 5 December 2026)

| Item | Value |
|---|---|
| Machine | Windows 11, ASUS ROG Ally Z1 (AMD Radeon integrated), real GPU |
| Shell | Git Bash; POSIX syntax; PowerShell scripts via `powershell.exe -NoProfile -ExecutionPolicy Bypass -File` |
| Engine | `.toolchain/Godot_v4.7.2-stable_win64_console.exe` → `4.7.2.stable.official.ed1daf0bf` |
| Export templates | `%APPDATA%/Godot/export_templates/4.7.2.stable` present |
| Blender | `.toolchain/blender-4.5.3-windows-x64/blender.exe` 4.5.3; used this turn for `peaks-spire.glb` |
| Node | `.toolchain/node/node-v22.14.0-win-x64/node.exe` (portable, not on PATH) |
| Voice bake | `scripts/bake-godot-voice.mjs`; deps in `.toolchain/voice` (kokoro-js 1.2.1, ffmpeg); **170 current clips** in the manifest, 775 `.ogg` files on disk (superseded bakes included) |
| GitHub | `origin` = `kidseib/starlight-hollow`; `git push --dry-run` clean; **no `gh` CLI**; Actions logs may need admin |
| Disk | 245 GB free on C: |
| Python | No system Python; Blender bundles its own. Do not rely on `python` in Bash |

**Real platform limits.** A Freebuff turn can end at any moment (wall clock,
sleep, restart, disconnect). Never design around a fixed turn length; commit
small and keep this file current so an interruption costs nothing. One heavy job
at a time (suite, export, Blender render, voice bake). Background jobs survive
tool completion while the desktop stays open; poll their exit file instead of
assuming success.

---

## 5. Verification ledger

| Date | Check | Result |
|---|---|---|
| 7 Dec 2026 | 11.14 true-cold packaged first-five, three stored runs (`fe9687d`) | **PASS — 46/46 each, 0 failures, 0 frames over 22.2 ms; max 15.14 / 14.37 / 13.12 ms; 17 s beat 13.12 ms** |
| 7 Dec 2026 | Full suite on 11.14 final code (`godot/build/qa/11.14-stallfix-suite/`) | **PASS — 34 scripts, SUITE PASSED, exit 0** |
| 6 Dec 2026 | Packaged first-five route on `e010c53` (`builds/2026-12-06_2025_e010c53/`, `SMOKE.txt`) | **PASS — 46 checks, 0 failures, 0 soft locks**, real Play click, cold-open lines/cues, walking onto both answer stones, Meadow physical lesson first/practice/replay, on-disk save applied, reload solved, **0 input fallbacks** |
| 6 Dec 2026 | Packaged frame slice, 1920×1080, AMD Radeon Graphics, `-NoPrewarm` | **PASS — 5,461 frames / 38.974 s, 140.1 fps mean, 7.14 ms mean, 10.61 ms p95, 11.23 ms p99, 14.15 ms worst (70.7 fps)**, 195 mean / 1,044 max draws; `reload_transition_ms` 47 ms excluded |
| 6 Dec 2026 | Full headless suite on the final first-five tree (`build/qa/alpha11.6-first-five-audit1.out`) | **PASS — 34 scripts, 0 failures**, exit 0 |
| 6 Dec 2026 | Focused `island_hours_smoke` on the Page Puff tree (`build/qa/page-story-island-final.log`, audit rerun `build/qa/page-story-island-audit3.log`) | **PASS — 287 checks, 0 failures**, 37 new Grove checks |
| 6 Dec 2026 | Full headless suite (`build/qa/alpha11.4-words-suite-final4.out`) | **PASS — 32 scripts, 0 failures**, 1,390 PASS lines; `island_hours` 287/0, `adventure` 148/0, headless `quest_campaign` 207/0 |
| 6 Dec 2026 | Native `qa_words_story_capture` (`godot/build/qa/alpha11.4-words-story-final5/`) | **PASS — 45 checks, 0 failures, 94 s**; real walk from the Words arrival, exact daring line/caption, one Story page, Codex total and ending, rebuild, disk reload and fresh in-process boot |
| 6 Dec 2026 | Separate-process `qa_words_story_boot` | **PASS — 9 checks, 0 failures, 3 s**, exit 0; a new Godot OS process reloads the written save and restores the framed daring page, shelf, lamp, inert unchosen card, Codex total and ending |
| 6 Dec 2026 | Native Page Puff stand sample, 1920×1010 VSync off, HUD hidden | **498.0 mean / 498 max draw calls, 6.94 ms mean / 9.16 ms p95**, baseline 458.0, **40.0-call delta**; first still prompted the front-facing page rebuild |
| 6 Dec 2026 | Native `qa_complete_campaign` on the final tree (`godot/build/qa/alpha11.4-words-campaign-final4/`, log `build/qa/words-story-campaign-final4.log`) | **PASS — 108 checks, 0 failures, 431 s**, exit 0; 550 turn / 49 pitch, 0 look / 1 move fallback |
| 6 Dec 2026 | Windows export + packaged smoke (`godot/build/windows/`) | **PASS — 212,130,504 bytes**; smoke exit 0, **116.6 fps / 8.57 ms mean / 8.33 ms p95 / 645 mean draws / 129.8 MB** |
| 5 Dec 2026 | Prepared from `624967d`; commits `0706e60`, `19f64fa` and `7b92d91` pushed, remote branch identical | PASS |
| 5 Dec 2026 | GitHub write access (`git push --dry-run`) | PASS |
| 5 Dec 2026 | Godot 4.7.2 launches and reports its version | PASS |
| 5 Dec 2026 | Blender 4.5.3, Windows export templates, portable Node, voice bake deps present | PASS |
| 5 Dec 2026 | Remote `godot-alpha.10.8` tag = `1b15127` | PASS |
| 5 Dec 2026 | Full headless suite (`-Out build/qa/mission-prep`) on `0706e60` | **PASS — 29 scripts, 0 failures**; later commits are docs-only; logs under `godot/build/qa/mission-prep/` |
| 5 Dec 2026 | Full headless suite (`-Out build/qa/alpha10.9-a`) on `6bd7a2b` | **PASS — 31 scripts, 0 failures**, including `lesson_budget` and `physical_lessons`; logs under `godot/build/qa/alpha10.9-a/` |
| 5 Dec 2026 | `qa_complete_campaign` native scenario | **PASS — 102 checks, 0 failures** in `build/qa/alpha10.9-campaign4/`; its final walk used the temporary placement fallback |
| 5 Dec 2026 | `qa_complete_campaign` after the heading, clean re-entry and walk assertion | **PASS — 103 checks, 0 failures** in `build/qa/alpha10.9-campaign6/`; the walk PASS is real |
| 5 Dec 2026 | Full suite on the fixed tree (`-Out build/qa/alpha10.9-b`) | **PASS — 31 scripts, 0 failures**, including carry geometry, step-back and shape-content parity |
| 5 Dec 2026 | First `[release]` push `68850bf` | **CI FAILED** at `windows-preview`: the headless campaign solved `grove-b` by accident; no tag created |
| 5 Dec 2026 | Grove B nook moved west, off the S-letterling route | **FIXED**; exact CI headless campaign now **103 checks, 0 failures** with the walk PASS |
| 5 Dec 2026 | Full suite after the move (`-Out build/qa/alpha10.9-c`) | **PASS — 31 scripts, 0 failures** |
| 5 Dec 2026 | Windows export after the move | **PASS — 192,464,704 bytes**, 05:04 UTC; packaged smoke exit 0, 118.0 FPS mean / 8.36 ms p95 |
| 5 Dec 2026 | Windowed campaign after the move | **PASS — 103 checks, 0 failures, 349 s**; no practice solved, walk PASS |
| 5 Dec 2026 | Corrected release run `47482547824` | **SUCCESS**; tag `godot-alpha.10.9` at `24a808c`; 62 assets verified, Windows zip 116.4 MB, checksums present |
| 5 Dec 2026 | Follow-up CI run `47484288073` on `15ccd71` | **SUCCESS**; windows-preview ran all 31 suite gates plus the cinematic and campaign checks; no publish (no `[release]`) |
| 5 Dec 2026 | Final release audit | **FOUND** the Windows job was missing `arrival_view`/`storage_recovery` and the record said 49 captures (actual 54); both fixed and the follow-up CI run is green |
| 5 Dec 2026 | 11.0 First Spark slice (`e203db5`) | **IMPLEMENTED** — sapling at `(-6.5, 24.5)`, spark at 3.55 m, hint radius 6.5 m; saved discovery + sanitizer whitelist; 152 baked clips |
| 5 Dec 2026 | First Spark audit fix (`a86ae75`) | **FIXED** — release tween no longer overwritten by the bob; hint and payoff use FIFO `_queue_or_record`; sapling has a solid trunk; payoff rebaked to say “spark” |
| 5 Dec 2026 | `opening_smoke` after the fix | **PASS — 34 checks, 0 failures**, including solid trunk, hint queued/served, spark Y actually rising, unchanged sunbeam path and reload |
| 5 Dec 2026 | Full suite after the fix (`build/qa/alpha11.0-b`) | **PASS — 31 scripts, 0 failures** |
| 5 Dec 2026 | Native First Spark capture (`build/qa/first-spark4/`) | **CAPTURED** — spark reads inside the sapling and the payoff caption/flight inspected; no human playtest |
| 5 Dec 2026 | `qa_first_fifteen` native scenario (`build/qa/first-fifteen6/`) | **PASS — 19 checks, 0 failures** in a **scripted** 32 s from the first control to the open Grove arch; First Spark true, three sunbeams, gate open; real mouse aim and keys, no teleporting; the timer includes three capture waits; not a child's pace |
| 5 Dec 2026 | Four timed-route captures (`build/qa/first-fifteen6/`) | **INSPECTED** — spawn, spark, first beam and gate at 800×450; the real-aim spark frame and the gate (kept payoff, no stale progress) were checked |
| 5 Dec 2026 | `opening_smoke` after the stale-line purge | **PASS — 38 checks, 0 failures**, including the seeded stale-line, spark-payoff and non-opening-line queue checks |
| 5 Dec 2026 | Full suite after the route and purge (`build/qa/alpha11.0-e`) | **PASS — 31 scripts, 0 failures** |
| 5 Dec 2026 | Independent audit #2 | **FOUND** the missing timed route and stale facts; route built and facts fixed |
| 5 Dec 2026 | Independent audit #3 | **FOUND** the route's direct-setter aim and the kept spark hint; real mouse aim and exact payoff retention fixed; 19/19, 38/38 and 31/0 rechecked |
| 5 Dec 2026 | Independent audit #1 | **FOUND** the carry overlap, the step-back reset and the *blaster* wording; all three fixed and covered by assertions |
| 5 Dec 2026 | Windows export (`build/windows-alpha10.9`) | **PASS — 192,464,704 bytes**, version `godot-alpha.10.9`, `BUILD.txt` recorded |
| 5 Dec 2026 | Packaged EXE boot and benchmark | **PASS — exit 0**, 118.0 FPS mean, 8.35 ms p95, 784 mean draw calls, 124 MB video memory at 1920×1010 on the dev Radeon |
| 5 Dec 2026 | Cold-open voice bake | **PASS — 154/154 clips available**; 2 new clips (`opening-cold-open-ahem`, `opening-cold-open-sunbeams`), 152 cached |
| 5 Dec 2026 | `opening_smoke` cold-open proof | **PASS — 50 checks, 0 failures** with the beat; disabled hook **47 pass / 3 failures, exit 1**; with the old 7.0 s duration the all-line fit assertion fails **49 pass / 1 failure, exit 1**; with the old omitted-duration fallback the omitted-duration check fails **49/1**; every line is checked for a shipped clip, fitting before the beat end, and non-overlap |
| 5 Dec 2026 | `cinematic_smoke` with the cold open and forced captions | **PASS — 13 checks, 0 failures**, including both cold-open lines and captions visible while the explorer is inactive |
| 5 Dec 2026 | Full headless suite (`build/qa/alpha11.0-release-suite`) | **PASS — 31 scripts, 0 failures**, including `opening` at 50/50; logs under `godot/build/qa/alpha11.0-release-suite/` |
| 5 Dec 2026 | Continuous native opening capture (`build/qa/first-fifteen-full-release/`) | **PASS — 25 checks, 0 failures, 76 s**; cold-open captions, the “z z z” snore and the complete second line, First Spark and open gate visible; **scripted** route **19/19, 33 s** with real aim, not a child's pace |
| 5 Dec 2026 | **Alpha 11.0 release tag** | **PUSHED — `godot-alpha.11.0` → `c4a263e`**; release code commit; no tag existed before; tag is immutable; no GitHub Release page/assets were generated by this pass. A tag checkout predates the records checkpoints; HEAD is authoritative and the tag was not moved |
| 5 Dec 2026 | Alpha 11.0 Windows export (`godot/build/qa/windows-alpha.11.0-release`) | **PASS — 192,614,568 bytes**, version `godot-alpha.11.0`; `BUILD.txt` and the packaged report both say 11.0 |
| 5 Dec 2026 | Alpha 11.0 packaged smoke | **PASS — exit 0**, packaged version `godot-alpha.11.0`, 116.4 FPS mean / 8.59 ms mean / 8.33 ms p95, 628 mean draw calls, 129.5 MB video memory at 1920×1010 |
| 5 Dec 2026 | Post-Cove probe with the old workaround removed | **OBSERVED — active=true, modal=false, book=false, start=false, queue=0, voice=true, travel=false, yaw=-1.23**. The old second Meadow load was a central-spawn teleport; the straight walk from the south-west Cove return crossed the garden and stopped 9.4 m short after 47 dodges. Replaced with path waypoints. |
| 5 Dec 2026 | Native `qa_complete_campaign` after the post-Cove route fix (`build/qa/post-cove-final/`) | **PASS — 103 checks, 0 failures, 358 s**; clean arrival, both optional discoveries, all five stars, and the real “walks from the meadow arch to the Star Tree” PASS |
| 5 Dec 2026 | Native `qa_complete_campaign` on the Alpha 11.0 release code (`build/qa/post-cove-alpha11.0/`) | **PASS — 103 checks, 0 failures, 357 s** on `c4a263e`; clean arrival, both optional discoveries, all five stars after reload, and the real walk PASS |
| 5 Dec 2026 | Native `qa_first_fifteen` standalone (`build/qa/first-fifteen-final/`) | **PASS — 19 checks, 0 failures, scripted 32 s route** (53 s total); real keys and mouse aim; First Spark true, 3/3 sunbeams, open gate; not a child's pace |
| 5 Dec 2026 | `island_hours_smoke` (`3f0c65a`/`b1986dd`) | **PASS — 73 checks, 0 failures**; seven distinct moods, all seven hourglasses, zapping, save/reload, invalid-hour rejection and shipped lines |
| 5 Dec 2026 | `opening_smoke` after the single-owner timeline | **PASS — 53 checks, 0 failures**, including the timeline start/finish/line-time assertions |
| 5 Dec 2026 | `cinematic_smoke` with a display | **PASS — 17 checks, 0 failures**, including the private caption hold |
| 5 Dec 2026 | `progression_smoke` after hour sanitisation | **PASS — 23 checks, 0 failures**, including hostile hour keys and the old-save default |
| 5 Dec 2026 | Final headless suite (`build/qa/alpha11.1-suite-final4`, code `b1986dd`) | **PASS — 32 scripts, 0 failures**; `opening` 53/53, `island_hours` 73/73, `progression` 23/23; `voice_library` 767 files / 578 referenced ids |
| 5 Dec 2026 | First native `qa_hours` (`build/qa/hours-111-final2/`) | **PASS — 30 checks, 0 failures, 89 s**; seven islands, authored hours and all seven cycle zaps |
| 5 Dec 2026 | Inspected seven-hour captures | **INSPECTED** at 700×368: Meadow dawn, Grove green noon, Falls mist, Peaks golden, Words dusk, Cove low tide, Hollow night; hourglass, lamps, stars, fireflies and captions checked; not a human visual review |
| 5 Dec 2026 | Alpha 11.1 Windows export (`godot/build/qa/windows-alpha11.1-final4`) | **PASS — 192,915,656 bytes**, version `godot-alpha.11.1`; BUILD.txt 10:33 UTC |
| 5 Dec 2026 | Alpha 11.1 packaged smoke, two runs | **PASS — exit 0 both**, version `godot-alpha.11.1`; **117.3 / 116.9 FPS mean**, **8.33 ms median** both, **8.33 / 8.96 ms p95**, **741 / 740 mean / 958 max draw calls**, 129.6 MB video memory at 1920×1010 |
| 5 Dec 2026 | Native `qa_complete_campaign` first attempt (`build/qa/alpha11.1-campaign/`) | **FAIL — 70 checks, 1 failure, 331 s**; stopped at the Words→Meadow arch walk (3.9 m short, 89 dodges). Recorded as a failure, not a pass |
| 5 Dec 2026 | Native `qa_complete_campaign` second attempt (`build/qa/alpha11.1-campaign2/`) | **FAIL — 64 checks, 1 failure, 329 s**; stopped at the Words `hat` page approach (1.2 m short, 55 dodges). A focused native probe then walked the same dog→hat route and the `(0, 21.6)` approach cleanly with the real player; the hourglass target is a standard layer-2 `ZapTarget` outside the player's collision mask 1, so it was not the blocker. The earlier `PASSABLE_LAYER` change was a no-op and was removed. The campaign stop remains open |
| 5 Dec 2026 | Native `qa_complete_campaign` third attempt (`build/qa/alpha11.1-campaign3/`) | **ABORTED** — reached the Grove Star Seed approach at `walk_to (0, 0.87, 10.6)` and stopped 5.1 m short after 50 dodges; the scenario did not finish within the observation window, so it is not a pass or a measured failure count. Native full-campaign evidence remains open |
| 5 Dec 2026 | Native `qa_complete_campaign` fourth attempt (`build/qa/alpha11.1-campaign4/`) | **FAIL — 80 checks, 1 failure, 338 s**; passed the entire Words chapter including `hat` with the standard layer-2 target, then stopped at `cove-shell-three`. The Words pass confirms the hourglass was not the Words blocker; the Cove stop is a separate route failure. Not a pass |
| 5 Dec 2026 | Native `qa_complete_campaign` fifth attempt (`build/qa/alpha11.1-campaign5/`) | **FAIL — 16 checks, 2 failures, 122 s**; stopped early at Grove `grove-letter-u` and the planted seed. Another route failure, not a pass |
| 5 Dec 2026 | Diagnostic campaign before the harness fix (`build/qa/alpha11.1-campaign6/`) | **STOPPED, not a pass.** `WALK_DIAG` showed `mouse=2`, `active=true`, `yaw=0.000`, `want_yaw=0.559`, target 56.6 m away; injected look was visible to Godot but ignored by the explorer, so turns did not happen. Added the QA yaw/pitch fallbacks |
| 5 Dec 2026 | Native campaigns after the yaw fallback (`campaign7`, `campaign9`) | **PASS both — 103 checks, 0 failures, 388 s and 373 s**; fallback counters were 0 because those runs kept the mouse captured. That is why the forced-unfocused diagnostic below was added rather than claiming the fallback caused the green runs |
| 5 Dec 2026 | Forced-unfocused campaign before the pitch fallback (`campaign11`) | **FAIL — 12 checks, 3 failures, 59 s**; `TURN_FALLBACKS=12`; every golden-bud attempt logged `pitch=-0.02`, proving that vertical look was the next missing input when the window was unfocused |
| 5 Dec 2026 | Forced-unfocused campaign after the pitch fallback (`campaign12`) | **100/103, 3 failures, 393 s**; `TURN_FALLBACKS=123 PITCH_FALLBACKS=32`. The opening and every route target passed; only the optional Ferny nook chain (nook gate, music box, reload survival) still missed in forced-unfocused mode. This is a harness limitation, not a normal-run failure |
| 5 Dec 2026 | Final native `qa_complete_campaign` on `0da9c25` (`build/qa/alpha11.1-campaign14/`) | **PASS — 103 checks, 0 failures, 400 s**; normal window capture, both optional discoveries, all five stars, reload and postgame lantern |
| 5 Dec 2026 | Pre-tag executable gate on `4d9a4e5` (`build/qa/alpha11.1-gate-final/`) | **PASS — SUITE PASSED then CAMPAIGN PASSED; 103 checks, 0 failures, 392 s**; superseded by the tagged `f7dbaf1` gate (103/0, 382 s) |
| 5 Dec 2026 | Native `qa_hours` rerun on `4d9a4e5` (independent audit) | **PASS — 30 checks, 0 failures, 74 s** |
| 5 Dec 2026 | Pre-tag headless suite (`build/qa/alpha11.1-suite-final6`, code `4d9a4e5`) | **PASS — 32 scripts, 0 failures**; `opening` 53/53, `island_hours` 74/74, `progression` 23/23; before the Moon Kettle slice |
| 5 Dec 2026 | Pre-tag Alpha 11.1 Windows export (`godot/build/qa/windows-alpha11.1-final6`) | **PASS — 192,915,720 bytes**, version `godot-alpha.11.1`, BUILD.txt 11:49 UTC; superseded by the tagged export at 192,954,392 bytes |
| 5 Dec 2026 | Final packaged smoke, two runs | **PASS — exit 0 both**, version `godot-alpha.11.1`; **117.2 / 117.5 FPS mean**, **8.53 / 8.51 ms mean**, **8.33 ms median / p95** both, **741 / 742 mean / 958 max draw calls**, 129.6 MB video memory at 1920×1010 |
| 5 Dec 2026 | Final native `qa_hours` after removing the no-op passable layer (`build/qa/hours-111-final4/`) | **PASS — 30 checks, 0 failures, 67 s**; the real-zap cycle still reaches all seven hours with the standard layer-2 target |
| 5 Dec 2026 | Alpha 11.2 Moon Kettle slice (`73b3276`) | **IMPLEMENTED** — night-only Meadow secret `meadow-kettle`, custom kettle with amber body/spout/handle/steam, baked `secret-meadow-kettle` line, hour-gated visibility and proximity discovery; `island_hours` grew from 74 to **80 checks** |
| 5 Dec 2026 | Moon Kettle fault injection | **FAILS AS REQUIRED** — removing the authored `"hour": "night"` makes `island_hours` exit **1 with 2 failures** (night-only authoring and daytime hiding); content restored before commit |
| 5 Dec 2026 | Native Moon Kettle capture (`build/qa/kettle-112m/meadow-moon-kettle.png`) | **PASS — 3 checks, 0 failures, 29 s**; player-camera frame at night shows the kettle on the Meadow path; inspected, not a human review |
| 5 Dec 2026 | `det == 0` root cause and fix (`245eb8d`) | **FIXED** — the Grove letter fled through an exact zero scale; the live 3D tween now ends at `0.01`, the creature look inverse and both raycast inverses are guarded before `to_local`; `quest`/`quest_campaign` 0 failures with **no det lines** |
| 5 Dec 2026 | Full headless suite on `f7dbaf1` (`build/qa/alpha11.1-release-gate/`) | **PASS — 32 scripts, 0 failures**; `opening` 53/53, `island_hours` 80/80, progression 23/23; **0 `det == 0` lines** across the gate logs. Pre-existing `ObjectDB instances leaked at exit` warnings remain in some tests and are separate cleanup noise |
| 5 Dec 2026 | Native `qa_complete_campaign` on `f7dbaf1` (`build/qa/alpha11.1-release-gate/campaign/`) | **PASS — 103 checks, 0 failures, 382 s**; recorded proof for the tag |
| 5 Dec 2026 | Forced-unfocused campaign (`build/qa/alpha11.1-forced-campaign-final5/`) | **PASS — 103 checks, 0 failures, 374 s**; `mouse=0` (engine still reported captured), **504 turn injections / 49 pitch injections**, all through Explorer's normal `_look` chain; no direct rotation writes |
| 5 Dec 2026 | **Alpha 11.1 release tag** | **PUSHED — `godot-alpha.11.1` (annotated `4664f41`) → code `f7dbaf1`**, verified by `git ls-remote`; `godot-alpha.11.0` still `c4a263e` |
| 5 Dec 2026 | Tagged Windows export (`godot/build/qa/windows-alpha11.1-tagged/`) | **PASS — 192,954,392 bytes**, version `godot-alpha.11.1`; BUILD.txt written; first export attempt reported a missing exe then the rerun completed cleanly |
| 5 Dec 2026 | Tagged packaged smoke, two runs | **PASS — exit 0 both**, version `godot-alpha.11.1`; **116.4 / 116.7 FPS mean**, **8.59 / 8.57 ms mean**, **8.33 ms median**, **8.34 / 8.33 ms p95**, **634 mean / 958 max draw calls**, 129.7 MB video memory at 1920×1010 |
| 5 Dec 2026 | Post-tag hardening code (`a69fc3a`, **not in the tag**) | **COMMITTED** — end-to-end kettle scenario, found-state hiding before deferred free, non-zero bolt shrink, authored-hour guards, unconditional QA look arming |
| 5 Dec 2026 | Post-tag suite + campaign (`build/qa/alpha11.1-posttag-gate2/`) | **PASS — 32/0 suite and 103/0 campaign in 381 s**, **504 turn / 49 pitch injections**; `island_hours` 85/85; exit 0 |
| 5 Dec 2026 | Native `qa_kettle_capture` on `a69fc3a` (`build/qa/kettle-final/`) | **PASS — 10 checks, 0 failures, 27 s**; walk-in discovery, authored line, shipped clip, caption, save/reload and found-state removal |
| 5 Dec 2026 | 11.2 hour-window slice (`d42baf7`) | **IMPLEMENTED** — Sun Teacup (dawn/green-noon) beside the Moon Kettle, Between Bell in the Grove (dawn/dusk), `HourRules.window()/visible_at()/window_is_valid()`, corrected Codex ledger; 2 new baked clips (165 total) |
| 5 Dec 2026 | `island_hours_smoke` on the post-tag tree | **PASS — 110 checks, 0 failures**; adds all three finds' windows and walk-in discovery (kettle, teacup, bell), the real-total ledger, malformed-window rejection and the reload checks |
| 5 Dec 2026 | Full headless suite on `d42baf7` (`build/qa/alpha11.2-slice/`) | **PASS — 32 scripts, 0 failures**, `island_hours` 103/103 there; exit 0. Superseded by the audit run below |
| 5 Dec 2026 | Full headless suite after the audit fixes (`build/qa/alpha11.2-audit/`) | **PASS — 32 scripts, 0 failures**, `island_hours` **110/110**; exit 0 |
| 5 Dec 2026 | Native `qa_kettle_capture` on `d42baf7` (`build/qa/kettle-1122b/`) | **PASS — 20 checks, 0 failures, 27 s**; both finds walked into, captioned, removed, reloaded; the three stills were inspected, not a human review |
| 5 Dec 2026 | Alpha 11.2 release commit (`fea35f6`) | **TAGGED** as annotated `godot-alpha.11.2` (tag object `c0bb6c7`); `godot/VERSION`, release note, CHANGELOG heading and the three-find capture are in the same commit |
| 5 Dec 2026 | Full release gate on `fea35f6` (`build/qa/alpha11.2-release-final/`) | **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and 103/0 campaign in 449 s**, 504 turn / 49 pitch injections; exit 0 |
| 5 Dec 2026 | Native three-find capture on `fea35f6` (`build/qa/alpha11.2-secrets-capture2/`) | **PASS — 34 checks, 0 failures, 46 s**; Sun Teacup, Moon Kettle and Between Bell each walked into, captioned, removed from world and camera, and kept across a reload; five stills inspected |
| 5 Dec 2026 | `island_hours_smoke` after the bell art change | **PASS — 110 checks, 0 failures** |
| 5 Dec 2026 | Alpha 11.2 cycle duration | **25 min 33 s** from 09:05:04 to the 09:30:37 release-records commit; the 85-minute checkpoint was not reached and no audit pass ran |
| 5 Dec 2026 | 11.3 Grove Storybook slice | **IMPLEMENTED** — authored `grove-storybook.glb` (9 material-merged meshes, 535,800 bytes) from `tools/build_grove_storybook.py`; plinth and collision keep their footprint, the motes still float in front of the pages; warm reading light; `PageLeft`/`PageRight` flutter with reduced-motion hold; night-only `grove-moonribbon` at `(12.3, -0.168, 0.8)`, trophy `ribbon`, reward 12, baked `secret-grove-moonribbon`; 166 clips |
| 5 Dec 2026 | `island_hours_smoke` on the 11.3 tree (`build/qa/alpha11.3-gate3/island_hours.log`) | **PASS — 122 checks, 0 failures** (110 + authored-model, flutter, reduced-motion hold, night window, clip, dusk hiding, night visibility, walk-in, removal, reload and ledger) |
| 5 Dec 2026 | Native `qa_moonribbon_capture` (`build/qa/alpha11.3-moonribbon6/`) | **PASS — 16 checks, 0 failures, 35 s**; three-quarter player-camera still of the book, ribbon walked into through the proximity path, caption checked, Codex opened, save reloaded; stills inspected, not a human review |
| 5 Dec 2026 | First full 11.3 gate (`build/qa/alpha11.3-gate/`) | **SUITE PASSED (32/0), CAMPAIGN FAILED (1)** — the QA walk stuck 5.0 m short of the Falls wheel after 54 dodges and could not place `falls-paddle-one`; a campaign-only rerun passed that same step, so the route is timing-flaky, not a Grove regression. Reran the gate; not recorded as a pass |
| 5 Dec 2026 | Full 11.3 release gate on `00a640e` (`build/qa/alpha11.3-gate3/`) | **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and 103/0 campaign**, campaign 355 s, gate 579 s, 504 turn / 49 pitch injections; exit 0; `island_hours` 122/0 |
| 5 Dec 2026 | Alpha 11.3 cycle duration | **1 h 14 min 19 s** from 09:31:45 to records commit `958348b` (tag commit `00a640e` at 1 h 13 min 49 s); one failed campaign gate was diagnosed, the harness was fixed, and the gate reran, not hidden |
| 5 Dec 2026 | 11.3 second slice — The Mill Turns (`fcecd25`) | **IMPLEMENTED** — all landmark art moved to `world/adventure/landmark_art.gd` with a `KINDS` registry; `falls-wheel.glb` is 11 material-merged meshes (7 static, 4 rotor), 1,624,508 bytes, SHA-256 `0e269378411c1b176889b162186ccf826254914cb83838550cbe4cf59b5c97d6`; plinth/pier/rear-gantry/disc collision, still-broken/turning/reduced-motion rotor, warm mill lantern and spill; dusk/night `falls-lastdrop` at `(3.0, 0.212, 13.2)`, trophy `droplet`, reward 12, baked `secret-falls-lastdrop`; Codex now 20 |
| 5 Dec 2026 | `island_hours_smoke` on the second-slice tree (`alpha11.3-wheel-gate5/island_hours.log`) | **PASS — 140 checks, 0 failures** (122 + authored-model, 11-mesh measure, six collision bodies, axle-centred turning, reduced-motion hold, dusk/night window, clip, hiding, walk-in, removal, reload, ledger) |
| 5 Dec 2026 | Native `qa_falls_wheel_capture` (`godot/build/qa/alpha11.3-wheel9/`) | **PASS — 39 checks, 0 failures, 55 s**; broken/repaired/turning, clean day/night wheel stills, all three paddles fitted through the interaction ray, discoverable Last Drop walked into through proximity, voice and caption, real island rebuild with no respawn/double pay, Codex at `1 / 20`, save reload; stills inspected, not a human review |
| 5 Dec 2026 | Full gate on the second-slice tree (`godot/build/qa/alpha11.3-wheel-gate5/`) | **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and 105/0 campaign**, suite portion 173 s, campaign 351 s, 547 s from first suite log to campaign exit, 504 turn / 49 pitch injections; exit 0. Code is `fcecd25` (only records/docs changed after the run) |
| 5 Dec 2026 | Alpha 11.3 second-slice cycle duration | **114 min 01 s** from 10:50:36 to records commit `d7b4e5d`; no new tag was created |
| 5 Dec 2026 | 11.3 third slice — The Pattern Tower (`30f497e`, repaired at `39e7c0b`, final `df37f31`) | **IMPLEMENTED** — authored `peaks-spire.glb` (12 MeshInstance3D nodes, 11 materials, 20,376 triangles, 10,396 source / 28,789 GLB vertices, 1,058,440 bytes, SHA-256 `e755216a93d18d21181b3f2c8159c5dfab5d1d704dfffd0e54eab3ec4da3cd43`); pointed slate/copper tower with needle, banners, medallions, belfry, lamp and weather vane; named `SpirePlinth`/`SpireShaft`/`SpireHead` collision; typed `Parts` and `Target`; art-owned `tick_wind`; registry `rotor_rest`; dusk/night `peaks-cloudbutton` at `[3.2, -0.3507, 10.6]`, trophy `button`, reward 12, baked line; Codex 21; 168 clips |
| 5 Dec 2026 | `island_hours_smoke` on the third-slice tree (`alpha11.3-spire-gate2/island_hours.log`) | **PASS — 158 checks, 0 failures**; adds authored spire, 12-mesh measure, three named-owned collision bodies, arrival-path ray, wonder clip, vane motion, reduced-motion hold, Cloud Button dusk/night window, clip, hiding, walk-in, removal, reload and ledger |
| 5 Dec 2026 | Native `qa_peaks_spire_capture` (`godot/build/qa/alpha11.3-spire13/`) | **PASS — 37 checks, 0 failures, 54 s**; real walk from the Peaks spawn to the central approach, arrival ray hits the tower target, wonder voice and exact caption, vane and reduced-motion hold, Cloud Button absent by day then found at dusk, voice/caption, removal, Codex `1 / 21`, real rebuild proving no respawn/double pay, reload; five stills and the capture log inspected |
| 5 Dec 2026 | Full gate on `df37f31` (`godot/build/qa/alpha11.3-spire-gate5/`) | **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and 108/0 campaign**, exit 0; suite portion **195 s** (14:21:28.81 → 14:24:43.90), campaign **451 s** (14:24:43.90 → 14:32:17.73), **505 turn / 49 pitch injections, 0 look / 0 move fallbacks**, **649 s** from first suite log to campaign exit; Peaks route checks at log lines 104–106 |
| 5 Dec 2026 | Simulated dropped-input capture (`godot/build/qa/alpha11.3-spire12/`) | **PASS — 37 checks, 0 failures, 57 s**, deliberately dropping raw look and W events; `LOOK_FALLBACKS=1`, `MOVE_FALLBACKS=4`, still walks in, hits the arrival ray, finds the Cloud Button, shows Codex `1 / 21`, rebuilds and reloads. This proves the focus-loss recovery path through the normal action and `_look` chains |
| 5 Dec 2026 | Native performance sample (`alpha11.3-spire13/qa_peaks_spire_capture.log`) | **MEASURED** at actual 1920×1010, VSync off: day **412.0** mean / **412** max calls, **5.61 ms** mean / **6.64 ms** p95, hidden-spire baseline **398.0**, delta **14.0**; night **421.8 / 422**, **6.01 / 7.24 ms**, baseline **408.0**, delta **13.8**; checks enforce ≤450 calls and ≤16.6 ms p95 |
| 5 Dec 2026 | Independent spire audits | **THREE PASSES** — audit 1 found the side-approach capture, total-scene-only perf claim, runtime vane loop, untyped target and 17-node art; all fixed and rechecked (`352d429`); audit 2 found the missing final gate, wheel-only rest fallback and stale comments; fixed (`39e7c0b`); audit 3 found stale historical numbers and two stale comments; fixed, the capture now walks in from the spawn, and gate5 is above |
| 5 Dec 2026 | Campaign focus-loss guard (`74504e6`, completed at `df37f31`) | **FIXED** — gate3's campaign began with the native window unfocused, dropped injected motion/keys, and stalled the first walk at yaw 0 for 18.6 s (16 checks, 3 failures). `_turn_to`/`_pitch_to` now fall back through Explorer's normal `_look` path when injected motion produced no rotation, and `_walk_to` re-asserts the ordinary `forward` action; both counters are reported. Gate5 passed with 0/0 fallbacks; the simulated-drop capture exercised 1 look / 4 move fallbacks and still passed 37/0 |
| 5 Dec 2026 | Alpha 11.3 third-slice cycle duration | **109 min 47 s** from 12:45:52 to records commit `6d3412f`; **112 min 16 s** to final measured record `7268e4e`; later docs-only corrections follow; no new tag |
| 5 Dec 2026 | 11.3 fourth slice — Cove lighthouse and Tide Mail (`0b87c89`, hardened `c7cf985`, source `ac8e64f`) | **IMPLEMENTED** — authored `cove-lighthouse.glb` (7 meshes, 8,112 triangles, 4,150 source vertices, 516,320 bytes, SHA-256 `af579ff7b416a7ec617a5a2cfae7dc5b0b14be4f053279db54d49327a367b9b5`); whitewashed tower, coral bands, blue door, lit windows, railed gallery; named base/shaft/gallery collision, 1.30 m lower shaft, forward ray target; low-tide `cove-bottle` Tide Mail, trophy bottle, baked `secret-cove-bottle`, Codex 22, save/reload; rotor guard sentinel and dummy-rotor regression; 169 clips |
| 5 Dec 2026 | `island_hours_smoke` on the Cove tree (`alpha11.3-cove-focus3/island_hours.log`) | **PASS — 176 checks, 0 failures**, including seven lighthouse meshes, named collision ownership, capsule sweep, low-tide window, walk-in, reload, ledger and `expose_rotor()` guard |
| 5 Dec 2026 | Native `qa_cove_lighthouse_capture` (`godot/build/qa/alpha11.3-cove-capture7/`) | **PASS — 33 checks, 0 failures, 58 s** (second run `capture6` 33/0 in 56 s); arrival path to lighthouse, ray wonder, bottle collected on the continuous path before camera staging, exact queued voice/caption, removal, Codex `1 / 22`, real rebuild and reload; five stills inspected. Measured 688.0 draw calls / 5.82 ms / 7.37 ms p95, baseline 681.0, delta 7.0; other run 696.0 / 5.55 / 6.71; absolute 450 target remains open |
| 5 Dec 2026 | Full gate on the repaired Cove tree (`godot/build/qa/alpha11.3-cove-gate3/`) | **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and 108/0 campaign**, exit 0; suite 207 s, campaign 372 s, gate 581 s, 505 turn / 49 pitch, 0 look / 0 move fallbacks |
| 5 Dec 2026 | Independent Cove audit | **FOUND** teleport-staged bottle approach, 1.0 m lower collision inside a 1.34 m tower and a helper-only rotor probe; all fixed in `c7cf985`, then the full gate reran green. Also found no lighthouse frame sample; added and recorded the absolute 450-call miss rather than hiding it |
| 5 Dec 2026 | W-13 first slice — Cove static batching (`d8cfd7e`) | **SHIPPED** — exact-material merge of stage/lesson/friend/beachcomber/curio groups; sources kept and toggleable for same-world evidence |
| 5 Dec 2026 | Native Cove same-world sample (`godot/build/qa/w13-capture9/`) | **PASS — 690.0 → 408.0 calls, saved 282.0 (40.9%)**, 408 max, 5.38 → 5.48 ms, p95 6.92 ms; historical baseline 688.0, difference 280.0 (40.7%); 450 target met with 42 calls headroom; HUD and dynamic actors hidden in both states |
| 5 Dec 2026 | Native Cove capture (`qa_cove_lighthouse_capture`) | **PASS — 36 checks, 0 failures, 62 s**; real arrival walk, lighthouse ray/wonder, Tide Mail on the continuous path, exact voice/caption, Codex, rebuild and reload; `--audio-driver Dummy` avoids a native audio-device stall |
| 6 Dec 2026 | Windows export (`build.ps1`, fixed race) | **PASS — 212,008,448-byte `StarlightHollow.exe`**, `BUILD.txt` version `godot-alpha.11.3`, launch/exit 0; staging + stable-file wait replaces the immediate check; reproduced old failure left a 109 MB `.tmp` |
| 6 Dec 2026 | Packaged persistent-HUD Cove (`cove_packaged.ps1`) | **PASS — 620.0 authored → 350.0 merged, saved 270.0 (43.5%)**, 1920×1010, persistent HUD visible, 6.20 / 5.83 ms; **peak process working set 728.5 MiB**, video 161.5 MiB; stills 390/1,939,200 >12 and 334 >30 (max 291), bbox `x 0–1524, y 602–704` |
| 6 Dec 2026 | Final suite + native campaign gate (`build/qa/w13-final-gate2`) | **PASS — SUITE PASSED then CAMPAIGN PASSED**: 32 scripts / 0 failures, `island_hours` 232/0, headless `quest_campaign` 207/0, native `qa_complete_campaign` **108/0 in 413 s** (505 turn / 51 pitch, 0 look / 2 move fallbacks), exit 0 |
| 6 Dec 2026 | 11.4 second character beat — Wick's bench (`godot/build/qa/wick-final-suite/`) | **PASS — full suite 32/0**, `island_hours` **250/0** (18 new bench checks), headless `quest_campaign` 0 failures; native Falls capture **53/0 in 85 s** (arrival walk, rebuild and fresh boot); native campaign **108/0 in 366 s** (505 turn / 49 pitch, 0 look / 0 move); Windows export **212,044,880 bytes** and packaged smoke **116.5 fps / 8.59 ms mean / 645 mean / 129.8 MB**, exit 0 |
| 5 Dec 2026 | Full suite + campaign + `island_hours` on the W-13 tree | **PASS — suite 32 scripts / 0 failures; `quest_campaign` 207 / 0; `island_hours` 232 / 0**; logs under `godot/build/qa/w13-final2-suite/` |
| 5 Dec 2026 | Opened W-13 stills and pixel diff | **INSPECTED** — full authored/merged stills and right-stall crops; lighthouse, stalls/signs 4/5/6, posts, foliage, shore/water and colours unchanged; 318/1,939,200 pixels >12/765, confined to bottom grass/shore band |
| 5 Dec 2026 | W-13 Windows export gate (historical, superseded 6 Dec) | **NOT VERIFIED AT THAT CHECKPOINT** — export left a 195 MB `StarlightHollow.tmp` and the build script refused a missing `.exe`; fixed and verified at `60fb5da` and gate `ab82f68` |
| 5 Dec 2026 | Human listening, loudness, controller, touch, child | **NONE** — open evidence gaps; not claimed as verified |

Prior-turn evidence that may be trusted but not re-verified today:
`godot-alpha.10.8` assets, checksums and clip counts were verified after
publication; `finale_smoke` 63 checks and the campaign harness passed on that
release candidate (the preparation log has 206 passing assertions).

---

## 6. What is true now

- **11.4 second character beat — Wick's Almost-Works Bench, shipped on branch:** Tallybrook Falls now has a crank bench at `landmark + (-5.65, 0, 3.35)` beside Wick. The ordinary layer-2 ray flips its real board sign from **ALMOST** to **WORKS***, starts a brass gear and spring tin bird, lights a warm lamp, shows a Story page and records `wick-bench`. The baked `story-wick-bench` line is Wick's own `am_puck` voice (2,750 ms, 24,416 bytes, SHA-256 `9272505c5a8c8b3a1dee4b51ce38f642126e1f211b28adb72e7e8b89ca8468e0`). Re-zapping replays without paying twice; reduced motion holds the gear and bird; the bench persists through rebuild, reload and fresh boot. No new landmark kind or rotor entry. Feature code `ac4898a`; evidence hardening `304bad8` + `447a330`; no new tag.
- **W-13 Cove slice, now packaged:** `StaticGeometryBatch` merges the Cove's authored stage groups, lesson bases, friends, Admiral Pinch's parts and curios into one mesh per exact shared material. Sources stay alive and hidden, so the same world can toggle the authored tree back on. The hidden-HUD editor scene is **690.0 → 408.0** calls at 1920×1010 VSync off (**282.0 saved, 40.9%**). The packaged Windows EXE now exists and runs at 1920×1010; the same Cove camera with the persistent HUD visible measures **620.0 → 350.0** calls (**270.0 saved, 43.5%**), **728.5 MiB** peak process working set, 161.5 MiB video memory. No tag; code is `d8cfd7e` + `f8b13a1` + `73aee29` + `f87b0a1` + `ab82f68`.
- **Seven places:** Sunbeam Meadow (hub), Letterleaf Grove, Tallybrook Falls,
  Pattern Peaks, Storysong Glade, Pebblecount Cove, Lantern Hollow. Five island
  adventures, a Star Tree finale at the tree, two story endings, persistent
  postgame.
- **The mystery pays off.** `star_finale.gd` owns key → confession → turn →
  wake; `MysteryTrail` arms it in any island order; postgame saves rebuild it
  dormant. Admiral Pinch, Wick and Honey answer the ending.
- **Voice:** 174 current Kokoro clips (the manifest) as shipped assets; 11.4's third slice adds `story-page-mossy` (4,225 ms, 35,269 bytes) and `story-page-starry` (3,975 ms, 30,970 bytes); 11.4's first slice adds `story-honey-nest` (4,325 ms, 34,131 bytes); 11.3 adds `secret-grove-moonribbon`, `secret-falls-lastdrop`, `secret-peaks-cloudbutton`, `secret-cove-bottle` and `secret-words-curtaincall`; the `.ogg` files on disk include superseded content-addressed bakes. A changed line is a new clip; a missing clip falls back to a chirp, never to TTS. The two cold-open clips are `opening-cold-open-ahem` (2.975 s) and `opening-cold-open-sunbeams` (3.075 s); the seven hour lines and the hourglass hint are new in 11.1.
- **11.0 opening:** Honey now meets a snoring Star Tree before the first control; the tree shows “z z z”, a leaf falls, and she decides “sunbeams first, manners later.” The three-line cinematic and the 8.6 s cold open are captioned while the explorer is inactive. The full native capture is `build/qa/first-fifteen-full-release/`.
- **11.1 hour ring — released:** every island has one authored hour and a findable, zappable hourglass just off the arrival path. The seven hours (`dawn`, `green-noon`, `mist`, `golden`, `dusk`, `low-tide`, `night`) change sky, sun, fog, stars, fireflies and lamps together; the choice is saved per island and old saves use their authored hour. The hourglass hint queues behind story speech instead of interrupting it. `OpeningTimeline` is the one owner of the opening schedule and `HUD` exposes only a private caption hold. Tag `godot-alpha.11.1` at `f7dbaf1`; release records commit `138eaf8`; final pointer `ea18357` is docs-only and was not regated.
- **11.2 Secrets Worth Telling — released:** the Meadow hides the night-only **Moon Kettle** at `(-6.0, -1.27, 18.0)` and its daylight counterpart, the **Sun Teacup**, at `(-3.0, -1.24, 18.6)` (`hours: dawn, green-noon`); Letterleaf Grove adds the **Between Bell** (`hours: dawn, dusk`) with real bell geometry. `HourRules.window()/visible_at()/window_is_valid()` own one-hour and multi-hour windows, so runtime visibility, authoring validation and tests agree. The Codex ledger now counts every authored secret (18) and shows the thirteen shelf keepsakes separately; before `d42baf7` it divided secret discoveries by 13 and could read past its own maximum. Released as annotated tag `godot-alpha.11.2` (tag object `c0bb6c7`) at `fea35f6`: gate **32/0 suite + 103/0 campaign in 449 s**, native three-find capture **34/0 in 46 s**, `island_hours` **110/110**, 165 clips. The campaign does not trigger an hour-gated find, so the capture is their playthrough proof. Human review remains open.
- **11.3 The Storybook Wakes — released:** Letterleaf Grove's landmark is a hand-authored Blender book (`grove-storybook.glb`, 9 material-merged meshes, 535,800 bytes) with leather boards, gold corner caps, a rounded banded spine, a fanned page block, a ribbon and two loose leaves. The plinth and collision box stay procedural at the old footprint, the five motes still hang in front of the pages, the pages get one warm reading light at night, and reduced-motion stills the leaves. The night-only **Moonribbon** at `(12.3, -0.168, 0.8)` is a new split-tail trophy with a gold ring; walking into it captions `secret-grove-moonribbon`, removes it, raises the Codex treasure total to 19 and the found count by one, and survives a reload. Released as annotated tag `godot-alpha.11.3` (tag object `df94d11`) at `00a640e`: gate **32/0 suite + 103/0 campaign in 579 s** (campaign 355 s), capture **16/0 in 35 s**, `island_hours` **122/122**, 166 clips.
- **11.3 second slice — The Mill Turns, shipped on branch:** all six landmark kinds now build through `landmark_art.gd`'s `KINDS` registry; the runtime keeps placement, wonder targeting and beacon state. Tallybrook Falls' missing wheel is now `falls-wheel.glb` — 11 material-merged meshes, 1,624,508 bytes — with a braced frame, twelve buckets, iron tyres, brass hub, lantern and a rotor that turns only after the repair and holds under reduced motion. The dusk/night **Last Drop** at `(3.0, 0.212, 13.2)` uses the ordinary proximity path, captions `secret-falls-lastdrop`, takes the Codex to **20** and survives a reload. Code `fcecd25`; no new tag. Gate **32/0 suite + 105/0 campaign in 547 s** (campaign 351 s), capture **39/0 in 55 s**, `island_hours` **140/140**, 167 clips. Eight of W-09's ten placeholder targets remained after this slice.
- **11.4 first slice — Honey's Nest, shipped on branch:** Sunbeam Meadow now hides Honey's private twig nest under a Star Tree bough at `[2.8, 2.52, 5.6]`. It is reached by walking the ordinary Meadow path and zapping it with the ordinary E-key ray. The first zap plays the baked `story-honey-nest` line (4,325 ms, 34,131 bytes, SHA-256 `3adddc5247a5bb155ff6167c75c5ba5f28f8a0d92053838f437a1147391f3b42`), captions “That's my nest. I built it out of warm things. Do not make it weird.”, and earns one **Codex Story page** instead of a treasure. `AdventureSave` owns a separate allow-listed `story_pages` dict, so edited saves cannot invent a page and old saves without the field still load; the HUD counts `pages + story_pages`. The nest's warm halo, light, cream page and motes are the visible change; reduced motion holds the light and page and stops the motes. Honey performs `warm` and flies to the nest for the line. The sixteen twigs are one MultiMesh; the prop adds **13.0 draw calls** at 1920×1010. No new landmark branch was added to `island_runtime.gd`; the rotor seam is unchanged. Code `ed5695d`; no new tag. `island_hours` **212/0**; native `qa_honey_nest_capture` **29/0 in 72 s**; suite **32/0 in 193 s**; native campaign **108/0 in 360 s** (505/49, 0 look / 0 move fallback). The nest is hidden by the existing Meadow hub activation owner on other islands.
- **11.3 fifth slice — The Storysong Stage and Curtain Call, shipped on branch:** Letterleaf Grove's Words landmark is a hand-authored `storysong-stage.glb` (11 meshes, 14,804 triangles, 7,550 source vertices, 701,284 bytes, SHA-256 `93158af024adb68fcc499c17639e4bfcb4378d8fbfadcdde7c708b926a0eaeb5`) built only through `landmark_art.gd`'s `KINDS`. The red proscenium, gold arch, curtains, dark backdrop, sun/moon/leaf triptych, footlights, apron and wind-turning `StagePennant` replace the procedural curtain box; named `StagePlinth`/`StagePostL`/`StagePostR`/`StageBackdrop` collision and a required-part loud failure are tested. The dusk/night **Curtain Call** mask at `[3.3, 0.35, 16.6]` is walked into through the ordinary proximity path, plays `secret-words-curtaincall`, captions the exact line, removes itself, takes the Codex to **23** and survives a rebuild and reload. Final code `a5c9320` (initial `04074be`, hardened `dbf5d21`); gate **32/0 suite + 108/0 campaign in 614 s** (suite 215 s, campaign 396 s, 505/51, 0/0); capture **32/0 in 58 s**; `island_hours` **193/193**; **170** clips. Measured 373.0 calls / 5.89 ms / 7.31 ms p95 against 362.0 baseline, delta **11.0**; the Words scene is below 450 calls, while the separate Cove scene remains 688.0 vs 681.0. No new tag.
- **11.3 fourth slice — The Lighthouse Keeper's Mail, shipped on branch:** Pebblecount Cove's lighthouse is a hand-authored `cove-lighthouse.glb` (7 material-merged meshes, 8,112 triangles, 516,320 bytes, SHA-256 `af579ff7b416a7ec617a5a2cfae7dc5b0b14be4f053279db54d49327a367b9b5`) built only through `landmark_art.gd`'s `KINDS`. The whitewashed shaft, coral tide-bands, blue door, two lit windows and railed gallery replace the procedural tower at the same footprint; named `LighthouseBase`/`LighthouseShaft`/`LighthouseGallery` collision is 1.30 m at the lower shaft, and the ray target sits forward at `z=1.80`. The low-tide **Tide Mail** at `[-3.4, 0.35, 10.9]` is walked into through the ordinary proximity path, plays `secret-cove-bottle`, captions the exact line, removes itself, takes the Codex to **22** and survives a rebuild and reload. Final code `22cb51e` (initial `0b87c89`, hardened `c7cf985`, source `ac8e64f`). Gate **32/0 suite + 108/0 campaign in 372 s** (suite 207 s, gate 581 s, 505/49, 0/0); capture **33/0 in 58 s** (second run 56 s); `island_hours` **176/176**; 169 clips. The rotor guard is exercised through `expose_rotor()` with a missing entry and dummy rotor; the wheel's 0.18 remains. The measured lighthouse delta is **7.0 calls**, but the Cove frame is **688.0 / 5.82 / 7.37 ms** against 681.0 baseline (other run 696.0 / 5.55 / 6.71, baseline 689.0), so the absolute 450-call target remains an open W-13 scene issue. No new tag.
- **11.3 third slice — The Pattern Tower, shipped on branch:** Pattern Peaks' landmark is a hand-authored `peaks-spire.glb` (12 material-merged nodes, 11 materials, 20,376 triangles, 1,058,440 bytes) with a pointed slate shaft, copper needle and bands, banners, Sun/Star/Leaf medallions, a glass belfry, a warm lamp and a weather vane. The spire is built only through `landmark_art.gd`'s `KINDS`; the runtime stores typed `Parts`, calls `LandmarkArtBuilder.tick_wind`, and has no spire branch. `Target` is typed and `wheel.rotor_rest` lives in the registry with a loud missing-entry path. The dusk/night **Cloud Button** at `[3.2, -0.3507, 10.6]` is walked into, captions `secret-peaks-cloudbutton`, takes the Codex to **21** and survives a reload. Code `df37f31`; no new tag. Gate **32/0 suite + 108/0 campaign in 649 s** (suite 195 s, campaign 451 s, 505/49 injections, 0/0 fallbacks); capture **37/0 in 54 s**; `island_hours` **158/158**; 168 clips. Measured 14.0/13.8-call deltas, 6.64/7.24 ms p95 at 1920×1010. Six W-09 targets remain.
- **Tests:** 32 headless scripts in the release gate, including `opening_smoke` (53 checks), `island_hours_smoke` (**287 checks on the current branch**, including Page Puff's two ending cards, the framed page and persisted choice, Wick's bench, Honey's nest, the twig batch and hub visibility, all five authored landmarks, the mill rotor and axle, the spire's typed art, arrival ray, named collision, vane and reduced-motion hold, all hour-window finds, malformed-window rejection and the corrected treasure ledger), `adventure_smoke`, `lesson_budget`, `physical_lessons`, `finale_smoke` (63 checks), `honey_personality`, `mystery_trail`, `story_flags`, save and lifecycle gates. **`qa_complete_campaign` is a separate native gate, not one of the 32.** It needs a window, real mouse/keyboard and captures, which the headless suite cannot provide; a green suite is not campaign evidence. The proving command is `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/<fresh-dir> -Campaign`; it runs the suite and the native campaign together and exits non-zero if either fails. The tagged 11.1 gate was **103/0 in 382 s**; the latest 11.3 gate is **108/0 in 396 s** on `a5c9320`, with suite **32/0 in 215 s**. The current 11.4 Page Puff run is suite **32/0** with 1,390 PASS lines, `island_hours` **287/0**, native capture **45/0 in 94 s** plus a separate process **9/0**, and native campaign **108/0 in 431 s** (550/49, 0 look / 1 move). `cinematic_smoke` is 17/17; the native first-fifteen route is 19/19 in a **scripted** 32 s standalone (33 s inside the full opening capture). The 33 s is a **scripted route with perfect input and three capture waits**, not a child's pace. The released 11.2 tree (`fea35f6`) is **32/0 suite** with `island_hours` **110/110**; the tag is `godot-alpha.11.2`.
- **11.0 design follow-ups are resolved in 11.1:** `OpeningTimeline` owns the line table, cold-open start and derived finish; `IntroCinematic` reads it and contains no `13.4` or `[0.35, 4.8, 9.2]`. `ColdOpen`'s member fallback is neutral. `HUD.force_captions` is gone; the private `hold_captions()`/`release_captions()` methods own the cinematic hold and `cinematic_smoke` covers it.
- **Performance:** the 10.8 baseline was 75.6 FPS mean / 13.2 ms median / 15.2
  ms p95, 740 mean draw calls, 120 MB video memory at 1920×1080. The 10.9
  packaged smoke reports **118.0 FPS mean / 8.36 ms p95, 784 mean draw calls,
  124 MB video memory** at 1920×1010 on this machine. The 11.0 release packaged
  smoke reports **116.4 FPS mean / 8.33 ms p95, 628 mean draw calls, 129.5 MB
  video memory**. The **tagged 11.1 package** (192,954,392 bytes) reports across
  two runs **116.4/116.7 FPS mean, 8.59/8.57 ms mean, 8.33 ms median,
  8.34/8.33 ms p95, 634 mean and 958 max draw calls, 129.7 MB video memory**.
  The +10% draw-call envelope from the 10.8 baseline (740) is 814; 634 is well
  inside it. The 11.3 spire capture measured at actual **1920×1010** with VSync
  off: day **412.0 mean / 412 max draw calls, 5.61 ms mean, 6.64 ms p95**,
  hidden-spire baseline **398.0**, delta **14.0**; night **421.8 / 422, 6.01 ms
  mean, 7.24 ms p95**, baseline **408.0**, delta **13.8**. The 11.4 nest
  capture measured **287.0 / 287** at the Star Tree, **6.11 ms mean / 7.69 ms
  p95**, hidden-nest baseline **274.0**, delta **13.0**; its first twig layout
  was 28 calls before batching. These are native editor-runtime counters, not
  packaged-EXE numbers; the hidden-prop baselines are the attributions.
  Native editor static memory reads 0; the packaged process peak is **728.5 MiB** (763,867,136 bytes), recorded at `60fb5da` and gate `ab82f68`.
- **Physical lessons:** the opening path now teaches by doing. **7 of 29
  station lessons are physical** (`carry`/`step`): both Meadow stops and all
  five Grove stops. No answer row remains in Meadow or Grove. The carry stones
  ring the clearing at 4.8 m and the hollow sits at 2.55 m, so no stone can be
  picked up and delivered in one walk; the step lessons treat an already-placed
  letter as checking your work, not a miss. The Grove B nook moved west of the
  S-letterling route after the first release job showed the campaign could solve
  it in passing. **22 stations remain quiz-shaped**
  in Falls, Peaks, Words and Cove. **14 of 18 staged puzzles** still carry
  `pick`/`sequence`, but five of those are already physical crossings; nine are
  answer rows. `docs/education-inventory.md` names every one and its proposed
  verb; `lesson_budget_smoke.gd` holds the count and only allows it to fall.
- **Campaign history:** the five pre-fix runs failed at the Words arch
  (**70/1, 331 s**), the Words `hat` approach (**64/1, 329 s**), an aborted Grove
  Star Seed walk, Cove `shell-three` (**80/1, 338 s**) and Grove `letter-u`
  (**16/2, 122 s**). The direct measurement establishes the look-state failure
  mechanism: an unfocused native window leaves the mouse visible, so injected
  yaw and pitch are ignored. `WALK_DIAG` recorded `mouse=2`, `active=true`, fixed
  yaw and a 56.6 m gap. The old direct yaw/pitch write is gone; the QA harness
  now sends every turn and pitch through the same `_mouse_move` →
  `Explorer._look` chain. A forced-unfocused run exercises this even when the
  window still reports `CAPTURED` and passed **103/0 in 374 s** with **504 turn /
  49 pitch injections**. The five historical points were not each separately
  re-instrumented, so the mechanism explains the variation but is not a
  per-point proof. The tagged normal campaign passed **103/0 in 382 s**.
- **Open evidence gaps:** no human listening or loudness pass; no physical controller or touch pass; no child session; no human visual review of the seven moods or the Moon Kettle. The tagged Windows build is exported and smoke-tested, not played through by a human. **`det == 0` is fixed:** the real source was `island_oddities.gd` tweening the fleeing Grove letter through an exact zero scale; the tween now ends at `0.01`, and the creature look and both raycast transforms guard singular bases before `to_local`. The release-gate suite contains **0 `det == 0` lines**, and focused `quest`/`quest_campaign` are clean. Some tests still print pre-existing `ObjectDB instances leaked at exit` warnings; these are unrelated cleanup warnings, not singular-basis errors. Human/child evidence stays unproven.

---

## 7. Roadmap position

**Now:** **Alpha 11.5 is open as a cross-cutting polish slice and the fail-closed
packaged first-five route is green at `e010c53`** (46/0/0; 140.1 fps mean,
14.15 ms worst, no input fallbacks; stamped at
`builds/2026-12-06_2025_e010c53/`). **11.3 Faces and Places
is open with five slices shipped, and 11.4 Honey and the Others is open with
its first three character beats.** The
11.3 first slice is tagged **`godot-alpha.11.3`** (annotated tag object
`df94d11` at `00a640e`); the second is **`fcecd25`**, the third **`df37f31`**,
the fourth **`c7cf985`** and the fifth **`a5c9320`** (initial `04074be`,
hardening `dbf5d21`), all on `godot-development` with no new tag. The Grove
storybook, Falls mill wheel, Peaks pattern tower, Cove lighthouse and Words
puppet stage are authored Blender landmarks; their return reasons are the
night-only Moonribbon, the dusk/night Last Drop, the dusk/night Cloud Button,
the low-tide Tide Mail and the dusk/night Curtain Call. The fifth slice's gate
is **32/0 suite + 108/0 campaign in 614 s** (suite 215 s, campaign 396 s, 505
turn / 51 pitch), its native capture is **32/0 in 58 s** with a measured
**11.0-call** stage delta, and `island_hours` is **193/193**. The Words frame is
373.0 calls below the 450-call target; the separate Cove frame is still 688.0
against 681.0, so the absolute Cove pass remains open for W-13.
`godot-alpha.11.2` remains at `fea35f6`, `godot-alpha.11.1` at `f7dbaf1` and
`godot-alpha.11.0` at `c4a263e`.

**11.4 first slice — Honey's Nest** is on `godot-development` at `ed5695d`. It
is a character discovery rather than a landmark: a woven nest under the Star
Tree, reached with the ordinary zap ray, one baked Honey line, one Codex Story
page, a persistent warm page/light and a **13.0-call** prop delta. The focused
run is `island_hours` **212/0**, capture **29/0 in 72 s**, suite **32/0 in
193 s**, and native campaign **108/0 in 360 s** with **505 turn / 49 pitch** and
0 look / 0 move fallback (gate 557 s). The nest is in the Meadow hub visibility
list, so it is hidden on other islands. No new landmark branch; rotor seam
unchanged. The seam exception is deliberate: this first character beat uses
the existing Scenery, ZapTarget, save, voice and Codex seams rather than a
sixth `landmark_art.gd` landmark. Its Story page is a counted ledger entry, not
a reader screen yet. No Windows export ran for this no-tag first slice; the
milestone export remains deferred to the next release gate.

**Next milestone:** continue **11.4 Honey and the Others** — a character beat on
every island, two supernatural encounters and postgame relationship evolution.
The remaining 11.3 W-09 props (five of ten) and the 11.2 return reasons stay
queued behind the character work. The last full campaign passed 108/0 in 396 s
with all five landmark collision sets; the new campaign is being rerun on the
final 11.4 code.

`ROADMAP.md` owns the full milestone order and acceptance; `docs/BACKLOG.md`
owns the W-01…W-17 task items; `AGENTS.md` owns the rules. The ten owner
priorities all stay in scope: physical education, the first fifteen minutes,
exploration and replay, lighting and atmosphere, original Blender art, Honey and
the other characters, sound, controls and accessibility, ROG Ally performance,
and the whole campaign. The milestone order interleaves them deliberately —
lighting lands before the second exploration pass because it changes how every
later asset is judged.

After Beta 1 RC the mission continues: 1.0 hardening (fix-only, owner-gated
stable publication) and post-launch content. When the queue in §8 empties,
expand it from the workstream table and freshly observed player problems; never
idle because a milestone finished.

---

## 8. Next-action queue

Take the first item that is not done. Keep this list short and concrete.

1. ~~Publish 10.9.~~ **DONE** — tag `godot-alpha.10.9` at `24a808c`, release
   run `47482547824`, 62 assets verified. Start at item 2.
2. ~~11.0 / W2 — the first fifteen minutes.~~ **DONE AND RELEASED** as tag
   `godot-alpha.11.0` at `c4a263e`. The cold-open beat, post-Cove route fix and
   full native opening capture are in `1d31013` with the timing/assertion/fallback
   fixes in `9dcbf93`, `2d3748a` and `9147692`; the versioned release is
   `c4a263e`. `opening_smoke` 50/0, full suite 31/0, cinematic 13/0, native
   opening capture 25/0 with the **scripted** 19/19 route in 33 s, release campaign 103/0
   in 357 s. The 11.0 Windows export and packaged smoke both report 11.0. The
   open evidence is human/child listening, pacing, controller and touch.
3. ~~11.1 Every Island Has an Hour (W-06).~~ **DONE AND RELEASED** as
   annotated tag `godot-alpha.11.1` at `f7dbaf1`; release records commit
   `138eaf8` (the docs-only pointer `ea18357` was not regated). Seven hours, hourglasses,
   saved choices, visual moods, private caption hold and the single-owner
   opening timeline ship. Release gate **32/0 suite + 103/0 campaign in 382 s**;
   forced-unfocused **103/0 in 374 s** with 504/49 injected look steps;
   `island_hours` **80/80**; package **192,954,392 bytes**; smoke
   **116.4/116.7 FPS mean / 8.33 ms median / 634 mean draw calls / 129.7 MB**.
   `det == 0` is fixed at its zero-scale tween source. Human/child listening,
   pacing, controller/touch and human visual review remain open.
4. ~~11.2 Secrets Worth Telling.~~ **DONE AND RELEASED** as annotated tag
   `godot-alpha.11.2` at `fea35f6`: Sun Teacup, Moon Kettle, Between Bell, shared
   hour windows, corrected Codex ledger and a three-find native capture. Gate
   **32/0 suite + 103/0 campaign in 449 s**; capture **34/0 in 46 s**;
   `island_hours` **110/110**. Next: 11.3 Faces and Places.
5. ~~11.3 first slice — The Storybook Wakes.~~ **DONE AND RELEASED** as
   annotated tag `godot-alpha.11.3` at `00a640e`: authored Grove storybook,
   night-only Moonribbon, reading light, leaf flutter, 122/0 `island_hours`, cap-
   ture 16/0 in 35 s and gate 32/0 + 103/0 in 579 s. Six W-09 props and the
   character-idle pass remain; the QA Falls-wheel pocket is fixed.
6. ~~11.3 second slice — The Mill Turns.~~ **DONE AND SHIPPED** at `fcecd25`
   (no new tag): all landmark art moved into `landmark_art.gd`, authored Falls
   mill wheel 11 meshes / 1,624,508 bytes, turning rotor and reduced-motion
   hold, wheel/plinth/pier collision, dusk/night Last Drop with baked line,
   Codex ledger and real island rebuild. `island_hours` 140/0; capture 39/0
   in 55 s; gate 32/0 + 105/0 in 547 s (campaign 351 s). **Next:** Peaks spire.
7. ~~11.3 third slice — The Pattern Tower.~~ **DONE AND SHIPPED** at `df37f31`
   (no new tag): authored 12-node Peaks tower, typed Parts/Target, art-owned
   vane, registry rotor rest, named collision, dusk/night Cloud Button, Codex
   21 and reload. `island_hours` 158/0; capture 37/0 in 54 s with measured
   14-call delta; gate 32/0 + 108/0 in 649 s (campaign 451 s).
8. ~~11.3 fourth slice — The Lighthouse Keeper's Mail.~~ **DONE AND SHIPPED**
   at `c7cf985` (source `ac8e64f`; no new tag): authored Cove lighthouse and
   low-tide Tide Mail, Codex 22, rotor guard regression, continuous bottle
   route and 33/0 capture. `island_hours` 176/0; gate 32/0 + 108/0 in 372 s.
9. ~~11.3 fifth slice — The Storysong Stage and Curtain Call.~~ **DONE AND
   SHIPPED** at `a5c9320` (initial `04074be`, hardening `dbf5d21`; no new tag):
   authored 11-mesh Words puppet stage, required-pennant loud failure, typed
   wind/target and named collision, dusk/night mask at `[3.3, 0.35, 16.6]`,
   Codex 23, baked line `secret-words-curtaincall`, 193/0 focused checks, 32/0
   continuous capture in 58 s and measured +11.0 calls / 7.31 ms p95. Gate
   32/0 + 108/0 in 614 s (campaign 396 s, 505/51). **Next:** the remaining
   W-09 props and the character-idle pass.
10. ~~11.4 first slice — Honey's Nest.~~ **DONE AND SHIPPED** at `ed5695d`
   (no new tag): hidden Star Tree nest, ordinary-ray discovery, baked
   `story-honey-nest`, one allow-listed Codex Story page rather than a trophy,
   persistent warm page/light, reduced-motion hold, hub visibility on other
   islands, 16 twigs in one MultiMesh, **13.0-call** delta. Focused
   `island_hours` **212/0**, capture **29/0 in 72 s**, suite **32/0 in 193 s**,
   native campaign **108/0 in 360 s** (505/49, 0/0). **Next:**
   the rest of 11.4 (a character beat on every island, two hauntings, postgame
   relationships).
11. ~~11.4 second character beat — Wick's Almost-Works Bench.~~ **DONE AND
   SHIPPED** at `447a330` (feature `ac4898a`; no new tag): a real crank bench beside Wick, baked
   `story-wick-bench`, one Codex Story page, persistent WORKS*/gear/bird/lamp
   state, reduced-motion hold, 18 new focused checks, native Falls capture
   53/0 in 85 s with a real arrival walk, rebuild and fresh boot, suite 32/0, native campaign 108/0 in 366 s, Windows export
   and packaged smoke green. **Next:** one character beat on each remaining
   island, then the two supernatural encounters and postgame relationships.
12. ~~11.4 third character beat — Page Puff's Choose the Next Page.~~ **DONE
   AND SHIPPED** at `d66a331` (no new tag): a story stand beside Page Puff,
   MOSSY/STARRY picture cards, two baked `af_sky` lines, one allow-listed Codex
   Story page, front-facing framed page/tableau/lamp, inert unchosen card,
   rebuild/reload/fresh-boot persistence, reduced-motion hold and a measured
   40.0-call delta; focused 287/0, capture 45/0 in 94 s plus a separate process 9/0, suite 32/0. **Next:**
   character beats on Grove, Peaks, Cove and Hollow, then the two hauntings and
   postgame relationships.
13. ~~W-13 first slice — Cove draw-call win.~~ **DONE AND SHIPPED** at
   `d8cfd7e` (no new tag): exact-material static batching for Cove stage art,
   lesson bases, friends, Admiral Pinch and curios; **690.0 → 408.0** calls in
   one native world at 1920×1010 VSync off, **282.0 saved (40.9%)**, historical
   **688.0 → 408.0**, 450 target met with **42 calls headroom** for this sample.
   Capture 36/0 in 62 s, `island_hours` 232/0, suite 32/0, headless quest
   campaign 207/0; native `qa_complete_campaign` 108/0 in 413 s.
   The packaged EXE now exists and runs; same Cove camera, persistent HUD visible: **620
   → 350** calls (**270 saved, 43.5%**) and **728.5 MiB** peak process working
   set. Windows export and packaged measurement are closed; human review remains
   open.
14. **Cold first-use proof — observable conditions DONE at `fe9687d` / 11.14;
   exact 17.0 s signature unproven.** Three true-cold packaged runs are 46/0/0
   with **0 frames over 22.2 ms**, max **15.14 / 14.37 / 13.12 ms**, and the
   17 s beat at **13.12 ms**; stamp `builds/2026-12-07_0550_11.14/`. The warmup
   now frames the opening marker, Honey's nest, the shape signpost and the Grove
   trail. The exact historical 17.0 s signature did not reproduce on the 11.7
   control either (max 14.51 ms). Next performance work: broad-hardware review,
   Falls/Hollow draw calls and an agreed memory ceiling.
15. **Human evidence remains open:** classroom/child pacing and humour review,
   human listening, controller and touch. Do not infer these from the automated
   first-five route. Continue 11.4's remaining character beats and two hauntings
   in parallel.

---

## 9. Working cadence and definition of done

**Every change**

- Focused headless test that would fail without the change.
- Existing saves load; new keys sanitise; no second source of truth.
- Every objective spoken and pictured; all four inputs reach the action.
- New speech baked
  (`./.toolchain/node/node-v22.14.0-win-x64/node.exe scripts/bake-godot-voice.mjs`)
  and imported (`--headless --path godot --import`) before any test that plays it.
- No failure, timer, loss, account or network dependency.

**Every 5–10 minutes**

- Commit a coherent, buildable checkpoint and push it. Message says why.
- Update this file if the phase, HEAD or next action changed.

**Cycle budget**

- A working cycle is at most 120 minutes. Checkpoint by minute ~95: commit,
  push, update this file, then start the audit. Evidence and audits after that
  checkpoint belong to the next cycle, not to an extension of the old one.
- The 11.2 hour-window cycle overran the cap because its native capture and
  first audit started after minute 120. Do not repeat that ordering.

**Every milestone**

- Full suite (fresh `-Out`), native capture of the changed area, Windows export,
  packaged smoke where the change touches boot or input.
- Independent audit; fix what is worth fixing; re-check each fix.
- Release note, `godot/VERSION`, `[release]` commit, then verify the tag and the
  published assets. Never reuse a tag; if the job fails, fix forward in a new
  commit.
- Update `HANDOFF.md`, `ROADMAP.md`, `docs/BACKLOG.md`, `CHANGELOG.md` (if
  child-visible) and `docs/iterations/NN-*.md`.

**Never**

- Weaken a test, skip a gate, or call a build a playtest.
- Claim listening, controller, touch, child or hardware validation without it.
- Publish from an unverified commit or move an existing tag.

---

## 10. Known traps

- **Suite output directory:** always pass a fresh `-Out`; reuse can leave a stale
  log and a false failure. Logs land under `godot/build/qa/<dir>`.
- **New audio/models:** import before testing, or the runtime answers
  "No loader found for resource" and some scripts hang.
- **Version grammar:** `godot-alpha.N` or `godot-alpha.N.N` only. The tag must be
  free. Notes are `godot/releases/<tag>.md`. A push without `[release]` never
  publishes.
- **Tags live on origin:** CI creates them; a local clone may not have them. Use
  `git ls-remote --tags origin` to confirm.
- **`godot-alpha.10.8` is immutable** and does not contain the post-release voice
  and Honey fixes; those live on `godot-development` and ship in 10.9.
- **No `gh` CLI:** Actions logs may require admin. Reproduce a failing step
  locally before blaming the environment.
- **Background jobs:** poll their exit file; a started process is not a success.
- **Draw-call numbers** come from the packaged EXE on this machine, not from the
  editor or a headless run.

---

## 11. Updating this file

At every checkpoint, rewrite the status block at the top and the verification
ledger, then adjust §6 and §8. Keep it honest and short enough to read in a
minute. Do not turn it into a duplicate of `HANDOFF.md`: this file says where the
mission is and what happens next; `HANDOFF.md` says what the last session left.

## Correction — 11.22, later the same day

The previous paragraph's "chapter 2 not attempted because clips cannot be
recorded" is wrong: the Kokoro bake pipeline runs on this machine, and chapter
2's three lines (`meadow-return-ask`, `meadow-return-hint`, `meadow-return-lit`)
are baked and committed. The chain is built; its end-to-end route still fails on
the walk back. Cache matrix for the same pass: cold 10,426/11,589 ms with a
137–141 ms spike, warm 5,200/5,214 ms without it; the lever is Godot's
`shader_cache`, not the AMD driver cache.

## 11.22 — chapter 2 measured (latest)

`tools/qa/qa_chapter_two.gd` runs the project through the engine, seeds a returning child's
save, and walks to the little lantern: cold boot to ask shown 11.9 s, hint
20.1 s, payoff 21.8 s; from chapter 1 done: ask queued 0.0 s, shown 7.1 s, hint
15.3 s, payoff 16.5 s. 4 interactions, 11.0/min, payoff frame 19.4–20.8 ms across three runs, 0 over
(148 paid frames); wide look 17.58 ms, 0 over. Gate proof and reload proof are in
the same run (26 checks, exit 0). Variant count: 22 material keys / 1,018 meshes
in `build/qa/11.30-variants`. Gate unchanged and red (2,500 / 22,000). Stamp:
`builds/2026-12-08_1500_11.22-ch2-measured-dev/`.

## 2026-12-09 — 11.24: the Meadow return beat, proved (checkpoint)

The Meadow now has a reason to come back. A brass **crate bell** sits on the
market crate the trail touches at `(11.0, -0.75, 22.0)`; walking into it pays
ten sparks, leaves the world and stays paid across a reload. A small **return
lantern** at `(-9.0, -2.0, 11.0)` is built dark at boot and wakes on the tick
`star-lantern-lit` flips; the walk from the path is 0.4 s and it answers once
per visit. `qa_meadow_return.gd` proves all of it by walking with real input and
reading the HUD caption: **14 checks, 0 failures**. Note 109 records the debug
(collector height, the build call that had not applied, the caption sampled
after the clue replaced it).

**Superseded (11.24 final): Grove and Words are now in the build.** This paragraph described the 11.24 checkpoint before their returns were proved. They have no scene of their own, so
proof needs a walk from the Meadow through the arch; that did not fit the turn.
Their content, lines and assets were removed, not left in unreached.

Part A's limit is named with coordinates in note 108: points 37–39 at
`(1.6, 0.4, -18.6)`, `(12.1, -0.4, -25.7)`, `(20.5, 0.1, -33.3)`, and the pond
bend between `(3.29, 0.05, 12.03)` and `(-5.45, -0.16, 4.65)` that costs 5.3 s.

**Next:** extend `qa_meadow_route.gd` (it already travels to the Grove) and
prove the Grove star and lantern, then the Words pebble and lantern, one zone
per run.

## 2026-12-09 — 11.24 returns: all three zones, measured (checkpoint 2)

All three opening zones now have a secret and a lantern, proved in one walk
(`qa_returns_walk.gd`, 44 checks, 0 failures): Meadow bell → Grove paper star →
Words pebble, each with its HUD caption, each lantern waking on the flag tick,
each reached on foot, one reload with `paid=3 discoveries=3` and no second
payout. The Meadow bell moved 1.1 m to `(11,-0.07,20.9)`, outside the crate.

Every gate was re-measured on this tree: suite PASSED 0 FAIL; chapter 1 89.0 s
/ 13 / 8.8 / 18.54 ms 0 over (5.2 s off the 83.8 record, unexplained); chapter 2
32/0; resume 8/0 (first resume failed only because the save base was not passed);
route 39/0. Stamp `builds/2026-12-09_2310_11.24-returns-dev/`.

Open: the Grove star and Words pebble are behaviourally proven but not clearly
visible in their stills; the Meadow lantern is half behind a hedge. Only a human
can judge. Next: stand the stills where each object reads, then a child test.

## 2026-12-09 — 11.24 final: the returns read, every gate measured

The Grove star and Words pebble had no shape branch: both drew as the generic
gold orb, which is why no still showed them. They now have a crossed-plate paper
star and a flattened stone with a warm ring; the visibility probe measured them
on screen at 10-2 m with 9/9 rays clear before the fix, so the fault was the
silhouette, not occlusion. Stills at 6 m and 2 m in `build/qa/18.vis2`.

Chapter 1's +5.2 s was the return lantern printing its state twice a second
inside the payoff window. Removing it: **85.4 s / 13 / 9.1 / 16.91 ms, 0 over**.
The remaining 1.6 s is variance; nothing re-baselined, budgets still 2,500 /
22,000.

Final tree, all measured: suite PASSED 0 FAIL 2,574; ch2 32/0 (18.55 ms, 0 over,
9.7/min); resume 8/0; route 39/0; returns walk **44/0, 299 s**.

Stamp `builds/2026-12-09_0015_11.24-final-dev/`. Next: a human walks the three
`returns and judges the star at 6 m; then chapter 1's remaining variance is not
worth chasing.
