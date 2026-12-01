# Performance budgets and measured baselines

> Iteration 37 raised the JS raw ceiling from 1,000 kB to 1,050 kB. The cause is
> the compiled voice script (`src/spoken-lines.js`, 476 sentences, ~80 kB of text)
> which ships as bundle data so a clip can be found by text without a network
> round trip. Gzip stayed under its unchanged 300 kB ceiling, and the audio itself
> is a separate static asset streamed per line.
>
> Iteration 46 raised it again, to 1,100 kB, on a measured number: the baked clip
> manifest (`src/voice-clips.js`, 604 clips) is ~89 kB of the bundle, and the
> build measured 1,053 kB raw the first time the counting cairn's eleven new
> lines were in it — 3 kB over the old ceiling. Gzip measured 274 kB of its
> unchanged 300 kB. The ceiling moves with the measured manifest, not silently.
>
> Iteration 53 measured the beta.43 CI build at **1,131,158 B raw / 301,137 B
> gzip** with The Broken Span and 633 clips: 4,758 B over the old 1,126,400 B raw
> ceiling, while gzip stayed 6,063 B inside its unchanged 307,200 B ceiling. The
> raw ceiling moved to **1,110 kB (1,136,640 B)** in the same commit as the
> measurement; gzip did not move. The added bridge code and nine clip entries
> account for the growth; no unrelated dependency was added.
>
> Iteration 54 adds B-13, the Clapping Glade. Comparing clean builds of `649b0cf`
> and the B-13 tree with the same placeholder voice manifest measures **+12,488 B
> raw / +3,580 B gzip** of game code. A 641-clip synthetic manifest (beta.43's
> 633 entries plus the eight new B-13 entries) built at **1,144,561 B raw /
> 305,766 B gzip** locally. The raw ceiling therefore moves to **1,125 kB
> (1,152,000 B)** in the same commit — about 7.4 kB of raw headroom over that
> measurement — while gzip stays at its unchanged 300 kB (307,200 B). The
> clean-download proof of the published beta.44 packages measured **1,145,042 B
> raw / 305,156 B gzip** in the APK and 1,145,040 B / 305,160 B in the Windows
> asar: **6,958 B raw and 2,044 B gzip headroom** (Windows 6,960 B / 2,040 B).
> Against the beta.43 APK control measured the same way, that is +13,884 B raw /
> +4,019 B gzip for the eight new clips and the B-13 code; CSS is 35,311 B raw /
> 8,908 B gzip (+113 B / +8 B). No unrelated dependency was added.
>
> Iteration 55 adds B-14, the Sky Writer. The clean-download proof of the
> published beta.45 packages measured **1,167,342 B raw / 311,736 B gzip** in the
> APK and **1,167,347 B / 311,684 B** in the Windows asar: +22,300 B raw /
> +6,580 B gzip over beta.44's shipped APK JavaScript (Windows +22,307 B raw /
> +6,524 B gzip). The trace layer, slate art, demonstration and tests account
> for the code growth; the manifest gains 14 baked lines (13 Sky Writer lines
> plus one fixed zone-goal sentence that replaces a runtime template that used
> to fall through to the device voice). The raw ceiling moves to **1,175 kB
> (1,203,200 B)** with **35,858 B** of measured APK raw headroom (35,853 B
> Windows), and gzip to **309 kB (316,416 B)** with **4,680 B** of APK gzip
> headroom (4,732 B Windows). CSS ships at **35,453 B raw / 8,950 B gzip**, up
> 142 B / 42 B from beta.44 and 25,987 B / 11,530 B inside its ceilings. The
> local production build measured 1,167,335 B / 312,677 B before packaging; the
> shipped package numbers are authoritative.
>
> The baked voice library itself is **8,552,118 B in the APK and 8,549,294 B in
> the Windows asar (655 clips)**. The local bake declared 8,551,325 B; the jobs
> bake independent copies, so the shipped totals differ slightly and both are
> recorded. The former 8 MiB test ceiling had only 61 kB of headroom before
> B-14; it moves to **8.5 MiB (8,912,896 B)** with **360,778 B** of APK
> headroom (363,602 B Windows). The 14 added clips are required dialogue, and
> all are counted in both voice tests and in `scripts/check-budget.mjs`.
>
> Browser measurement for B-14 at 1280×720: title **467** draw calls, play
> **466**, Sky Writer **179** (433/434/721 under the unchanged 900-call
> ceiling), with 137,838 / 137,814 / 118,080 triangles. This was a virtualised
> software GPU; the CI smoke gate is the authoritative boot-and-play ceiling.
> `npm test` on the release tree: **241 tests, 241 pass**.
>
> **Correction, iteration 56.** The beta.45 title/play figures above are not
> reproducible at 1280×720 and are withdrawn. Re-measured on a fresh save with
> iteration 54's method — a production build in Chromium at 1280×720, the title
> sampled for 45 animation frames before Play, then the first-person play frame
> sampled for 150 frames after the camera reaches the player — the same session
> measured title **758** (median; peak 758, 157,703 triangles) and play **754**
> (median; peak 754, 157,695 triangles). All 45 and 150 raw samples were the same
> value; the median is the sampled frame. A 390×844 sample measured 280 calls,
> so the old 467/466 pair was neither the documented 1280×720 frame nor the
> portrait frame; the original sampling point is not recoverable. The corrected
> figures are **758/754 at 1280×720**, with **142** and **146** calls of margin
> under the unchanged 900-call smoke ceiling. The graded B-18 story-tree frame
> measured **842** calls (58 calls of margin) after the art was reduced from 932
> to 37 story-site meshes.
>
> Iteration 56 adds B-18, the Storykeeper's Tree: nine authored pages, the
> lesson state machine, story-tree art, two new page glyphs and 31 baked clips.
> The local production build with the full 686-clip manifest measured
> **1,191,001 B raw / 318,637 B gzip**. Raw remains inside the unchanged
> **1,175 kB (1,203,200 B)** ceiling with **12,199 B** headroom. Gzip moves to
> **314 kB (321,536 B)** with **2,899 B** local headroom because the new story
> copy and lesson data compress less well than the average bundle; the
> clean-download beta.46 package figures are recorded in
> `docs/iterations/56-storykeeper-tree.md` and are authoritative. The baked
> library is **686 clips / 8,871,678 B**, leaving **41,218 B** under the
> unchanged 8.5 MiB voice ceiling. `npm test` on the release tree: **251 tests,
> 251 pass**.
>
> **Measured from the published beta.46 assets.** The APK carries
> **1,191,359 B JavaScript / 317,744 B gzip -9** and **686 clips / 8,878,478 B**;
> the Windows asar carries **1,191,361 B / 317,687 B gzip -9** and **686 clips /
> 8,875,626 B**. Raw headroom is 11,841 B / 11,839 B; gzip headroom is 3,792 B /
> 3,849 B; voice headroom is 34,418 B / 37,270 B. CSS is unchanged at 35,453 B /
> 8,950 B gzip. The clean-download hashes and unpacking detail are in
> `docs/iterations/56-storykeeper-tree.md`.
>
> **Iteration 57 adds B-18 breadth, The Storykeeper's Library.** It authors 27
> pages in three books: every remaining set 4–7 grapheme, all six remaining
> sight words, four number pages and nine book-transition lines. The local
> production build with the full **749-clip** manifest measured **1,216,783 B
> raw / 323,559 B gzip**, and the manifest declares **9,583,463 B**. The raw
> ceiling moves to **1,225 kB (1,254,400 B)** with **37,617 B** of local
> headroom; gzip moves to **322 kB (329,728 B)** with **6,169 B** of headroom.
> Both moves are authored curriculum copy, 63 net-new voice entries and the
> Library art, not a dependency. Voice moves to **9.5 MiB (9,961,472 B)** with
> **378,009 B** of local headroom for the 63 new required clips.
>
> **Measured from the published beta.47 assets.** The APK carries **1,216,779 B
> JavaScript / 323,483 B gzip level 9** and **749 clips / 9,583,883 B**; the
> Windows asar carries **1,216,778 B / 323,481 B gzip level 9** and **749 clips /
> 9,581,242 B**. Raw headroom is 37,621 B / 37,622 B; gzip headroom is 6,245 B /
> 6,247 B; voice headroom is 377,589 B / 380,230 B. CSS is unchanged at
> 35,453 B / 8,962 B. The beta.46 control, re-downloaded and measured the same
> way, is 1,191,359 B / 318,702 B (APK) and 1,191,361 B / 318,676 B (Windows);
> iteration 56's 317,744 B was a `gzip -9` command result, 958 B smaller than
> Node zlib on the same file. Clean-download hashes and package sizes are in
> `docs/iterations/57-curriculum-breadth.md`.
>
> Smoke with the beta.47 tree measured **play 754 / peak 754**, intro **758 /
> peak 758**, 157,695 triangles, 1280×720. The Library's front
> frame, with its animation loop stopped and one software-WebGL frame drawn,
> measured **119 calls / 119,574 triangles at 640×360** and **120 calls at
> 800×450**, both far under the 900-call ceiling. The cloud browser cannot draw
> canvas text at all (even a minimal system-font `fillText` page is blank), so
> the screenshot cannot be used to judge stone glyphs; the font files are
> present and served. This is a runner limitation, not a bundle defect.

