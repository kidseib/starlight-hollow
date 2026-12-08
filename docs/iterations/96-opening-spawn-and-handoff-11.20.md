# 11.20 — spawn reads the lantern, the payoff names the next want, and the golden-bud stall is documented

Date: 8 December 2026
Version: `godot-alpha.11.20`

## What changed

1. **Spawn composition**: the opening now starts with the camera aimed at the
   Starlight Lantern's body, not at the Meadow arch. The destination point moved
   from `(354,86)` in the 1280×720 frame to **`(616,323)`** — the centre is
   `(640,360)` — and the lantern is fully inside the frame. The destination stays
   visible at Grove `(362,97)` and Words `(362,98)`. Only the initial gaze
   changes; movement, speed and collision are untouched.
2. **Hand-off**: the existing `opening-lantern-next` line is now protected from
   ambient Honey quips for 12 s after it starts, and two small sleeping return
   lanterns are built into the same sky and visible from boot; only their lit
   state changes at the payoff. At
   payoff +5 s the harness reads the exact caption
   `I wonder who lit the other return lanterns. Let's go find them.` and projects
   a next-want point inside the player's camera. Honey also turns toward the
   Words exit and guides there while the line plays.
3. **Migration and `opening-lantern-ask`** are byte-for-byte unchanged.

## The `golden_bud` stall: investigated, not fixed

**Verdict: the repeatable stall is still present in 11.20.** I stopped at the
user's explicit deep-engine clause rather than ship a half-fix. It has not been
moved to a different beat or hidden behind a p95 change.

Evidence gathered on this tree and the 11.19 stamp:

- 11.19 packaged cold runs: **142.71 ms and 133.33 ms** on adjacent frames at
  `golden_bud`; the previous build measured 144.96 / 127.21 ms at the same beat.
- Voice-first warm candidate: **147.7 ms** — no improvement. Removed.
- Instrumented `_opening_found` / `_opening_complete`: every script step measured
  **0–1 ms**; the cost is outside script execution. Removed.
- High-pitch Star Tree warm candidate: **135.52 ms** — no improvement. Reverted.
- A **cold** instrumented run still hit **139.34 ms**, while warm-cache runs sat
  at 13.77–15.83 ms. The first cold spike frame was **16.279–16.285 s**, camera
  pitch **1.0416**, **282 draws**, centre hit `star_tree_alpha8` static body, goal
  2/3 sunbeams. A second cold frame at **16.659 s** had **process_ms 365.696**,
  caption `opening-grove`, checkpoint 8.

The signature **points to** cold first-view/renderer work on the Star Tree view,
not a prop script allocating per use: every script step was 0–1 ms, and warming
the voice, the script path and the high pitch did not remove it. This is an
inference, not a profiler-traced root cause; the spike frame data and experiments
are exactly what was found. A proper fix needs a cold-start renderer/shader trace
and an engine-level change, which is the exact case the brief said to stop and
document rather than attempt half-way.

## Verification

- Opening harness: **22 checks; the new payoff-frame check fails**. The measured
  payoff frame is **728.0 ms** (9.0 ms process, 111 draws), a repeatable
  renderer-side stall that lit-material and payoff-ring prewarm did not remove; that prewarm was removed.
  The route still reaches payoff in **88.4 s**, **14 interactions**, **9.5/min**,
  **0 teleports / 0 forced control**; spawn and the caption/next-point
  assertions pass.
- Spawn destination: `(616,323)`, `visible=true`, `in_rect=true`,
  `frustum=true`, `occluded=false`.
- Hand-off at +5 s: caption
  `I wonder who lit the other return lanterns. Let's go find them.`,
  voice `opening-lantern-next.ogg`, next-want point on camera. The route took
  **123 s**, reaching the payoff in **88.4 s**; the payoff-frame check fails at
  **728.0 ms**, so this is not a clean harness pass.
- Full suite: **48/48 PASS, exit 0**, one uninterrupted run, 2,573 PASS lines.
  Feel/density are unchanged: **6.80 m/s**, 95% in **7 frames**, jump **1.75 m /
  1.03 s**, glide **13.64 / 6.41 m**, **31.0 interactions/min**, slowest gap
  **4.6 s**, 40 route pickups; largest caption ends at **1020,660** in 1280×720.
- Packaged smoke: exit 0, **87.6 fps mean**, **11.41 ms mean**, **12.96 ms p95**, max **139.43 ms**, 908 mean draws.
- Packaged first-five on the exact EXE: **46/46 checks, 0 failures, 0 soft
  locks**, **135.5 fps mean**, p95 **11.11 ms** — and **`performance_pass=false` /
  `beat_gate_pass=false`**. The two repeatable `golden_bud` frames are **142.82 ms
  at 16.250 s** and **133.33 ms at 16.621 s**. The gate now counts more than one
  over-budget measured beat frame (the old p95 passed them). This is why the
  stamp is an honest blocker document, not a green stamp.

## Still open

- **The `golden_bud` first-use stall at the same beat.** This is a known,
  documented blocker in 11.20, not a pass.
- The payoff still shows the inside of the lantern's gold light tower at the
  plinth; it is the same framing as 11.19, not a new regression.
- Automated evidence only; no human, child, controller or touch review.
