# Iteration 82 — Alpha 11.4 second slice: Wick's Almost-Works Bench

**Date:** 6 December 2026
**Branch:** `godot-development`
**Code:** `ac4898a` (feature, tests, voice asset and native capture); audit
hardening `304bad8` (arrival walk, rebuild and fresh boot) and `447a330`
(shared bench predicate, final still); docs checkpoint follows.
**Tag:** none new; `godot-alpha.11.0`–`11.3` stay at `c4a263e` / `f7dbaf1` /
`fea35f6` / `00a640e`.

## What shipped

Tallybrook Falls now has a second character beat: **Wick's Almost-Works Bench**,
standing just west of the mill at `landmark + (-5.65, 0, 3.35)`, beside Wick.
It is ordinary world furniture with one `ZapTarget` on its brass crank, reached
with the normal E-key ray. It is not a lesson, a landmark, a trophy or a gated
objective.

The first zap starts the machine's one glorious almost-working moment:

- the wooden gear turns and the tin bird springs into a bob;
- the board sign flips from **ALMOST** to **WORKS***;
- a small cream Story page appears on the bench;
- a warm lamp and halo come on;
- Wick raises his spanner, Honey reacts, and Wick's baked line plays.

The line is a shipped `am_puck` recording, not runtime TTS:

- id `story-wick-bench`, voice `am_puck`, speed 1.0
- **2,750 ms**, **24,416 bytes**, SHA-256
  `9272505c5a8c8b3a1dee4b51ce38f642126e1f211b28adb72e7e8b89ca8468e0`
- caption: “It works! ... For a given value of works.”

The interaction records the `wick-bench` character story flag and one
**Codex Story page**, never a treasure. Re-zapping replays the line and the
little gear/bird life without paying a second page. The page is allow-listed in
`AdventureSave.STORY_PAGE_IDS`; older changes that carry only the narrative flag
migrate to the page ledger, and an edited save cannot invent a page. The bench
stays working after a real island rebuild, a disk reload and a fresh boot.

Under reduced motion the gear and bird hold their pose, while the earned sign,
page and warm light remain visible. The bench itself is solid layer-1 furniture;
its target stays on layer 2, so it is ray-only and never a walking obstacle.

The art is built from the existing `Scenery` primitives: a dark-wood bench and
back board, brass gear with wooden teeth, a spring tin bird, a crank, a used
toolbox, spare springs, a lamp and a small paper tag. The sign and plaque are
real `Label3D` objects on the prop, not HUD prompts. No new `landmark_art.gd`
kind, rotor entry or runtime landmark branch was added.

## Verification

| Check | Result | Artifact |
|---|---|---|
| Focused `island_hours_smoke` | **PASS — 250 checks, 0 failures** (18 new bench checks) | `godot/build/qa/wick-island-hours-audit/island_hours.log` |
| Full headless suite | **PASS — 32 scripts, 0 failures**, including `island_hours` 250/0, `adventure` 0 failures and headless `quest_campaign` 0 failures | `godot/build/qa/wick-final-suite/`, `build/qa/wick-final-suite.out` |
| Native `qa_falls_wheel_capture` | **PASS — 53 checks, 0 failures, 85 s**, 1920×1080 native GPU; a real walk from the Falls arrival to the landing and bench, the ordinary approach ray, exact voice/caption, sign/page/lamp, page ledger, treasure unchanged, in-session rebuild, disk reload and fresh boot | `godot/build/qa/alpha11.4-wick-walk-final/`, `build/qa/wick-walk-capture-final.log` |
| Native `qa_complete_campaign` | **PASS — 108 checks, 0 failures, 366 s**, exit 0; 505 turn / 49 pitch injections, 0 look / 0 move fallbacks | `godot/build/qa/alpha11.4-wick-campaign-final/qa_complete_campaign.log` |
| Windows export | **PASS — 212,044,880 bytes**, `BUILD.txt` `godot-alpha.11.3`, export staging/wait path unchanged | `godot/build/windows/`, `build/qa/wick-export-final.out` |
| Packaged boot smoke | **PASS — exit 0**, 2,331 frames over 20 s, **116.5 FPS mean / 8.59 ms mean / 8.33 ms p95**, 645 mean / 971 max draw calls, 129.8 MB video memory, version matched | `build/qa/wick-smoke-final.out` |
| Still inspection | Bench, readable **WORKS*** sign, gear, page, lamp, Wick and Honey all present; Wick is angled toward the mill yard, with his face readable in profile; no HUD or caption in the art still | `godot/build/qa/alpha11.4-wick-walk-final/falls-wick-bench.png` |

The native capture first exposed the gear covering the sign and Wick falling
outside the frame. Both were corrected before the first evidence was recorded.
An audit pass then added the continuous arrival walk, a rebuild assertion and a
fresh-process boot assertion. Wick is angled toward the mill yard rather than
the wall so his face, not his back, reads in the final still. The pass also
removed the unused `VOICE`/`calm`/`running` state so `earned` is the single
working flag, and shared one working-bench predicate across the first zap,
rebuild and fresh-boot checks.

## What is still open

- One character beat on each remaining island, two supernatural encounters and
  postgame relationship evolution remain in 11.4.
- Human listening, child-paced play, controller, touch and human visual review
  remain open evidence.
- No new tag, no publication and no performance comparison beyond the packaged
  boot smoke. The packaged EXE is boot-smoked but has no route that visits the
  Falls bench; its feature proof is the native editor capture.
- The dialogue remains Wick's five existing ambient lines plus this one new
  bench line; the bench does not add a new conversation tree.