Performance is a budget, not an opinion. This file records the numbers a change
must stay inside, how each number is measured, and what was measured on which
date.

## Budgets

| Metric | Budget | Gate |
|---|---|---|
| Draw calls, opening view | ≤ 120 | review + smoke test ceiling 900 for any view |
| Triangles, opening view | ≤ 140,000 | review |
| JS bundle (raw / gzip) | 1,225 kB / 322 kB | `scripts/check-budget.mjs` (CI) |
| CSS (raw / gzip) | 60 kB / 20 kB | same |
| Voice library | 9.5 MiB | same + `tests/voice-*.test.js` |
| Android p95 frame time | ≤ 33 ms | physical device, `docs/PLAYTEST.md` |
| Android frames in budget | ≥ 95% | same |
| Windows frame rate | 60 fps at 1080p | physical device |
| Cold start (to title) | ≤ 6 s | physical device |
| Peak RSS | ≤ 450 MB | physical device |
| APK size | ≤ 60 MB | CI artifact size |
| Long-session hitch | none > 100 ms in 30 min | device trace |

## Measured baseline — 29 November 2026, 0.1.5-beta.3 source

Environment: production `vite build`, served by `vite preview`, loaded in a
Chromium-based browser with a virtualised desktop GPU (ANGLE/D3D11), viewport
1280×720. **This is a build-integrity and draw-call baseline, not a phone
measurement.**

| Metric | Value |
|---|---|
| Build time | 1.76 s |
| JS | 864.1 kB raw · 238.9 kB gzip |
| CSS | 17.8 kB raw · 5.0 kB gzip |
| `dist/` | 956 kB across 6 files |
| Tests | 115 pass, 479 ms |
| Draw calls | **59** |
| Triangles | **109,990** |
| Adaptive pixel ratio reached | 0.81 (governor stepped down 4 times under load) |
| Drawing buffer | 829 × 622 |
| Game state after one click on Play | `play`, zone `meadow`, goal "🍃 Choose a glowing arch" |
| HUD chips in DOM | 8 |

The draw-call count matches the 0.1.5-beta.1 release note (61 calls / 109,824
triangles) within two calls, which is good evidence that static batching is
stable and that this baseline is comparable across builds.

### Iteration 37 addition

With the 476-line script compiled in, the production build measured 974 kB raw /
264 kB gzip of JavaScript and 18.2 kB / 5.1 kB of CSS on the same machine, tests
138, build 1.80 s. That is 80 kB of text for the whole script, and the audio is
not in the bundle at all.

## How to measure

### Draw calls and triangles (any machine)

```bash
npm run build
npx vite preview --host 0.0.0.0 --port 3001
# open the game, press Play, then in the console:
window.__starlight.perf
```

In CI the same numbers are read headlessly by `scripts/smoke.mjs`, which fails
the build above 900 draw calls.

### Frame rate (real hardware only)

1. Install the debug APK on the reference device; connect `adb`.
2. `adb shell dumpsys gfxinfo com.starlighthollow.game.test reset`
3. Play for 90 s across a hub view and one busy island.
4. `adb shell dumpsys gfxinfo com.starlighthollow.game.test`
5. Record p50/p90/p95 and janky-frame percentage in `docs/PLAYTEST.md`.

Windows: enable the in-game perf hook, run at 1920×1080 on the reference laptop,
sample 60 s idle + 60 s moving, record p95 frame time.

## Reference hardware

| Tier | Device | Why |
|---|---|---|
| Android low | 4-year-old mid-range (Snapdragon 6-series / Helio G, 4 GB RAM) | The audience's hand-me-down phone |
| Android mid | Pixel 6a or Galaxy A54 | Realistic tablet/phone for a family |
| Windows low | Intel UHD 620 laptop, 8 GB RAM | School/family laptop |
| Windows mid | Any discrete GPU | Comfort check |

## Regression policy

- CI fails on: bundle budget, draw-call ceiling, or a smoke-test failure.
- A draw-call or triangle regression > 10% in the opening view must be explained
  in the commit or fixed before merge.
- Frame-time regressions are found only on hardware; the playtest record in
  `docs/PLAYTEST.md` is the evidence, and it must be re-run before a stable
  release.
- Never quote cloud-browser FPS as evidence. It is a virtualised desktop GPU.
