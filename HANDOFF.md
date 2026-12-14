Updated: 14 December 2026 (309). **Build 11.60 is cut and sealed, and the gate was green on the tree it was cut from.** `docs/qa/309-build-11.60.md`; gate logs `godot/build/qa/309-suite/`; seal `godot/build/windows-11.60-final/`; zip `godot/build/StarlightHollow-ally-11.60.zip`; runs and cache readings in `$TEMP/309/`. **The gate, exact command on a clean tree:** `commit=e3999dd tree=clean entries=72 pass-lines=3279 fail-lines=0 exit=0 SUITE PASSED` (22:30:29 UTC), runner exit **0**, recounted by me as **72 logs / 3,279 PASS / 0 FAIL**. **No failures, so nothing to name as bug, stale pin or harness limit. 3,279 = 3,277 + 2** from 308's two new pin checks; nothing was loosened. **Version `godot-alpha.11.60`** stamped at **`a2f4b25`** (VERSION + `project.godot`, 2 files, 2/2) and read back in the packed EXE's boot line and `BUILD.txt`. **EXE 211,075,336 B**, sha256 **`c546affd…9db453be`**; **zip 155,810,911 B**, sha256 **`5d5b577d…dd1ec99`**, **24 entries, 0 backslash**; **`SHA256SUMS` 23 lines**, sha256 **`8190bb0d…5580a9b`**, **23 of 23 OK in place and 23 of 23 from a fresh extraction** with `EXE cmp identical`; seal **24 files**, 0 sidecars, unmoved across a 61 s wait. **On the packed EXE, not the tree:** plain windowed launch **`D3D12 12_0 - Forward+`**, 38 checks / 0 failures, **0 ERROR, 0 SCRIPT ERROR, exit 0**, `window=(1920, 1050)`, world built, and the **fallback pair reads `OpenGL API 3.3.0 Core Profile Context`, 0 ERROR, exit 0** — the first time the fallback is proved on a shipped binary. **Launch speed, clock `Time.get_ticks_msec` from engine start to the first presented frame:** AMD `DxcCache` **240 files / 568,328,192 B** and engine `shader_cache` **268 / 32,642,292 B** before, **238 of 240 AMD files and all 268 engine files cleared** (2 AMD files are held open by the driver), **cold 17,954 ms**, **warm 3,811 / 3,926 ms**, then **4 / 25,178,112 B** and **103 / 7,543,228 B** steady; caches restored to their starting values. **The 26.6 s and 6.5 s came from 300–302 and are not these numbers.** **Front line:** the first-draw block is still unowned and is now small on D3D12 warm (3.8 s to the picture) and 18 s cold; the two ~1,000 ms stalls, the +25.6 ms lift one-off, `170-03`'s cut mill wheel and the "not proven" list are unchanged. **No playtest, no hardware frame rate, no spoken line, no pad or touch.**

Updated: 14 December 2026 (308). **The four switch edges the 307 audit opened are closed, and the market band reads painted timber.** `docs/qa/308-switch-edges.md`; logs, crops and the new still in `godot/build/qa/308/`. **Fog ceiling is set from the measurement now:** `FP_FOG_CEILING` **0.0016 → 0.0015** = the highest density the game writes **0.001425** (Falls, mist, 307) **+ 0.000075, 5.3 %**; it sits under the graded product 0.00152 on purpose and the comment says so. GL stays **0.0010**. **The self-reference is gone:** `art_style_smoke.gd` owns four absolute pins (0.86 / 0.96 exposure, 0.0010 / 0.0015 fog) and the zone checks compare against them, plus **two new checks** comparing `RenderStyle.fog_ceiling_for()` and `exposure_for()` to the pins, so moving the module fails in the test file. **42 → 44 checks.** **`exposure_for()` had the same hole** and got the same treatment. **Android:** `.mobile` back to **`gl_compatibility`** (untested, stays on the old path), the two Windows lines untouched. **`config/features` is generated, measured:** editor open does not rewrite the file (md5 unchanged), `ProjectSettings.save()` on a throwaway project wrote `("4.7", "GL Compatibility")`, and the engine's tag for Forward+ is `"Forward Plus"` — so the line is **edited** to `PackedStringArray("4.7", "Forward Plus")`; no game line reads it. **The band:** `_market_read`'s cloth face over the counter — apron `#b8805a`, cream rail `#f1e6c8`, eleven strips from one MultiMesh coloured with the stall's cloth; the pavilion's **`#3a3f8f`** indigo was the paint, not the light (it read lavender on GL in 301/302/304 too). **Fix:** `BAND_PAINT` **`#d6a878`** for a cool cloth only (`cloth.b > cloth.r`); awning and banner stay indigo, red and amber stalls unchanged. **Pixels, same camera:** band **(72,61,102) → (255,199,129)**; the wall above only **203,114,63 → 217,120,63**, so the frame difference is 304's grade, not this piece. **Verified on this tree:** `art_style` **44 / 0** headless, **D3D12 12_0 Forward+** and **OpenGL 3.3.0**; plain windowed boot **exit 0, 0 ERROR, 0 SCRIPT ERROR**, world built; stills scenario **PASSED**, `170-08-market-close` **1280x720, 780,037 B**. **Not done, by order:** no full 72-log suite and no build — **piece 309, clean box**. **Not proved:** no playtest, no Android build, band verdict is one frame by eye at 3×. Known and unchanged: 33 `world/qa_draw_groups.gd:79` probe errors in windowed script runs.

Updated: 14 December 2026 (307). **Independent audit of the renderer switch: PASS — nothing in 306 is false, and the switch is real.** `docs/qa/307-audit-switch.md`; logs `godot/build/qa/307-audit/`, boots and A/B in `$TEMP/307/`. **Proved by my own runs:** the switched tree boots **`D3D12 12_0 - Forward+`**, **0 ERROR, exit 0**; the fallback pair boots **`OpenGL API 3.3.0 Core Profile`**, **0 ERROR, exit 0**; no export preset overrides the renderer. **The GL grade did not move:** `art_style` **42 / 0 on GL** and **42 / 0 on D3D12**, and the GL fog reads the authored unmultiplied **0.000350 / 0.000220 / 0.000750 / 0.000450 / 0.000600 / 0.000300 / 0.000450**, so the shipped air is unchanged. **Diff `2acf55d..7906b05` read hunk by hunk:** 3 files under `godot/`, two expressions in `art_style_smoke.gd`, two constants plus `fog_ceiling_for()` in `render_style.gd`, 3 insertions / 2 deletions in `project.godot`'s `[rendering]` only; **3,268 + 9 = 3,277 = 3,277**, so no check was removed and no other pin moved. **Ceiling is derived, not tuned:** 0.0008 × 1.9 = **0.00152**, ceiling **0.0016 = product + 0.00008 (5.3 %)**; the highest density the game writes is **0.001425**, 12 % under it. **A/B:** with `FP_FOG_CEILING` at 0.0010 the run fails exactly `falls keeps fog light` (0.001425) and `words keeps fog light` (0.001140) — **40 / 2, exit 1** — then 0.0016 is restored and it is **42 / 0, exit 0**. **Suite, real command, `-Out build/qa/307-audit`: `commit=b34a5e9 tree=dirty entries=72 pass-lines=3277 fail-lines=0 exit=0 SUITE PASSED`** (21:36:25 UTC); `tree=dirty` was this audit's own untracked note, `git diff -- godot/` empty, so it was repeated on a committed clean tree: **`commit=5df5dc1 tree=clean entries=72 pass-lines=3277 fail-lines=0 exit=0 SUITE PASSED`** at 21:57:00 UTC, runner exit **0**. The suite also reaches D3D12: the windowed entries **`finds`** and **`pad_bed`** print **`D3D12 12_0 - Forward+`** and pass, and headless `art_style` takes the Forward+ branch (`fog=0.001425`). **Four things the 306 reply left a reader to get wrong:** the **fog limit on the shipping backend rose 0.0010 → 0.0016 (+60 %)** though the summary says no threshold moved; **the check is now self-referential** (ceiling and density in one module); the **`.mobile` line moved too**, so an Android export asks for Forward+ mobile, untested; `config/features` still says **"GL Compatibility"**, and the hour path can still write **0.0019**, above the new ceiling. **Not proved:** playtest, hardware FPS, the fallback on a packed EXE, Android, the stills. **Next action:** the highest unblocked player-visible item; the lavender band on the market panel and the unopened still verdicts are still open.

Updated: 14 December 2026 (306). **The renderer switch is IN: D3D12 Forward+ passed the gate.** `docs/qa/306-renderer-gate.md`; logs in `godot/build/qa/306-suite/`. **What changed (3 files, 26 insertions, 4 deletions):** `render_style.gd` gained `FOG_CEILING` **0.0010** (GL, unchanged) and `FP_FOG_CEILING` **0.0016** (0.0008 × 1.9 = 0.00152 plus a margin) plus `fog_ceiling_for()`; `art_style_smoke.gd` asks `RenderStyle.exposure_for()` and `fog_ceiling_for()`, with a comment naming 304/305/306; `project.godot` reads `forward_plus` on both method lines plus `rendering_device/driver.windows="d3d12"`. **No check removed, no other threshold moved, no game, material or environment value changed.** **Both grades proved exact:** `art_style` 0 failures headless, on D3D12 Forward+ and on OpenGL 3.3. **Smoke on `7906b05`:** plain windowed boot **0 ERROR, 0 SCRIPT ERROR, exit 0**, world built; stills probe **`window=(1920, 1050)`, 38 checks / 0 failures, nine stills**, 0 ERROR, 12 SCRIPT ERROR from the QA probe `world/qa_draw_groups.gd:79` only (known since 290); first playable picture opened. **Suite, real command, clean tree: `commit=7906b05 tree=clean entries=72 pass-lines=3277 fail-lines=0 exit=0 SUITE PASSED`** at 21:12:50 UTC. **Four stills opened from that set (not re-shot) and all four hold:** pads sign (label reads, faintest in frame), sun wheel (no lavender or green cast), Falls wide (warm wheel and greens), day meadow (warm greens, cream lamps). **Fallback: `gl_compatibility`** — block **24,455–32,218 ms** every launch, **29.8–39.6 s** to picture, shader cache **48 dirs, stores nothing**; new backend **26.6 s** first launch then **6.5 s**, so **the gain starts on the second open**; fall back with `StarlightHollow.exe --rendering-method gl_compatibility --rendering-driver opengl3` (measured on this tree, **not yet on a packed EXE**). **Not proved:** playtest, hardware frame rate, the fallback on a packed EXE, the cache numbers (from earlier pieces). **The lavender band on the market panel is still there.** **Next action:** fix the lavender panel band, then cut the next build and check the fallback flag on the packed EXE.

Updated: 14 December 2026 (305). **The renderer switch was tried under the gate and put back: the suite on the switched commit is red on nine look checks, so `gl_compatibility` stays.** `docs/qa/305-renderer-switch.md`; logs in `godot/build/qa/305-suite/`. **The value 304 wrote down does not switch the backend:** `renderer/rendering_method="d3d12"` is refused (`ERROR: Cannot instantiate RenderingDevice-based renderer with renderer type 'd3d12'. Defaulting to Forward+ renderer.`) and lands on **Vulkan** with one ERROR every launch — `d3d12` is a driver name, not a method. **Measured on three 90-frame boots:** literal `d3d12` → Vulkan Forward+ / 1 ERROR; `forward_plus` → Vulkan Forward+ / 0 ERROR; `forward_plus` + `rendering_device/driver.windows="d3d12"` → **`D3D12 12_0 - Forward+` / 0 ERROR**. That third form was tried (one file, 3 insertions and 2 deletions; nothing else in the file). **Smoke on `b240d7e`:** plain windowed boot **D3D12 Forward+, 0 ERROR, 0 SCRIPT ERROR, exit 0**; the stills probe reports **`window=(1920, 1050)`, 38 checks / 0 failures, nine stills**, 0 ERROR, and **12 SCRIPT ERROR from the probe itself** (`world/qa_draw_groups.gd:79`, `surface_get_format` on a CylinderMesh — the same 12 piece 290 saw on GL, not a game line); the first playable picture was opened and shows the arrival beat. **Suite on `b240d7e` (clean tree): `entries=72 pass-lines=3268 fail-lines=9 exit=1`**, all nine in `art_style`: **7 × exposure baseline** (0.86 expected, the Forward+ grade writes 0.96) and **2 × "keeps fog light"** (0.0010 ceiling, the grade multiplies island fog by 1.9). **Verdicts: check wrong — they encode the GL grade; no real bug, no unknown.** The exposure check should read `RenderStyle.exposure_for()`; the fog ceiling is the owner's look limit and was not moved. **The switch is back out:** `git diff 2acf55d -- godot/project.godot` is empty, so the file is the one 303 proved green. **Next action:** make `art_style` grade-aware and decide the fog ceiling as a look question, then try the switch and the full suite again.

Updated: 14 December 2026 (304). **The new backend has its own night grade and it works; the switch is NOT in `project.godot` because its suite gate could not run inside the box.** `docs/qa/304-night-grade.md`. **Grade, all behind `RenderStyle.is_forward_plus()`:** sky contribution 0.28 -> 0.13, cool ambient fill 0.35 -> 0.12, cool fill energy 0.22 -> 0.09, ambient energy x1.18, exposure 0.86 -> 0.96, saturation 1.04 -> 0.98, fog density x1.9, fog colour 34 % toward #ffe4c6, warm prop glow 45 % toward #fff1d8 at x0.86. **Shipped look proven unmoved:** nine stills, pixel mean absolute difference **0.18-2.43 of 255** against the 301 baseline. **New backend, nine stills, 38 checks / 0 failures, twice:** dusk, night, bridge and market path **hold**; market close **holds with a fault** (one pale panel band still lavender-grey); **pads sign, sun wheel, Falls wide and the day meadow were not opened after the grade — unknown, not fine**. **Switch ready:** `godot/project.godot` lines 47-48 `gl_compatibility` -> `d3d12`, then the full suite must be 72/72 exit 0 or it comes back out. **Suite on this tree: not run to completion.** **Next action:** flip the two lines, run the full suite, keep it if green and document `gl_compatibility` as the fallback; open the four unopened stills and fix the lavender band.
Updated: 14 December 2026 (303). **The suite gate that was owed is CLOSED: the full suite ran to the end on a clean tree.** `docs/qa/303-suite-gate.md`; logs in `godot/build/qa/303-suite/` and `godot/build/qa/303b-suite/`. **Run 1 on `dff6413`:** **72 logs, 3,276 PASS, 1 FAIL, exit 1**. **The one failure was a stale check, not a bug:** `island_hours` pinned the Cove stage merge at **449** authored sources and read **495**, while every guard beside it passed (**39 draws** under the 60 ceiling, **573** authored meshes remain, sources alive, materials kept, merged mechanisms still toggle). **A/B on one tree:** `STARLIGHT_QA_NO_BAKE_SCALE=1` reads **exactly 449**, the shipped path **495** — the 46 extra props are 299's non-uniform scale bake, kept by 301, and the suite had not reached this check since (301 stopped at 23 of 72 logs, 302 at 4). **Fixed by re-basing that one pin to 495 with a comment naming the cause; nothing deleted, skipped or loosened, no threshold moved, no game file changed.** **Run 2 on `5953f2a` (clean): `entries=72 pass-lines=3277 fail-lines=0 exit=0 SUITE PASSED`** at 20:16:12 UTC. **No unknown left failing.** Known and allowed, not chased: the two ~1,000 ms stalls at ~35 s and ~40 s (closed known limit); the windowed slice smoke and `qa_first_five` are not in `run_suite.sh`, so neither ran here (the two windowed suite entries `pad_bed` and `finds` passed 0 failures). **Not proved:** playability, hardware frame rate, that the stalls are gone — a test gate is not a build. **Next action:** the tree is green and clean at `5953f2a`, so the next piece can take the highest unblocked player-visible item; the only open owner question is still the D3D12 night look from 302.

Updated: 14 December 2026 (302). **The renderer switch is REFUSED: D3D12 is 27 s faster but its dusk and night are worse.** `docs/qa/302-renderer-decision.md`. **All nine zones opened on both backends:** **4 hold** (sun wheel, Falls wide, meadow arrival, market path), **3 hold with a fault** (pads sign label smaller/fainter; market close hanging sign blooms white and one bench reads lavender; bridge lamp globes go warm yellow with a green rim), **2 do not hold** — **Words at dusk** (plants turn cold blue-green) and **Words at night** (green halo on the lamp glow, thinner light shaft and hill fog). **Cause read from the scene:** the one `WorldEnvironment` has **no glow setting at all**, so the halos are hand-made emissive cards, and the dusk/night gap is **ambient sky light plus a height-less fog**; each renderer reads sky radiance and applies fog differently, and GL is what the art was authored against. Every knob that would pull D3D12 back is shared, so turning it would re-grade the shipped look — refused. **A fix needs a per-renderer environment and a lamp-colour pass with a nine-zone, three-time-of-day still check.** **First-launch honesty:** a new player waits **26.6 s** on D3D12 (writes 103 cache dirs) against **29.8–34.4 s** on GL, so the first launch gains only **3–8 s**; the big gain starts on the second launch, and the cache is per machine and per user. **Suite gate, owed then, is CLOSED by 303** (**72 logs, 3,277 PASS, 0 FAIL, exit 0** on `5953f2a`); it was started first on `b3c83d5` and reached **4 of 72 logs, 66 PASS, 0 FAIL**. **Next action:** the night question with the owner. **No game file, material, environment, `project.godot`, ceiling or seal was touched.**

Updated: 14 December 2026 (301).
Updated: 14 December 2026 (301). **The suite caught a real regression from 299 and it is fixed; the faster renderers are measured but not adopted.** `docs/qa/301-renderer-choice.md`. **Red gate:** suite reached **23 of 72 logs, 599 PASS, 6 FAIL** — all six in `crown_density` (`Trees found (0)`). **A/B proved 299's flat merge was the cause** (merge on 8 checks / 6 failures; `STARLIGHT_QA_NO_FLAT_MERGE=1` 8 / 0), so `merge_flat` and its two call sites were removed and the scale bake kept; `crown_density` is now **37 trees, 46,860 leaf triangles, 8 checks / 0 failures**. **The 72-log total is still owed** — the running suite had its tree changed under it. **Backends (same EXE, one at a time, cache 264 dirs and AMD 29 / 78,716,928 B steady):** GL block **26,813 / 32,218 / 27,335 ms** (first picture 33.6–39.6 s); D3D12 warm **390 / 439 / 387 ms** (6.9–8.7 s to the picture); Vulkan warm **395 / 383 / 512 ms** (7.3–17.2 s). Both candidates boot **38 / 0** and make nine stills. **Picture:** Meadow holds, Market close holds with a white-blown hanging sign and one lavender bench, Falls holds, **Words at night does not hold** (green halo round the lamp glow, weaker fog and light shaft); five of nine stills not opened, so unknown, not fine. **No switch made** — `project.godot` unchanged; D3D12 and Vulkan documented as fallbacks worth about **27 s earlier to play**. **Need from the owner:** is the D3D12 night look acceptable? That decides the switch. **Next:** re-run the full suite on the fixed tree, then open all nine stills plus a night still per island on both backends.
Updated: 14 December 2026 (300). **The block is the renderer's shader programs, and the shipped backend is the one that pays them every launch.** `docs/qa/300-what-does-the-work.md`; runs in `godot/build/qa/300/runs/`. Same EXE as 299 (211,077,736 B), 1920x1080, one run at a time, load and cache beside every number. **Who presents the first frame:** `gl_compatibility`, OpenGL 3.3 Core Profile, driver 26.20.15.14.261022, `AMD Radeon Graphics`, nothing rasterised on the CPU. **Backends, same method:** GL block **23,633 / 23,826 / 24,455 ms** (first picture **29.8–34.4 s**) with `shader_cache` **48 → 48 dirs every run**; Vulkan cold **26,943 ms** (52.1 s) and **48 → 149** dirs, warm **384 / 391 ms** at **6.5–9.9 s**; D3D12 cold **5,419 ms** (26.6 s) and **149 → 252** dirs, warm **420 / 378 ms** at **6.5–6.6 s**. **Resolution is dead as a cause:** 1920 **24,661**, 1280 **24,295**, 640x360 **28,265** (medians of three interleaved runs) — nine times fewer pixels, no reduction. **Objects are dead as a cause** (299). **Correction of record:** 296 tested the AMD `OglCache` and concluded it was probably not shader compilation; the engine's own `shader_cache` is the right one and GL never writes it. **Not proven:** that the whole 24 s is program creation (no RenderDoc or RGP installed, so no driver capture) and what the 6.8 s floor is. **Next action:** piece 301 tries the backend switch (`d3d12` or `vulkan`) and re-checks the picture zone by zone; expected **30–34 s → 6.5 s warm, 26.6 s cold**. **Suite:** started on this tree and still running at the checkpoint — see `MISSION_STATE.md` for how far it got; it did not run while any number above was taken.

Updated: 14 December 2026 (299). **The one-by-one meshes are batched and the block did not move.** `docs/qa/299-batching.md`. Drawn meshes **1,275 → 771 (−40 %)**, batched **78 → 187**; two changes: **bake the non-uniform scale** (normals by inverse-transpose; `STARLIGHT_QA_NO_BAKE_SCALE=1`) took refusals **466 → 248**, and the **flat per-material merge** (`merge_flat`, `STARLIGHT_QA_NO_FLAT_MERGE=1`) took the world's **633 sources → 107 batches** and the island's **395 → 68**. **The guard kept the toggled art out:** the six `Puzzle*Closed` sets (**349 meshes, 27 %**), `QuestTarget`, the clock, the friends and the curios are skipped because a scripted or animated ancestor hides or moves them. **Six runs on one scratch EXE (`godot/build/qa/299-exe/StarlightHollow.exe`, 211,077,736 B), baseline = both switches on:** block **28,681 / 24,199 / 24,043 ms** (CPU 61.6 / 47.7 / 47.4 s) against **25,286 / 24,341 / 24,324 ms** (CPU 50.1 / 47.9 / 47.7 s) — **medians 24,285 vs 24,466, zero taken back**. **The finding to carry forward: 504 fewer meshes and the same 47.4–47.9 CPU-seconds, so the block is not per object — it is per vertex, per pipeline or per state change.** Still difference **0.63 / 255 mean, 1.6 % of pixels over 8**, same view and caption, differences are motes and glow, no black or missing prop seen. Built EXE boots **37/0/exit 0/0 SCRIPT ERROR** headless and **38/0/exit 0/0 SCRIPT ERROR** windowed. **Not done: the full suite** (298's stopped at **41 of 72 logs, 1,313 PASS, 0 FAIL**; 299 ran none — that is the largest gap) and the draw-across-frames experiment. **Next action:** measure vertices and state changes per first frame, not object counts.

Updated: 14 December 2026 (298). **The opening frame is NOT cheap: the 40 % target was missed, 0 % was taken back, and no change shipped.** `docs/qa/298-opening-frame.md`, tool `godot/tools/qa/qa_298_census.gd`, output `godot/build/qa/298/`. **Game code is unchanged from `71b270a`** and no seal was touched. **Offenders, counted not guessed:** the first frame draws **1,275 visible meshes** in **528 groups** across **212 material keys**; the six lesson answer-tile sets (**75 / 72 / 69 / 63 / 37 / 33 = 349 meshes, 27 %**) lead, then `QuestTarget` 50, `Hourglass` 23, the three friends 17 each. **Why they are unbatched:** **680 meshes pass every refusal rule and are still drawn one by one**, and **466 are blocked only by non-uniform scale**; 32 transparent, 18 shader, 78 already batched. **Tried and reverted:** `merge_group_deep` (merge past a group-level refusal) — it merged **0** more meshes and the block did not move (built EXE, 1920x1080: deep off **24,410 / 22,063 ms**, deep on **22,015 / 22,002 ms**; AMD cache moved 27 / 74,522,624 B → 28 / 76,619,776 B on the first run and stayed). **Not run:** the draw-across-frames experiment, because the suite held the machine. **Built EXE boot:** headless **37/0/exit 0/0 SCRIPT ERROR**, windowed **38/0/exit 0/0 SCRIPT ERROR** at **1920x1050**, nine stills in a temp root. **The full suite was started and had NOT finished at this checkpoint** — 24 of 72 logs, **686 PASS / 0 FAIL**; finish it first (its result belongs in the next checkpoint's first line). **Next action:** piece 299 takes the **680-mesh flat per-material merge** behind a switch with a scripted-ancestor guard and a still pair, from **22,002 ms** and **1,275 visible meshes**; the unattributed **6.8 s floor** still needs a driver-level trace.

Updated: 14 December 2026 (297). **The ~19 s first-draw block is diagnosed: it is inside the first frame's 3D draw, on the CPU, at about two cores. Nothing was fixed.** `docs/qa/297-first-draw.md`, harness `godot/tools/qa/windows/qa_297_run.ps1`, output `godot/build/qa/297/`. All runs are the **shipped 11.59 EXE** with the probe it already carries (`--qa-start294`), so no probe and no game file were touched. **The timeline (eleven windowed runs):** window **489–598 ms**, `OpenGL API` 1,461 ms, first world print 3,100 ms, **end of `meadow._ready` 4,026–4,524 ms**, **first `_process` 4,058–4,717 ms**, **first presented frame 10,869–31,170 ms**. The gap `frame=1` → `first_frame` is the block (**6,843–26,535 ms**); the next script frame follows **3–14 ms** later. **Headless never pays it** — same world ready at **2,518 ms**, and `frame_post_draw` never fires — so it is not loading and not the window; it is the first draw. **It is CPU work:** **37.3 CPU-s in 18.95 s (1.97 cores)**, **13.2 CPU-s in 6.84 s (1.93 cores)**. **It follows what the first frame draws:** `--qa-hide=props,primitives` (2,111 nodes) → **6,843 ms / 13.2 CPU-s (65 % gone)**; primitives only 16,772 / 32.9; props only 15,807 / 30.7; **HUD/labels/sprites/emitters** 24,151 / 39.2 (**no change**); **every group** → **6,868 ms / 13.2 CPU-s floor, unattributed**. **Ruled out with numbers:** `NO_VOICE` 22,091 / 43.2, `NO_MERGE` 21,048 / 41.3, `NO_START_PICTURE` + `NO_HANDOVER_VEIL` 22,108 / 43.3 with `warmup_ms=1` (both run after the first frame). **Census:** 1,130 visible meshes, 26 material keys → ~33 ms CPU per visible mesh, once. **AMD cache 27 / 74,522,624 B unchanged across all eleven runs; Godot shader_cache 0** — nothing amortised, no cold-vs-warm comparison made. **Fix named, not applied:** cut the number of distinct things the opening frame draws — reaches at most **12.2 s of 18.9 s**, realistic first slice **3–6 s**; the 6.8 s floor needs a driver-level trace (Radeon GPU Profiler / RenderDoc) before anyone promises the whole block. **Next action:** take that driver trace, or start piece 298 on the first-view mesh count, starting from this note's numbers.

Updated: 14 December 2026 (296). **The owner's audit of build 11.59 is done: PASS.** `docs/qa/296-audit-11.59.md`. My own measurement confirms the EXE (211,072,920 B, `139d79cf…`) and the zip (149,155,643 B, `f8359416…`), **24 entries with forward slashes only**, `SHA256SUMS` **23 lines with 23 of 23 OK** in place and from a fresh extraction (EXE identical), all four version places at `godot-alpha.11.59`, `be15272` holding only the two version files, and after it documentation plus **one QA capture tool** — no game code, no data. The packed EXE boots **37/0/exit 0/0 ERROR** headless and **38/0/exit 0/0 ERROR** windowed at **1920x1050**. All twelve pictures were opened and **`170-09` is now whole head to feet**; the splash is the picture with the name and no HUD. **The Apache-2.0 text is in the pack by file MD5** (entry size 11,358, md5 `3b83ef96…`), control `assets/fonts/OFL-Fredoka.txt` matching in both builds, and a bare text search reads 1 in 11.58 **outside the pack** — the record's path test was right, mine is stronger. **The finding that decides the next piece:** the first drawn frame is **not** a 11.59 regression. Measured externally on both EXEs in one session, nine runs: 11.59 **26.5 / 35.3 / 36.3 / 36.7 / 37.3 s**, 11.58 **23.3 / 35.9 / 36.1 / 36.2 s** — 11.58 reaches the record's own 23,249 ms, and the figure follows machine load (12 % load → 23.3 s; 25 %+ → 35–37 s), not the build. AMD cache **27 files / 74,522,624 B** identical before and after every run. `PERF warmup` is **3,943 ms in my run** against 2,737 in the sealed log: over the 2,500 ceiling both times, and the ceiling was not moved. Seal **24 files** counted twice, hash unchanged, 11.58's folder intact at 20 files / 19 of 19 OK. No game file, build or seal changed. **Next action:** the first-draw block needs an owner (old, large, load-sensitive, never owned) — it is not the version bump.

Updated: 14 December 2026 (295). **Build 11.59 is sealed and the boot splash is proven with a picture.** Version `godot-alpha.11.59`, bumped in `godot/VERSION` and `project.godot` alone at **`be1527223ea7da078eea0313fcca4c3b3e8872ce`**; the build was cut from that commit on its game code and **no later change entered it**. **Suite: 72 entries, 3,277 pass-lines, 0 fail-lines, exit 0, SUITE PASSED.** **EXE 211,072,920 bytes**, sha256 `139d79cf…9b766015a1`; **zip 149,155,643 bytes**, sha256 `f8359416…f9d1ccdc`, **24 entries, forward slashes only**; **`SHA256SUMS` 23 lines, 23 of 23 OK in place and from a fresh extraction**, `EXE cmp identical`. Packed EXE: **headless 37/0/exit 0/0 ERROR**, **windowed 38/0/exit 0/0 ERROR**, `window=(1920, 1050)`. **The three new pictures are in the seal and I opened all of them:** `295-01-boot-splash.png` (screen capture at 15,320 ms — the picture with the name, no HUD, so **the splash is seen**), `295-02-start-picture.png` (the handover veil, same image plus its glow), `295-03-first-playable.png` (the child on the lit pad under the gate arch, caption, control legend). **Two findings stated plainly:** the packed EXE's **first drawn frame is ~23 s** on this machine (23,249 / 23,957 ms) and the splash covers it — 294's "~2 s" was `PERF warmup`, not the first frame; and **the Apache-2.0 text is inside the pack** (path string 1 in 11.59's EXE, 0 in 11.58's, control `assets/fonts/Fredoka.ttf` 2 in both). **`170-09` is now whole head to feet** — 293's stand move is confirmed from the build's own still. **Seal: 24 files, counted twice 60 s apart, manifest hash unchanged, 0 sidecars**; 11.58's folder had grown to 29 again from this piece's suite import and its nine sidecars are moved to `godot/build/qa/295-import-sidecars/`. **Known limits:** two ~1,000 ms stalls at ~35 s and ~40 s; the cinematic cover at 2.15 % is by design; the ~23 s first draw; `PERF warmup total=2737` over the 2,500 ceiling. **Open:** the lift frame's +25.6 ms one-off, no spoken line proven, no pad or touch play, no real double-click window size. Detail `docs/qa/295-build-11.59.md`. **Next action: the owner's independent audit of 11.59, then measure the ~19 s first-draw block.**

Updated: 14 December 2026 (294). **The way into the game is a picture now, not a black rectangle.** The handover veil (`FirstViewWarmupVeil`, a flat `#111321` for 2.3–2.9 s) carries `ui/start_picture.gd`: one imported image — the meadow at dusk with **“Starlight Hollow”** across the top third, made from the sealed still `170-06` with the name in Fredoka — plus one slow lantern glow, **2 draws a frame**, and the same image is the **boot splash**, so the window's first frame is a picture. Switch **`STARLIGHT_QA_NO_START_PICTURE=1`** (prints `START294 on/off`). **Measured on the dev tree, same machine state, one run at a time (load 2.0–2.6 %, cache 48/26 unchanged):** the veil's own frames read **25.84 % mean luminance against 7.68 %**, and **launch to control is 32,547 ms with the picture against 32,760 ms without — 213 ms earlier, not later**. Frame cost **+4.9 ms a frame over 28 frames (~130 ms), worst frame lower**. **Honest limits:** the near-black count in the first 3 s did **not** fall — 124 of 127 frames there are the **approved cinematic cover at 2.15 %**, untouched by design, and the 5 % line never caught the flat veil at 7.68 %; the **boot splash is set but not photographed**; the dev tree's 26 s first frame is a source-run artefact (the sealed 11.58 EXE reads `PERF warmup total=1991`). Version stays `godot-alpha.11.58`, no build, no export, the sealed folder read only. Detail `docs/qa/294-start-picture.md`. **Next:** the first build whose EXE shows the picture is the next cut; its windowed launch is the proof that is still owed.

Updated: 14 December 2026 (292). **The owner's audit of build 11.58 is done: PASS.** `docs/qa/292-audit-11.58.md`. My own measurements confirm the EXE (208,553,248 B, `66e73542…`) and zip (142,297,572 B, `a64efb9e…`) hashes, 20 zip entries with forward slashes only, `SHA256SUMS` 19 lines with **19 of 19 OK** in place and from a fresh extraction (EXE identical), all four version places at `godot-alpha.11.58`, `b06eae2` holding only the two version files, three documentation-only commits after it, and an empty code/data diff over `godot/`. The packed EXE boots **37/0/exit 0/0 ERROR** headless and **38/0/exit 0/0 ERROR** windowed at **1920x1050**; all nine stills were opened and **`170-09` is confirmed cut to head and shoulder**. The suite reproduces on `b06eae2`: **72 entries, 3,277 pass-lines, 0 fail-lines, exit 0**. The seal holds **20 files** with nothing added and nothing missing. No game file, build or seal was changed. **Open:** the two ~1 s stalls, ~2.4 s cover, no Apache-2.0 text for Kokoro, the `170-09` framing, +25.6 ms lift one-off. **Next action:** the smallest open items — add the Apache-2.0 licence text, then fix `170-09` by moving her stand ~1.2 m onto the deck (a world change, not yet done).

Updated: 14 December 2026 (291). **Build 11.58 is sealed.** Version `godot-alpha.11.58`, bumped in `godot/VERSION` and `project.godot` and committed alone at **`b06eae2`**; the build was cut from that commit with a clean tree and **no later change entered it**. **Suite on that commit: 72 entries, 3,277 pass-lines, 0 fail-lines, exit 0, `tree=clean`.** **EXE 208,553,248 bytes** sha256 `66e73542…afdac732f`; **zip 142,297,572 bytes** sha256 `a64efb9e…1940ad2c1c`, **20 entries, forward slashes only**, carrying `BUILD.txt`; **`SHA256SUMS` 19 lines and 19 of 19 OK in place and from a fresh extraction** with the EXE byte-identical. The packed EXE boots **headless 37 checks / 0 failures / exit 0 / 0 `ERROR`** and **windowed 38 / 0 / exit 0 / 0 `ERROR`**, and **the boot line says the window is 1920x1050, not 1080** — this record quotes the run. Nine stills from the packed EXE were all opened; **`170-09` still cuts the child to head and shoulder** (the lantern is now whole; the post and hedge hide her), so it is not counted as a pass. The sealed folder was counted **20 files, waited 100 s, counted 20 again** with the manifest hash unchanged. **11.57's folder had grown to 29 files again and this piece's export import did it**: the nine sidecars are moved to `godot/build/qa/291-import-sidecars-1157/`, the folder is back to 20 and 18 of 18 OK, and the 11.57 zip is unchanged at `4e1a20e8…`. **Known limits stay:** two ~1,000 ms stalls at ~35 s and ~40 s, and ~2.47 s of near-black cover before control. **Open:** no Apache-2.0 text for the Kokoro clips, the `170-09` framing, the lift frame's +25.6 ms one-off. Detail `docs/qa/291-build-11.58.md`. **Next action: the owner's independent audit of 11.58** — open `godot/build/windows-11.58-final/` and run `StarlightHollow.exe`.

Updated: 14 December 2026 (290). **Two stills reframed; one now reads, one is still cut by the world.** Only two still cameras in `godot/world/qa_170_build.gd` moved, the nine stills were retaken in one run, and no game value, child camera, version, world geometry, sealed folder or zip was touched. **`170-03-falls-wide`** is built around the mill wheel and its pool: child at **(-3.6, 19.8)**, free camera at **(-0.2, +2.1, 21.9) fov 66** aimed at the pool, so she is a whole figure at **0.30 of the frame height**, the pool is behind her, the wheel is the subject at the right edge and no two pale structures sit in the middle — the WindPerch is behind the camera. The wheel is still **cut by the right edge**. **`170-09-bridge-lantern-lit`**: her stand is unchanged, the camera went from 2.4 m to **3.6 m over her feet**, fov 70 → **76**, aimed at the gate's foot instead of its head. The lit lantern is **fully in frame** and the gate and bridge read, but **the child is still cut** at the bottom: she stands on the risen stone way and that way and the hedge hide her body from every lens tried, including a 9.4 m deck stand. **The fix is a world change** — move her stand about 1.2 m across onto the deck planks, lower the way's lip, or cut the hedge. Run: window **1280x720**, **40 checks, 0 failures**, **nine stills**, 0 `ERROR`, 12 known `surface_get_format` `SCRIPT ERROR` lines. Detail `docs/qa/290-two-stills.md`; trial probes deleted.

Updated: 14 December 2026 (287). **The second mechanic is in: the leaf gun has a wind puff.** It is on `F`, pad **D-pad up** and its own touch button `✧`, it moves loose props and spins hanging ones, and in the air it gives **one** lift per air time (5.6 m/s against the jump's 7.4, so it tops about a metre and stays well under the glide). Three authored uses, one per zone: a **pinwheel that swings a bramble gate open** in the Meadow, a **heavy chain-hung log** in the Falls, a **paper bird lifted back onto its perch** in the Words. Two new sounds (`gust`, `lift`), both synthesised — no new asset file. **Proven:** the full suite on `8035ae1` — **72 entries, 3,277 pass-lines, 0 fail-lines, exit 0, SUITE PASSED** (72 because `wind_puff` is new; the summary says `tree=dirty` only because this entry was written while it ran); `qa_third_person` **55 checks / 0 failures** with `AIM283 gap=0.21794 rad view_pitch=1.0939 ray_pitch=1.2087`, so the aim ray and its 0.50 rad guard are unchanged; the new check alone 24 checks / 0 failures / exit 0; the stills run 14 checks / 0 failures in 51 s with six opened stills, one puff solving each of the three uses; the cost probe **13.1 µs mean per frame for 20 moving leaves and 30.1 µs per blast**. **Not proven:** the puff felt on a real pad and a real touchscreen in a window, and the lift's height in a traced windowed run — the six stills came from the only windowed run of this piece. **Not touched:** the aim ray and its 0.50 rad guard, the look clamp, the glide numbers, the 1.03 s jump, the route checks, `godot/build/windows-11.57-final/` and `godot/build/StarlightHollow-ally-11.57.zip`. Version stays `godot-alpha.11.57`; **no build was cut**. Detail `docs/qa/287-wind-puff.md`.

Updated: 14 December 2026 (286). **11.57's record is corrected, its seal is clean and the cream slab is named.** The window is **1920x1050**; `qa_third_person` is **53 checks / 0 failures**; the aim gap is not one number (**0.20096 rad at `view_pitch=1.1457`**; 0.21794 at 1.0939) and its 0.50 rad guard holds; the sealed folder holds **20 files** (zip 19 + `BUILD.txt`). The nine `stills/*.png.import` sidecars written after the seal are moved out and `sha256sum -c` is **18 of 18 OK**; the EXE, the zip and `SHA256SUMS` are unchanged by hash. The blank cream slab is **two real props**: the **`WindPerch`** tower at the Falls, **(14, 3, 24)**, 4x6x4 m, in 01-03, and the **Starlight Lantern's** waiting-light tower at **(-38, 21, -38)**, 5x42x5 m, in 04-06. Detail `docs/qa/286-record-fix-and-slab.md`.

Updated: 14 December 2026 (284). **Build 11.57 is sealed.** Suite green on the cut tree (71 entries, 3,253 pass-lines, 0 fail, exit 0), EXE 208,533,352 bytes sha256 `a36410321bce4e2bd9070796ac0febccd776e720d173dcf00872fa0448bc6b4a`, zip 142,603,537 bytes sha256 `4e1a20e8d5be1df242580c9c7e32bbe522b2d527c77410236587ca0396d17bc8`, 18 of 18 in place and from a fresh extraction, headless 37 checks / 0 failures, window 38 checks / 0 failures with the nine stills. No audit run — the owner runs that.

**286 — what happened.** Read audit 285, then measured each of its four findings before writing them down. **Corrections** (in `docs/qa/284-build-11.57.md`, `MISSION_STATE.md` and here): window **1920x1050**; `qa_third_person` **53 checks / 0 failures**; the aim gap is a function of the look pitch and is recorded with it (0.20096 rad at 1.1457 here, 0.21794 at 1.0939 in 283), guard 0.50 holds; the sealed folder is **20 files**, not 19. **Seal cleaned:** nine `.png.import` sidecars written at 04:19 by the editor, after the 04:18 seal, moved to `godot/build/qa/286-import-sidecars/`; folder back to 20 files; `sha256sum -c` 18 of 18 OK; EXE, zip and `SHA256SUMS` byte-identical by hash. **The slab:** named by ray-triangle hits from each still's own camera on this tree, with the static batching turned off so the merged `sky-static*` batches could not answer for it — `WindPerch` (Falls, (14, 3, 24), 4x6x4 m, `_add_perch_dress`) in 01/02/03 and the Starlight Lantern's `beacon`+`beam` ((-38, 21, -38), 5x42x5 m and 3x36x3 m, `_build_sky`) in 04/05/06. Both are cream, both are intended, neither is visible-broken. **Not proven:** no windowed frame was read, so this is measurement, not a picture. **Not done:** the slab was not changed.

**284 — what happened.** The suite on `0aad733` finished green: **71 entries, 3,253 pass-lines, 0 fail-lines, exit 0** (3,253 because 283 added the `AIM283` check; nothing removed). Stamped `godot-alpha.11.57` in `godot/VERSION` and `project.godot` at `0161175`, exported with `build.ps1` into a fresh `godot/build/windows-11.57-final/`, packed, hashed and verified. **Not done:** the market still — `qa_276_market.gd` was running when the piece stopped, so there is still no confirmed market still; 282's empty field stands. The packed tree carries `170-07/08` market frames but they were **not opened**. **ZIP note:** packed by `Compress-Archive`, so entries use backslashes (11.56's used forward slashes); it unpacks and verifies here. **Next action:** the owner's independent audit of 11.57. Open `godot/build/windows-11.57-final/` and run `StarlightHollow.exe`.

Updated: 14 December 2026 (283). **The aim gap is measured at 0.21794 rad; the fix reaches 0.00000 rad and breaks the steep looks, so it is reverted. Dead hold code is deleted. Build 11.57 is NOT cut — the suite on this tree did not finish.** No build, version still `godot-alpha.11.56`.

**283 — what happened.** Added `AIM283 gap` to `qa_third_person.gd`: the shipped ray sits **0.21794 rad** from the view at the steep up-look (view 1.0939, ray 1.2087). Pointing the ray along the camera's forward (origin on that line 0.45 m past the head, `AIM_REACH` 16 m and clamp 1.32 untouched) gives **gap 0.00000 rad** and **51 pass / 4 fail** — the chase view clamps at **1.094 rad** against a look of **1.32**, so the golden bud and the Falls hour stand fall out of reach. That is a camera change, outside this piece's brief, so the ray is **reverted** and `qa_third_person` is **53 checks / 0 failures** (286 corrected the 55 that stood here), with the new check guarding the gap at `<= 0.50 rad`. **Dead code deleted:** the whole hold API from `explorer.gd` and the disabled bud block from `meadow.gd`; `tools/qa/qa_280_stills.gd` removed. **Not done:** the market still (desktop never free — `qa_276_market.gd` not run) and **build 11.57, because the suite on this tree (`build/qa/283-suite`) had not finished at the stop**. 282's green suite (71 / 3,252 / 0 / exit 0) belongs to commit `449a43d`. **Next action, exactly:** finish `build/qa/283-suite`; if it reads 71 / 3,252 / 0 / exit 0, cut 11.57 with the 11.56 seal (stamp, pack to `godot/build/windows-11.57-final/`, `SHA256SUMS`, 18 of 18 in place and from a fresh extraction, nine stills from the packed tree), and take the market still with `tools/qa/qa_276_market.gd`. **Do not point the aim ray at the camera before raising the chase view past 1.094 rad.**

Updated: 14 December 2026 (282). **The handover veil is cleared: the two stalls stay when the veil and its sweep are switched off, so the veil is not the owner.** Switch `STARLIGHT_QA_NO_HANDOVER_VEIL=1`, four-traced-run ABBA in `docs/qa/282-handover-veil.md`. No build, version still `godot-alpha.11.56`.

**282 — what happened.** Added the QA switch at the top of `_warm_hidden_views()` in `meadow.gd` (prints `VEIL282 on/off`). **A (veil on), clean run a3:** bud **999.5 ms**, ring **986.6 ms**, veil 2,267, control 6,046, pass 47 / fail 0. **B (veil off), b2:** bud **1,020.9 ms**, ring **1,000.0 ms**, veil **5 ms**, control 3,796, pass 47 / fail 0; b1 bud **3,087.2 ms** (worse). **The stalls survive the veil being off, so the veil does not own them and Job 2 does not apply.** Side fact worth a later look: the sweep costs ~2.3 s of handover and buys nothing on these two frames. **Stills:** `282-01-meadow-start` and `282-02-reveal-bud` accepted (opened and confirmed); **`282-03-market` is the wrong place — an empty field**, the 274 failure again (`TRAVEL282` never printed), not accepted. **Suite:** started on this tree (`build/qa/282-suite`), result recorded in `docs/qa/282-handover-veil.md`. **Numbers:** bud 999.5–1,020.9 ms, ring 986.6–1,000.0 ms, worst first-60-s frame 999.5–1,220 ms, `physical_carry` < 100 ms, `beat_gate_pass` 22.2 ms / 1 bar untouched. **Targets not raised; both stalls remain uncovered known limits.** **Next action:** re-take the market still with `tools/qa/qa_276_market.gd` (the probe that worked) and finish the suite if it did not finish; do not touch the handover path.

Updated: 14 December 2026 (281). **The bud hold is withdrawn** (the stall is clock-driven, so a distance gate opens at the wrong moment), the clock probe is written but **not wired**, and **the five clean runs, the stills and the suite are still not delivered**. No build, version still `godot-alpha.11.56`.

**281 — what happened.** Withdrew the bud hold from `meadow.gd` (`if false and …` with the reason at the line), left `begin_hold` in `explorer.gd` unused, left `docs/qa/280-hitches.md` as it was and added the dated note in `docs/qa/281-clock.md`. Wrote `world/qa_clock.gd` to print every one-shot event of the first 45 s (`SceneTree.node_added`, every `hud.say` line, opening-quest signals). **The probe was its own worst enemy:** printing 1,870 events while the frame runs turned the ~1,000 ms stall into **2,365 / 2,428 ms** and the veil into **3,150 / 3,159 / 4,856 ms**; the buffered version parses but its single run returned `pass=0, veil=-1` with no `CLOCK281` line, so it is **not wired** and is kept for the next piece to prove. **My own mistake:** two route jobs overlapped (I stopped a job's shell but its loop had already started the next run), which is the source of the disturbed readings. **What the disturbed runs still show:** stalls at 33.9 / 37.9, 36.4 / 40.5 and 37.2 / 41.4 s while the walk moved by tens of seconds — the clock signature holds. **Not delivered:** five clean runs, any event named within 0.3 s, the three stills, the suite. **Next action, exactly:** buffer the probe (never print inside the frame), print the authored `opening_timeline.gd` cinematic times beside the stalls, run one clean route, then the five, then the stills, then the suite. `tools/qa/qa_280_stills.gd` needs its bud-hold shot removed before it runs because the hold is gone.

Updated: 14 December 2026 (280). **The hitch chase is closed.** The tree is back to 277's shape (one bud hold, 5.2 m, 1.2 s, self-ending), the ring hold is deleted, and both hitches are written down as known limits in `docs/qa/280-hitches.md`. **Five route runs, one at a time, offsets 0/20/45/0/30 s: 0 of 5 covered.** The suite was started on this tree and did not finish before the stop; the stills were not taken. No build, version still `godot-alpha.11.56`.

**280 — what happened.** Restored 277 exactly: removed 279's `hold_release` signal and `_release_reveal`, removed the ring hold and its gate, kept 278's probe (off unless `STARLIGHT_QA_RING_PROBE=1`). **The five runs:** r1 hold 33.36→35.97 s with the bud stall at **36.13 s (982.3 ms)** — outside by 0.16 s — veil 1,902, **pass 47 / fail 0**; r2 hold 61.70→64.90 with the stall at 35.44 s, veil **2,556** (over ceiling), pass 46 / fail 1; r3 hold 62.17→65.23, stall 34.71 s, veil 2,351, **pass 47 / fail 0**; r4 hold 63.16→66.28, stall 35.33 s, veil **2,688**, pass 46 / fail 1; r5 hold 62.05→65.19, stall 35.25 s, veil 2,449, **pass 47 / fail 0**. **The walk reached 5.2 m of the bud at ~62 s in four of five runs and at 33.36 s in the first** — that gap is why the cover does not hold, and it is the single thing a future piece would have to understand. **Numbers:** bud frame **982.3–1,054.1 ms**, ring frame **974.7–1,222.2 ms**, worst first-60-s frame **1,222.2 ms**; `physical_carry` < 100 ms; `beat_gate_pass` 22.2 ms / 1 bar untouched. **Targets not met and not raised. Covered is not fixed — and 280 did not cover it.** **Not done:** the suite did not finish (`build/qa/280-suite`, started, no summary) and no still was taken. **Next action, exactly:** run `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/<fresh>` to the end on this tree, then the five stills with `tools/qa/qa_280_stills.gd`, then cut build 11.57. Do not touch the bud trigger: it is closed.

Updated: 14 December 2026 (279). **The hold now owns its beat's reveal, but the covering does not hold: in the one clean run both stalls landed outside both holds (36.31 s vs hold 44.03 s; 40.34 s vs hold 80.05 s). Route restored to pass 47 / fail 0, veil 2,445 ms. No stills, no suite.**

**279 — what happened.** Built `signal hold_release(beat)` on the explorer, fired **0.45 s into the hold** (`HOLD279 release beat=… at=…`), and `_release_reveal()` in `meadow.gd` (`HOLD279 reveal beat=… at_ms=…`) which shows the ring for the ring beat. **The bud has no visibility of its own to release** — it is built into the world and its light belongs to the opening quest — so the bud's "release" is the shot, stated plainly and not sold as a fix. **Mistake made and reverted:** removing the `solved` gate also removed the `hold_ring_done` guard, so the ring hold reopened on every step (**hundreds** of begins, route past 128 s, bud hold at 57.58 s); reverted to 277's gate and 5.2 m. **Five-run proof not delivered:** the runs overlapped the revert run on one desktop (veil 5,241, control 9,031, frames 3,099/3,880); stopped the job and killed the leftover QA processes. **One clean run `build/qa/279/final`:** **pass 47 / fail 0**, veil **2,445 ms**, control 6,228, exactly **2** holds — bud hold 44.03→47.24 s with stall **36.31 s / 1,059.0 ms**, ring hold 80.05→81.21 s with stall **40.34 s / 1,017.0 ms**. **Covered is not fixed — and here not even covered.** `physical_carry` < 100 ms; `beat_gate_pass` 22.2 ms / 1 bar untouched. **No stills, no suite.** **Next action, exactly:** print the child→bud distance every 0.5 s from `explorer.active` (the ring probe in `meadow.gd` is the pattern) and put 277's run and 279's run on the same page — the trigger reads distance, so a 10 s shift means the walk pace or the walk's start moved. Radius stays at 5.2 / 7.0 until that curve exists. Detail `docs/qa/279-hold-owns-reveal.md`.

Updated: 14 December 2026 (278). **The ring gate was measured, not guessed: `lesson.solved` is false on every step of the replay's walk. Two alternative gates were tried and both were reverted because they cost the route its timing. The ring beat still fires late; the bud covering is timing-dependent.** No build, version still `godot-alpha.11.56`.

**278 — what happened.** **Job 1, the probe (`STARLIGHT_QA_RING_PROBE=1`, proven by `HOLD277 probe=on`):** on every step of the replay's approach the log reads `solved=false`, `lessons=1`, `solved_count=0`, `fired=false` — the board is marked solved only after the round the player is walking into, so 277's gate could never fire on time. **Gate A, keying on every approach (4.5 m, re-armed at 6.5 m):** it fires inside the *first* lesson too — control **8,092 ms**, veil **4,304 ms** (over 2,500), route **pass 46 / fail 1**. **Gate B, keying on the second visit:** the run moved as a whole — bud hold opens **44.74 s** against a stall at **36.21 s** (outside it), veil **2,686 ms** (over ceiling), **pass 46 / fail 1**. **Both reverted**; the tree carries 277's gate exactly, plus a probe that is off unless asked for. **Honest result:** the bud covering held 3/3 in 277 but **missed in both of this piece's disturbed runs** (holds at 60.97 / 44.74 s against stalls at 38.75 / 36.21 s), so the covering is **timing-dependent** and is not claimed as reliable. Bud **1,021.9 / 1,003.2 ms**, ring **1,013.2 / 989.4 ms**, worst first-60-s frame ~1,022 ms — **targets not met, not raised**; `physical_carry` < 100 ms; `beat_gate_pass` 22.2 ms / 1 bar untouched. **Suite `build/qa/278-suite` started on the reverted tree and had not finished at the stop — no claim on it.** **Stills not taken.** **Next action, exactly:** with the probe on, print the **replay ring's own `global_position`** and the child's distance to it during the replay walk (`lesson.practice_ring` exists once the board is solved), then gate the beat on ring visibility + distance to the ring. One probe run decides it. Detail `docs/qa/278-ring-beat.md`.

Updated: 14 December 2026 (277). **The reveal is now an authored hold: the golden bud stalls fall inside it three runs out of three. The practice-ring beat exists but fires late, so its stall is not covered yet.** No build, version still `godot-alpha.11.56`.

**277 — what was built (in the game, not behind a switch).** `player/explorer.gd`: `begin_hold(seconds, target, beat)` brings the child to rest, settles the camera on the beat's own point and skips the whole movement block; the hold ends by itself, on a **new** movement press, on jump, or at a **4 s wall-clock cap**, so it can never trap anyone. `world/meadow.gd`: `_reveal_holds()` starts the two beats — golden bud within 5.2 m of the sunbeam root, practice ring within 7.0 m of a solved board. Both print `HOLD277 begin/end`. No speed, jump, glide, camera limit, stand, bud or ring was touched.

**Timing, three traced runs at 1920x1080.** Bud: hold 33.68→36.32, 33.80→36.43, 33.63→36.23 s against stalls at **1,003.5 / 994.4 / 994.4 ms** at 35.23, 35.51, 35.52 s — **covered 3/3**, with the hold beginning 1.6–1.9 s before the frame and ending 0.7–0.9 s after it. **Ring: not covered.** `HOLD277 begin beat=practice-ring` fires at **68.88 / 68.68 s** while the ring stall is at **39.49 (971.0) / 39.53 (980.7)**; widening the trigger 5.0→7.0 m did not move it, so the failing condition is `lesson.solved` at the replay, not distance. **Covered is not fixed:** bud still ~1,000 ms and ring ~980 ms, targets **not met**. Veils **1,916 / 1,981 / 2,038 ms** (under 2,500); `beat_gate_pass` untouched. **The hold adds no cost:** frames during it read 6.7–8.5 ms and no frame at its end crossed 100 ms. **Suite started on this tree (`build/qa/277-suite`) and had not finished at the stop — check its `suite-summary.txt` before trusting anything.** **Stills not re-taken:** the nine from 274/276 stand; the two hold stills do not exist. **Next action, exactly:** print `HOLD277 probe` each physics step within 12 m of the ring with `lesson.solved`, the lesson id and the distance, then key the trigger on the condition that is true at 39.5 s (the route is replaying a solved board there, so its `solved` flag is presumably set after the practice starts, not before). Then re-take the stills, including one still inside each hold, and finish the suite. Detail `docs/qa/277-reveal-hold.md`.

Updated: 14 December 2026 (276). **The tail is split: the draw costs 8.7 ms, the swap 1.9 ms, and 1,008.7 ms sits between them. Seven pieces of measurement have named nobody, and I propose no more measurement — the next piece makes the design call. The stills are now complete.** No build, version still `godot-alpha.11.56`.

**276 — what happened.** **Job 1, the tail split:** `RenderingServer.frame_pre_draw` / `frame_post_draw` stamp three spans on every stalled frame. t1, 1920x1080, veil **2,133**: bud **1,011.4 ms** with `tail_render` **8.7**, `tail_swap` **1.9**, `tail_left` **1,008.7**, `setup` 0.58, `brk_head` 1.1, `brk_tail` 1,009.4; ring **983.8 ms** with `tail_render` **8.3**, `tail_swap` **2.3**, `tail_left` **981.0**. A third frame read **206.1 ms** with the same shape. **The second is neither the draw nor the swap**; it is in the engine's own span between the last script step of one frame and the first of the next. **Job 2, stills: closed.** `build/qa/276/market/276-01-market.png`, **583,839 bytes**, opened — pennants overhead, the lamp, stalls with awnings and goods, the child walking between them. The market is not a zone: it is the meadow's square around `MARKET_LAMP=(6.9, 0.0, 4.4)`, printed by `PLACES191`. **Job 3, shader ruled out three ways:** submission is 8.7 ms; **every run reports `cache_godot_before=48`**, so the cache was already warm and the stall repeats anyway; the `--single-threaded-scene` run (veil **2,247**) still reads **997.8 / 988.3 ms**. `vmem_delta=0.00`, `draw_delta` 0 or −1 on every stalled frame. **Job 4, WPR could not run:** `wpr.exe` fails `-start CPU` without administrator rights ("Failed to enable the policy to profile system performance") and there is **no `xperf.exe` or `wpaexporter.exe`** on the machine to read a trace, so no ETL was produced and `build/qa/276-wpr/` is empty.

**Decision point reached.** After seven pieces, every monitor this engine has is exhausted and the numbers say: all of both stalls is in the engine's frame span between script steps; draw 8.7 ms and swap 1.9 ms are not it; CPU about 1.2 cores; disk silent; nothing created, drawn or compiled; same on Vulkan, OpenGL and D3D12; single-threaded scene processing changes nothing. **I am proposing no more measurement.** The next piece takes the design call already written in `docs/qa/267-first-look.md` §6 — cover the two stalls with an authored beat so the second reads as intent — and moves on to the queue. Targets stay as they are and are **not met**.

Updated: 14 December 2026 (275). **The bracket puts every millisecond of both stalls inside the engine's own frame tail — our scripts run 1.3 ms — and the disk is completely silent through both. Nothing shipped.** No build, version still `godot-alpha.11.56`.

**275 — what happened.** **Job 1, the bracket:** two nodes at `process_priority` **−1000** and **+1000** bracket every script step. Bud frame **1,008.0 ms**: `brk_head_ms` **1.3** (all our scripts), `brk_tail_ms` **1,006.1** (engine's frame tail), `mon_phys` 300.14, `mon_proc` 434.71, `unaccounted_ms` **272.1**. Ring frame **985.2 ms**: `brk_head` 1.3, **`brk_tail` 983.4**, `mon_phys` 2.48, `mon_proc` 19.49, `unaccounted` **962.3**. **Both seconds are after every script step has returned.** **Job 2, the disk:** `qa_275_io.ps1` samples `ReadTransferCount`/`ReadOperationCount` every 250 ms — **0 bytes and 0 read operations in both stalled seconds and in the two seconds before**, no burst, no blocking read. **Job 3, plain disk: not completed** — `robocopy` returned exit 16 twice and the `cp -r` fallback stopped at 189 MB with `project.godot` missing; no stall time from `C:\` is reported, and the zero-read result already removes most of the reason for it. Veil **2,060 ms** (under 2,500), pass 47 / fail 0. **Nothing shipped, no ABBA pairs** — the only code changes are QA-only (two bracket nodes, two trace columns, the I/O sampler). **Stills: 274's report was wrong — the run took fifteen images.** Opened: `274-01-meadow-start` 725,046 and `274-02-reveal-bud` 701,079 are both real (the reveal is the authored stand, not foliage); `274-03-market` 226,602 is real but an **empty field** — the 265 camera is not in the market; six group pairs (FunPass 131 meshes, meadow-curios 84, unnamed 55, meadow-color 46, meadow-friends 28, IslandHour 25) at 723,670–729,144 bytes. **Remaining stills fault is the market camera only**: stand 6 m from `market_lamp=(6.9, 0.0, 4.4)` (printed by `PLACES191`), at eye height, like the meadow shot. **Next action:** attach an external profiler to the process while it stalls — **Windows Performance Recorder + WPA** first (free, no build), Tracy only if a custom Godot is acceptable — and read the ~1 s frames by function name. Detail `docs/qa/275-disk-and-bracket.md`.

Updated: 14 December 2026 (274). **The physics phase is 292 ms with one 3D body and one collision pair, and our only GDScript physics step takes at most 10.2 ms of it. The ring frame counts nothing at all and this build has no monitor for the present. Nothing shipped.** No build, version still `godot-alpha.11.56`.

**274 — what happened.** **Job 1, physics attributed:** `world/meadow.gd` holds the only `_physics_process` in `world/`. A QA stamp (`STARLIGHT_QA_PHYS_WATCH=1`, off in play, proven in the log by `PHYS274 watch=on`) prints every call over 5 ms. One traced route run at 1920x1080: bud frame **1,003.8 ms** at 35.36 s with `mon_phys` **291.78**, `mon_proc` **428.79**, `idle_gap_ms` **1,001.1**, `idle_in_ms` 2.84 — and the **largest meadow physics call is 10.2 ms**. `physobj=1 pairs=1` on that frame. **So the 292 ms physics phase is neither our step nor many bodies nor many pairs.** **Job 2:** with one body and one pair there is **no shape to name** — no trimesh, box or area can cost 292 ms without more than one pair, and no file is named because the numbers do not point at one. **Job 3, the ring frame:** 986.8 ms with `mon_phys` **2.29**, `mon_proc` **17.74**, `mon_nav` 0.00, frame setup 0.54–1.05 ms, draws 791, watchdog 238 ticks / gap 11.7 ms. **Nothing is counted**: the main thread is inside the engine's C++ frame, and **`TIME_AUDIO_PROCESS` does not exist in this build** (parse error), nor does any `TIME_PRESENT`/swap timer, so no monitor can be printed for it. **Veil 2,222 ms** (under 2,500), route pass 47 / fail 0. **Nothing shipped, no ABBA.** **Stills: fifth piece owed, nothing delivered.** The probe fixed both known faults — stand at 267's `(3.8, y=-0.49, z=7.8)` instead of 272's y/z swap, and a zone-arrival wait with a printed 30 s timeout — but it **never reached its first shot** (nine minutes, no `SHOT274`, no `TRAVEL274`, no `FAIL:`); stopped at the 20-minute timebox. **Next action, exactly:** add a node with `process_priority = -1000` and `physics_process_priority = -1000` that stamps the start and end of a whole main-loop iteration, plus a second node at `+1000` to bracket the span between the last script step and the first of the next frame. The difference from `idle_in + mon_phys + mon_proc` measures the engine's own C++ frame by subtraction — the first reading that does not need a monitor this build lacks. Detail `docs/qa/274-physics-owner.md`.

Updated: 14 December 2026 (273). **The CPU stays at about 1.2 cores through both stalls — no collapse, no spike — and on the bud frame the engine itself counts 385–411 ms of process and 242–286 ms of physics of the 1,011 ms. Nothing shipped.** No build, version still `godot-alpha.11.56`.

**273 — what happened.** **Job 1, CPU from outside:** `tools/qa/windows/qa_273_cpu.ps1` samples `TotalProcessorTime` every 250 ms; the game prints `WATCHDOG started … unix_ms=` so the two clocks line up. Means: **158.7 % → 116.4 %** for the bud stall's second and **154.4 % → 118.2 %** for the ring's. **No collapse and no spike: the process is not waiting idle.** **Job 2, stamps:** `idle_in_ms` is **0.87–0.97** on every stall, so our own `_process` costs under a millisecond; the second sits in `idle_gap_ms` **1,010.9 / 982.9 / 999.6 / 978.3**. On the bud frame the engine's own counters read **`mon_proc` 411.06 / 384.57 ms and `mon_phys` 286.36 / 242.27 ms** (two runs) with `script` 1.6–1.8 ms — **real work in the process and physics phases, not GDScript**. On the ring frame they read **2.4–2.6 ms physics, 11.4–13.0 ms process** while 978 ms passed, so **the two stalls are different shapes**. Navigation is 0.00–0.01 ms everywhere. **Job 3:** `--disable-vsync` changes nothing (**1,000.4 / 979.3 ms**, veil 1,940); audio has been `--audio-driver Dummy` in every run already; **Godot 4.7.2 has no physics-interpolation command-line switch**, so that exclusion **was not tested and is not claimed**. **No owner named, nothing shipped, no ABBA pairs.** **Next action, exactly:** attribute the ~250–286 ms physics step to a node — stamp `OS.get_ticks_usec()` inside every `_physics_process` (island runtime and child) and print `PHYSICS_3D_ACTIVE_OBJECTS` and `PHYSICS_3D_COLLISION_PAIRS` on the stall frame; a step that spends 280 ms is either many bodies or one expensive shape query. **Stills: not taken this piece** — six route runs and the CPU sampler held the machine. Still owed: three standard (reveal eye must move out of the foliage) and six group pairs (market travel must wait on zone arrival, not a frame count). Detail `docs/qa/273-cpu-sample.md`.

Updated: 14 December 2026 (272). **The process lives and the main loop is what blocks: a watchdog thread never loses more than 12.1 ms across either stall, and the freeze happens on Vulkan, OpenGL and D3D12 alike. Nothing shipped.** No build, version still `godot-alpha.11.56`.

**272 — what happened.** **Job 1, the watchdog:** a `Thread` starts with the trace, records `Time.get_ticks_usec()` into memory under a mutex every 10 ms, and stops with the trace. The `WIDE` line now prints `wd_ticks`, `wd_gap_ms`, `wd_gap_at` and `frames_drawn`. Three route runs at 1920x1080: stalls **1,007.7 / 989.7 / 996.6 ms** at ~35.3–36.2 s and **968.3 / 976.4 / 980.9 ms** at ~39.3–40.2 s, and in every window **237 ticks, largest gap 11.5–12.1 ms**. **So the whole process was not stopped — the main loop alone was blocked.** `script` reads 1.5–1.9 ms, so the block is in a span `TIME_PROCESS` does not count. **Job 2, the driver:** the same two blocks on **OpenGL compatibility** (`--rendering-driver opengl3 --rendering-method gl_compatibility`: 1,206.6 / 970.7, veil 1,934) and **Direct3D 12** (`--rendering-driver d3d12`: 1,006.9 / 990.8, veil 2,214), beside Vulkan's 1,941 / 2,147 / 2,235 — every veil under 2,500. Switches are command-line only, off in play, and printed in each run's `extra='…'`. **The freeze follows the game, not the driver.** **Job 3, stills:** the probe now prints `save_png`'s result and byte size and checks the cover is gone. `272-01-meadow-start.png` **725,131 bytes**, opened — a real meadow still. `272-02-reveal-bud.png` 82,291 bytes — saved, but the camera is **inside foliage**, unusable. The market shot and the **six group pairs were not taken**: travel to the market never arrived inside the 900-frame wait and the run was stopped after nine minutes. That is **one of three standard stills and none of the six pairs**. **Next action, exactly:** stamp `Time.get_ticks_usec()` at entry and exit of `_physics_process` and of `_process`, print the entry gap and the exit gap on the stall frame beside `TIME_PHYSICS_PROCESS` and `TIME_PROCESS`. That separates physics step, idle step and the span between them in one run. Also move the reveal still camera out of the foliage and give the market travel its own wait with a printed timeout. Detail `docs/qa/272-freeze-owner.md`.

Updated: 14 December 2026 (271). **The ~1 s is not a wait we wrote: the frame loop produces no frames for about a second, twice. Nothing named, nothing shipped. Stills still not delivered, third miss.** No build, version still `godot-alpha.11.56`.

**271 — what happened.** **Search (no run needed):** no 1 s timer, `OS.delay`, `Mutex` or `wait_to_finish` in `island_runtime.gd`, `meadow.gd`, `lesson_station.gd` or `hud.gd`; the only two `create_timer` calls are `meadow.gd:1233` (caption hold) and `meadow.gd:3220` (4.2 s Honey nest). **New reading of the existing trace:** `TRACE_MISMATCH at=36.196 delta_ms=11.1 wall_ms=2454.6` and `at=40.179 delta_ms=10.6 wall_ms=975.4`, and the frame trace has **no rows** across the stall (`39.204 → 40.180 = 0.976 s`). So the engine produced **no frame at all for ~1 s** twice — a freeze of the frame loop, not a slow frame. **Save ruled out from the logs** (14 `save.write` marks at **1.3–4.8 ms**, including a 565 ms frame whose save took 2.4 ms), so the three-on/three-off `STARLIGHT_QA_NO_SAVE=1` batch was **not run** and the switch is **not written** — that is my decision and it saved 27 minutes. **Cover ruled out:** the `STARLIGHT_QA_REVEAL_ALL_VISIBLE=1` run still freezes **1,022.5** (36.25 s) and **978.4** (40.24 s), unchanged from 984.7–1,014.9 / 973.9–976.1; but the variable was set in the shell, the summary prints `env=''`, so **the run does not prove the switch arrived**, and its **veil read 2,707 ms — over the 2,500 ceiling**, so it failed the handoff check (`fail=1`). **Stills: attempted twice, nothing delivered.** Attempt 1 shot the opening cover (a 7,282-byte black frame with the star, ×2 — I opened one). Attempt 2 waited for control, printed the meadow `(2.69, 2.50, 33.08)` and reveal `(6.49, 10.42, 2.58)` cameras, saved **no image**, and ended `SCENARIOS PASSED` after the second shot. The capture path is what fails, not the camera. **Next action, exactly:** a `Thread` started at boot that appends `Time.get_ticks_usec()` to a file every 10 ms — if it also loses ~1 s at 36 s and 40 s the **whole process** was stopped; if it keeps ticking, the **main loop alone** was blocked and the search moves inside the frame. Print `Engine.get_frames_drawn()` either side of the stall in the same run. Also fix the stills probe to print the result of `image.save_png()` beside each shot, as `qa_176_stills.gd` does. Detail `docs/qa/271-wait-owner.md`.

Updated: 14 December 2026 (270). **The trace rules out every measurable candidate on the reveal stall and names none. Two ~1,000 ms frames, twice, at a fixed point; halving the resolution does not change them. Nothing shipped.** No build, version still `godot-alpha.11.56`.

**270 — what happened.** `TRACE_SLOW` gained a widened line, `WIDE`: every frame over 100 ms prints the clock, the frame before and after, `draw_delta`, `vmem_delta`, `node_delta`, `res_delta`, frame setup, `caption`/`caption_prev`, `say_ms` (new: `hud.last_say_ms`), the voice clip and its playing/paused state, the card, the timer, the stage and its marks. Godot 4.7.2 exposes **no** pipeline-compilation monitor (checked: neither `RENDER_PIPELINE_COMPILATIONS_CANVAS` nor `..._SKETCH` exists), so a compile can only be inferred from memory and setup time. **Three traced route runs at 1920x1080:** each has exactly **two** frames over 100 ms, the same two events every time — bud 35.3–36.2 s (**1,014.9 / 988.5 / 984.7**), ring 39.3–40.2 s (**976.1 / 973.9 / 976.1**), with 9–12 ms before and 23–27 ms after. **On those frames nothing is created or changed:** `res_delta=0`, `node_delta=0`, `vmem_delta=0.00`, `draw_delta` 0 or −1, script 1.4–1.9 ms, setup 0.54–1.05 ms, caption unchanged (11/11, 78/78), `say_ms` 0.02–0.31, voice unchanged. **Lazy resource and shader compile are ruled out.** **Resolution is ruled out:** at 1280x720 the same two events read **1,022.6** and **1,014.3 ms**. The shape is a **fixed ~1,000 ms wait, twice, four seconds apart** — the trace names the shape and rules out every candidate it can measure, but **it does not name an owner, so nothing was shipped and there are no ABBA pairs.** The probe's 7.6 s event was not measured with these fields, so it is **not claimed** to be the same event. **Suite on this tree:** 71 entries, 3,252 `PASS:`, 0 `FAIL:`, exit 0, SUITE PASSED (`build/qa/269-suite`; started on `f30eb0d` and finished after print-only edits, so its summary says `tree=dirty`). **Numbers:** veil 2,430 / 2,268 / 2,256 ms (under 2,500), `physical_carry` 19.4 ms, route pass 47 / fail 0, `beat_gate_pass` false, `beat_max_ms` 145.6. **Found on the way:** the route's own stage timer reads bud 145.6 / ring 131.0 ms on the same stages, so the ~1 s wait sits **outside the stage's measured window** — more reason to stamp marks before naming an owner. **Next action, exactly:** add `QaFirstFive.mark` stamps around the cover lift, the camera move, the zone build and **the save write** (the only in-frame candidate that leaves resources, nodes and video memory untouched), then run once with `STARLIGHT_QA_REVEAL_ALL_VISIBLE=1` to see whether the two stalls belong to the cover's path. **Not done:** stills (three standard + six reveal groups) — the suite held the machine 40 minutes and the four route runs took the rest. Detail `docs/qa/270-trace-owner.md`.

Updated: 14 December 2026 (269). **The line is not the owner: with the voice skipped and no caption change the stationary frame still reads 815–942 ms, and the route's reveal frame carries no line and no voice. The runner can now pass a switch and prove it.** No build, version still `godot-alpha.11.56`.

**269 — what happened.** **Plumbing first, because 268 lost an experiment to it:** `qa.ps1` takes `-Env KEY=VALUE`, sets it before any child starts and echoes `env  KEY=VALUE`; `tools/qa/qa_269_env.gd` prints `ENV269 NO_VOICE='1'` from inside Godot and passes. **The split:** two switches in `world/meadow.gd`, off in play — `STARLIGHT_QA_NO_VOICE=1` skips the voice stream and keeps the caption, `STARLIGHT_QA_CAPTION_TEXT_ONLY=1` keeps the voice and lays out eight characters. Six probe runs: voice on **902 / 849 / 928 ms** with a line landing (caption 60 → 41), voice off **847 / 942 / 815 ms** with no line at all — **inside the 77 ms noise of each other**. **Neither the voice nor the caption owns it.** Also excluded: the pause length (0.2 s → 9 ms, 1.0 s → 10 ms in the same run that later reads 815 ms), the card (`card=false`), audio mixing (Dummy driver everywhere). The expensive frame appears **once, about 7.6 s into the probe**, and a 6 s watch that ends at 6 s prints nothing over 60 ms: it is a one-off event at a particular time, not a per-pause or per-line cost. **The route:** `TRACE_SLOW` now prints `caption_prev`, `voice` and `card`; the reveal frame reads `caption=11 caption_prev=11 voice=- card=true` at **1,042.4 ms**, so **no line lands on it** and the route's second is not a line either. **The trace still does not name the route's cost** — said plainly, not guessed. **Nothing shipped to the game.** **Next action, exactly:** one route run with a timed watch across the reveal — every frame over 100 ms for 20 s around it, with the clock, `caption_prev`, `voice`, `card`, draws and stage. The probe's expensive frame is a one-off the 6 s watch missed; a watch that spans the moment is the cheapest way to see whether both are the same event. **Not done:** ABBA pairs (nothing shipped), stills. Detail `docs/qa/269-caption-owner.md`.

Updated: 14 December 2026 (268). **The stationary 650–800 ms frame is the frame a narration line lands on; warming the caption sizes did not fix it and cost 242 ms of veil, so nothing shipped.** No build, version still `godot-alpha.11.56`.

**268 — what happened.** 267's probe, extended to print the caption state beside every frame time: the frame **0.4 s after a pause** reads **680 / 726 / 649 ms** in three runs and the only thing that changes on it is the caption — text **60 → 41 characters**, timer **4.33 → 0.79 s**. Every other frame is 7–13 ms and a 6 s watch prints nothing over 60 ms. **The name suggested a fix and the fix failed:** the HUD warms glyphs at `16, 17, 19, 20, 26` while `CAPTION_FONT_SIZES` is `[22, 27, 33]`, so 27 and 33 were never warmed; adding them, and a `33` to the veil's caption pass, made the stationary frame **809 ms** and the veil **2,742 ms (242 over the ceiling)**. **Reverted — no game change in this piece.** **What is left inside "a line arrives":** the caption label's text layout or the voice stream's first load and decode. The card is not drawn (`card=false`), audio mixing is out (`--audio-driver Dummy` everywhere), and there is no voice-only switch, so the probe cannot split those two. My own `-Env` attempt to run with `STARLIGHT_QA_NO_CAPTION=1` was rejected — `qa.ps1` has no such parameter — and that run executed with captions on; the note records it. **The route's reveal frame does not match:** `caption=11` there, not a fresh line, so "a line arrives" explains the probe's stationary frame and **not** the walk's second. **Next action, exactly:** add a switch that skips only the voice stream and keeps the caption, run this probe with it, then the route. One switch, two runs, and it splits the last two candidates. **Not done:** ABBA pairs (nothing shipped), stills. Detail `docs/qa/268-state-owner.md`.

Updated: 14 December 2026 (267). **The reveal's second is not the view: a probe camera on the same spot at the same moment draws it for 8 ms. It belongs to something the child's walk brings.** No build, version still `godot-alpha.11.56`. Known limit: the 1152x648 entry veil is 2,654–2,724 ms on the composited-window path, not our code.

**267 — what happened.** New probe `tools/qa/qa_267_first_look.gd` puts a body on the route's own second-pass stand `(3.8, 7.8)`, aims it at the golden bud `(0.0, 16.1, 4.0)` two seconds after control, and times the frames: first look **8 / 9 / 8 ms** (three runs), after a `_travel("meadow")` rebuild **70 / 9 / 8**, after 15 s standing in the rebuilt world **69 / 8**. The child's arrival at that same view costs **987–1,015 ms** (266). So the cost is not the view, not the rebuilt world and not elapsed time — it is something the walk produces: pickups taken, a lesson solved, a ring lit, lines spoken, a save written. **Every geometry theory is dead**: ten pieces cut geometry out of that frame and none of it moved. A 20 s stationary watch printed no frame over 100 ms, but the frame 0.4 s after a pause reads **649–653 ms** in three runs of three — a stationary expensive frame with no new view, which is the shape of a voice or caption hand-off. **Job 2 (visible from the start) was not run:** §1 removes its premise, since a first look at those groups' view is 8 ms; the switch `STARLIGHT_QA_REVEAL_ALL_VISIBLE=1` (`island_runtime._qa_reveal_all()`, off in play) is in the tree for a later run. **Nothing shipped to the game.** **Next action:** bisect the walk's state, not the renderer — take one thing the walk does before the bud (the save write, the lesson's completion effects, the practice ring, the voice hand-off) and undo it in a probe, then read the same 8 ms moment. The 650 ms pause frame is the cheapest way in. Detail `docs/qa/267-first-look.md`.

Updated: 14 December 2026 (266). **No reveal group owns the second: hiding any one of the six costs 17–28 ms whether it is 226 meshes or 12, and objects, draws, groups and identical materials are all measured dead. The cost is a first-use every reveal frame pays. No build, version still `godot-alpha.11.56`.**

**266 — what happened.** Two switches, both off in play: `STARLIGHT_QA_HIDE_GROUP=<name>` (`island_runtime._qa_hide_group()`) hides one direct child of the zone runtime for a whole run, and `STARLIGHT_QA_SHARE_MATERIALS=1` (`Scenery.material()`) gives every prop with the same colour and glow one material. **The bisect, one group per run, 1920x1080 traced, load 2.0–2.3 %, 47/0 in all eight:** bud **1,015.1** (base1) and **1,003.2** (base2); hiding `FunPass` **987.3** (226 meshes, −115 draws and −32,700 prims), `meadow-curios` **988.7**, `meadow-friends` **993.0**, `IslandHour` **997.8**, `meadow-color` **994.1**, `@Node3D@2598` **986.7** (12 meshes). Every group buys **17–28 ms** whatever its size, so the cost is **not per object and not per draw**; 264's 3 ms per object is dead. **Material test:** sharing identical materials gave **999.9** against **996.3** off — dead too. **What the shape says:** a first use paid once on the frame, the same shape 257 measured at the veil (first wide draw **1,386 ms on 29 draw calls**). **1152x648: not ours.** The canvas is drawn at scale 1.0 at 1152 and 1.64 at 1920, so our 2D stages do less work in the smaller window, and the HUD stage reads the same 43–61 ms at both sizes; the ~450–500 ms is on the swap-chain side, as 258 found. Treat 1152 as a known limit and do not spend more on it. **Next action:** the naming probe — a free camera on the bud view at t≈2 s inside a probe, timed. If that frame is also ~1 s the cost is "this view has never been drawn"; if it is cheap there, the cost belongs to the walk's own resource state. Then the fix follows from which one it is, and the two candidate fixes are `RenderingServer` precompile of whatever the probe names, or a cheaper material for it. **Suite `266-suite` on `27d6976`, tree clean:** **71 entries, 3,252 pass-lines, 0 fail, exit 0, SUITE PASSED**. **Not done:** the stills of the six groups, the naming probe, the four ABBA pairs (266 shipped no fix, so there was no side to pair). Detail `docs/qa/266-reveal-cost.md`.

Updated: 14 December 2026 (265). **The reveal props are already made before the reveal; what the reveal pays is their first draw, and that cannot be bought early on this renderer. Cutting 50 objects from two of the six groups moved the stall by nothing measurable. No build, version still `godot-alpha.11.56`, sealed 11.56 untouched.**

**265 — what happened.** The brief's plan (build the props early, pay their first draw early, spread it over frames) was tested step by step. **Step 1 has nothing to move:** all six groups are built at island runtime and sit in the world until the camera first looks at them; the Meadow's whole reveal set costs **48 ms to make** (`GROUP265 build=fun_pass 33 ms, curios 10, friends 2–3, island_hour 1–2`). **Step 2 does not fit:** a first draw needs a camera, the child's camera would flash, the entry veil has **~300 ms** free of its 2,500, and a second off-screen `SubViewport` costs **792 ms for six objects and 1,998 ms at its worst** (264's probe, repeated). **Step 3 cannot pace a fixed cost,** so no half pre-make was shipped. **The accepted fallback shipped:** curios and friends batch in every zone (not only the Cove), so **70 → 20** and **22 → 17** meshes; pads, pots, puffs and pickups batch inside themselves; a pickup's stretch moved from its node into its mesh so its orb and ring can batch (`Scenery.orb_y`). Same art, fewer objects. **Measured ABBA, 1920x1080 traced, load 1.9–2.3 %:** carry **19.7 / 21.5 / 23.7 / 22.1 ms**, bud **1,205.2 / 1,002.0 / 993.8 / 1,008.3**, ring **992.3 / 1,006.0 / 976.6 / 987.4** (old, new, new, old) — **the two sides overlap, so the object cut bought no measured time**, and single-run readings that looked like a 14 % win did not survive the batch. All four **47/0**, `beat_gate_pass` false, veil 1,922–2,253 ms. **1152x648 veil, owed and done, six runs:** **2,316 / 2,713 / 2,670 / 2,654 / 2,724 / 2,698 ms** — **five of six over the ceiling on both sides**, at 7.6–8.3 % load; a real risk of its own. **Market still fixed:** the probe's stand was inside the boulders; it is now `(-1.5, 3.4, 7.0)` and shows the stalls, awning, counters and arch. **Suite `265-suite` on `b8a0bff`:** `tree=dirty` (the census camera), **71 entries, 3,252 pass-lines, 0 fail, exit 0, SUITE PASSED**. **Not done:** stills of the six groups before and after the reveal, and why the pickup merge did not lower the FunPass count. **Next action:** the per-object rate is not linear, so the next instrument is a GPU capture of the reveal frame or a hide-one-group bisect; also decide whether the reveal can move to a still moment. Detail `docs/qa/265-premove.md`.

Updated: 14 December 2026 (264). **The two remaining first-look stalls are not a lesson station and cannot be warmed earlier; 263's attribution was a grouping fault. No build, version still `godot-alpha.11.56`, sealed 11.56 untouched.**

**264 — what happened.** `TRACE_NEW_BY` grouped fresh mesh paths four parts deep, which stops at the zone runtime node, so every prop in the Meadow pooled into one line and 263 blamed "one lesson station". Five parts (`world/qa_first_five.gd`) names them on the `second_pass_bud` frame: `FunPass` **111**, `meadow-curios` **70**, `@Node3D@2598` **50**, `IslandHour` **25**, `meadow-friends` **22**, the lesson station `meadow-color` **17**, others **84**. Those props are built by the code that reveals them, so there is no earlier frame in which they exist. **Two ways of paying it early were built and measured; both cost more than they save.** (1) Sharing identical materials cut the island from **481 surfaces to 124 materials** and left the stalls at **1,150.9 / 1,131.0 ms** — the stall frame still first-draws **241** materials minted after the pass. Removed. (2) `world/first_draw_warm.gd` draws small batches into a 320x180 SubViewport on render layer 20 with the child's camera mask cleared, and restores every flag; on a quiet machine its own first frame cost **1,998 ms**, the stalls stayed at **1,155.4 / 1,129.2 ms**, it warmed only **120 of 379** meshes, and a repeat on a loaded machine read a 4,864 ms frame. Off by default, kept as a probe behind `STARLIGHT_QA_FIRST_DRAW_WARM=1`. **The target is not met.** Six 1920x1080 traced runs: bud **1,143.4 / 1,152.8 / 1,141.4 ms** new against **1,206.9 / 1,210.7 ms** old, ring **1,128.7 / 1,138.7 / 1,141.5** against **1,172.5 / 1,184.9**; carry **24.3 / 24.6 / under 100** against **719.9 / 829.1**. All six **47/0**, veil 1,904–2,282 ms, exit 1 (`beat_gate_pass` false, as written). **The p50 question is answered:** the first run of the session reads **6.2 ms**, every later run **9.0–9.4 ms** on both sides — the 0.4–0.7 ms 263 saw was run order, not the merge. **1152x648 (owed from 263):** bud **1,253.6 → 1,186.1**, ring **1,249.1 → 1,177.1**, carry **1,009.2 → 22.1**, p50/p95 **8.1 / 11.7** both sides, but veil **2,719 / 2,705 ms**, over the 2,500 ceiling on both sides, 46/1 in each run, at 8.9 % machine load. **Next action:** either accept a reveal that builds its props early (a design decision, not a rendering one) or cut what those six groups are made of; a warm cannot lead the reveal. Detail `docs/qa/264-station-warm.md`.

Updated: 14 December 2026 (263). **One of the three first-look freezes fell from about 820 ms to 23 ms; the other two did not move, and the trace now says exactly what owns them. No build, version still `godot-alpha.11.56`, sealed 11.56 untouched.**

**263 — what happened.** The design call was to cut how much new geometry one frame draws: merge static scenery, and spread the rest over frames if needed. **Merging was built and measured, and it is not what makes these frames slow.** The Meadow's static art is now merged per direct child (`meadow_world._batch_static_art()`) and every zone's lesson station is merged (`island_runtime._batch_static_art()`, with the Cove's own pass kept); `STARLIGHT_QA_NO_MERGE=1` turns both off for a same-world pair. The world-wide version merged **391 meshes into 47 draws** and took the `second_pass_bud` frame from **1,593 to 1,223 draws** — and the frame stayed **1,212.6 → 1,224.3 ms**. What the new `TRACE_NEW_BY` histogram shows is that **356 of the 379 mesh nodes and ~250 material resources that frame first draws live in one lesson station** (`@Node3D@2160/meadow-color`), not in the meadow (9–19 nodes). That station's remaining pieces are **already one mesh each** (`items_sources=0` for its carried stones and sockets), so merging has nothing left to take; ~4.8 ms per new material is the shape 225 already found on this renderer. **Four traced pairs, 1920x1080, old then new in one batch:** `physical_carry` **859.7 / 840.3 / 790.5 / 824.0 ms → 831.5 / 814.2 / 24.4 / 23.3 ms** (the two 23–24 ms runs are the ones with the lesson merge); `second_pass_bud` **1,212.6 / 1,227.1 / 1,208.5 / 1,416.0 → 1,224.3 / 1,211.7 / 1,198.2 / 1,188.8 ms**; `second_pass_ring` **1,177.2 / 1,191.3 / 1,185.3 / 1,188.6 → 1,190.3 / 1,186.3 / 1,148.9 / 1,125.6 ms**. **The target (no frame over 100 ms in the first 60 s) is not met.** Route: **47 checks / 0 failures** in all eight runs, `beat_gate_pass` still false, veil 1,930–2,286 ms, all under 2,500. **Suite `263-suite` on this tree:** `tree=clean`, **71 entries, 3,252 pass-lines, 0 fail, exit 0, SUITE PASSED** — the hidden meshes change no behaviour the suite checks. Walk frame rate did not get worse on the floor count (**10/17/15/21 → 17/15/15/15** frames over 22.2 ms); p50 reads 0.4–0.7 ms worse, but the new run was always second in its batch. **Lever 2 was not built** and the note says why: the weight is inside one station's single-mesh subtrees, so a reveal budget has nothing to pace and would pop the answer the child is standing in front of. **Not run:** 1152x648. **Next action (264):** the two remaining freezes need the lesson station's carried and socket meshes to stop being first-use material compiles — bake them onto materials the entry already compiles (the veil), or give that station's art a shared material, and re-run the four pairs with the lesson merge on. Detail `docs/qa/263-mesh-budget.md`.

Updated: 13 December 2026 (249). **Build 11.56 is cut and sealed: a late line shows at once, a blank line takes no room, and the pad's B closes the Codex. Version commit `44164b4`, export from that commit with the tree clean.**

**11.56 — what shipped.** 247's four fixes, audited by 248: **the late line** (`HUD.say()` shows and fits the caption card in the same call through `_fit_caption_card()`, so a line that lands after `_process` is drawn at its real size on its first frame, with the prompt badge out of its band; timer unchanged at `max(2.0, length + 0.35)`); **the blank line** (a trimmed-empty line clears the text, sets the timer to 0 and hides the card, so no empty box holds the prompt; the one caller is the cold open, which speaks its first real line on the same frame); **pad B closes the Codex** through `_close_codex()`, with Escape, C and the Close button still working and the tool not switching underneath; and **the two QA scripts read `Explorer.LOOK_STEP` and `look_gain_per_pixel()`** instead of `0.0027` (tools only; 248 measured that the value is right for the slider and 1.62x above what one injected window pixel gets at 1920x1080, which is recorded in the audit and not fixed). **Pack** `godot/build/windows-11.56-final/`: EXE **208,503,232 B**, sha256 `34871fd5d2beb2228858e47ec23b32e8a1c847b098f730e4cc74f0177c27ef59`, **one `alpha.11.56`, zero `alpha.11.55`**, 20 files; `SHA256SUMS` 1,633 B, **18 of 18 OK**. **Zip** `godot/build/StarlightHollow-ally-11.56.zip`, **142,554,627 B**, sha256 `bf4d1a7dd43f8ca601a96e0c07d54059f28100665696bb1d8d0e39f5137cdce0`, **19 entries**, verified 18/18 from a fresh extraction, all payloads byte-identical. **Boots:** headless **37/0 rc 0 three times, 0 `ERROR`, 109 lines each**, `CACHE234 drop cached=2`; window **38/0 rc 0, 0 `ERROR`, 127 lines, nine stills**; close from the Meadow **rc 0 twice, `cached=1`**; entry probe falls/cove/words **rc 0**, `ENTRY219 ok=true`, each with the known `2 resources` line. The logs carry `RAMP243`, `RIM_WALL island=falls/cove/words` and `gate241 size=(2.05, 3.48, 0.18)`. **Stills:** all nine looked at; `170-09` is 246's retake and now reads as a gate; 01 and 02 carry 246's names. **Suite** `249-suite` at `5d0c121`: **71 entries, 3,245 pass-lines, 0 fail, SUITE PASSED** (`tree=dirty` only because this piece's note was untracked). **Not proved:** nobody has played it, one adapter (AMD Radeon Graphics), no frame timing from the EXE, `qa_first_five` fails 12 checks on this machine before and after 247 for harness reasons, the `2 resources` line is untraced, and the Falls 116.3 ms cached-return frame is still open. **Next action (11.57):** the per-island lighting pass — authored ambient colour, baked or vertex light, time-of-day palettes, inside the frame budget and captured for review. Detail `docs/qa/249-build-11.56.md`.

Updated: 13 December 2026 (245). **Build 11.55 is cut and sealed: the walk up to the mill gate, and an edge that holds all the way round. Code `8763cd7`, and the export was cut from `8763cd7` with the tree clean.**

**11.55 — what shipped.** 243's two fixes, audited by 244: **the sluice ramp is a walk** (its foot height came from a layer-1 ray that caught a village stall top beside the path, 0.859 m over terrain 0.213, so the plank started a step up and sloped down; foot and head now come from the terrain and the deck's own top, and a plain walk ends **0.43 m from the shut gate, on the deck**, with no frame lifting her more than **0.049 m**), and **the Falls and Cove lips have no daylight under them** (`RIM_DEPTH 6.0` below the lip with `RIM_ABOVE 5.0` as its own number; 48 one-heading runs, **0 out, 0 snaps, 0 FAIL**; `visible=false`, top still 5.73 / 6.23 m above the lip). 244 corrected three lines in the 243 note (the ribbon is not entirely below the surface, the old skirt log prints +10.55/+10.79 not the arithmetic, and "0.33 m inside" is 0.33–0.61 m to the face). **Pack** `godot/build/windows-11.55-final/`: EXE **208,501,680 B**, sha256 `55a01b267ff47cb16c0dc0c2d0e5cdcc2ab730302a4cdf21582110a3a7d16015`, **one `alpha.11.55`, zero `alpha.11.54`**, 20 files; `SHA256SUMS` 1,614 B, sha256 `e2cb4ee0…dd7e33f`, **18 of 18 OK**. **Zip** `godot/build/StarlightHollow-ally-11.55.zip`, **142,306,561 B**, sha256 `8a490ef5c24eaeeb7caccfeb0cca802c834d7f66f89a52dcf2dbac6f7a7ea53c`, **19 entries**, verified 18/18 from an extracted copy and byte-identical to the folder. **Boots:** headless **37/0 rc 0 three times, 0 `ERROR`, 111 lines each**; window **38/0 rc 0, 0 `ERROR`, 125 lines, nine stills**; close from the Meadow (no travel) **rc 0 twice, 0 `ERROR`, 35 lines**; entry probe falls/cove/words **rc 0**, `ENTRY219 ok=true`; the 170 probe's Falls → Words → Meadow → quit close test **exits 0 three times** with `CACHE234 drop cached=2`. The pack's own log carries `RAMP243`, `RIM_WALL island=falls/cove/words` and `gate241 size=(2.05, 3.48, 0.18)`. **Suite** `245-suite` on the tree that became `8763cd7` (its own summary says `commit=efd80ffb`, `tree=dirty`, because the version and corrections were not committed yet): **71 entries, 3,245 pass, 0 fail, SUITE PASSED**. **Stills:** the nine pack stills all looked at; `170-09` is still the weak frame and is captioned as what it is; the ramp, shut gate, Cove lip, Peaks, wind ledge and Cove pool are **editor captures** of the same tree (`docs/qa/245/`), because a packed build cannot run a tool script. **Next action (11.56):** the per-island lighting pass — authored ambient colour, baked or vertex light and time-of-day palettes inside the frame budget, captured for review; the Falls 116.3 ms cached-return frame from 237 is still open and nobody has played 11.55. **Not proven:** no playtest, one adapter (AMD Radeon Graphics), no frame timing on the EXE, the `2 resources still in use at exit` line is untraced, and six of the reviewed frames are editor captures. Detail `docs/qa/245-build-11.55.md`.

Updated: 13 December 2026 (240). **Build 11.54 is cut and sealed: the sail and the six finds. Code `4d238cd`, docs `71c147e`; the export was cut from `71c147e` plus the version string, tree clean.**

**11.54 — what shipped.** 237's paper sail (hold jump in the air: three primitives on three shared materials in the free left hand, lean and bank, glide steer 66 against the ground's 58, sink 1.33–1.37 m/s, 7.80 m/s forward, +6.58 m past an apex; one wind loop; one hint per launch; the sail and the 1.12× speed freed on the first grounded frame) and 238's six finds (one class `found_secret.gd`, hold 0.8 s inside 2.2 m, one allowlisted save key each, a chime and a climbing glow, no line, no counter, no menu; the Falls one is glide-only). **Pack** `godot/build/windows-11.54-final/`: EXE **208,499,680 B**, sha256 `6619a4b1214e7dfd32d41e9fde6bc78351d7d7fe8644ac5ecca0fa5ddd46f8c9`, **one `alpha.11.54`, zero `alpha.11.53`**, 20 files; `SHA256SUMS` 1,614 B, sha256 `8429aa9a…832eb5`, **18 of 18 OK**. **Zip** `godot/build/StarlightHollow-ally-11.54.zip`, **142,283,983 B**, sha256 `3f7cfc34feca23eb3e8c64d07fedde881789eedcc6c37d174304fac258242a03`, **19 entries**, verified 18/18 from an extracted copy and byte-identical to the folder. **Boots:** headless **37/0 rc 0 three times, 0 `ERROR`, 106 lines**; window **38/0 rc 0, 0 `ERROR`, 122 lines, nine stills**; entry probe **rc 0 twice** (one with the known `2 resources` line); the 170 probe's Falls → Words → Meadow → quit close test **exits 0 three times** with two zones cached. **Suite** `238-suite` on `4d238cd`: **71 entries, 3,245 pass, 0 fail**; not re-run for this piece. **Next action (11.55):** raise the Falls sluice blocker to its 3.4 m frame — a jump clears the 1.45 m blocker — and add the Words-style rim wall to the Falls and Cove lips; both are audit 239's findings, not regressions. **Not proven:** nobody has played it, one adapter (AMD Radeon Graphics), no frame timing from the EXE, the Falls 116.3 ms cached-return frame is unresolved, and the sail/find stills are editor captures because an export cannot run a tool script. Detail `docs/qa/240-build-11-54.md`.

Updated: 13 December 2026 (238). **There is one small thing to find in each of the six places, and one of them can only be reached by gliding. HEAD `4d238cd`, suite `4d238cd`.**

**238 — six things to find.** One prop class, `godot/world/adventure/found_secret.gd`, built from `Scenery` primitives (no model file, no Blender, no texture) on **two shared materials**, so all six cost the same two shader programs. Taken with the bundle's own hold — `explorer.zap_held()`, `HOLD_TIME 0.8 s`, `REACH 2.2 m` — so keyboard, pad and touch work with **no new input and no new action**. **Where:** Meadow, a stone with a hole behind a grey rock at `(16,−16)`; market, a honey drop behind a small crate at the counter's right-hand end; Falls, a wind shell on the wind ledge; Peaks, a tin bell at a four-slab cairn at `(−14,−14)`; Words, a paper bird under a leaning board at `(18,22)`; Cove, sea glass in a stone pool at `(14,6)`. **The answer is the chime and a light, and no line**: every existing find answers with a bespoke baked clip, a new line id would find no clip, and the fallback would put words on screen that nothing says — the one thing this game does not do. The brief allows silence; `docs/qa/238-secrets.md` §3 says why. **No counter, no menu, no pop-up, no HUD element**: `hud.gd` was not touched. **Save:** six new keys in `adventure_save.gd`'s `story_ids` allowlist (`find-meadow-rock`, `find-market-stall`, `find-falls-wind`, `find-peaks-cairn`, `find-words-shade`, `find-cove-pool`), written the way `meadow-bundle-open` is; a second process proved all six `kept=true gone=true` after a quit and a relaunch. **The glide-only ledge (Falls):** `FIND_LEDGE (24, 36.2)`, 6 × 7.5 m, top 1.3 m under the wind perch. A plain jump from the perch's rim crosses the ledge's height at **9.38 m**, **1.09 m short** of the near edge at 10.47, and lands **y 0.43, 4.94 m under** the top; the sail crosses at **21.46 m**, and released at **13.85 m** she lands **on** it (y 5.39, `on_ledge=true`). Said plainly: the sail still floats 5.37 m above the ledge when it crosses its near edge, so the glide case **lets go above the ledge** — the release that ends every glide. **Prompt rule, 232's shape in pixels:** 14,148 px drawn with a caption timer running and no card, **0 px** with a card up, 14,148 px again when it drains (`238` changes no HUD code). **Stills:** six at 1920×1050, all six looked at and captioned by what is in the frame; two had to be re-shot — the Meadow spot tried first stood **in the pond**, and the find sat **inside** its cover. **One real defect found only by the EXE:** the rock cover's first box was written against the find's node before that node existed, a null parent — the editor build survived it (the still showed a stone with a piece missing) and **every exported boot segfaulted (rc 139)**; `_build()` now makes the find's node first, and the rebuilt EXE boots, checks and closes. **Route, no find touched:** slow seconds **0 / 0 / 0**, `ms_max` **137.0 / 191.2 / 201.2** (232: 0/0/0, 128.0/215.7/207.5). **Cached returns, six zones, 24 visits: worst frame 8.2 ms, 0 frames over 100 ms.** **Suite** `build/qa/238-suite` on `4d238cd`: `tree=clean`, **71 entries, 3,245 pass-lines, 0 fail, exit 0, SUITE PASSED** (237: 70 / 3,162) — the new entry is part of that and runs **windowed** (83 checks, 0 failures, 124 s), because it counts pixels and the headless renderer never presents a frame; that hang is why `_grab()` now refuses a headless start. **EXE** `godot/build/windows-11.53e-turn/StarlightHollow.exe`, 208,499,776 B, `alpha.11.53`, **not sealed**: headless **rc 0 ×3, 0 errors, 37/37**; window **rc 0, 122 lines, 0 errors, 38/38**, nine stills; travel-then-quit close test **rc 0** on five runs, two of which printed 234's known untraced `2 resources still in use at exit`. **Not proven:** no child, no pad, no touch screen, no speaker; the chime is proven as a clip that plays, not as a sound anyone heard; the stills are aimed by the probe, not by a child; one machine, one adapter; the Meadow stone's ring is clipped by its rock in its still. Detail `docs/qa/238-secrets.md`.

Updated: 13 December 2026 (232). **The prompt follows the card, not the caption timer. HEAD `6d5853b`, suite `6d5853b`.**

**232 — the defect 231 found, fixed.** The HUD drew the interaction prompt only while `caption_time <= 0`, the field that times a caption card, so **a line that started the timer without painting a card held every prompt in the game down for the whole line**. `hud.gd:252` shows the card only while `(playing or _captioned_hold) and captions_enabled`, so the state is a real one a child can choose: **captions off in Comfort settings** — the state 231 measured (`caption_time=3.37 card=false`, prompt text set, 900 frames, nothing on screen). It is not a race with the narrator. **The change is one predicate** (`hud.gd:495`): `if not prompt_text.is_empty() and not caption_card.visible:`. A card that is really up still holds the badge, kept on purpose: the badge is wider than the card and sits inside its band, so it would poke out at the sides. **Every writer of `caption_time`**: `hud.gd:20` (0.0), `hud.gd:425` (`say()`), `hud.gd:437` (`advance_caption`), `hud.gd:251` (the decrement), `meadow.gd:856` (the warm-up restores what 821 saved), plus seven stills probes that clear it. **Readers**: the card (`hud.gd:252`), `advance_caption`'s 0.4 s guard (`hud.gd:436`) and, before this piece, the prompt. **Probe `qa_232_prompt.gd` measures pixels**, not the condition: two grabs of one frozen frame (`Engine.time_scale = 0`), prompt versus cleared, over the badge rectangle mapped from 1184×648 into the 1920×1050 frame — a painted badge is **~21,300 px**, the same-frame floor **11–61 px**. **Before `1173db5` / after, same probe:** blocked case (bundle 2.00 m, timer 3.27 s, card hidden) **51 px drawn=false → 21,323 px drawn=true**, and half a second later **36 → 21,340**; a visible caption still holds it **13 → 26 px**; card gone **21,310 → 21,310**. 19 checks, 0 failures after; 6 before. **`waiting()`** copies slots 0 and 1 instead of appending, so two slots, three-with-`true` and three-with-`"must"` all return what the old literal `[line[0], line[1], true]` returned — the audit's `S231_WAIT_SHAPE equal=false` is closed; `forced()` untouched (its one caller passes two slots). **Still retaken:** `docs/qa/229-crouch-pickup/229-thing-2m-prompt.png`, 1920×1050, same stand, **21,339 px with the card down**, replacing the picture that showed no prompt; the 229 note's "1184×648" becomes **1920×1050**, and the 230 note's probe line 90 → **107**. **Route** three runs: slow seconds **0 / 0 / 0**, `ms_max` 128.0 / 215.7 / 207.5. **Cached returns, all six, 24 visits: 18.4–80.9 ms, worst frame 73.4, 0 frames over 100 ms.** **Start:** idle **8,733** (274→275 processes) and **8,713** (276), both over 8,000; 8 loops **8,416** (291), under 10,000 by 1,584 — **neither idle read is a rested desktop** (230's quiet read was 265 processes), so the 8,000 bar is not claimed either way. **Suite** `build/qa/232-suite` on `6d5853b`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**. **Not proven:** nobody played it; only the bundle's prompt was photographed; a `say()` landing after the HUD's `_process` can still show the prompt for one frame before the card arrives; an empty caption line still holds the prompt. Detail `docs/qa/232-prompt-rule.md`.

Updated: 12 December 2026 (230). **The speech policy has a name instead of a bare index. No player-visible change. HEAD `4279403`, suite `4279403`.**

**230 — the third slot, named.** A narration line is `[clip id, caption]` with an **optional third slot**: absent means speak now and cut, `true` waits its turn, `"must"` takes the channel over a story line. It was **read by a bare index at one place** (`meadow.gd:1158`, `_record`) and **written by hand at five** — `meadow.gd:2507` (`+ ["must"]`, FORCE) and `island_oddities.gd:414`, `island_runtime.gd:723`, `starlight_lantern.gd:590`, `star_finale.gd:260` (`true`, WAIT) — plus `qa_voice_channel.gd:11` as probe data. **The data holds no marker at all:** a sweep found **1,692 arrays, 855 lines, all two-slot**, so all three policies are built in code and the brief's byte-for-byte rule was about code, not content. **New:** `godot/world/adventure/speech_policy.gd` — `enum Mode { CUT, WAIT, FORCE }`, `of(line)`, `waiting(line)`, `forced(line)`. **Why the slot stayed:** the lines live in `content.json`, the zone definitions and the save-facing story records; converting at load copies 855 lines and touches every reader on the boot path for no visible gain, and `of()` is one static call with no allocation. **Unknown value:** keeps the old fallback (**CUT**) and logs **once per distinct value** (`unknown_count`), so a bad line runs the way it ran before. **Probe** `qa_230_speech_policy.gd`: **19 checks, 0 failures**; old rule vs new over **1,692 arrays — 0 mismatches**, same 855 lines and order; 10 edge cases clean; the three real cases in a booted Meadow with the voice busy agree; both builders produce the identical array; a **306-file** source scan finds **two** index reads, the boundary and the probe's own old-rule copy, **0 stray**. **Route** 3 runs: slow seconds **0 / 0 / 0**, `ms_max` 139.8 / 203.5 / 142.0. **Cached returns, all six, 24 visits:** meadow 18.7–23.8, grove 27.3–41.5, falls 33.7–75.1, peaks 35.1–53.9, words 39.9–53.7, cove 39.6–50.8 ms, **0 frames over 100 ms**. **Start:** idle **9,188 / 9,234** busy (275 processes, over by 1,188) and **6,448** quiet (265 processes; under the bar by 1,552 and the same read as 229's 6,423 / 6,510); 8 loops **8,632** against 10,000. **Suite** `build/qa/230-suite` on `4279403`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**, the same counts as 229. **Next action:** none open from this piece; the marker is a convention, kept honest by the probe's scan. Detail `docs/qa/230-speech-policy.md`.

Updated: 12 December 2026 (229). **One small thing in the Meadow a tap cannot take, only a held hand. No crouch exists on this tree; the piece says so and uses the Meadow's own hold verb. HEAD `85d70fd`, suite `2761e70`.**

**229 — the bundle, and the crouch that is not there.** The brief asked for a pickup only a crouch could reach. **There is no crouch here**: `project.godot` holds ten input actions and none is `crouch`, `Explorer._drive_body` has no crouch state, `player.glb` has nine clips and no crouch, and `git log -S crouch` returns only piece 120's *lowered pickup* and one mention inside the jump clip. So the second movement is **hold**, the verb `MeadowReturnLantern` already teaches. **Built:** a **dropped red cloth bundle** at `(-6.60, 26.40)` beside the first stretch of path, at the end of a bench — pale cloth spread, red sack with a cream tie, three warm things spilled out, one warm ring and one warm spark, **3 shared materials**, `Scenery` primitives only, no collider, no new art, texture, shader, sound, control or counter. **Rule:** inside **2.4 m** and holding the interact button **0.9 s**, read through `explorer.zap_held()` so touch and pad work; two taps and half a hold take nothing; the answer is the fun layer's `pickup_answer()` — the three lines `_take_pickup` already ran, now one function. **Refused while the opening arc owns the hand**, so the first minutes stay quiet and the child meets it just after learning to hold. **Probe `qa_229_bundle.gd`: 21 checks, 0 failures**; stills at 8 m (**26.0 px** of a 648-px frame), 2 m with the prompt, mid-hold, gone, after a return. **Save gap found:** the loader keeps only known story keys, so `meadow-bundle-open` is now in `story_ids`; the first resume pair failed 4 of 5, the second passes **5 of 5** from a separate process on the same save. **Route** three runs: slow seconds **0 / 0 / 0**, `ms_max` 134.0 / 141.6 / 137.4. **Cached returns, all six, 2 runs × 3 visits:** meadow **28.6–30.1**, cove **37.3–45.5**, words **37.5–46.3**, falls **47.1–94.7**, grove **40.4–62.4**, peaks **28.6–66.1** ms, **0 frames over 100 ms in 24 cached visits**. **Start:** idle **8,935** in a busy batch against 8,000, the same probe reading **6,423 / 6,510** quiet; 8 loops **8,697 / 8,129 / 9,745** against 10,000 — all hold. **Suite** `build/qa/229-suite2` on `2761e70`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**. **Next action:** a crouch would need a control, a pose and a way to teach it without text — a decision, not a code change. Detail `docs/qa/229-crouch-pickup.md`.

Updated: 12 December 2026 (227). **All six zones are cached, and a return costs 29–63 ms. The Grove was never different and the Cove only by its random tide; the save field that freed every zone was `story`, in the one key a zone writes on its own arrival. HEAD `c82056a`.**

**227 — the zone cache finished.** `grove` and `cove` join `ZONE_CACHE_SAFE`. **The Grove:** 221 freed it because its probe hashed **raw node names** (`@MeshInstance3D@5309`), which differ for every rebuild in a process; dumped line by line and normalised, a cached Grove is the **same 2,648 nodes** as a rebuild, 0 differing lines in 6 comparisons. **The Cove:** the only difference is the **tide prop** (`randf` angle, radius and kind) — a rebuild and a rebuild differ by the same four node lines — so `IslandOddities.refresh_visit()` frees the old props on a cache hit and restarts the tide, which is what `_build_tide()` does. **The stale field: `story`**, and the single key that moved was **`story-<zone>-arrive`**, written on the visit that builds the zone; it is now left out of the fingerprint (`_story_without_arrival`) because no rebuild draws from it (a cached island keeps its own narration record; a rebuilt one replays the line). Every other story key still frees the zone. A stale hit now prints `CACHE227 field zone=<id> key=<field> before=… after=…`. **Returns on the EXE** (2 runs per zone, 3 visits, fresh `--data-root` each): grove **62.4 / 62.8 / 61.3 / 61.3 ms**, cove **43.9 / 39.8 / 40.5 / 40.5**, falls **45.4 / 47.1 / 49.1 / 43.8**, peaks **43.7 / 46.9 / 29.2 / 41.1** — worst frame 20.6–52.2 ms, longest gap 1.8–13.2 ms, **0 frames over 100 ms in all 16 cached visits**; the same visits with the cache off are **2,027–2,893 ms** with 2–3 frames over 100. Before the `story` change the 2nd visits rebuilt (cove 2,269 / 2,312, falls 1,991 / 1,846, peaks 1,822 / 1,778). **The Grove's 61 ms is outside the 30–50 ms band of the brief** and inside its 100 ms ceiling; why is not measured. First entry unchanged. **Route** 3 runs: slow seconds **0 / 0 / 0**, `ms_max` 142.8 / 145.0 / 142.0. **Start:** idle **7,792 / 7,792** vs 8,000 (a first pair on a busy desktop read 9,500 / 9,706); 8 loops **9,226 / 10,065**, **9,141 / 10,146**, **9,257 / 9,847** — **2 of 6 crossed the 10,000 bar by 65 and 146 ms**, and the tree without this change read 9,247 / 9,868, so it is not attributed to this piece. **Suite** `build/qa/227-suite2` on `8ed170f`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, exit=0, SUITE PASSED**; the first run said `tree=dirty` because the note was untracked, so the whole runner was re-run in a fresh folder. **Next action:** the first entry's 4–6 s stop is the next target; the cache means that work is now paid once per process. **Not proven:** one machine and one adapter, synthetic entries, no playtest, the Grove's extra 20 ms. Detail `docs/qa/227-zone-cache-gap.md`.

Updated: 12 December 2026 (226). **The entry beat: a lantern mark on the veil, photographed for the first time; it cannot move while the loop is blocked, and batching gives motion but no shorter stop. HEAD `f8804f2`.**

**226 — the entry stop, made to read as loading.** The veil now carries a **lantern mark** (`godot/world/entry_beat.gd`): three soft honey rings, a turning arc and a wick, drawn in the veil's own canvas layer, no font and no asset. `docs/qa/226-veil.png` is the first photograph anyone has taken of the veil while it is up (`STARLIGHT_QA_VEIL_SHOT=<dir>`, one still per reveal batch). **The mark is still during the stop**: a blocked main loop presents no frame, so no tween, shader `TIME` or thread can animate it. **Batching** (`STARLIGHT_QA_ENTRY_BATCH=1`: hide all but a twelfth of the island after the build, reveal 12 batches over 12 frames) gives the mark 12 real frames and a cached-entry worst frame of **102.5 ms**, but the **cold** stop does not shrink — worst gap **5,005 ms** against a one-block 4,230–6,264 ms — and the cold total was **0.7–1.2 s worse**, so it is **off by default**. **Entry, shipped (portal, veil, EXE):** words first frame 934.6 / 871.1 ms, longest gap **6,263.6 / 4,230.2**, total 11,766 / 9,059; grove 795.9 / 800.9, gap **3,398.7 / 3,145.8**, total 9,758 / 9,362; cached return **36.8 ms**. Before: words 12,317 / 10,064, grove 9,525 / 10,067 — **same time**. **Route** 3 runs: slow seconds **0 / 0 / 0**, `ms_max` 206.8 / 148.4 / 142.1. **Start:** idle **7,840 / 7,729** vs 8,000, 8 loops **9,423 / 9,059** vs 10,000. **Suite** `build/qa/226-suite2` on `f8804f2`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**; a first run failed flakily on `honey_personality`'s shutdown (standalone exit 0), so the suite was re-run in a fresh folder. **Next action:** the stop cannot be animated on `gl_compatibility`; the open question is a design decision — accept the held lantern for 4–6 s, or move the work off the entry. **Not proven:** whether the beat reads as loading to a child (nobody has played it); why the first drawn batch compiles as much as the whole island. **Known defect, not from this piece:** the entry probe crashes on exit (`exit=139`, leaked buffers) on the 225 EXE too. Detail `docs/qa/226-entry-beat.md`.

Updated: 12 December 2026 (225). **The one-material Words island was built and rejected: a custom shared shader costs +1.9 s of compile and moved the look. Materials are a dead end on this renderer. HEAD `971c4fb`.**

**225 — built, measured, did not hold.** `prop_shade.gdshader` (no instance uniform, colour from `COLOR`, glow in alpha) plus `Scenery.bake_props()` put **894 of 1,318 Words props** on one material (**850 → 361 materials**, 684 → 676 draw calls, 147.5 → 138.5 MB video; 423 kept for shading, **0 kept for textures**, 58 multimeshes). **Split, ms:** cold **7,234.8** (was 4,751.1), warm rebuild **2,629.6** (2,067.3), 320×180 294.3 (258.4), **compile 4,605.2** (2,683.7), **frame share 2,335.3** (1,809.0) — a custom shader costs ~1.9 s more than the 850 `StandardMaterial3D`s it replaced; 223's instance uniforms were **not** the cause. **Look drifted on Words only:** 0.144/86 → **0.134/79**; grove 0.146/91, falls 0.141/120, peaks 0.141/98, cove 0.147/82 unchanged (controls). **Reverted entirely — the tree is `971c4fb` byte for byte; no game code changed.** Settled: `StandardMaterial3D` is the only cheap material here and it cannot carry per-prop emission, so the look and the material count cannot both be cheap; **224's 2.6 s floor is not reachable with the look intact**. **Route** 3 runs: slow seconds **0 / 0 / 0**, `ms_max` 143.8 / 141.7 / 140.3. **Start:** idle **7,876 / 7,903** vs 8,000, 8 loops **9,121 / 9,188** vs 10,000. Cached return **49.2 ms**. Veil 1,058.9 with, 6,332.1 without. **Suite** `build/qa/225-suite` on `971c4fb`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**. **Next action:** do not spend another piece on materials on `gl_compatibility`; if the first-entry stop must fall it needs an ADR-level renderer change (Forward+/Vulkan has a threaded pipeline compiler and a disk pipeline cache) or a decision to accept it. **Not proven:** whether Forward+ compiles this scene faster; why a custom shader costs 1.9 s (no pipeline counter). Detail `docs/qa/225-words-materials.md`.

Updated: 12 December 2026 (224). **One material for a whole island: compile falls only 0.55–1.38 s; the frame-time share falls 87–90%. Materials are the lever for the stop, not for the compile. HEAD `593f92e`.**

**224 — the blunt material test.** `--qa-one-mat` (default off) puts every island surface on **one** plain `StandardMaterial3D`. **words 850 → 10 materials, grove 1,061 → 11**, draw calls unchanged. Split in ms, shipped → one material: **words compile 2,683.7 → 2,132.5, warm rebuild 2,067.3 → 467.5, at 320×180 258.4 → 235.4, cold 4,751.1 → 2,600.0; grove compile 2,738.2 → 1,354.4, warm rebuild 2,578.3 → 462.3, cold 5,316.5 → 1,816.7.** Conclusion: **the 2.0–2.7 s compile is mostly the engine's own program set** (it survives an island with ten materials), and the "pixel-count" share 222 named is **per-material draw-state work** that collapses with the material count. **222/223's premise is disproved — do not chase per-prop materials for compile.** Counts found: words **831 StandardMaterial3D + 19 ShaderMaterial**, 1,332 slots / 850 unique, 1,327 meshes, 71 multimeshes, first frame 684 calls / 819,715 primitives, video 147.5 MB, texture 104.3 MB, buffers 45,306,696 B; `gl_compatibility`; **no async compile setting**, **no pipeline counter**. Kept: the default-off switch, the probe's `SPLIT224` counts, the note. **Start:** idle **7,743 / 7,884** against 8,000, loaded **9,276 / 9,707** against 10,000 — 223's 8,065 was variance. **Suite** `build/qa/224-suite` on `593f92e`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**. **Next action:** a look-preserving handful of materials (vertex colours for colour and glow, `EMISSION = COLOR.rgb * COLOR.a * 3.0`, no instance uniforms), measured with `--qa-split` against 224's one-material floor. **Not proven:** what the remaining 1.35–2.13 s of compile is; whether a plain vertex-colour shader is cheap; the look cost of the change. Detail `docs/qa/224-compile.md`.

Updated: 12 December 2026 (223). **The material families: two ways built, both made compile worse, nothing kept. The first entry is 7.5–7.6 s, not 6.5. Next: one shared glow material reading colour and energy from the mesh. HEAD `2e7f593`.**

**223 — the material attempt, and what it settled.** **Regression answer first:** re-measured the Words first entry twice on `2e7f593` before any edit — **7,729.1 / 7,588.0 ms** to a moving picture (stop 4,421.9 / 4,335.8, worst frame 140.4 / 135.0). **7.5–7.6 s is the true number; 220's 6.5 s does not reproduce** (cache state recorded: AMD pipeline cache 5 files / 23,334,912 B, 265–270 processes). **Approach A** — one shared `ShaderMaterial` with `instance uniform vec4 tint`/`glow_energy` for every prop through `Scenery.place()` — moved unique materials **850 → 444** but **compile 2,325.7 → 2,790.7 ms** (pipeline per instance in the Compatibility renderer); reverted. **Approach B** — colour baked into each prop's vertex colours (`vertex_color_use_as_albedo` + `vertex_color_is_srgb`) with one shared `StandardMaterial3D` — moved **850 → 754**, video 147.5 → 156.0 MB, **compile 2,325.7 → 2,858.0 ms**; reverted. **Tree is `2e7f593` byte for byte.** **Counts now known:** the `Scenery` path owns **406/850 (48%)** unique materials and **~310 of those carry a glow**; the rest is imported GLB art and station/creature/HUD code. **Look baseline:** grove 0.146/91, falls 0.142/120, peaks 0.141/98, words 0.144/86, cove 0.147/82 (structure / colours), 7 checks 0 failures, stills kept. **Route** 3 runs: slow seconds **0 / 0 / 0**, `ms_max` 139.3 / 212.8 / 145.4. **Start:** idle **7,806 / 8,065** against 8,000 — **one run 65 ms over, on unchanged code**; loaded **9,259 / 9,137** against 10,000. Cached returns **34.7 / 35.7 ms**. Veil: 898.6 ms with it, 5,327.6 without — kept. **Suite** `build/qa/223-suite` on `2e7f593`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**. **Next action:** a shared glow material with a small shader (`ALBEDO = COLOR.rgb; EMISSION = COLOR.rgb * COLOR.a * 3.0;`, colour and glow baked into the mesh) so the ~310 glow materials become one program without instance uniforms; then count materials by origin in `--qa-split`. **Not proven:** whether imported GLB materials can be unified safely; whether the glow shader wins (must be measured with `--qa-split`). Detail `docs/qa/223-materials.md`.

Updated: 12 December 2026 (222). **The first draw is 2.3 s of shader/pipeline compilation and 1.9 s of pixel-count cost; upload is nothing. Two cuts measured and both worse. Next: one material per look family. HEAD `3b1d35d`.**

**222 — the split, and two failed cuts.** `qa_219_entry.gd --qa-split` plus `meadow`'s `--qa-no-cache` split the first draw three ways in one session on the EXE. **words: cold 4,200.4 / warm 1,874.7 / small 320×180 279.8 ms → compile 2,325.7, fill 1,594.9, upload ≈2. falls 4,418.9 / 2,024.1 / 383.4 → 2,394.8 / 1,640.7 / ≈0. grove 4,112.2 / 2,095.4 / 254.4 → 2,016.8 / 1,841.0 / ≈0.** Full-size rebuilds on passes 4–5 still cost 1,890.6 / 1,895.1 (words), so the pixel-count share is paid every time and a warm cannot be free. **Counts:** words **1,327 meshes / 1,332 material slots / 850 unique materials / 0 albedo textures**, 684 draw calls, 819,715 primitives, video 147.5 MB, texture 104.3 MB; falls 2,386 / 1,749; grove 1,659 / 1,061. Every prop is an untextured flat-colour `StandardMaterial3D` minted per prop by `Scenery.material(color, glow)` — **one material per prop is the problem**. **Rejected with numbers:** render scale 0.2 behind the veil → entry stop **9,077.2 vs 4,367.5 ms**, moving **12,932.1 vs 7,561.2** (reverted); layer slicing +7.1 s (220); boot warm cannot fit (idle start **7,927 / 7,836** against 8,000). **Nothing kept but the probe.** First entry unchanged: **6.46–7.61 s** to moving per zone, longest frame 136.0–148.1 ms; 2 s target not reached. Cached returns still **35.8 / 35.1 ms**. **Route** 3 runs: slow seconds **0 / 0 / 0**, `ms_max` 139.2 / 135.8 / 142.7. **Start:** idle **7,927 / 7,836** vs 8,000, 8 loops **9,420 / 9,127** vs 10,000. **Suite** `build/qa/222-suite` on `3b1d35d`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**. **Next action:** one material per look family with colour in the vertex attribute, proved with `--qa-split` and a before/after photograph of the same view. Do not retry slicing or a render-scale switch. **Not proven:** which pass the 1.9 s pixel-count share is (no GPU profiler); per-material compile cost; nothing was cut. Detail `docs/qa/222-first-draw.md`.

Updated: 12 December 2026 (221). **A zone that was left comes back in 15–45 ms, because it was never freed. Grove and Cove wait for proof. Next: the 5.18 s first draw. HEAD `1b54574`.**

**221 — the zone cache.** `meadow._load_island` keeps up to two built `IslandRuntime`s alive out of the tree (`island_cache`, cap 2, LRU) and re-adds the same node on a return, so a return costs no rebuild and no first draw. A zone is reused only when the fingerprint taken **when it was built** (hash of every save field a rebuild reads: solved, stars, discoveries, collected, pages, story_pages, gates, story, lantern_ways, return_lights, quests, quest_items, hours, shards, placed, shards, bundles, gifts, upgrades) still matches at the return; any change frees it. `STARLIGHT_QA_NO_ZONE_CACHE=1` is the A/B switch. **Recent bug, kept as a rule:** the fingerprint was first taken at departure, which cached away a keepsake earned inside the zone — `zone_lift_smoke` and `quest_smoke` caught it. Take it at build time. **Equality probe** (`STATE221` in the entry probe): hour, ambient, fog, sun, gates, berry, sparkles, curios, arrival, and every node as `path|class|visible` — identical for **words, falls, peaks** (and the meadow); **grove and cove differ by one or two oddity meshes, so both are freed** (`ZONE_CACHE_SAFE`). **Numbers, three visits per zone on the EXE:** cached returns **14–30 ms stop, 26.9–45.5 ms to first frame, worst frame ≤ 29.9 ms, no frame > 100 ms**; the same returns with the cache off **1.5–2.7 s to first frame, 3.4–3.9 s to moving, 3 frames > 100 ms**. One of the two measured returns to falls/peaks rebuilt (save changed during the visit); the next hit. First entry unchanged. **Memory at the cap:** peak working set **783.6 MB with cache vs 793.8 MB without** (250 ms sampling, whole process; engine counters read 0). **Route** 3 runs: slow seconds **0 / 0 / 0**, `ms_max` 205.1 / 138.2 / 141.4. **Start:** idle **7,418 / 7,631** vs 8,000, 8 loops **8,878 / 8,996** vs 10,000. **Suite** `build/qa/221-suite2` on `1b54574`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, SUITE PASSED**. **Next action:** piece 222 is the 5.18 s first draw; the cache now means a drawn zone can be kept. Also admit grove/cove after naming the oddity nodes. **Not proven:** which save field goes stale between a falls/peaks build and its first return; grove/cove; one machine; synthetic entries; no playtest. Detail `docs/qa/221-zone-cache.md`.

Updated: 12 December 2026 (220). **Every zone stops the picture 3.8–7.2 s on the way in, the cause is the new zone's first draw, and the fix I tried made it worse. Next: cache the built zone. HEAD `baba14e`.**

**220 — all five zones, the cause in ms, one rejected fix.** The entry probe now takes `--qa-zone=<id>`; two runs per zone per entry type on the measurement EXE at 1920×1050. **Words is not special.** To a moving picture, first entry / re-entry: **words 6.53 / 6.60 s and 3.91 / 3.91 s; falls 6.30 / 6.30 and 3.96 / 3.94; grove 7.16 / 6.66 and 4.82 / 4.83 (worst of the five); peaks 5.85 / 5.78 and 3.83 / 4.06; cove 6.89 / 6.57 and 4.62 / 4.57.** **Named cause:** the build is only **205.6 ms** (the Meadow's own build reads 58.4), biggest phase lesson stations **101.1**; with the built island hidden before its first frame the entry falls **8,122.1 → 2,938.4 ms** (re-entry **5,204.0 → 1,628.9**), so **5.18 s of the 8.12 s is the first draw**. **1.49 s remains with nothing of the island drawn** and every entry has a second stop of **1.84–1.95 s** (Grove **2.62 s**) — both unnamed. **Tried:** slicing the draw over 16 render layers behind the veil → **15,263.9 ms against 8,122.1** (slices 12,574 ms, frames over 100 ms 3 → 12), so the code was reverted. **Nothing kept** except the probe's argument; the veil stays; no version bump; `windows-11.52-turn/` and the 11.52 zip untouched (zip `495acb54…c566b3f3`, pack 18 of 18). **Route** three runs: slow seconds **0 / 0 / 0**, `ms_max` 140.5 / 142.5 / 141.0. **Start:** idle **7,412 / 7,471** against 8,000, 8 loops **9,583 / 8,997** against 10,000. **Suite** `build/qa/220-suite` on `baba14e`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail, exit 0, SUITE PASSED**. **Next action:** cache the built `IslandRuntime` per zone in `meadow._load_island` (cap two) and write its refresh pass (hour, zone light, lantern/dark, gates, berry, arrival position); a re-entry should fall to **under 0.6 s**. Then split the 1.49 s remainder. Do not re-try layer slicing. **Not proven:** compilation vs upload inside the draw; the remainder and the second stop; one machine and one adapter; synthetic entries; no playtest. Detail `docs/qa/220-zone-entry.md`.

Updated: 12 December 2026 (219). **A Words entry stops the picture for 1.8–4.2 s because of the zone's own first draw, not the warm; the stop now sits behind the boot's dark veil. HEAD `723656f`.**

**219 — what a first Words entry costs.** 218 could not explain `WORDS_FARWARM ms=2325` in the 11.52 log. New exported probe `godot/world/qa_219_entry.gd` (`--qa-219-entry`, `STARLIGHT_QA_ENTRY_LOG=1`) writes **every frame** of an entry from the measurement EXE at 1920x1050 — its wall-clock offset, draw calls and whether the child had control — because a blocked main loop runs no `_process`, so the engine's own delta cannot see the stop. **Measured:** first entry of a session is **0.8 s build + 3.3–4.7 s with no frame + one 1.9–2.0 s frame + three frames of 103–146 ms (about 6.2–6.5 s)**; every re-entry is **0.2 s + 1.6 s + one 1.9 s frame (about 3.8 s)**, and a third entry is no cheaper. **The warm is not the cost:** on vs off changes the first frame by less than the spread (4,162 vs 4,152 ms; 4,095 vs 4,275), the warm's line reads **3,078 / 2,885 ms cold and 1,175 / 1,178 on a re-entry** while the block stays 1.9 s, and frame 1 draws 1,300 calls warm-on against 933 warm-off. So the 2,325 ms is **the arrival's first-draw frame with the far view in it**. **Options priced:** split the warm (no gain), warm earlier (the zone must be built first, so it becomes building it in view), drop the warm (entry unchanged, 215's 450 ms walk frame returns), cheaper far view (would show). **Kept:** `_request_travel` raises the boot's own `ColorRect` (`#111321`, full rect, `z_index` 1000), lets one frame paint it, runs the still-synchronous `_travel` behind it, and holds until two consecutive frames at or under 45 ms (5 frames measured). Before/after on one EXE, twice each, by `STARLIGHT_QA_NO_TRAVEL_VEIL=1`: first frame **4,937 / 4,755** veil off against **833.8 / 833.2** veil on, longest gap **1,867 / 1,877** against **3,823 / 3,870**. **Same total, different picture:** the frozen Meadow-then-glade is replaced by a held dark beat, and the glade appears once, whole. **The numeric goal was not met** — no frame near 100 ms — and the note says so. **Route** three runs: **slow seconds 0 / 0 / 0**, `ms_max` 138.3 / 199.8 / 144.8, mean 76.2 / 75.5 / 75.4 fps. **Start:** idle **7,572 / 7,397** against 8,000; 8 loops **8,761 / 8,651** against 10,000 — both hold. **Suite** `build/qa/219-suite` on `723656f`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail-lines, exit 0, SUITE PASSED**. The sealed `windows-11.52-turn/` pack and the 11.52 zip were not touched, no version was bumped. **Not proven:** the second 1.85–2.03 s block is unnamed; the veil was never photographed inside the stop; nobody has played it; one machine and one adapter; both entries synthetic. Detail `docs/qa/219-words-entry.md`.

Updated: 12 December 2026 (217). **Build 11.52 is cut, stamped, verified and sealed, and the seven sentences 216 failed are corrected. HEAD `4690ec7`.**

**217 — the docs first, then the build.** 216 listed six false sentences in `docs/qa/215-words-stall.md` and one misattribution in `docs/qa/213-words-light.md`; all seven are corrected in place, each with its false claim left visible, and 215 carries a corrections block plus one honest cost sentence. They were fixed before the export so the stamp matches the tree. **Version:** `godot/VERSION` and `project.godot` read `godot-alpha.11.52`; the EXE holds **one `alpha.11.52`, zero `alpha.11.51`**. Files that keep `alpha.11.51` on purpose: `CHANGELOG.md` (history for a shipped build) and the notes in `docs/`, `HANDOFF.md`, `MISSION_STATE.md` — rewriting those would falsify the record. **Pack** `godot/build/windows-11.52-turn/` from `4690ec7`, tree clean: EXE **208,430,968 B**, sha256 **`07021a58…3a0a86b7f`**; `SHA256SUMS` 1,614 B over **18** files, **18 of 18 OK**, sha256 `e412776c…aff3f9fc7`; 20 files in the folder, `BUILD.txt` written last. **Boots from the shipped EXE:** headless **`ok=true`, 37 checks, 0 failures** (`adapter=` empty, `window=(0,0)`); window **1920x1050, adapter AMD Radeon Graphics**, **`ok=true`, 38 checks, 0 failures**, nine stills each 1920x1050. **The new `_warm_words_far_view()` is confirmed in the EXE:** one **`WORDS_FARWARM ms=2325`** line, printed as the Words zone builds and **not** during boot; the headless run holds zero because the warm returns early with no display. **Credits, opened inside the pack before sealing:** `godot/ASSET_CREDITS.md`, 16,246 B, `821e95d1…bfa72`, bell heading **line 270**, bell row **line 272** (`bell_market.wav`), byte-identical to the source; it deliberately does **not** match `docs/ASSET_CREDITS.md` (13,315 B), which is the file 11.51 wrongly shipped. **Licence:** the pack now carries `LICENSE` (`MIT License`, line 3 `Copyright (c) 2026 kidseib2`), which no older pack had. **Zip** `godot/build/StarlightHollow-ally-11.52.zip` **142,337,229 B**, sha256 **`495acb54…70c566b3f3`**, 19 entries; fresh extraction: 19 files, 0 backslash names, 18 of 18 OK, all 18 payload files byte-identical. The first zip was rebuilt because `Compress-Archive` wrote `logs\headless.log`; only the forward-slash copy is counted. **Suite** `build/qa/217-suite` on `4690ec7`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail-lines, exit 0, SUITE PASSED**, and the runner's own summary sits unedited in the pack's `logs/`. **Not proven:** nobody has played it, no frame timing on the EXE, one machine and one adapter, the nine stills are 11.51's same stops, and the 0.46–0.66 s entry cost is measured on the probe tree. Detail `docs/qa/217-build-11-52.md`.

Updated: 12 December 2026 (215). **The Words route's repeatable 450 ms frame is the glade's far view, drawn for the first time under a walking child; it is paid at zone load now. HEAD `7532081`.**

**215 — the stall is named, fixed and gone from the walk.** 213 and 214 both saw one enormous frame on `qa_213_words_route` and could not attribute it. The same walk with a per-frame table (`qa_215_words_route.gd`) puts it in **3 of 3 runs at walk 69.4 m, (16.0, −30.3)**, t=15.77–15.82: **450.1 / 476.0 / 449.4 ms**, the one frame that first holds **814 draws instead of 117**, with the same 867,726 primitives every time. **Not** the probe (`QA_215_TRACE=0` -> 466.7), **not** the sprite program (75 `Sprite3D` hidden -> 464.2), **not** a spawn or load (nodes 4,589 and memory 199.3 MB flat), **not** the dusk override (applied at zone build), **not** a light or shadow map (10 visible lights throughout, no shadow-casting light), **not** the save, **not** a GC pause, **not** script time (10–13 ms). Drawing that one view before the walk (**519 ms**) removed it, so it is first-draw work. **Fix:** `_warm_words_far_view()` in `island_runtime.gd`, deferred from the Words zone's `_ready`, draws the far view once in a **320×180 `SubViewport` that shares the world and is never shown**, then frees it; `STARLIGHT_QA_NO_FAR_WARM=1` skips it, and with it skipped the **457.8 ms** frame returns. **After, three runs:** `ms_max` **204.1 / 200.5 / 141.1**, **76.0–76.2 fps** mean, p99 19.7–20.1 ms, **0 slow seconds in all three**. **Cost:** island swap to control **7,934 ms** without the warm against **8,429 / 8,500 ms** with it. **Suite** `build/qa/215-suite` on `7532081`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail-lines, exit 0, SUITE PASSED**. The nine false or misleading sentences 214 found in `docs/qa/212-words-zone.md` and `docs/qa/213-words-light.md` are corrected in place, each with its false claim left visible. **Not proven:** **140–204 ms** first-draw frames remain at other views on the walk; the exact resource is not named; one machine, one GPU, windowed; no child has walked it; no build was cut. **Next action:** if the remaining fifth-of-a-second hitches matter, warm more of the zone's views the same way at load, or give the travel a short cover and warm inside it. Detail `docs/qa/215-words-stall.md`.

Updated: 12 December 2026 (210). **The start was measured twice and not shortened: no route removes its cost without moving it. HEAD `87f1d15`.**

**210 — the start's bill is shader compile, and the four named routes are closed.** No game file changed (`godot/` is identical to `a1d005f`). `qa_180_fill`, six runs idle and six with eight busy loops, twice: with this agent working on the desktop the idle start read **7,316–7,907 ms** and the loaded one **9,655–10,000** (one run at the bar); with the desktop quiet the same tree and commands read **6,881–7,662** idle and **8,604–9,215** loaded, so the bars hold every run on a quiet desktop and the crossing was the desktop's own work (process and CPU record kept beside each run). The blocking step is `PERF warm turn`, **1,361–1,863 ms idle and 3,540–4,833 ms loaded**, 55–85% of the sweep. **Proved what it is:** replacing every visible mesh material for those two frames drops the stage to **261–542 ms** and the same cost reappears on the very next frame that draws the real materials — so ~80–90% of it is first-draw shader-program compilation on one thread, at 0.3–0.9 s a program (twenty sprite copies cost 855–1,052 ms for three programs). The world carries **21 material keys over 9 `ArrayMesh` formats**. **Tried and rejected:** giving every material the emission feature so a split family is one program (249 materials, `PERF warm unified=249`) made the sweep **+5.5 s** and saved nothing — reverted. Deferring the turned view moves the cost (measured again). A shipped warm cache does not exist on this renderer: `user://shader_cache` is written (34 files) and cleared by `--qa-cold`, but the start does not follow it (4-file run 5,643 ms, 34-file run 6,971 ms). **Route gate fails today:** 4 of 4 `qa_route_perf` samples read **49.9–53.7 fps mean**, 175–460 frames under 45, p99 119.8–124.3 ms, where 208 read 75.4–78.7 and p99 18 on the same code; the tree did not change, and I cannot attribute it (leading candidate: the AMD driver cache my own `--qa-cold` run cleared). **Suite** `build/qa/210-suite` on `87f1d15`: `tree=clean`, 68 entries, 3,094 pass-lines, 0 fail-lines, exit 0, **SUITE PASSED**. **Not proven:** no shortening exists yet, the 8-loop load is eight spin loops and not a busy Ally, nobody has played the tree, and the route failure is unattributed. Detail `docs/qa/210-start-savings.md`.

Updated: 12 December 2026 (205). **Build 11.51 is cut, stamped and proven to boot. HEAD `79b3273`.**

**205 — build 11.51.** Packaging only, so **no player-facing change**: the tree's only product edits are `godot/VERSION`, `project.godot` and two `CHANGELOG.md` lines. `godot/build/windows-11.51-turn/`: EXE **208,418,504 B**, sha256 **`5d6977a6…d44014af`**; `SHA256SUMS` 1,540 B, **17 of 17 OK**; the folder carries both run logs, the runner's `suite-summary.txt`, the credits and the nine pack stills, 19 files in all. Ally zip `godot/build/StarlightHollow-ally-11.51.zip` **142,412,590 B**, sha256 **`d785be9f…7b56e7f5`**, 18 entries, **17 of 17 OK** inside the unzipped copy. **Boots from the shipped EXE:** headless **`ok=true`, 37 checks, 0 failures**, `falls_build_ms=733`; windowed 1920x1050 on the AMD adapter **`ok=true`, 38 checks, 0 failures**, nine stills, `falls_build_ms=772`, `version=godot-alpha.11.51`; neither run log writes an exit code, so none is quoted. The EXE holds one `alpha.11.51` and no `alpha.11.50`. **Suite** `build/qa/205-suite2` on `79b3273`: **tree=clean, 68 entries, 3,094 pass-lines, 0 fail-lines, exit 0, SUITE PASSED**. **The first full run said `tree=dirty`** because this piece's own scratch script sat in the project root during it (all 68 entries passed anyway); the script was moved out and the suite was run again. 11.47, 11.48, 11.49 and 11.50 packs and zips untouched. **Not proven:** nobody has played it, no frame timing on the EXE, one window run on one adapter, and the grown-up corner and keys screen are not among the nine stills. Detail `docs/qa/205-build.md`, `docs/iterations/205-build.md`.

Updated: 12 December 2026 (201). **Build 11.50 is cut, stamped and proven to boot. HEAD `be271c7` + this commit.**

**201 — build 11.50.** `godot/build/windows-11.50-turn/`: EXE **208,418,504 B**, sha256 **`72189705…cce2ec8`**; `SHA256SUMS` 1,540 B, **17 of 17 OK**; the folder carries both run logs, the runner's `suite-summary.txt`, the credits and nine pack stills, 19 files in all. Ally zip `godot/build/StarlightHollow-ally-11.50.zip` **142,414,686 B**, sha256 **`e6d51c7e…521835c3`**, 18 entries, **17 of 17 OK** inside the unzipped copy. **Boots from the shipped EXE:** headless **`ok=true`, 37 checks, 0 failures**, `version=godot-alpha.11.50`, Falls built in 773 ms; windowed 1920x1050 on the AMD adapter **`ok=true`, 38 checks, 0 failures**, nine stills, Falls built in 826 ms; neither run log writes an exit code, so none is quoted. Version bumped in `godot/VERSION` and `project.godot`; the EXE holds one `alpha.11.50` and no `alpha.11.49`. **Suite** `build/qa/201-suite2` on `be271c7`: **tree=clean, 68 entries, 3,093 pass-lines, 0 fail-lines, exit 0, SUITE PASSED**. **The first full run was red** (`tree=dirty` from the new `.uid`, `ledge_grip` 3 failures); alone, that entry gave 2 red and 1 green, so it is intermittent, not this piece's doing — reported, not fixed. 11.47, 11.48 and 11.49 packs and zips untouched. **Not proven:** nobody has played it, no frame timing on the EXE, one window run on one adapter, and the two new screens were photographed by a probe of the same tree rather than by the EXE. Detail `docs/qa/201-build.md`, `docs/iterations/201-build.md`.

Updated: 11 December 2026 (191). **The Meadow market now has a moving colour line and a warm pool, and the pond bridge's far bank has a lit post. The market voice and a far-bank collectable are not delivered, with the reason and the cost.**

**191 — two places worth walking to.** One new function in `godot/world/meadow_world.gd`: a rope across the market square with **six cloth pennants** in one MultiMesh draw (`#a8322a`, `#e7b94f`, `#3a3f8f`, `#f1e6c8`, `#1f6f6a`, `#c9683a`), a new `_process` that tilts each flag 0.22 rad so the line ripples, three emissive lanterns over the counters, one warm `OmniLight3D` (`#ffcf8a`, 1.15, 10.5 m) as the pool, and a 3.1 m **post with an emissive head on the far bank at `(-17.6, 2.8)`**. **Paired 300-frame cost:** market **+0.41 ms** (12.20 -> 12.61), bridge near end **+0.13** (12.38 -> 12.51), deck **-0.12** (13.86 -> 13.74); worst 19.1-20.3 ms; **0 frames over 22.2 ms** in both runs. A second omni on the bridge was measured, judged not worth about 1 ms, and removed. **Not delivered:** the market bell (all pack clips are speech; a bell needs baking at -16 LUFS) and a far-bank collectable (no Meadow-hub pickup or relightable lantern type exists without a save change; about an hour to add one). **Stills** `docs/qa/191-places/` (six frames): the market before/after from the path at 12 m and the bridge near end before/after plus the deck's view of the far bank. **Not proven:** no hands, no motion watched, and the market still reads as stalls behind the Star Tree at 12 m. Detail `docs/iterations/191-places.md`, `docs/qa/191-places.md`.
Updated: 11 December 2026 (190). **Build 11.48 is cut, stamped and proven to boot. HEAD `8d8c7ef` + this commit.**

**190 — build 11.48.** `godot/build/windows-11.48-turn/`: EXE **208,384,176 B**, sha256 **`6004a55d…bd4f9e516`**; the folder carries its own notes, both run logs and four before/after stills, and `sha256sum -c SHA256SUMS` is **14 of 14 OK**. Ally zip `StarlightHollow-ally-11.48.zip` **137,164,467 B**, sha256 **`fa4a5e1e…c43da90`**, and 14 of 14 OK inside the unzipped copy. **Boots from the shipped EXE:** headless **exit 0, 36 checks, 0 failures**, `version=godot-alpha.11.48`, Falls built in 767 ms; windowed 1920x1050 on the AMD adapter **exit 0, 37 checks, 0 failures**, six stills, Falls built in 959 ms. The EXE was rebuilt from the clean commit `8d8c7ef` after the first export was taken on a dirty tree and thrown away; the green suite is `997d66b`, and `8d8c7ef` changes only the two version strings, `CHANGELOG.md` and the still blocks of the QA harness. **The audit found six claims to fix** — both build times taken from the discarded run, the phrase "tree clean", an unverifiable hash comparison, a stamp time that disagreed with `BUILD.txt`, and the folder's missing evidence — all six are corrected. 11.47 is untouched and still verifies 7 of 7. **Not proven:** nobody has played it, one window run on one adapter, no frame timing on the EXE, and the apron body and rock band are 184/185 numbers this piece did not re-measure. Detail `docs/qa/190-build.md`, `docs/iterations/190-build.md`.

Updated: 11 December 2026 (189). **The warm key now has a cool fill, island-wide: Words 81 -> 88 colours, falls 110 -> 121, peaks 90 -> 99, grove 87 -> 89, cove 85 -> 82.**

**189 — a second colour in the light.** The dusk sun is one warm direction at 0.55 energy, so terrain, straw, kerb and timber collapsed into one hue family. Two levers, measured one at a time on `qa_look_play`: **(A) a cool ambient** — the hour's ambient lerps 0.35 toward `#8fb6d8` at the same luminance (grove +6, peaks +7, falls +1, but **words -5 and cove -5**: rejected alone); **(B) a cool fill light** — a new `SkyFill` `DirectionalLight3D` at `#9fc4e8`, **0.22 energy**, pitch **-34 deg**, yaw **sun + 148 deg**, no shadows, no specular (grove +2, falls +3, peaks +4, words +2, cove -2, but words' contrast fell 0.137 -> 0.126); **(C) both, kept** — `AMBIENT_FILL_MIX 0.35` with `FILL_ENERGY 0.22`: words **81 -> 88**, falls **110 -> 121**, peaks **90 -> 99**, grove **87 -> 89**, cove **85 -> 82**, all means up 0.01-0.03. A softer pair (0.18 / 0.22) was measured and rejected (words 86, cove 82 — no gain). **Frame cost** (`qa_189_light_cost.gd`, 300 frames per zone, fill off then on): means differ by **-0.36 to +0.41 ms** with the sign changing per zone — inside the noise; grove is the only zone near the floor (19.8-20.2 ms mean both ways). **Stills** `docs/qa/189-light/` (ten frames): the field greens go cooler and the shaded faces lift; the sunlit path, cream stone, lantern pools and the pink sky keep their warm values, so it reads as blue-hour light and **not** as a filter. **Cost of keeping it:** words drops 0.137 -> 0.126 structure and is still the weakest zone, and cove loses 3 colours in the already-brightest zone (0.595 mean). **Not proven:** one run per configuration on one machine (cove reads 82-85 across runs), no motion, no other hours, no played build, no timing on an export. Detail `docs/iterations/189-warm-key-cool-fill.md`, `docs/qa/189-light.md`.

Updated: 11 December 2026 (188). **The Words colour pass kept no lever: colour is still 83 against 90. The suite is green on the unchanged tree: `SUITE PASSED`, exit 0, 64 entries, 3,022 PASS.**

**188 — four levers for the Words colour, measured one at a time, none kept.** Target 90 colour with 0.139 brightness; the glade stayed at **0.137 / 83** (`falls=0.142/109`). Stands measured before anything: A **0.146 / 77**, B **0.178 / 71**, C **0.211 / 90**. Levers, each alone: **(1) hue in the big fields** — two terrain-following ring meshes, `#a8c0a6` 9 m at (-7.2, 21.0) and `#d9c68e` 8 m at (7.4, 19.0), same value: A 77 -> **81**, B 72, C 89, but the still shows **a flat grey disc about 9 m across lying on the field** and a sand wedge at the frame edge — **reverted**; **(2) a lit straw stack `#efcf7a` (emission 0.35) and a slate stone `#7d94ab`** 8-10 m out: **80 / 71 / 91** — reverted; **(3) the 30 kerb stones in three tints** (sand/sage/cool grey, one batch): **79 / 72 / 93** — reverted; **(4) stronger cool blooms** `#5fd8c0 / #5f9ee8 / #9a6fe0`: with lever 1 in **82 / 72 / 90**, alone **78 / 70 / 88** — reverted. **Limiting factor:** one warm sun and one warm ambient at dusk collapse terrain, straw, kerb and timber to one hue family, and the levers with enough area (the terrain's vertex colours, the sky) belong to the whole island, not one zone. The Falls reads 109 on *materials* — teal water, brass, dark timber, cream paving, stone — which is the model to copy next, not more patch colour. **The walk-in spikes are not first-draw:** new `qa_188_words_warm.gd` warms the view for 180 frames then samples 300, and reads `worst=31.4 ms at_frame=218 over22=5` with **533 draws** on the worst frame, the same as its neighbours. Nothing to warm; nothing added. **Suite (`build/qa/188-suite2`, final tree): `SUITE PASSED`, exit 0, 64 entries, 3,022 PASS, 0 `FAIL` lines**, ~16 min; `build/qa/188-suite1` was started while the file was being edited and stopped, results void. Stills `docs/qa/188-words/` (five, 1920x1050). **Not proven:** no lever reached 90, the terrain-vertex-colour route was not tried, and the 31.4 ms frame was named as variance, not chased further. Detail `docs/iterations/188-words-colour-2.md`, `docs/qa/188-words.md`, `docs/qa/188-suite2.md`.

# Starlight Hollow — agent handoff

Updated: 11 December 2026 (187). **The suite is green: `SUITE PASSED`, exit 0, 64 entries, 3,021 PASS. The red `third_person` was a press taken while the child was still turning.**


**187 — the red `third_person` probe is fixed, and the suite is green.** On `a1f8dab` + this commit, `qa.ps1 -Out build/qa/187-suite1`: **`SUITE PASSED`, exit code 0**, **64 entries all `ok`, 3,021 PASS lines, 0 lines containing `FAIL`**, about 16 minutes; `third_person` **45 checks, 0 failures**. Cause, measured commit by commit with each commit's own probe and world files: `e9558b8` **44/0 green** (walk ends `(4.0,0.0,25.0)`, `reach=true`), `7e593c8` **36/5 red** (`(4.0,0.0,26.0)`, `reach=false`), `f58d37d` **36/5 with identical numbers** — the **184 apron body** moved the walk line and the 185 ledge rock band changed nothing. The third walk loop stops within 0.8 m of `(4.2,25.4)`; the apron's 54 slab lips deflect a leg that is still turning, so the stand ends 0.6 m south, the standing reach is missed, and the press went off **2.45 rad** from the shelf. **Fix:** one deterministic `Explorer._look` step per frame for the pre-press turn (wanted angle over the live sensitivity, bounded retries, prints `LEDGE face frames/error/yaw`) and a **new** check that the heading is inside 0.12 rad before the press. **Five runs in a row: 45 checks, 0 failures each**, all `frames=1 error=0.028`. The ledge is reachable from that stand in every green run, so this was a probe defect, not a game defect; no world file, art or build was touched. **Not proven:** whether a hand feels a 5 cm lip on the apron — no straight north walk over it was measured — and five runs is not thirty. Detail `docs/iterations/187-third-person-red.md`, `docs/qa/187-suite1.md`.

**186 — the suite on the Falls and Words tree, run to its exit.** `build/qa/185-suite1`, on `f58d37d`, one run that was left alone until it finished: **`SUITE FAILED: 1 script(s)`, exit code 1**, 63 entries, **2,752 PASS lines, 5 failures in one probe**, **14 min 18 s**. `third_person` (36 checks, 23 s) failed *the lip catch plays grab*, *the pull plays pull_up*, *the lip catch rumbles (2 -> 2)*, *the child ends on top (0.56 vs 3.19)* and *the ledge carries a zap target within reach*. Its own log shows the cause is upstream of the grab: the walk to the lip ended at **(4.0, 0.0, 26.0)**, about 2 m short, and `can_reach` read **false** (`lip=3.19 above_stand=2.84`), so no catch played. **Not diagnosed, not fixed, nothing weakened.** **184 and 185, recorded here for the first time:** Falls ranking **0.136 -> 0.141** against Words **0.139** (three stands 0.142/0.139/0.149 -> 0.146/0.144/0.150), the far fir lever **reverted** because it cost the ranked frame, the apron given its **54-box StaticBody3D** (dress 9 draws / 537 / 1 body), the landmark lamp measured (**+0.77 / +0.86 ms**); the ledge shelf re-stoned from the Falls band with a ten-rock band outside its body (**structure 0.171 / 0.157, unchanged**); the Words hue pass kept two levers and **reverted** the `grassB` shift. **Three numbers short:** Words colour **83 against 90**, Words brightness **0.137 against 0.139**, and single frames over 22.2 ms — Words **25.9 ms worst, 4 over**, Falls **23.0 ms worst, 1 over**, with means of 14.38 and 16.36 ms. **Next action:** make the `third_person` ledge walk reach the lip, then re-run the suite before any build. Verdict and logs: `docs/qa/186-suite.md`.
**183 — 11.47 is cut and the turn fix is proven.** Suite on the fixed tree (`build/qa/183-suite`): **64 entries ok, 0 FAIL, 3,020 PASS lines, no `FAIL:` in any entry log, `SUITE PASSED`, `EXIT=0`**. Firsts, three runs: first view change **13.9 / 12.4 / 13.1 ms** worst, pad bounce **21.3 / 14.6 / 14.0**, lantern zap **10.6 / 10.3 / 10.6**, 0 frames over 22.2 ms each. Idle fill, three runs on the final tree: worst **18.8 / 18.2 / 18.2 ms**, control **7,793 / 7,726 / 7,822 ms**. The sprite warm is invisible: the cover is black (mean 0.0005), no copy is left in the tree, and the first frame differs from a no-warm run in **0.73% of pixels**. **Build 11.47:** `godot/build/windows-11.47-turn/`, EXE **208,377,088 B** `8be56062…57c59b`, `sha256sum -c` **7/7 OK**, headless **exit 0 / 35 / 0**, windowed **exit 0 / 36 / 0**, engine reads 11.47; zip **132,287,946 B** `f9bd4a15…174411b`, 8 flat entries, clean inside. **Not proven:** nobody played it, no Ally run, no frame timing on the EXE, and the loaded control margin is thin (9.5–10.0 s against 10.0 s). Detail `docs/iterations/183-closeout.md`, `docs/qa/182-build.md`.

**182 — the first-turn freeze is gone.** Three passes could not name the 446–546 ms stall on the first turned frame. It was **draw submission, not script**: routed through `_look` it reads 501.6 ms with 1.5 ms of script and **480.0 ms of draw**. Hiding drawn objects one class at a time names it: MultiMeshInstance3D 537.2 ms, Label3D 530.4 ms, CPUParticles3D 537.1 ms — **Sprite3D 12.6 ms worst, 0 frames over budget**. The stall is the billboard sprite draw. Fix: a new cover stage copies all twenty authored `Sprite3D` (texture and every render setting) and draws them in one frame, then frees them; `SPRITE_WARM_BUDGET_MS = 4000` skips it when the sweep is already late, and a busy machine skipped it (14–15 ms) as intended. Idle three runs worst **22.1 / 18.9 / 18.0 ms**, control **7,808 / 7,907 / 7,764 ms**; loaded three runs worst **34.4 / 30.5 / 32.3 ms**, control **9,654 / 9,488 / 9,973 ms**; the first view change reads **14.3 ms** where it was 500. **Not run: the full suite on this tree, and no build was cut.** Detail `docs/iterations/182-turn-freeze.md`.

**173 — the 11.43 build is cut, proven and stamped.** `godot/build/windows-11.43-falls/` (eight flat files) and `godot/build/StarlightHollow-ally-11.43.zip`: EXE **207,705,512 B** `6ef09806…824e43c`, zip **131,700,933 B** `b472ff9d…f9ad69d`, `sha256sum -c` 7/7 OK, 8 flat entries. The EXE is from clean `918625e`, reports `godot-alpha.11.43` (both live version copies are right; there is no third), and boots **headless exit 0 (35/0)** and **window exit 0 (36/0)**. In the pack: Falls dress **8 draws / 532 pieces** (the 171 apron), **0 dress vertices inside 1.6 m** of any pad bed (closest 1.672 m), landings 3.211 m, wind 2.595 m in 1.6 s. Stills `docs/qa/173-build/`. **Suite run 1 green** (64 entries, 2,945 PASS, SUITE PASSED); **run 2 red on `north_walk`** — the walk in came within **1.01 m** of the south pad's **1.02 m** trigger and the pad fired; alone the probe is **16/0 twice in 6 s**. Reported, not tuned; **what moves her nearer in the suite is not diagnosed**, and a test-route change is the owner's call. One audit before the stamp found a false draw count, a `tail` exit code, an under-diagnosed margin and an uncommitted probe; all four fixed. 11.43 is +560 bytes over 11.42. Open: nobody has played it with hands, a child, a pad or a touch screen; no frame timing on this EXE. Next: the `north_walk` corridor decision, then the next roadmap item.

**171 — the Falls way in gets a paved landing.** The Falls was the weakest zone
on the look measure. Structure was fixed, not colour. Baseline reproduced first
on this tree: falls **0.130 / 112 colours**. A probe that hid the whole dress
proved the measure sees only **7 of 576 sample points** through 478 pieces of
knee-high ground, so the levers had to have area in the frame at 3-8 m. Measured
one at a time: reeds behind the terrace **0.130 -> 0.130 (reverted)**, a stone
face on the 165 bank **0.130 -> 0.129 (reverted)**, a **flag apron either side
of the way in 0.130 -> 0.134 (kept)**, rush stands on the west shoulder **0.134
-> 0.134 and 0.134 -> 0.133 (reverted — visible, but they cost the number)**, the
apron carried north and wider **0.134 -> 0.135 (kept)**. After: **0.135 / 112**,
`falls=0.135/112 words=0.139/79 cove=0.141/91 peaks=0.141/86 grove=0.143/86`,
so the Falls is still last and this is +0.005. Dress **8 draws / 532 pieces / 0
colliders**; Peaks dress **7 draws / 634 pieces** (first time written down,
`docs/qa/171-falls-look-2.md`). Cost 1920x1050 chase camera, three runs:
**12.55-12.76 ms (78.4-79.7 fps)**, apron +0.02 to +0.23 ms, no spiked pair,
**9.46 ms margin** to the 22.22 ms floor. `qa_169_pad_bed` **6/0**. Stills
`docs/qa/171-falls-look-2/171-01..03`. Suite, twice: **63 entries, 2,939 PASS lines, 0 FAIL, exit 0** (`godot/build/qa/171-suite1`) and the same again (`godot/build/qa/171-suite2`); `north_walk` 16/0 in both.
Detail `docs/iterations/171-falls-look-2.md`. **Open: nobody has played it, the
mid-distance vertical is untried from a viewpoint that can see it, and no
weak-hardware frame number exists.**

Previous (170): **the 11.42 build**.

`godot/build/windows-11.42-pads/`, eight flat files: EXE **207,704,952 B**,
SHA-256 `c1dbd12e61a09fe84890feaf98b2394bf9e2b681c1c62e4c505f77f4c3074a09`;
ally zip `godot/build/StarlightHollow-ally-11.42.zip` **131,699,639 B**, SHA-256
`d6dcaf55e8b5623bbaea23710488ff111424b9a68831a6476fe76ef66d14a5bd`;
`sha256sum -c SHA256SUMS` 7/7 OK; `windows-11.41-toys/` and the 11.41 zip untouched. The preset
and `project.godot` are byte-identical to the 11.41 commit. The EXE comes from a
**clean tree at `f80a4d3`** and boots **headless exit 0** (35 checks) and
**window exit 0** (36 checks), both 0 failures, from a new packaged route
`--qa-build-170` (`godot/world/qa_170_build.gd` + one flag branch in
`meadow.gd`; no gameplay, movement, colour or dress change). In the pack: both
shelf pads at **(7.0, 24.0)** and **(7.0, 20.2)**, aimed at the top's centre;
pads before the dress (21 vs 26); a no-input landing at **3.211 m** on the
**3.191 m** top, **0.24 m** and **0.44 m** from the centre, one launch, no grab;
the wind lifting **2.59 m in 1.6 s** under its **6.993 m** cap; **478** Falls
dress instances in **7 draws** with **0 vertices inside 1.6 m** of any pad bed
(closest 1.672 m); 656 Words instances. Four stills in `docs/qa/170-build/`.
Suite on the build commit (`build/qa/170-suite3`): **63 entries, 63 ok, 0 fail,
2,939 PASS lines, SUITE PASSED, exit 0**. One audit before the stamp found and
this pass fixed: an EXE from a dirty tree, a false "no new draws" CHANGELOG line,
a ride still that hid the pad with a caption band over every shot, a bed check
that passed on bounding boxes and printed green in headless, and a 467 that is
478. **Open: `north_walk` went red once in six runs under heavy CPU load (a
dodge reached the south pad's trigger: 1 launch, 1.01 m), so the walk is proven
on a quiet machine only and the probe was not retuned; 169/166/167 window probes
still have no `run_suite.sh` entry; no frame timing on this build; `VERSION`
stays `godot-alpha.11.22`, as 11.41 shipped it.** Detail `docs/qa/170-build.md`.

Previous (169): **the Falls pad beds clear themselves**. The pad merge moved `pad-shelf-north` to (7.0, 20.2), but the Falls
ground dressing still cleared the old spot, so a 1.25 m boulder at (6.6, 19.6)
stood on the pad's landing bed. `_add_falls_dress()` in
`godot/world/adventure/island_runtime.gd` now reads each pad's bed off the live
pad: the three typed-in pad entries are gone from `keep`, a `beds` array is built
from `bounce_pads`, and every scatter passes its own half width as `reach`, so
the whole 1.6 m circle is clear. `_add_move_toys()` now runs **before** the dress.
Measured new vertices not boxes: the north bed went from **668 vertices over
0.25 m, tallest 1.15 m at 0.09 m from the centre** to **0**; the trail pad from
3 to **0**; the south pad stays **0/0**. Dress is now 467 pieces in the same 7
draws and 0 colliders (165: 495). Same probe `qa_look_play`, same stand: falls
structure **0.130 -> 0.130**, colours **106 -> 111** (colours move up to 11 on
one commit, so that is noise), and the Falls is still the weakest zone of five.
`qa_165_falls_cost` **+0.17 ms** on 12.67 ms, floor 22.22 ms. New probe
`godot/tools/qa/qa_169_pad_bed.gd` (6 checks) measures the beds at each piece's
vertices and takes the before/after stills in `docs/qa/169-falls-pad-bed/`.
`qa_north_walk` never waited for control after `_go()`; its first leg walked 0 m
of 4 m on the merged tree with the Falls change stashed as well as with it, so
one `await _wait_control()` was added and the probe now reads **16/0**.
`qa_bounce_pad` **46/0**, `qa_165_pad_landing` **4/0**. Full suite on the final
tree (`build/qa/169-suite2`): **63 entries, 63 ok, 0 fail, 2,939 PASS lines,
0 FAIL, SUITE PASSED, exit 0**; the run before the probe fix
(`build/qa/169-suite`) was 62 ok, 1 fail, `north_walk`. Detail
`docs/iterations/169-falls-pad-bed.md`. No build, no export; `godot/build/` and
every zip untouched. Open: nobody has played it; the walk probe's route is still
flaky; the bed bar is a vertex test, not a solid test.

Previous (168): the shelf pad branch merged into the game. `165-pad-landing` came in as merge commit `c1fbc45` on
`godot-development`: the pad's no-input landing (`LAUNCH_SPEED` 11.2,
`SOLVE_GRAVITY`, an aim point per shelf pad, `push_from` and the flight carry),
the north pad at **(7.0, 20.2)** — 2.80 m off the trail walk line and 5.91 m from
the grab stand — plus `qa_165_pad_landing`, `qa_north_walk`, `qa_166_north_still`
and the `north_walk` suite entry. No merge conflict: the Falls/Peaks/Words look
code and the pad code sit in different parts of `island_runtime.gd` and both are
present. The 4 uncommitted pad files the main tree held were an **earlier draft
of the same 165 work**, missing only the flight carry (`pad_carry`) and the
`hold_jump` case; the branch holds every line of it, so the working copy was
discarded, not stashed.

**Gates on the merged tree.** Suite run A (`build/qa/168-suiteA`): **63 entries,
63 ok, 0 fail, 2,939 PASS lines, 0 FAIL, SUITE PASSED, exit 0**. Suite run B
(`build/qa/168-suiteB`): **62 ok, 1 fail — `north_walk` 3 failures**, so the two
runs do **not** agree. The cause is the probe's own approach, not the game: its
long walk to the grab stand bumped the wall and the walk helper's dodge-jump
pulled her up before the measured jump (`NORTH_SEAT at=(4.0, 3.0, 24.0)`). In run
A the same probe read **16/0**. The probe commit `bfd12c1` shortened the last
legs and repeats the turn; a further attempt (two short legs up the trail, verb
held off for the walk) was still red at the wrap and was reverted, so the tree
stands at `bfd12c1`. Probes inside run A: `ledge_grip` **15/0**, `third_person`
**44/0**, `bounce_pad` **46/0**, `wind_lift` **25/0**, `north_walk` **16/0**;
`qa_165_pad_landing` on the merged tree **4/0** (flight 4.20 m, touchdown 3.21 m).
No build, no export; `godot/build/` and every zip untouched.

**Open (168).** The north walk probe is flaky on its approach and needs a route
that cannot dodge into a pad or a pull-up. ~~The Falls dress `keep` list still
clears the **old** pad spot `[4.2, 21.65, 2.0]`, so its 1.25 m boulder at
(6.6, 19.6) now stands on the north pad's bed~~ — **fixed in 169**: the beds now
come from the live pads. Nobody has played the merged tree.

Previous (167): the Words glade gets a
near and a far band. The glade read last of the five zones on the look probe
(dusk, one dark olive floor), so `godot/world/adventure/island_runtime.gd` now
builds `_add_words_dress()`: **eight MultiMeshes, 656 pieces, 8 draws and no
collider** — pale straw tussocks in twelve drifts, coral peach bushes with every
third the zone's sage, a pale sand kerb on both sides of the worn way, trunk-brown
boulders, gold and peach blooms with one lilac drift, five tall page stones and
six short lantern posts with warm orbs. Every cleared spot is read from
`definition` (stations, puzzles, friends, portals) plus the worn way itself.
`qa_look_play` on the same stand: words structure **0.118 -> 0.139** and colours
**70 -> 79**; the ranking after is `falls=0.130/106 words=0.139/79 cove=0.140/92
peaks=0.141/88 grove=0.143/87`, so **the Falls is now the weakest zone and the
Words is third of five**. Structure beats the 0.129 target; **colour is 11 short
of the 90 target and that gap is recorded, not painted over**: the zone's palette
is one warm family and every new colour is in it. Cost in the Words on the chase
camera, two runs, 1920x1050: **18.20 ms / 55.0 fps and 18.45 ms / 54.2 fps**
against a 22.22 ms floor, with the dress's own cost **+0.14 and +0.40 ms** and
three clean pairs kept in each run. `qa_167_words_cost` now **throws away a pair
whose control sample is spiked** — a 166 defect. Probes `qa_167_words_look`
**12/0** (8 batches, 656 instances, 0 bodies, 16 walk-clear rays 0 blocked) and
`qa_167_words_cost` **3/0** per run. Four stills, 1920x1050 from the chase camera,
`docs/qa/167-words-look/`. Detail `docs/qa/167-words-look.md`. **Open: colour 79
against 90; no child has looked at it; one desktop machine, not weak hardware,
no weak-hardware number.**

Previous (165): the Falls middle gets a shape. The zone read as one flat green sheet from the 4 m chase camera, so
`godot/world/adventure/island_runtime.gd` now builds `_add_falls_dress()`: **seven
MultiMeshes, 495 pieces, 7 draw calls and no collider** — grass clumps in ten
drifts, leafy clumps, boulders, a kerb of set stones on the worn way and the bank
foot, cream/gold blooms, and a marked flag ring with standing stones at the wind
column's foot. `qa_look_play` on the same stand: falls structure **0.126 ->
0.129** and colours **86 -> 94**; the ranking after is `peaks=0.112/73
words=0.122/66 falls=0.129/94 grove=0.135/98 cove=0.139/81`, so **the Falls is
still third of five and peaks is now the weakest** — the measure did not move
far and was not changed to make it. Cost in the Falls on the chase camera, five
runs: **15.02-16.91 ms at 1920x1050 (59.1-66.6 fps)** and 15.05 ms at 1280x720
(66.4 fps) against a 22.22 ms floor. The added ground's own cost is **-0.01 to
+0.24 ms, and -0.18 ms in the audit: below the noise floor**, and **no
weak-hardware number exists**. Probes `qa_165_falls_look` **6/0**, `qa_165_falls_cost` **3/0** at each
resolution, `qa_look_play` **7/0**; full suite **62 entries, 62 ok, 0 fail,
2,908 PASS lines, 0 FAIL, SUITE PASSED, exit 0** (`godot/build/qa/165-suite2/`).
Five stills, 1920x1050 from the chase camera, `docs/qa/165-falls-look/`. Detail
`docs/qa/165-falls-look.md` and `docs/iterations/165-falls-look.md`. No new build
and no export. **Open: no child has looked at it; the measure barely moved; one
desktop machine, not weak hardware, no frame pacing.** This tree also arrived
with uncommitted pad work in `explorer.gd`, `bounce_pad.gd`, `qa_bounce_pad.gd`
and `island_runtime.gd` that is not part of 165; it was stashed while this piece
was committed and put back afterwards.

Updated: 11 December 2026 (164). The previous work is **a build a child can hold**:
the two new ways to move and the moved shelf pad are in a Windows build for the
first time. `godot/build/windows-11.41-toys/` holds the same **eight flat files**
as 11.40; the EXE is **207,655,024 B**, SHA-256 `2a4a94f4…f96b8`, and the ally zip
is `godot/build/StarlightHollow-ally-11.41.zip`, **131,650,989 B**, SHA-256
`22107831…3387c`. The preset and every rendering setting are byte-identical to
11.40's. The exported EXE boots **headless exit 0** and **window exit 0**, 14
checks and 0 failures each, from a new packaged route `--qa-move-toys`
(`godot/world/qa_move_toys.gd` plus one flag branch in `meadow.gd`; no gameplay,
look or movement value changed): the shipped Falls carries **3 pads** and the
**wind column**, the pad throws her **4.84 m** (0.38 -> 5.22) with one launch, the
wind climbs her **2.66 m in 1.6 s** to a **6.80 m** peak under its **6.99 m** cap
with one catch and one release, and the Falls builds from the pack in **914 ms**.
The input map, read inside the binary: jump Space+pad0, view V+pad10, zap
E+mouse1+pad2, tool Q+mouse2+pad1, pause Esc+pad6. Two stills, 1920x1050, in
`docs/qa/164-build/`. Full suite on this commit: **62 entries, 62 ok, 0 fail,
2,908 PASS lines, SUITE PASSED, exit 0** (`godot/build/qa/164-suite/`). One audit
pass fixed three packaged-proof bugs before stamping and recorded a dead
`qa.ps1 -Fast` slow-entry match. 11.41 is +9.38 MB over 11.40 because it also
carries 161's 833 re-encoded voice Oggs. Detail `docs/qa/164-build.md` and
`docs/iterations/164-handheld-build.md`. **Open: nobody has played the toys with
hands, a child, a pad or a touch screen; one window run on one AMD machine; no
frame pacing on this build.**

Updated: 11 December 2026 (163). The newest work is **one placement**: the shelf
pad moved off the trail walk. `pad-shelf-south` stood at (4.2, 26.35), 0.95 m
from the stone shelf's grab stand and inside its 1.02 m trigger, so a child who
walked the worn way in was thrown onto the 3.19 m top and never reached the
pull-up. It now stands **east of the shelf at (7.0, 24.0)**: 2.80 m from the
trail walk line, 3.13 m from the grab stand, 1.78 m from the east face with its
leaf bed 0.62 m short of the stone. The shortcut holds — the pad fires 1.02 m
out, she crosses the east face ~1.4 m above the top, and one step lands her at
3.21 m, 0.42 m from the top's centre, 40 frames, no pull-up; peak 5.21 m. The
step is the verb: letting go alone drops her on the grass beside the rock. One
line of product code; no movement constant, shelf height, wind value or other
art. `qa_bounce_pad` 31/0 (same numbers three times), `ledge_grip` 15/0 (was 3),
`third_person` 44/0 (was 6), `qa_wind_lift` 25/0, `qa_touch_arc` 16/0; full
full suite **twice, both clean**: run 1 and run 2 each **62 entries, 62 ok, 0 fail,
SUITE PASSED, exit 0**, 2,908 PASS lines, 0 FAIL (`godot/build/qa/163-suite1`,
`godot/build/qa/163-suite2`), with the same shortcut numbers in both. New still `docs/qa/162-move-toys/162-04-pad-and-shelf.png`
from the child's own camera. Detail `docs/iterations/163-shelf-pad-move.md`. One
audit pass; open: only the let-go-and-step pattern is measured, and **nobody has
played it with a child, a pad or a touch screen.**

Updated: 11 December 2026 (162). The previous work is **two new ways to move**,
both in Tallybrook Falls. Three **leaf pads** launch at 12.6 m/s: 4.94 m of rise,
1.65 s of flight, a squash-and-pop, a boing, leaf bits and a camera dip of
-0.176 m; the two beside the stone shelf put the child on its 3.19 m top without
the pull-up. One **wind column** lifts a glide at 1.8 m/s (1.02 m/s measured),
climbs 6.49 m, stops at its cap and lets go at -0.83 m/s, ending on a stone perch
6.38 m over the floor. No movement constant changed. Probes `qa_bounce_pad` 31/0,
`qa_wind_lift` 25/0 and `qa_touch_arc` 16/0; cost 0.12 ms a frame. Stills
`docs/qa/162-move-toys/`, detail `docs/qa/162-move-toys.md`. **The suite ran on
this tree: 62 entries, 60 pass, 2 fail.** `ledge_grip` (3 of 15) and
`third_person` (6 of 36) are red for one cause: `pad-shelf-south` stands 0.95 m
from the shelf's grab stand, inside its 1.02 m trigger, so the walk in is thrown
onto the 3.19 m top and the pull-up is never reached. That is a placement call
for the owner; no probe or pad was moved. `qa_wind_lift` was fixed to read the
steady climb (1.80 m/s) instead of a window that held its ramp. **Open: nobody
has played the toys with a pad, a touch screen or a child.** The 11.40 build and
the ally zip are untouched.

Updated: 11 December 2026 (161). The newest work is **one loudness for every
spoken line**. All 833 Oggs were measured and given one fixed gain to -16 LUFS
(±1 dB band): 831 land in it, median -16.47, highest true peak -1.75 dBTP, nothing
clips. In the running game a line peaks 28.7 dB over the loudest effect when both
play and sits 19.3 dB over the summed beds. Gates: suite 59/59 SUITE PASSED, pad
30/0, voice_channel 8/0, find_line 27/0 (new held-story-line case), meadow_return
14/0, mix_margin 5/0. Detail: `docs/qa/161-audio-mix.md`. Next: a person listens —
nobody has heard this mix, and how the limited plosives sound is still open.

Updated: 10 December 2026 (155). The previous work is **the child holds the tools**.
The Starbolt and the Leafwhisk ride a BoneAttachment3D on hand.R in third person
with one seat written in bone space, so every clip carries them; first person
keeps its view model alone. qa_held_tool 24/0, cost -0.3 fps. The stamped build
is godot/build/windows-11.38-tools (godot-alpha.11.22, 198,237,496 B) and the
ally zip is refreshed from it. Next: the grip is placed by eye and the whisk
needs its own run and grip stills.

Updated: 10 December 2026 (154). The previous work is **an edge for the falls**.
The tree was audited at 24e0f7f and its findings fixed (foam path deleted, a find
no longer swallows a holding line, the speech marker tested by type). The falls
now has one MultiMesh stone lip with three posts at 0.103 -> 0.113 structure,
fourth of five zones. The terrain layers cost 3.6 fps as written and 0.0 fps now
that they reuse the ground's own detail samples. `qa_base` owns the probe
walkers; suite 59/59, pad 30/0. Next: the flat green middle of the falls.

Updated: 10 December 2026 (153). The previous work is **the falls ground, the
find voices and a find that always speaks**. The terrain shader has optional
scree, run-off and foam layers, off by default; the falls asks for scree 0.44 and
run-off 0.34, reading 0.101 -> 0.105 structure and 72 -> 77 colours. A foam band
looked good on the number (0.113) but washed the whole field, so it was removed.
The three second-run finds are baked (-20.4 to -20.6 LUFS) and in the exported
pack; a find now cuts in over a running line (`_speak` force + a `"must"` marker)
and `qa_find_line.gd` proves it 22/0. Suite 59/59, pad 30/0.

Updated: 10 December 2026 (152). The previous work is **the pond rim, the look
measurement and three second-run finds**. The pond rim now carries a stone kerb
(`PondRimStones`, one MultiMesh of `Rock_1`, one draw call, no new collider);
from the chase camera 13.0 m out, 2.4 % of frame samples change when it is
hidden. `qa_look_play.gd` measures every zone from the chase camera: cove 0.142
leads and **falls 0.101 is weakest**; the falls look pass was tried three ways
and did not move the number, so it was reverted and is open. Grove
`grove-tin-kettle`, words `words-paper-boat` and cove `cove-brass-button` are
finds that wait for the zone star; `qa_second_run.gd` 24/0 proves the walk, the
payout, the caption and no return after a reload. **Open: those three lines have
no baked voice clip.** The 11.37 build and the Ally zip are untouched.

Updated: 10 December 2026. The current checkpoint is **the third-person
merge** on `godot-development` at `4041268` (merge commit; the work branch is
`third-person` at `1d1f6e7`). Third person is the default view: the animated
22-bone body with a cape, a 4 m chase camera, and a toggle on V, pad RB, the
Comfort View button and touch ◉; first person keeps the Starbolt. Retune on the
merged tree: jump apex 2.88 m / 1.40 s, glide 1.08–1.17 m/s across runs, ledge lip 3.19 m and
3.79 m on top, camera 4.47 m with 0 hits through all three; no movement value
changed. Merged suite **59/59 SUITE PASSED**, exit 0
(`godot/build/qa/151-merge-suite2`); pad 28/0; touch 16/0. The reticle is now
first-person only (four stills, `godot/build/qa/151-reticle/`), and the Comfort
View row follows every view change (pad 30/0). **Stamped build**
`godot/build/windows-11.36-third`: exe 198,112,464 B, sha256 `bf4bd67f…83ca`,
commit `5861c6d`, suite 59/59 exit 0; Ally zip 121,823,113 B, sha256
`b7e3e7ee…ae8b`. The feel pass (`b624bd7`) adds the land dip (0.054 m), a
0.915 body squash, 14 dust puffs on lands/turns/footfalls and one short rumble
per land (jump-gated), per zap and per grab; turn settle 58 ms, land settle
176 ms, camera lag 0.030 m in a jump, stop 0.24 m unchanged. Stills in
`docs/qa/151-feel/`. **The 11.37 build is cut:** `godot/build/windows-11.37-feel`
(exe 198,115,040 B, sha256 `bc1f61a1…24bb`, commit `b624bd7`, suite 59/59, pad
30/0, feel 13/0) and `godot/build/StarlightHollow-ally-test.zip` (121,825,159 B,
sha256 `56952b40…2af9`) is the file to play. Next: the handheld playtest on that
zip, the hardware pass, and a physical-pad turn still.

Updated: 8 December 2026. Read `AGENTS.md` for the permanent rules, then
`MISSION_STATE.md` for the live checkpoint and this file for what the last
session left. The current checkpoint is **the Meadow's run beat** (route probe
29/0, suite 2,574 pass, stamp `builds/2026-12-09_0135_11.22-meadow-run2-dev/`;
no new tag).

> **Latest checkpoint — a driver that looks, and returns withdrawn (9 December 2026, `godot-alpha.11.22`; no new tag).** The windowed `first_sixty` wedge is fixed: the test driver now casts three rays (ankle, waist, eye) 2.1 m along the aim and at ±0.4/0.8/1.2 rad, taking the smallest clear heading, so it steps around the market crate at (11,-1,22) instead of pressing into it. Windowed `15.flake3`: **37/40 points, 31.0/min, worst gap 5.3 s**; headless suite `15.suite`: 31/40, 27.0/min, 4.6 s, **SUITE PASSED, exit 0**. Two honest limits: 40/40 is not reachable in 60 s by any run (the green headless gate itself reaches 31/40), and the windowed 5.3 s gap at the pond hedge is 0.3 s over the smoke's 5.0 s check (headless 4.6); no ceiling was raised. The returns pass (three secrets, three post-arch lanterns, six baked Kokoro lines, a walk-based probe) was built and then **withdrawn**: the probe `15.returns` paid the Words pebble but did not reach the Meadow bell or Grove star, no lantern woke, and narration ids were not captured, so the whole change was reverted rather than shipped broken. Record: `docs/iterations/108-driver-and-returns-13.3.md`. No new stamp: nothing that ships changed; the 1930 stamp (197,261,080 B, SHA-256 `e153ffd2fd0972a3a8db81811ae1d0db94832aa11bb3cd2a0c929af945dd2ff4`) still stands. **Automated evidence only.** Next: prove one zone of the returns pass with the probe before building the other two, listening on `game._record` for the caption.

> **Previous — the worn path answers a child's feet (9 December 2026, `godot-alpha.11.22`; no new tag).** The route had a beacon but no event. Every worn disc now carries a dim gold ember; running within 2.4 m wakes it with a rising note (659.25 / 783.99 / 987.77 Hz, built by `AdventureSound` like every other effect), and at sixteen discs the beacon answers: the last two at the gate wake with it, a ring climbs the 9.5 m post, the halo swells, the light peaks at **2.45**, a four-note chord sounds, and ten seconds later the line dims itself so it can be run again. No press, count, reward, save key or menu; reduced motion keeps the embers still and skips the ring. The probe found the old straight line crossed the pond: at `z=8` it ran at `x=-14.3` inside a solid rim around `(-16,8)` of 7.4 m radius, so discs between 30 % and 50 % sat under water and the walk stopped dead on the rim. The line now bends east of the water through `(-6,18)`, `(-5,6)`, `(-11,-2)` to the arch: **59.1 m**, 19 samples, 18 discs, crest `(-14,-1,-4)` view 0.86, lens 76.0°. The willow stays at `(-4,12)`: a move to `(6,9)` put its body on the opening density route and chapter 2's arch walk, so it went back; the pond hedge is still in the mid view, and the path and beacon beside it are clear. Probe **29 checks, 0 failures, 81 s** (`godot/build/qa/13.14-route/`): 19/19 clear sightlines, 7 of the first 10 discs in frame at spawn, light 0.90–1.40, mid frame 58 % open, crest frame 83 % open, 4 discs woken by feet, 18/18 at the finish (16 by foot, peak 2.45), self-reset, 5 lit on a second run and a partial run not counted, walk 21.2 s. Chapter 1 **84.5 s / 13 / 9.2 per min**, payoff frame max **17.2 ms, 0 over** (`13.23-opening`; probe red only in its known chapter-2 tail; benchmark 86.5 / 13 / 9.0 / 14.22). Chapter 2 **32/0** cold (ask 11.9, hint 19.4, payoff 22.4, 4, 10.7/min, frame 18.32 ms, 0 over of 244; `13.24-ch2`) and **8/0** resume `paid=true asked=false target=true sky_awake=true` (`13.24-ch2r`). Suite **2,574 PASS, 0 FAIL, exit 0** (`13.21-suite`). Stamp `builds/2026-12-09_0135_11.22-meadow-run2-dev/`, **197,254,976 B**, SHA-256 `1b2120c2eca28141c6973c7748927f957f4332daa98894220d4c4e9915b12d5f`, code `3935953`. **Automated evidence only: no child, controller, touch or hardware review; one first_sixty run in this session stopped at 12/40 with the same code the green suite ran, and the full suite then passed on that tree — recorded as an unexplained environmental failure.** Next: play it with a child and watch whether they run the line a second time; then one movement-answer beat on another zone's first walk.

> **Previous — the Meadow shows a child where to go (8 December 2026, `godot-alpha.11.22`).** The son's complaint was that the game never made him want to go anywhere; this pass is the Meadow's way out. A **9.5 m brass beacon** with a breathing amber orb, a halo and a foot light stands on the Letterleaf Grove arch and is on screen from the spawn gate at **`(313, 236)`** in 1280×720. Eighteen worn discs and one-sided edge stones draw a **54.9 m** path from spawn `(0,-1,30)` to the arch `(-30,-1,-16)`; the crest is the highest late point in 55–92 % of it whose forward view fan is at least half open (`(-25,-1,-8)`, fan 0.67), where the lens opens 70° → **76.0°** for 12 s, once, only after chapter 1 is paid, and never under reduced motion. The lens is `Explorer.vista_kick`, driven inside `_physics_process` because that is the only writer of `camera.fov`; a direct tween read 70.0° at the crest and was replaced. Probe `tools/qa/qa_meadow_route.gd`: **18 checks, 0 failures** (`godot/build/qa/12.47-route/`), **18/18** path samples clear to the beacon from eye height, **7 of the first 10** worn discs in frame at spawn, light energy swinging **0.90–1.40**, the beacon orb on screen at the crest, the crest frame **100 % open** past 20 m, a real-input walk in **14.6 s**, stills `meadow-route-01-spawn`, `-02-mid`, `-03-crest`. Chapter 2 stays the same beat: cold **32/0** (ask 11.8 s, hint 20.5 s, payoff 23.5 s, 4 interactions, 10.2/min, payoff frame 21.73 ms, 0 over of 254; `12.41-ch2`) and second boot **8/0** `paid=true asked=false target=true sky_awake=true` (`12.41-ch2r`). Chapter 1 was not edited; it re-measures **84.2 s** to payoff, **14** total interactions, **10.0/min**, 0 forced control, payoff frame **16.84 ms, 0 over** of 1,505 (`12.40-opening`), with its probe red in the known-broken chapter-2 tail, so the 86.5 / 13 / 9.0 record stands beside it. Suite **2,573 PASS, 0 FAIL, exit 0** (`12.39-suite/`). Stamp `builds/2026-12-08_1554_11.22-meadow-route4-dev/`, **197,249,104 bytes**, SHA-256 `1fed42e85807de72f1f649f99d818ae6b529049e57176b28e293d960be343057`, tree `72a7ce0` clean at export. **Automated evidence only.** Next: put the same beacon language at the Grove's own exits, and have a person look at the crest still.

> **Previous — chapter 2 is a reward now (8 December 2026, `godot-alpha.11.22`; no new tag).** The little return lantern breathes as you approach, needs a **held** point (1.1 s) instead of chapter 1's tap, brightens while you hold it, then sends its flame 81.5 m across the meadow to wake the first sleeper on arrival; the post goes soft because the light left. Ask 11.9 s, hint 19.2–21.4 s, payoff 21.6–24.3 s, 4 interactions, 9.9/min, payoff frame 20.01 ms with 0 over; returning child 0.0 / 7.1 / 16.5 / 19.5 s. Probe 32/0 (`godot/build/qa/11.74-ch2a`), second boot 8/0 (`11.74-ch2b`). A first-play Ogg decode on the payoff clip was the cause of a 1-frame 22.5–25.6 ms spike; Decoding the three `meadow-return-*` streams at boot fixed it. **Automated evidence only.** Next: use the same clip warm on any other beat that starts a fresh line, then the staged puzzle rows.

> **11.22 fixes the lit payoff from a measured cause; `golden_bud` is narrowed and still red (8 December 2026, `godot-alpha.11.22`; no new tag).** Audit 2’s two source gaps are closed: `_apply_lit()` only assigns materials cached at setup, and `StarlightLanternPlinth` is built at boot, hidden in Meadow and shown in Words. The payoff was **583.8 ms of music synthesis**, not rendering: `PERF payoff total=586.9 audio=583.8` named `sound.set_zone("wishing-lights")`, which built a 19.2 s theme and a 7 s ambience in GDScript on the reveal frame. Both now build behind the first-view veil (`AdventureSound.prewarm_themes`, `_ambient_stream` cached), and two cold runs measure **17.95 ms** and **17.08 ms** with **23/23 checks, 0 failures** each, and the hidden handoff warmup now prints its own cost (**13.9–15.6 s**). `golden_bud` remains a repeatable **143.17 / 127.11 ms** pair: hiding the 250-mesh `star_tree_alpha8` model, the crown orb and the HUD each leave it at ~138 ms, script on the frame is **0.6–1.4 ms**, and warming the model and the exact 59.7° pitch does not move it. `Performance.TIME_PROCESS` lags several frames (158 ms and 303 ms on 12 ms frames), so only stopwatch lines are trustworthy. `project.godot` is 11.22, and the QA PNG worker is joined so the packaged run no longer segfaults on exit. Suite **48/48 PASS, exit 0** in `godot/build/qa/11.22-suite-final3/`. Dev stamp `builds/2026-12-08_0645_11.22-dev/`, **197,089,096 bytes**, SHA-256 `a54dcabbaac091f31c55f5ddc42a1117ca5867ee05af9fef4b22295be0e1826b`. **Automated evidence only.** Next: a renderer-level trace of the first steep look-up; do not relaunch it as another warmup guess.

> **Previous — 11.21 instruments both opening stalls and keeps both red (8 December 2026, `godot-alpha.11.21`; no new tag).** The packaged `golden_bud` spike records **15.99 ms process**, **5.53 ms physics** and **329 draws**; the following sample reports a contradictory **365.53 ms deferred process** time. A separate GPU profile probe peaked at `mossy_vines`, not `golden_bud`, so the exact counter is still open. Script work inside `_opening_complete` totals ~1.3 ms; the cost is not a draw burst. Two cold runs: **143.85 ms** and **136.70 ms**, two over-budget frames each, 46/46 content checks. The lit payoff is **578.25 ms** and **595.74 ms** cold, with 9 ms process and 121 ms setup; a targeted plinth/sky warmup lowered the first run from 602.29 ms, but the remaining ~470 ms is still unisolated. Both probe runs are **23 checks / 1 failure**. The +5 s hand-off still is `11.21-opening-handoff.png`; all three hand-off assertions pass and the exact next-want caption is visible. Full suite **48/48 PASS, exit 0** in `godot/build/qa/11.21-audit2-suite/`. The unproven sky-only warmup and unrelated lesson cache were removed; star, GateBloom, hub and voice prewarm experiments were also removed because they did not fix either stall. Stamp `builds/2026-12-08_0625_11.21/`, **197,084,296 bytes**, SHA-256 `5fcdd342c7a33cc06e6ae2a446a35b4040d42cd0771f410d9aa6e64c5bd30cc0`. **Automated evidence only.** Next: an engine/renderer fix for the deferred setup batch, or a GPU/driver trace finer than Godot's setup timer.

> **Previous — 11.20 centres the lantern and measures the hand-off, with the cold `golden_bud` stall still open (8 December 2026, `godot-alpha.11.20`; no new tag).** Spawn now aims at the Starlight Lantern body: its destination point moved from the clipped upper-left **`(354,86)`** to **`(616,323)`** in 1280×720, fully in frame; Grove and Words still project it at `(362,97)` and `(362,98)`. After the lit payoff, the existing **`opening-lantern-next`** line is protected from ambient Honey quips for **12 s**, and two small sleeping return lanterns are visible in the same sky from the first view. At **payoff +5 s** the harness reads the exact caption **“I wonder who lit the other return lanterns. Let's go find them.”** and projects a next-want point inside the player's camera: **22 checks, payoff-frame check failing at 728.0 ms**, 123 s cold route, **88.4 s**, **14 interactions**, **9.5/min**, 0 teleports / 0 forced control; spawn and hand-off assertions pass. `opening-lantern-ask` and migration inference are unchanged. **The repeatable cold `golden_bud` stall is still present:** 11.19 measured **142.71 / 133.33 ms**; voice warm **147.7 ms**, script steps **0–1 ms**, high-pitch warm **135.52 ms**, cold instrumented **139.34 ms** versus warm 13.77–15.83 ms; 282 draws at 16.279–16.285 s and a `star_tree_alpha8` hit point to cold first-view renderer work. It is documented and not relocated; the new payoff probe also found a separate repeatable **728.0 ms** render stall at the lit payoff, unfixed (`docs/iterations/96-opening-spawn-and-handoff-11.20.md`). Full suite **48/48 PASS, exit 0** in `godot/build/qa/11.20-suite-final5/`; packaged smoke exit 0 at **87.6 fps mean / p95 12.96 ms**, max **139.43 ms**, 908 mean draws; packaged first-five **46/46 checks, 0 failures, 0 soft locks**, but **`performance_pass=false` / `beat_gate_pass=false`** with two repeatable **`golden_bud`** frames at **142.82 ms (16.250 s)** and **133.33 ms (16.621 s)**; 135.5 fps mean, p95 11.11 ms. Stamp `builds/2026-12-08_2017_11.20/`, **197,083,992 bytes**, SHA-256 `f650844660677715c4a1e41cd2d0e677be69a09d1be8facdf2391bf334960ce2`. **Automated evidence only; no human, child, controller or touch review.**

> **Previous — 11.19 gives the opening a destination and a chapter that resolves (8 December 2026, `godot-alpha.11.19`; no new tag).** A huge dark **Starlight Lantern** hangs over the Words glade at `(-38, 34, -38)` with a brass cage, tapered gold light tower and sky line; it is visible from spawn and at both thirds of the real route. Honey asks for its **star wick** in the Grove storybook; the line changes while carrying it and at the plinth. The wick is a proximity pickup; arriving auto-lights the lantern for good with a warm body, bright halo, motes, `restore`, `wishing-lights` and saved `star-lantern-lit`. Words opens after three sunbeams so the loop is reachable. All **14** opening stations suppress their worksheet prompts through `opening_arc`, the correct pad/stone gets a warm prop cue, the HUD objective card is hidden and the old `GUIDE`/“Zap a sign” prompts are gone. Cold-start harness: **89.4 s**, **12 interactions**, **8.1/min**, destination visible at spawn `(354,86)`, Grove `(362,97)` and Words `(362,98)`, **0 teleports / 0 forced control**, payoff and disk wick reload verified, `19/19 PASS` in `godot/build/qa/11.19-opening-loop-final12/`. The carried wick is a visible gold curl held in the first-person view; no worksheet caption is visible at spawn, Grove or Words. The route reports live counters (0 teleport frames, 0 forced-control frames, 0.13 m largest step); a legacy mid-opening save without the flag infers it once on load. Full suite **48/48 PASS, exit 0** in one uninterrupted run (`godot/build/qa/11.19-suite-final6/`). Stills `docs/screenshots/11.19-before/` and `11.19-after/`; iteration `docs/iterations/95-opening-loop-11.19.md`. Windows stamp `builds/2026-12-08_0221_11.19/`, **197,081,448 bytes**, SHA-256 `b97c244c…a61c32`, version `godot-alpha.11.19`; packaged smoke exit 0 at **73.8 fps mean / p95 13.89 ms**, max 130.26 ms, 1,083 mean draws; packaged first-five **46/46, performance_pass=True**, 133.3 fps mean, p95 11.67 ms, max 142.71 ms at golden_bud. **Automated evidence only; no human, child, controller, touch or listening review.**

> **Previous — 11.17 makes Lantern Hollow a real final chapter, walks it to the wish on the packaged EXE, and proves the Grove/Peaks beats (7 December 2026, `godot-alpha.11.17`; no new tag).** Hollow now has **4 station lessons, 3 staged puzzles, 2 new finds and a spoken Moon Observatory wonder**: lantern pattern, four-wish carry, moon word, two-plus-one lantern count, low/middle/high bells, moth word-stone, Wishing Starwell, Moon Paper Boat. The festival bells now lead to the lantern pattern as the final key; the wish is gated on it. **19 new Kokoro lines** are baked and preloaded; body verbs use `LessonStation`; lantern rows, bell posts, moth, Starwell and Paper Boat are authored code props; counts are **33 stations / 29 physical / 4 memory**, **20 staged / 11 body-verb / 3 page / 1 rhythm / 5 Falls crossing**, **9 quiz-shaped of 53 learning stops**. The packaged Hollow finale writes `hollow-finale-1920x1080.json`: **39/39 checks, 0 failures, 0 soft locks, 0 fallbacks**, walks the Meadow arch, lights the welcome lantern, rings all three bell stones, steps moon→star→moth, completes the wish, reloads the disk save with no second wish and opens/closes the book; **111.9 fps mean, 8.93 ms mean, 11.50 ms p95, 13.30 ms p99, 150.00 ms max, 14 load frames over 22.2 ms**. The Grove/Peaks route is **32/32, 0 failures**, both pages earned through real walking/aim/E, saved and reloaded with no second page: **118.7 fps mean, 8.43 ms mean, 10.61 ms p95, 12.27 ms p99, 150.00 ms max, 20 load frames**. The first-five gate on the same EXE is **46/46, 0 failures, 0 soft locks, 0 fallbacks, 0 frames over 22.2 ms: 146.0 fps mean, 6.85 ms mean, 10.00 ms p95, 13.03 ms max**. `old_save` writes and reloads a literal 11.16-era save, keeping every old ledger and inventing no Hollow id; the known one-key dual `words-cat` count is recorded, not fixed. The full suite is **41/41 PASS, exit 0**, parse gate **152 scripts / 3 shaders / 0 broken**. Stamp `builds/2026-12-07_0549_11.17-final/`, **197,395,312 bytes**, SHA-256 `e2d397e7…8283f7`; evidence `docs/qa/11.17/`. The `words-cat` collision remains **unfixed by design**: `docs/qa/11.17-words-cat-risk.md` shows the old key cannot distinguish the C-A-T station from the Word Tree and every mapping loses or invents progress. **Automated evidence only; no human, child, controller, touch or listening review.**
>
> **11.16 lands the final two resident beats and converts the last non-memory station rows (7 December 2026, `godot-alpha.11.16`; no new tag).** **Bramble Puff's Quiet Dell** and **Snow Puff's Warm Spot** are walk-up/E Story beats with authored code props, baked lines, one page, one payout and prewarm; the inventory is **7/7**. **25 physical / 4 quiz station rows** and **13 physical / 5 quiz staged rows**: the four memory rows and five Falls rising-bridge rows are deliberately kept and justified in `docs/education-inventory.md`. Honest total **9 quiz stops of 47**. New tests `character_beats` and `lesson_conversion`; **suite 39/39 PASS, parse gate 148 scripts / 3 shaders / 0 broken; two packaged 1920×1080 routes 46/46, 0 failures, 0 soft locks, 0 fallbacks, 0 frames over 22.2 ms (132.67 / 134.40 fps mean, worst 14.58 / 14.38 ms)**. Stamp `builds/2026-12-07_0256_11.16/`, 196,516,848 bytes, SHA-256 `a212541d…5e1040cf`; evidence `docs/qa/11.16/`; stills `docs/screenshots/11.16-character/`. The known `words-cat` identity collision (station and Hollow Word Tree share `checkpoint.solved["words-cat"]`) is documented and left open because a safe rename needs a save migration. Both 46-check packaged routes are Meadow first-five only; the new Grove/Peaks beats have headless 7/7 and windowed prewarm proof, not a packaged route visit. **Automated evidence only.**
>
> **Previous — 11.15 lifts the two weakest whole zones and replaces the repeated W-09 portal prop (7 December 2026, `godot-alpha.11.15`, stamp `builds/2026-12-07_0938_11.15/`; no new tag).** Tallybrook Falls and Pebblecount Cove now use physical verbs for ten former answer rows: Falls has four carry stations and one ordered step circuit; Cove has five carry stations. `cove-memory` is deliberately kept as a demonstrated row. The total is **12 quiz-shaped / 17 physical stations**; every id, sign, prompt, hint, reward and save is unchanged. Each zone has a star-gated return prop (Falls test flight, Cove review stand), a resident who moves there (Wick, Admiral Pinch) and one Story page per first zap. **Suite 37/37 PASS, exit 0; parse gate 144 scripts/3 shaders/0 broken; two packaged 46/46 routes on the W-09 binary with 0 failures/0 soft locks/0 fallbacks.** Both runs: 0 frames over 22.2 ms, mean 132.1 / 134.0 fps, p95 11.25 / 11.67 ms, worst 16.59 / 14.10 ms. W-09 moves to **6/10** with the repeated island arch; the Lantern Hollow moon observatory is a bonus sixth landmark kind outside the recorded ten and is not counted: W-09 smoke 0 failures, capture 3/0 in 51 s, before/after stills in `docs/screenshots/11.15-w09/`. Evidence in `docs/qa/11.15-w09/`, `docs/qa/11.15-zone-lift/` and `docs/screenshots/`; README has the before/after stills and “what you’ll notice”. **Automated evidence only.** Next: staged puzzle rows, remaining 4/10 recorded placeholder targets, human/controller/touch review.
>
> **Previous — the separate ~17 s cold-first-use stall no longer reproduces on 11.14 (7 December 2026, `godot-alpha.11.14`, code `fe9687d`; stamp `builds/2026-12-07_0550_11.14/`; no new tag).** A truly cold packaged run (Godot shader cache and AMD OpenGL driver cache cleared) reproduced **128.96 ms at `mossy_vines`**, then **150.00 ms at `golden_bud`** when the opening marker, Honey nest and signpost were hidden for isolation. The mossy capture showed the opening marker's first close view; the 150 ms isolation timing points to `grove_trail` becoming visible, though its stored spike at 17.908 s is 51.78 ms and shows the ground before completion, so that attribution is inference. Neither target was in `_warmup_points`. The covered warmup now includes both, plus Honey's nest, the shape signpost and every Grove trail piece. Three consecutive stored cold runs on the final binary are **46/46, 0 failures, `frames_over_budget=0`**, with max **15.14 / 14.37 / 13.12 ms**; the 17 s beat measured **13.12 ms at 16.950 s**. The exact historical 17.0 s frame did **not** reproduce on the 11.7 control under the same dual-cache procedure (max 14.51 ms), so the reproduced class is fixed and the 17 s mark is clean, but the original 17.0 s signature remains unreproduced. Cold reports: `godot/build/qa/windows/cold-runs/cold-{1,2,3}.json`. Full suite: **34 scripts / 34 PASS / exit 0** (`godot/build/qa/11.14-stallfix-suite/`). **Automated evidence only.** Next: broad-hardware review and the unexplained first-control/reload `process_ms` samples.
>
> **Previous — 11.7 fixed the golden-bud glyph stall, not the separate ~17 s cold-route stall (7 December 2026, `godot-alpha.11.7`, code f30739b; stamp `builds/2026-12-06_2100_11.7/`; no new tag).** Audit 3 reproduced **133.79 ms at `golden_bud`** on the stamped 11.6 EXE and found that `Hud._draw` early-returned at `not explorer.active` before the glyph warm, so the warm never painted. In 11.7 the warm draw is above that guard, adds `☀◎Ⅱ`, and the camera turns 8 yaws × 3 pitches from the player's approach spot. **Five stored packaged runs including the first cold run: 46/46, 0 failures, 0 over 22.2 ms**, mean 128.9–131.6 fps, p95 11.67–12.12, max 14.00–16.67, golden bud 11.11–13.24, second-pass ring 11.67–13.99 ms. A host-starved 30-check run was refused and not stored. Full suite **34 scripts / 2,470 PASS / no failing script / exit 0** (`godot/build/qa/alpha11.7-suite5/`). **Automated evidence only.** Next after the suite: the 14–17 ms startup/first-control frame and broad-hardware review.
>
> **Previous — audit-2 hardening and 11.6 stamp (7 December 2026, `godot-alpha.11.6`, code 83220bc; stamp `builds/2026-12-06_1900_11.6/`; no new tag).** Audit 2 found four gaps in 11.5 and all are fixed: `warm_stop()` now hides the burst/sparkles (emission alone left live particles past the veil); `Hud.warm_glyphs()` owns a real 16/17/19/20/26 px glyph draw (the old field edit was overwritten by `_update_prompt`); **seven** beat stages are gated, adding `practice_carry` and `second_pass_ring`; and `_finish` now exits nonzero when `performance_pass` is false. The rejected loaded-host run is text only (`GATE_REJECTED.txt`), so every stored route JSON in the stamp has 0 over-budget frames. Four packaged `-NoPrewarm` runs: **46/46, 0 failures, 0 soft locks, 0 teleports, 0 fallbacks**, mean **130.4–131.9 fps**, p95 **11.67 ms all four**, max **14.71–16.67 ms**, **0 over 22.2 ms**; worst gated beats golden bud **14.67**, second-pass ring **13.90**, arch **12.05**, lesson arrival **10.10**, lesson solve **12.01**, practice carry **12.51 ms**. The 136.69 ms audit frame did not reproduce and its cause is unproven; the gate is the guarantee. Full suite on 11.6: **34 scripts / 2,470 PASS / no failing script / exit 0** (`godot/build/qa/alpha11.6-suite4/`). **Automated evidence only.** Next: the 14–17 ms second-pass/startup draw cost and broad-hardware review.
>
> **Previous — first-use beats with a five-stage gate (7 December 2026, `godot-alpha.11.5`, code `d396e07`; stamp `builds/2026-12-06_1830_11.5/`; no new tag).** The audit reproduced **136.69 ms at `golden_bud`** on the 11.4 EXE, so that stamp is **withdrawn** (`builds/2026-12-06_1800_cc72e14/SUPERSEDED.md`). Two real warmup defects were fixed: the opening burst and lesson sparkles were started but not stopped before the veil lifted, and the HUD task card, goal and solve badge (`draw_string` at 16/17/19/20 px) were never warmed, so `•` in “Look up • zap the golden bud” and `✓` on the solve badge could rasterize on the beat. The warmup now stops every one-shot, draws every authored character at those sizes, and warms the up-look at eye height in eight directions plus a pitch arc. The route report gained **`stage_max_ms`, `beat_stage_max_ms`, `beat_gate_pass`**; a beat stage over 22.2 ms now fails the run, and the driver also rejects a missing second pass. Four clean packaged `-NoPrewarm` runs: **46/46, 0 failures, 0 soft locks, 0 teleports, 0 fallbacks**, mean **130.1–131.5 fps**, p95 **11.38–12.12 ms**, max **13.89–16.76 ms**, **0 over 22.2 ms**; worst beat-stage maxima golden bud **14.93**, arch **11.43**, lesson arrival **11.55**, lesson solve **9.72**, replay ring **11.48** ms. A fifth loaded-host run hit **79.66 ms at `physical_lesson`** with **80.66 ms of process time on 131 draws** and took five times as long; the gate rejected it and it is stored as `loaded_host_failure_not_stored.json`. Full suite **34 scripts / 2,470 PASS / no failing script / exit 0** (`godot/build/qa/alpha11.5-suite3/`). **Automated evidence only:** no human, child, controller or touch validation. Next: the 14–17 ms second-pass/startup draw cost and broad-hardware review.
>
> **Superseded — first-use beats on 11.4 (code `cc72e14`; claim withdrawn).** Stamp `builds/2026-12-06_1800_cc72e14/` (212,186,472 bytes, SHA-256 `e32c4d70…`) is withdrawn after the audit repro. Do not cite it. The 141.78 ms golden-bud outlier and the editor's 32–55 ms beats were treated as first-use cost, not noise. Fixed at the cause: one persistent `SunbeamBurst`/gate bloom/`AnswerSparkle` reused instead of a new particle system + mesh + material per event; every feedback tone cached at load; every Meadow voice id decoded at boot; the covered warmup now renders the exact close-up bud/arch/lesson views and emits each one-shot effect once. Gameplay, copy, models and effect parameters are unchanged — only when the cost is paid moved. Four consecutive packaged `-NoPrewarm` runs each drove the full route, then walked back over the golden bud and started a **second practice round** after the disk reload: **46 checks / 0 failures / 0 soft locks / 0 teleports / 0 fallbacks**, **122.5 / 126.7 / 132.6 / 131.7 fps mean, p95 13.73 / 12.50 / 11.90 / 11.67 ms, worst 18.42 / 16.04 / 15.64 / 14.77 ms, 0 frames over 22.2 ms in every run**. Beat-specific worst: golden bud **16.04 ms**, lesson arrival **18.42 ms**, arch and solve below 15 ms; the slowest frames now sit on the second-pass walk (14.8–18.4 ms, ~1,150 draws). Full suite **34 scripts / 2,470 PASS / no failing script / exit 0** (`godot/build/qa/alpha11.6-suite2/`); the voice-preload smoke was updated to assert the real contract after the cache grew from 118 to 149. **Automated evidence only:** no human, child, controller or touch validation. Next: second-pass draw cost, Falls/Hollow draw pass, broad-hardware review. Superseded proof: `builds/2026-12-06_1714_e3e5f40/`.
>
> **Previous — playtest pass — Starbolt proportions and packaged first-five re-stamp (7 December 2026 01:03 UTC, code `e3e5f40`; no new tag).** The stamped build is `builds/2026-12-06_1714_e3e5f40/StarlightHollow.exe`, **212,183,128 bytes**, SHA-256 `4e151e6d2ff9f484d4f9dbf81a82ec608cef66ea5017f8825cf3157200b261a6`, `godot-alpha.11.3`. **The blaster was too small, not too big.** Camera projection from the authored bounds: Starbolt 0.230 m tall at 0.92 m from the eye ≈ **18% of screen height**; Leafwhisk drawn body 0.386 m at 0.79 m ≈ **35%**. The Blaster node is now scaled **0.48 → 0.64** and moved to **0.84 m**, measuring 0.288 × 0.306 × 0.564 m and projecting to ≈ **26%**, so the pair finally read together; the stills are in the stamp and the capture tool is `godot/tools/qa/qa_tool_proportions.gd`. Three packaged `-NoPrewarm` route runs each passed **46 checks / 0 failures / 0 soft locks / 0 teleports / 0 input fallbacks**, at **139.3 / 139.5 / 138.9 fps mean, p95 10.89 / 10.96 / 10.88 ms, worst 13.33 / 15.34 / 14.69 ms** — **7 / 44 / 21 frames over 12 ms (0.1–0.8%), 0 / 1 / 0 over 15 ms, 0 over the 22.2 ms budget in every run**, so no spike ships. The slowest frames repeat in the first-sunbeam window (12.8–15.5 s) and at the sampling boundary, 7–9 ms under the budget. The route gate counts over-budget frames and fails above three. Editor runs show three recurring 32–55 ms frames at fixed beats (Grove arch ≈18.47 s, lesson arrival ≈25.64 s, lesson solve ≈36.8 s) that do not reproduce in the EXE; recorded, not fixed. The route gate is now mean ≥75 fps, p95 ≤22.2 ms and at most three over-budget frames, with worst frames still reported. **Automated evidence only:** no human, child, controller or touch validation. Superseded proof: `builds/2026-12-06_2025_e010c53/`.
>
> **Previous packaged first-five route — 6 December 2026 (code `e010c53`; no new tag).** The stamped build is `builds/2026-12-06_2025_e010c53/StarlightHollow.exe`, **212,182,264 bytes**, SHA-256 `5ad422c61661b38a658ecad6b5ad9de96fb567bafe38ce55e3c6864c79418a30`, `godot-alpha.11.3`, built **20:46 UTC**. The EXE itself drove the complete first-five route with the real Play button: **46 checks, 0 failures, 0 soft locks** from title through the cold open, control, walking, zapping, the Meadow physical colour lesson, its replay ring and a disk save/reload. Cold-open lines/cues, walking onto both answer stones, lesson first/practice/replay, unchanged reward counts, the applied save and the reloaded solved state all passed, with **0 look / 0 move fallbacks**. The measured slice used `-NoPrewarm` (no QA visual warmup): **5,461 frames / 38.974 s, 140.1 fps mean, 7.14 ms mean, 6.94 ms median, 10.61 ms p95, 11.23 ms p99, 14.15 ms worst (70.7 fps)**, **195 mean / 1,044 max draws**, 9.16 ms process / 4.02 ms physics; `reload_transition_ms` is **47 ms** and is separate. The 130–150 ms concern is fixed at its product causes: one persistent `CPUParticles3D` celebration instead of a first-use GPU pipeline, one cached solve chime per process instead of GDScript regeneration, and one append-only narration log handle instead of reopening the file per line. A covered **product** first-view warmup now runs after the cold open and before control; it is not a QA-only benchmark path. **Automated evidence only:** no human, child, controller, touch or multi-hardware validation was done. Full suite **34/0**; no tag moved. The previous Windows handoff, now superseded, follows.
>
> **Previous packaged Windows handoff — 6 December 2026 (code `0fdad48`; gameplay feature `ca33d8a`; test follow-up `eb8bd63`; no new tag).** The handed-off build is `builds/2026-12-06_1848_0fdad48/StarlightHollow.exe`, **212,152,320 bytes**, SHA-256 `ea331111…d3e9cd`, version `godot-alpha.11.3`, built **18:48 UTC**. It boots and plays a 30 s packaged run at **76.0 fps mean / 13.16 ms mean / 14.29 ms p95 / 15.28 ms p99 / 23.99 ms worst (41.7 fps instantaneous)**, 976 mean draws, 124.5 MB video, **118** opening/Honey clips cached. A Dummy-audio diagnostic is 80.6 fps mean / 22.75 ms worst, so the residual 22–24 ms spike is not one audio driver or file loading; **the 45 fps worst-frame floor is not fully met** (one frame at 41.7 fps) and is recorded as open. The former 146.85 ms sample was a **cinematic line cue**; the gameplay probe now starts after the cinematic and does not re-measure that path. The first-use Honey clip load is fixed: the exported PCK now reads `assets/adventure_voice/preload.txt` (118 ids) and the smoke proves the cache; a custom `.tres` manifest arrived empty and was replaced. Focused `voice_preload_smoke`, `opening_smoke`, `music_smoke`, `movement_smoke` and `lesson_retry_smoke` are 0-failure; native campaign remains **108/0 in 489 s** on `ca33d8a`; full suite for this tree is **34 scripts, 0 failures** in `build/qa/alpha11.5-final-suite4.log`. **Next:** profile the rare 22 ms frame, then the Falls/Hollow draw-call pass and human/classroom review. No tag moved.
>
> **Alpha 11.5 Starbolt, puzzle variety and replay (6 December 2026, code `ca33d8a`; no new tag).** The blaster was genuinely invisible: the scene forced `visible=false`, and `set_active()` and `_switch_tool()` wrote the same hide. It now stays on screen with a teal muzzle emitter, warm charge spark, sway, recoil and FOV kick; the capture helper also re-ensures play after its focus wait. Repeated rows now remix safe numeric/shape pictures and card order with the same spoken answer, and a wrong tap swaps the pictures in place after a 0.9 s beat. Every solved board is a replay button: a gold ring marks it, zapping re-arms a fresh practice round, the lantern relights, and the round pays no second page, star, berry or Codex entry; the Meadow shape lesson replays too. The board hitbox was separated from the middle card so the sign ray actually lands. Sound adds jump/land/tool/zap-hit, five surface steps with speed-aware cadence, bird/cave-drip/water ambience, landing dust and a solve bell. Evidence: movement 17/0, lesson retry 18/0, puzzle variety 465/0, physical 23/0, adventure 149/0, island hours 288/0, native capture 38/0 in 38 s, held-tool 447.0 mean draws / 10.0-call delta / 9.70 ms p95, full suite 33/0 with 1,872 PASS lines. **Campaign 108/0 in 489 s (505 turn / 49 pitch, 0/0 fallbacks) and the Windows export 212,145,688 bytes at `godot-alpha.11.3` are green; packaged boot smoke is recorded with the stamped build.** Human listening, child pacing, controller/touch and the 450-call busiest-scene target remain open. Start with `build/qa/alpha11.5-suite.log`, `godot/build/qa/alpha11.5-capture-5/` and iteration `docs/iterations/84-alpha11.5-starbolt-replay.md`.
>
> **Page Puff's Choose the Next Page shipped (6 December 2026, code `fe43a46`; feature `d66a331`; no new tag).** Letterleaf Grove now has a small story stand beside Page Puff at `friend + (-4.5, 0, 2.8)`, facing due south down the Words approach and 10.96 m from the `words-story` lesson (outside its 10.5 m prompt radius). Two picture cards, **MOSSY** and **STARRY**, are ordinary layer-2 targets; the normal E ray chooses one ending for good. The choice plays Page Puff's exact `af_sky` line, earns exactly one Codex Story page (never a treasure), opens a front-facing framed page with matching art, changes the shelf tableau and lamp, and makes the unchosen card disappear and inert. The page, frame, tableau and light survive a real rebuild, disk reload and fresh process boot; retelling never pays twice; reduced motion holds the mobile, kite and moth while keeping the earned page/light. The choice uses one `chosen(page_id)` signal and one save writer; a hostile save with both Grove ids is repaired to one page and the Codex names the chosen ending. Focused `island_hours` **287/0** (37 new checks), full suite **32/0** with 1,390 PASS lines, native Words capture **45/0 in 94 s** (real arrival walk, exact daring line/caption, Codex total and ending, rebuild, disk reload and in-process fresh boot), plus a **separate Godot OS process 9/0 in 3 s** that reloads the same save, native stand sample **498.0 mean / 498 max draw calls, 6.94 ms mean / 9.16 ms p95**, **40.0 calls** above the 458.0 no-stand baseline, native campaign **108/0 in 431 s** (550 turn / 49 pitch, 0 look / 1 move), Windows EXE **212,131,144 bytes** and packaged smoke **116.3 fps / 8.60 ms mean / 644 mean draws / 129.8 MB**. Evidence: `godot/build/qa/alpha11.4-words-story-final5/`, `build/qa/words-story-capture-final5.log`, `build/qa/alpha11.4-words-suite-final4.out`, `godot/build/qa/alpha11.4-words-campaign-final4/`, `build/qa/words-story-campaign-final4.log`, `build/qa/words-story-export-final4.log`, `build/qa/words-story-smoke-final4.log`, `build/qa/page-story-island-final.log`; iteration `docs/iterations/83-alpha11.4-page-puff-story.md`. Separate-process evidence is `9b96d1d`; audit-1 hardening is `fe43a46`. The first still exposed a tiny edge-on page and the original stand sat inside the lesson prompt; the page, placement and framing were corrected before evidence. No new landmark kind, no Cove re-measure.
>
> **Previous checkpoint — Wick's Almost-Works Bench shipped (6 December 2026, code `447a330`, feature `ac4898a`; no new tag).** Tallybrook Falls has a new physical character beat beside Wick's mill: a crank bench at `(-5.65, 17.35)` with a real **ALMOST → WORKS*** sign, brass gear, spring tin bird, warm lamp and one ordinary layer-2 zap target. The first zap starts the machine, plays Wick's baked `story-wick-bench` line in `am_puck` (2,750 ms, 24,416 bytes, SHA-256 `9272505c…a8468e0`, exact caption “It works! ... For a given value of works.”), and earns one allow-listed **Codex Story page**, never a treasure. The bench stays working across rebuild, reload and fresh boot; re-zapping replays without paying twice; reduced motion holds the gear and bird while keeping the earned sign, page and light. No new landmark kind or rotor entry. Focused `island_hours` **250/0** (18 new checks), full suite **32/0**, native Falls capture **53/0 in 85 s** (real arrival walk, rebuild and fresh boot), native campaign **108/0 in 366 s** (505 turn / 49 pitch, 0 look / 0 move fallbacks), Windows EXE **212,044,880 bytes**, packaged smoke **116.5 fps / 8.59 ms mean / 8.33 ms p95 / 645 mean draws / 129.8 MB**. Evidence: `godot/build/qa/alpha11.4-wick-walk-final/`, `godot/build/qa/alpha11.4-wick-campaign-final/`, `godot/build/qa/wick-final-suite/`, `build/qa/wick-export-final.out`, `build/qa/wick-smoke-final.out`; iteration `docs/iterations/82-alpha11.4-wick-bench.md`.

> **Previous checkpoint — packaged W-13 verified (6 December 2026, code `ab82f68`; no new tag).** `build.ps1` no longer races Godot's deferred Windows rename: it exports to a unique staging file, waits for a stable ≥1 MB artifact, then moves it to `StarlightHollow.exe`. This reproduction left a 109 MB `.tmp` (the earlier hidden-HUD attempt left 195 MB); the fixed build produced **212,008,448 bytes**, passed the ordinary packaged benchmark (959 frames, 119.8 fps mean) and the new persistent-HUD-visible Cove run. In the same packaged world, camera and 1920×1010 window: **620.0 authored → 350.0 merged draw calls**, saving **270.0 (43.5%)**; peak process working set **728.5 MiB** (763,867,136 bytes), video memory 161.5 MiB. Opened stills keep the lighthouse, stalls/signs 4/5/6, posts, foliage, shore/water, HUD task card and control legend; **390/1,939,200** pixels differ >12/765 and **334** >30 (max 291), all in the bottom grass/shore band. Suite **32/0**, `island_hours` **232/0**, headless `quest_campaign` **207/0**, native `qa_complete_campaign` **108/0 in 413 s** (505 turn / 51 pitch; 2 move fallbacks recorded), exit 0. Evidence: `godot/build/qa/w13-packaged-final/`, `godot/build/qa/w13-final-gate2/`, `build/qa/w13-final-export4.log`, `build/qa/w13-final-smoke2.log`; iteration `docs/iterations/81-packaged-cove-and-export.md`.
>
> **Session handoff / next action:** the current packaged proof is `builds/2026-12-08_1255_11.22-draw-audit-dev/` (shared primitives; veil 12,597 / 13,432 ms, control 34,751 / 35,572 ms, handoff gate red by design, payoff 17.47 ms); run it, read `README.md` there, then read `MISSION_STATE.md`. The first five minutes are the cold open, Honey's sunbeam scheme, Mossy Puff, the Leafwhisk, three sunbeams and the Grove gate. The automated route is green at 46/0/0 across three runs, with **0 frames over 22.2 ms** and a 15.34 ms worst, and only 7–44 frames (0.1–0.8%) over 12 ms; the blaster now reads ≈26% of screen height against the Leafwhisk's ≈35% (it was ≈18%, too small); a both-tools frame is `proportions-together.png` in the stamp. **A later run of the same EXE on a loaded host hit one 141.78 ms frame at `golden_bud`**, so the first-use story-beat stalls are recorded open, not proven absent. The open work is profiling those stalls, W-13's Falls/Hollow draw-call pass and human/classroom/controller/touch review. The final gate remains SUITE PASSED then CAMPAIGN PASSED; rebuild with `godot/tools/qa/windows/build.ps1`, then `qa.ps1 -Out build/qa/<fresh>`, `smoke.ps1 -Exe build/windows/StarlightHollow.exe` and `first_five.ps1 -Exe <build> -NoPrewarm`. Never overwrite a stamped `builds/` folder. Tags unchanged: `godot-alpha.11.0` `c4a263e`, `11.1` `f7dbaf1`, `11.2` `fea35f6`, `11.3` `00a640e`.
>
> **Previous checkpoint — Alpha 11.4 first slice shipped (5 December 2026, code `ed5695d`; no new
> tag).** Honey's **Nest** is hidden under a Star Tree bough in Sunbeam Meadow
> at `[2.8, 2.52, 5.6]`. Walk the ordinary path and zap it with the ordinary
> ray: the baked `story-honey-nest` line plays and is captioned exactly, and
> the first **Codex Story page** is earned instead of a treasure. The nest
> stays warm and lit; a cream page rises from the woven bowl and warm motes
> drift from it. Reduced motion holds the light and page and stops the motes.
> The page and `honey-nest` story flag survive a rebuild and reload; re-zapping
> never pays twice. `AdventureSave.story_pages` is allow-listed and separate
> from lesson `pages`; edited saves cannot invent a page and old saves without
> the field still load. The 16 twigs are one MultiMesh; the prop adds **13.0
> draw calls** at 1920×1010 (287.0 / 6.11 ms / 7.69 ms p95, baseline 274.0).
> It is a character prop, not a landmark: no new `island_runtime.gd` branch and
> the rotor seam is unchanged. `island_hours` **212/0**; native capture
> **29/0 in 72 s** in `godot/build/qa/alpha11.4-honeynest-capture9/` with exact
> voice/caption, Story pages 1, hidden-on-Grove, rebuild and a fresh game boot; suite
> **32/0 in 193 s**; native campaign **108/0 in 360 s** (505/49, 0 look / 0
> move fallback; gate 557 s). Voice set **171**. The separate Cove scene remains **688.0 vs 681.0**, so the 450-call
> W-13 gap is unchanged. Tags `godot-alpha.11.0`–`11.3` remain at `c4a263e` /
> `f7dbaf1` / `fea35f6` / `00a640e`.

> **Previous checkpoint — Alpha 11.3 fifth slice shipped (5 December 2026, final code `a5c9320`;
> initial `04074be`, hardening and measurement `dbf5d21`; no new tag).**
> Letterleaf Grove's Words landmark is now an authored puppet stage:
> **11 MeshInstance3D nodes / 14,804 triangles / 7,550 source vertices /
> 701,284 bytes**, SHA-256
> `93158af024adb68fcc499c17639e4bfcb4378d8fbfadcdde7c708b926a0eaeb5`,
> from `godot/tools/build_storysong_stage.py`. It is built only through
> `landmark_art.gd`'s `KINDS`; `island_runtime.gd` gained no landmark branch.
> The stage has a red proscenium, gold arch, curtains, dark backdrop, a
> sun/moon/leaf triptych, four footlights, apron/step, `StagePlinth` /
> `StagePostL` / `StagePostR` / `StageBackdrop` collision and an art-owned
> `StagePennant` wind tick. A missing required pennant now reports loudly.
> The dusk/night **Curtain Call** mask at `[3.3, 0.35, 16.6]` is walked into
> through the ordinary proximity path; it plays `secret-words-curtaincall`,
> captions the exact line, removes itself, raises the Codex to **23**, and
> survives a real rebuild and reload. It is a porcelain face with a gold plate
> rim, dark eyes, brow and red ribbons, held front-on. Final gate
> `alpha11.3-stage-gate3`: **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and
> 108/0 campaign**, suite **215 s**, campaign **396 s**, **505 turn / 51
> pitch**, 0/0 fallbacks, gate **614 s**. `island_hours` **193/0**; native
> `qa_storysong_stage_capture` in `godot/build/qa/alpha11.3-stage-capture9/` is
> **32/0 in 58 s**, mask collected on the continuous path before beauty staging,
> Codex `1 / 23`, rebuild and reload, five stills inspected. Measured at
> 1920×1010 VSync off: **373.0 draw calls / 5.89 ms mean / 7.31 ms p95**,
> hidden-stage baseline **362.0**, delta **11.0 calls**; the Words scene is
> below 450 calls. The separate Cove scene remains **688.0 vs 681.0**, so the
> absolute Cove 450-call pass stays open W-13. Voice set **170**. A test-only
> capsule-height repair after the third audit reran `island_hours` **193/0**
> and the suite **32/0 in 241 s**. Records checkpoint `53bd926` at **61 min
> 7 s** from 15:56:22; final evidence `6cd9185` at **71 min 1 s**; this docs-only
> pointer is the final HEAD at **72 min** (rounded), with its exact hash and real
> elapsed time in the final report. `godot-alpha.11.3` remains at `00a640e`;
> 11.0–11.2 remain at `c4a263e` / `f7dbaf1` / `fea35f6`.

> **Previous checkpoint — Alpha 11.3 fourth slice shipped (5 December 2026, final code `22cb51e`;
> initial `0b87c89`, hardening `c7cf985`, source cleanup `ac8e64f`; no new
> tag).** Pebblecount Cove now has an authored
> whitewashed **lighthouse**: 7 material-merged meshes, 8,112 triangles, 516,320
> bytes, SHA-256 `af579ff7b416a7ec617a5a2cfae7dc5b0b14be4f053279db54d49327a367b9b5`,
> from `godot/tools/build_cove_lighthouse.py`. It is built only through
> `landmark_art.gd`'s `KINDS`; the lower shaft collides at 1.30 m and the ray
> target sits forward at `z=1.80`. At low tide the **Tide Mail** bottle at
> `[-3.4, 0.35, 10.9]` is walked into through the ordinary proximity path,
> plays `secret-cove-bottle`, captions the exact joke, removes itself, raises
> the Codex to **22**, and survives a real rebuild and reload. The rotor seam
> now returns a sentinel when `rotor_rest` is missing, refuses to configure the
> rotor, and is covered by a dummy-rotor builder regression. Final gate
> `alpha11.3-cove-gate3`:
> **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and 108/0 campaign**, suite
> **207 s**, campaign **372 s**, **505 turn / 49 pitch**, 0/0 fallbacks, gate
> **581 s**. Native `qa_cove_lighthouse_capture` in
> `godot/build/qa/alpha11.3-cove-capture7/`: **33/0 in 58 s** (second run
> `capture6` 33/0 in 56 s), bottle collected on the continuous arrival-path
> walk before beauty staging; five stills inspected. `island_hours` **176/0**
> (post-addendum run includes the expected loud ERROR lines); post-addendum
> suite **32/0 in 225 s** and capture **33/0 in 61 s**; voice **169**. Records checkpoint `27dc6f2` at **15:24:52** was **42 min 16 s**
> from 14:42:36; audit repair `22cb51e`; final evidence `a60ce37` at 15:44:45,
> **62 min 9 s**. A test-only addendum drives the rotor report path and is the
> final HEAD; the final handoff gives its hash and elapsed time. The lighthouse
> delta is **7.0 calls** at 1920×1010, latest **5.82 /
> 7.37 ms** (other run **696.0 / 5.55 / 6.71**), but the absolute Cove scene is
> **688.0** against a **681.0** baseline, so the 450-call target is an open W-13
> scene-density item. `godot-alpha.11.3` remains at `00a640e`;
> 11.0–11.2 remain at `c4a263e` / `f7dbaf1` / `fea35f6`.

> **Previous checkpoint — Alpha 11.3 third slice (code `df37f31`, no new tag).** Pattern Peaks now has an authored **12-node pattern tower**: a pointed
> slate shaft on a stone plinth, copper needle and bands, red banners,
> Sun/Star/Leaf medallions, a glass belfry with a warm lamp, and a weather vane
> that turns in ordinary play and holds its angle under reduced motion. The
> tower is built entirely through `landmark_art.gd`'s `KINDS`; the runtime stores
> typed `Parts` and calls `LandmarkArtBuilder.tick_wind` instead of owning a
> spire branch. `Target` is typed; a rotor kind must declare `rotor_rest` in the
> registry; collision bodies are named `SpirePlinth`, `SpireShaft` and
> `SpireHead` and tested for ownership. A dusk/night **Cloud Button** at
> `[3.2, -0.3507, 10.6]` is walked into through the ordinary proximity path,
> captions `secret-peaks-cloudbutton`, removes itself, takes the Codex to **21**
> and survives a reload. The GLB is **12 MeshInstance3D nodes / 11 materials**,
> 20,376 triangles, 10,396 source / 28,789 GLB vertices, 1,058,440 bytes,
> SHA-256 `e755216a93d18d21181b3f2c8159c5dfab5d1d704dfffd0e54eab3ec4da3cd43`,
> from `godot/tools/build_peaks_spire.py`. Final gate on `df37f31`:
> **SUITE PASSED + CAMPAIGN PASSED — 32/0 suite and 108/0 campaign**, exit 0,
> suite **195 s**, campaign **451 s**, 505 turn / 49 pitch injections and 0/0
> look/move fallbacks, **649 s** from first suite log to campaign exit
> (`godot/build/qa/alpha11.3-spire-gate5/`). Native capture **37/0 in 54 s**
> (`godot/build/qa/alpha11.3-spire13/`): a real walk from the Peaks spawn to the
> central approach, arrival ray, wonder, caption, vane/reduced motion, Cloud
> Button at dusk, Codex `1 / 21`, rebuild and reload; the five stills and saved
> capture log were inspected. A simulated dropped-input run (`spire12`) also
> passed 37/0 in 57 s with 1 look / 4 move recoveries. Measured 1920×1010 with
> VSync off: day **412.0 calls / 5.61 ms / 6.64 ms p95**, hidden baseline 398.0,
> delta **14.0**; night **421.8 / 6.01 / 7.24 ms**, baseline 408.0, delta
> **13.8**. `island_hours` is **158/158**; voice set **168**. The tag
> `godot-alpha.11.3` remains at `00a640e` (first slice); this slice is
> branch-only. Next: the Words stage or Cove lighthouse, then character idles.
> No human listening, child-paced, controller, touch or human visual pass was
> done.
>
> **Alpha 11.3 second slice shipped (5 December 2026, code `fcecd25`, no new
> tag).** Tallybrook Falls now has an authored **11-mesh mill wheel** behind the
> counting-wheel stand: braced oak frame, twelve buckets, iron tyres, brass hub,
> lantern and a rotor that turns only after the repair, holding its angle under
> reduced motion. Collision covers the plinth, both main posts, both rear gantry
> posts and a thin wheel disc; the quay route stays open. A dusk/night **Last Drop** at `(3.0, 0.212, 13.2)`
> is walked into through the ordinary proximity path, captions and voices
> `secret-falls-lastdrop`, takes the Codex to **20** and survives a reload. All
> six landmark kinds moved to `landmark_art.gd`'s `KINDS` registry; the runtime
> now only places, targets the wonder and switches the beacon. The wheel GLB is
> 11 material-merged meshes (7 static, 4 rotor), **1,624,508 bytes**, SHA-256
> `0e269378411c1b176889b162186ccf826254914cb83838550cbe4cf59b5c97d6`, from
> `godot/tools/build_falls_wheel.py`. The gate on the exact code passed **SUITE
> PASSED + CAMPAIGN PASSED: 32/0 suite and 105/0 campaign in 547 s** (campaign
> 351 s, 504 turn / 49 pitch injections; `godot/build/qa/alpha11.3-wheel-gate5/`).
> Native `qa_falls_wheel_capture` passed **39/0 in 55 s**
> (`godot/build/qa/alpha11.3-wheel9/`), including all three paddles fitted
> through the normal interaction ray, a repaired turning still and a real
> island rebuild; `island_hours` is **140/140** and the
> voice set is **167**. The tag `godot-alpha.11.3` remains at `00a640e` (first
> slice); this slice is branch-only. Next: Peaks spire, then the remaining seven
> W-09 targets and character idles. No human listening, child-paced, controller,
> touch or human visual pass was done.
>
> **Alpha 11.3 first slice released (5 December 2026, annotated tag
> `godot-alpha.11.3`, tag object `df94d11`, at code `00a640e`).** Letterleaf Grove's
> storybook is now a hand-authored Blender landmark: leather boards, gold
> corner caps, a rounded banded spine, a fanned page block, a ribbon and two
> loose leaves that breathe in the wind. At night a **Moonribbon** slips out of
> the book at the foot of the plinth; walking into it speaks and captions
> Honey's line, removes it, takes the Codex treasure ledger to 19 and survives a
> reload. The release gate on `00a640e` passed **SUITE PASSED then CAMPAIGN
> PASSED: 32/0 suite and 103/0 campaign in 579 s** (campaign 355 s, 504 turn /
> 49 pitch injections; `godot/build/qa/alpha11.3-gate3/`). Native
> `qa_moonribbon_capture` passed **16/0 in 35 s**
> (`godot/build/qa/alpha11.3-moonribbon6/`); `island_hours` is **122/122** and
> the voice set is **166**. The model source is
> `godot/tools/build_grove_storybook.py`, the GLB is 9 material-merged meshes,
> 535,800 bytes, SHA-256
> `0ba31532c188714b010c9e3eefd50e232b88d902751c6cbae71da0b4a21a26d1`. Nine of
> W-09's ten placeholder targets remain. The first gate run's campaign flaked at
> the Falls wheel (walk stuck 5.0 m short after 54 dodges); the harness was then
> hardened with a retreat step and alternate approaches, and the hardened
> campaign passed **103/0 in 373 s** before the final gate. Next: replace the
> next visible landmark and add character idles. No human listening,
> child-paced, controller, touch or human visual pass was done.
>
> **Alpha 11.2 released (5 December 2026, annotated tag `godot-alpha.11.2`,
> tag object `c0bb6c7`, at code `fea35f6`).** The Meadow has the night-only
> **Moon Kettle** and the daylight **Sun Teacup** at dawn/green noon; Letterleaf
> Grove has the **Between Bell** at dawn/dusk. `HourRules` owns one-hour and
> multi-hour windows, and Honey's Codex counts every treasure (18) separately
> from the thirteen shelf keepsakes. The release gate on `fea35f6` passed
> **SUITE PASSED then CAMPAIGN PASSED: 32/0 suite and 103/0 campaign in 449 s**
> (`godot/build/qa/alpha11.2-release-final/`, 504 turn / 49 pitch injections).
> A native capture on the same tree walked into all three finds and passed
> **34/0 in 46 s** (`godot/build/qa/alpha11.2-secrets-capture2/`); `island_hours`
> is **110/110** and the voice set is **165**. The campaign never triggers an
> hour-gated find, so the capture is their playthrough proof. `godot-alpha.11.1`
> remains at `f7dbaf1` and `godot-alpha.11.0` at `c4a263e`. No human listening,
> child-paced, controller, touch or human visual pass was done. Next: 11.3.
>
> **Alpha 11.1 released (5 December 2026, annotated tag
> `godot-alpha.11.1` at code `f7dbaf1`; release records commit `138eaf8`).**
> The follow-up pointer commit `ea18357` is docs-only and was not regated; the
> tag and its measured package remain at `f7dbaf1`. Every island has an authored hour
> and a findable hourglass that cycles `dawn -> green-noon -> mist -> golden ->
> dusk -> low-tide -> night` on a real zap and saves the child's choice. Each
> hour moves the sky, sun, fog, stars, fireflies and lamps together. The release
> gate on `f7dbaf1` passed **SUITE PASSED then CAMPAIGN PASSED**:
> **32 scripts / 0 failures** and **103 campaign checks / 0 failures in 382 s**
> (`godot/build/qa/alpha11.1-release-gate/`). The suite has `opening` **53/53**,
> `island_hours` **80/80**, progression **23/23**, and the gate logs contain
> **zero `det == 0` lines**. A forced-unfocused campaign with the engine still
> reporting the mouse captured passed **103/0 in 374 s** with **504 injected
> turns and 49 injected pitch steps**, all through Explorer's normal `_look`
> chain (`godot/build/qa/alpha11.1-forced-campaign-final5/`). `godot-alpha.11.0`
> remains at `c4a263e` and was not moved.
>
> **Alpha 11.2 first slice ships in the 11.1 tag: the Moon Kettle.** The Meadow
> hides a night-only secret at `(-6.0, -1.27, 18.0)`: a purpose-built amber
> kettle with a spout, loop handle and steam. It has the baked line
> `secret-meadow-kettle`; its night visibility and proximity discovery are
> guarded by six `island_hours` checks. Removing the `hour: "night"` authoring
> makes the test fail two checks and exit 1, so the guard is not vacuous. Native
> evidence is `godot/build/qa/kettle-112m/meadow-moon-kettle.png` (player camera,
> 3 checks / 0 failures / 29 s); it was inspected, not reviewed by a human.
>
> The **tagged Windows export** is
> `godot/build/qa/windows-alpha11.1-tagged/StarlightHollow.exe`
> (**192,954,392 bytes**). Two packaged smoke runs report
> **`godot-alpha.11.1`**, **116.4/116.7 FPS mean**, **8.59/8.57 ms mean**,
> **8.33 ms median**, **8.34/8.33 ms p95**, **634 mean / 958 max draw calls**,
> **129.7 MB** video memory at 1920x1010.
>
> **The `det == 0` warnings are fixed at their real source.** A Grove letter's
> flee tween drove a live node's scale to exactly zero; it now ends at `0.01`.
> The creature's look basis and both raycast transforms are guarded before
> `to_local`. Focused `quest` and `quest_campaign` finish 0 failures with no
> det lines; the release gate has no det lines. Some tests still print
> pre-existing `ObjectDB instances leaked at exit` warnings; those are separate
> cleanup warnings, not singular-basis errors.
>
> **Human/child evidence remains unproven:** no human listening or loudness
> pass, no child-paced play session, no physical controller or touch pass, and
> no human visual review of the seven moods or the Moon Kettle. The release is a
> scripted/native automated checkpoint, not a human playtest. The next milestone
> is **11.2 Secrets Worth Telling**; the collection ledger shipped in `d42baf7`,
> so continue with one return reason per island.
>
> **Post-tag hardening (`a69fc3a`) and the 11.2 hour-window slice (`d42baf7`)
> are on `godot-development`, outside the immutable tag.** `a69fc3a` turns the
> Moon Kettle into end-to-end native evidence (10/0 in 27 s) and greens the
> post-tag gate with **32/0 suite and 103/0 campaign in 381 s**. `d42baf7` adds
> the **Sun Teacup** (dawn and green noon) as the kettle's daytime counterpart,
> the **Between Bell** in the Grove (dawn and dusk), shared `HourRules` windows
> for one or many hours, and a Codex ledger that counts all **18** treasures
> with the **13** shelf keepsakes separate. Evidence is `island_hours` **110/0**,
> suite **32/0**, native capture **20/0 in 27 s** with both finds walked into,
> captioned, removed and reloaded (`godot/build/qa/kettle-1122b/`); the stills
> were inspected. The tree now has **165** voice lines. Neither commit is
> packaged, and `godot-alpha.11.1` was not moved.

> **Alpha 11.0 released (5 December 2026, code `c4a263e`; tag
> `godot-alpha.11.0`; records checkpoint on top).** The cold open now plays before
> the first control: Honey says “Ahem… Tree? Did you just snore at me?”, the
> Star Tree shows `z z z`, a bright leaf falls, and she finishes “Right.
> Sunbeams first. Manners later.” The cinematic and the cold open are captioned
> while the explorer is inactive. Two new Kokoro clips bring the manifest to
> **154**. `opening_smoke` is **50/0**; with the headless hook temporarily
> disabled the three cold-open state assertions fail (**47 pass / 3 failures**,
> exit 1), with the old 7.0 s duration the all-line fit assertion fails **49/1**,
> and with the old omitted-duration fallback the new omitted-duration check
> fails **49/1**, so the test is not vacuous. The `cinematic_smoke` is **13/13**
> and asserts the caption override. The release headless suite in
> `build/qa/alpha11.0-release-suite/` is **31 scripts, 0 failures** with
> **opening 50/50**.
>
> The post-Cove workaround was masking a **route**, not a Cove state leak. With
> the old workaround removed, the arrival is clean (`active=true`, no modal/
> book/start card, empty queue, travel settled, chapter voice playing). The
> second `game._travel("meadow")` was a reload/teleport to the central spawn;
> the Cove return arch is the south-west portal, and a straight walk to the tree
> crosses the garden (`stopped 9.4 m short after 47 dodges`). The scenario now
> follows the existing path junctions from that arrival, with no second travel
> and no avatar/HUD resets. The release-code rerun is
> `build/qa/post-cove-alpha11.0/`: **103 checks, 0 failures, 357 s** on
> `c4a263e`, clean arrival and a real walk PASS.
>
> The continuous native opening capture is
> `godot/build/qa/first-fifteen-full-release/`: **25 checks, 0 failures, 76 s**,
> with the **scripted** 19-check route at **33 s** (not a child's pace), the
> cold-open captions and snore, the First
> Spark and the open gate. The release tag is `godot-alpha.11.0` at `c4a263e`;
> the versioned export is `build/qa/windows-alpha.11.0-release/StarlightHollow.exe`
> (**192,614,568 bytes**) and its packaged smoke reports **`godot-alpha.11.0`**,
> **116.4 FPS mean / 8.33 ms p95**, **628 mean draw calls**, 129.5 MB video memory.
> No GitHub Release assets were generated by this pass; the pushed tag is the
> release marker. The records checkpoints follow the tag; a tag checkout
> shows the earlier pre-release records, and the tag was not moved.
> Next: 11.2 Secrets Worth Telling. The 11.1 campaign gate is green; human
> listening, child pacing, controller and touch remain open evidence gaps.
>
> **Historical recovery checkpoint (5 December 2026).** HEAD `15ccd71` at that
> time; it is superseded by the checkpoint above. The follow-up Windows CI run
> `47484288073` is green across all 31 suite gates plus
> the cinematic and campaign checks. `godot-alpha.10.9` remains the published
> tag at `24a808c`.
>
> **Alpha 11.0 First Spark and timed route (5 December 2026, `e203db5`,
> `a86ae75`, `4e5d415`).** The First Spark is a little spark caught in a sapling
> at `(-6.5, 24.5)`, visible above eye level on the way to the first sunbeam.
> Honey points it out, the child zaps it free, and it sneezes up to the Star
> Tree. The save uses the existing discovery path with a sanitizer whitelist;
> the first audit's release/queue/collision findings are fixed in `a86ae75`.
> `qa_first_fifteen.gd` then walks a fresh save with real keys and mouse aim from
> the first control to the open Grove arch: **19/19, scripted 32 s** (not a
> child's pace), spark found, 3/3
> sunbeams, no teleporting; the timer includes three capture waits. Captures are
> in `godot/build/qa/first-fifteen6/` (spawn, spark, first beam, gate) and were
> inspected. The route caught a queued “Two sunbeams!” line playing after the
> gate; the opening now drops stale progress and the spark hint while keeping
> only the payoff. `opening_smoke` is 38/38 and the full suite is
> 31/0 in `alpha11.0-e`; 152 baked clips. Next: the post-Cove QA state cleanup,
> then the cold-open humour beat and the full-opening capture.

`ALPHA9_PROGRESS.md` is the Alpha 9/10 checkpoint history and
`docs/ALPHA9.1-REFERENCE.md` is the original 9.1 brief. This file records what is
true right now; older notes below describe what was true when they were written.

> **Alpha 10.9 published (5 December 2026, tag `24a808c`).** The opening path now
> teaches by doing: both Meadow stations and all five Grove stations are
> `carry`/`step`, with no answer row left in either zone. Carry stones ring the
> clearing at 4.8 m and the hollow sits at 2.55 m, so a child cannot pick up and
> deliver a stone in one walk; stepping back over an already-placed letter is
> treated as checking your work, not a miss. `docs/education-inventory.md`
> classifies all 29 stations and 18 staged puzzles; `lesson_budget_smoke.gd`
> holds the quiz count at 22 station / 14 staged and only lets it fall. The
> shape tutorial's three stones are physical and its caption now asks the child
> to wake the meadow instead of a tool. 150 baked clips. Full suite 31 scripts
> green; `qa_complete_campaign` 103 checks green, including the arrival walk. Audits found and fixed the
> carry overlap, step-back reset, wording and a false PowerShell exit. The first
> `[release]` push failed in CI because the headless campaign solved Grove B by
> accident; the nook moved west of the S route, the exact CI command passed
> 103/0, and the corrected run published 62 assets from
> [run 47482547824](https://github.com/kidseib/starlight-hollow/actions/runs/47482547824):
> Windows zip 116.4 MB, 54 captures, checksums and the portable-save guide.
> Windows export is 192,464,704 bytes and the packaged smoke exits 0 at 118 FPS
> mean / 8.36 ms p95 / 784 draw calls. No human, controller, touch or child pass.
>
> **Alpha 10.8 published (5 December 2026, tag `1b15127`).** The mystery now
> ends at the Star Tree: Honey brings the key, you turn it, the tree wakes. The
> hollow's floating key is gone and `star_finale.gd` owns the scene. Admiral
> Pinch and Wick have postgame lines, the Admiral also gets the returned boot as
> geometry, and Honey has an `after` ambient bank. All five oddities answer the
> ending once per visit. `tests/finale_smoke.gd` is the new gate (rule, staging,
> earshot, argument-flag timing, clip presence) and the Windows CI job now runs
> it. 136 baked lines. Still no human listening, controller, touch or child pass.
>
> Two post-publication fixes are in the tree on the way to 10.9: a beat owns the
> audio channel while it plays (stations, hints and quips hold, so the Falls
> argument's last line cannot be cut), and Honey leaves the offered key if the
> child walks away. Next roadmap: education rework, then per-island lighting,
> then draw calls.

> **Mission mode prepared (5 December 2026).** `MISSION_STATE.md` now carries the
> durable phase, the Beta 1 roadmap, the next-action queue and the verification
> ledger. The old 120-minute session schedule in `AGENTS.md` §14 is replaced by a
> continuous contract: commit every 5–10 minutes, treat every turn end as a safe
> pause, and never stop at a milestone or release. The tree is clean, the
> workspace and write access are verified, and the next milestone is 10.9.

> **Alpha 10 on-hardware pass (4 December 2026).** Development now runs on the
> owner's Windows machine with a real GPU. Portable Godot 4.7.2, the Windows
> export templates and Blender 4.5.3 are in `.toolchain/` (gitignored); nothing
> was installed system-wide. QA-008, QA-011, QA-020 and the ground wedge banding
> are fixed at their causes (see `docs/iterations/61-alpha10-presentation.md`).
> New: `godot/tools/qa/windows/{build,qa,smoke,shot-resize,shot-crop}.ps1`, the
> shipped `--qa-benchmark` runtime probe and `--data-root=<path>` for isolated
> QA runs. Measured on the packaged EXE at 1920x1080: 75.6 FPS mean, 13.2 ms
> median, 15.2 ms p95, 743 draw calls, 120 MB video memory. Draw-call count is
> the next performance item. Still no human, child, gamepad, touch or listening
> pass. Read further down for the historical Alpha 9 notes.
> **Current Alpha 10 development checkpoint.** Alpha 9.4 adds the playable
> Lantern Hollow festival and persistent postgame. Alpha 9.5 connects the
> campaign and verifies an ordinary-input fresh save through both story
> choices. Alpha 10 starts with Honey's original character meshes and the new
> Meadow entry composition. Start with the [live tracker](ALPHA9_PROGRESS.md)
> and [rendered presentation captures](docs/qa/alpha10/presentation.jpg).
> Continue with Falls rim art, terrain joins and original landmark meshes.

> **Alpha 9.1 production started, 3 December 2026.** Alpha 8 is closed at
> `godot-alpha.8.5` (tag `960aa64`). The active phase is Alpha 9.1, *The
> Sleeping Star Tree*: one complete 20–30 minute adventure from a fresh save,
> Sunbeam Meadow → Letterleaf Grove → back to the Meadow, ending in a visible
> Star Tree restoration and the Falls reveal. The transition is committed:
> `AGENTS.md` now names Alpha 9, `ALPHA9_PROGRESS.md` is the tracker,
> `docs/archive/ALPHA8_PROGRESS.md` is history, and the owner brief lives at
> `docs/ALPHA9.1-REFERENCE.md` with the original `.docx` and its three
> historical reference images in `docs/reference/`. Do not resume Alpha 8.3,
> 8.4 or 8.5 assignments and do not wait for owner playtesting: the autonomous
> QA gates in `AGENTS.md` §13 are the release gate.

> **Godot Alpha 8.3 QA preview, 3 December 2026.** Built on top of the published
> `godot-alpha.8.2` (`2c9967c`). This pass restored meadow ground cover (the
> imported grass mesh was a thousand times too small), repainted the meadow
> ground map, gave every island a terrain-following trail network from the
> arrival point to the landmark and each study station, and replaced the spiky
> island grass with denser fine turf. Full headless suite, `qa_playthrough_b`,
> `qa_playthrough_c` and `qa_visual_tour` all pass. Still unverified: any human
> playtest, any GPU other than llvmpipe, and the Wine run of the Windows
> executable.

> **Godot branch note, 2 December 2026.** The active work is the native Godot 4.7.2
> build on `godot-development`, not the archived web beta described below. Resume
> from `43f7503` or newer. The prerelease name is read from `godot/VERSION`;
> `.github/workflows/godot-playtest.yml` has no hardcoded Alpha number. A push
> whose commit message contains `[release]`, or a manual dispatch with
> `publish=true`, publishes that version. See `ALPHA4_PROGRESS.md` for the
> current Godot milestones and `godot/tests/` for the Godot smoke suite. The web
> notes remain for the finished 0.1.5 line.

> **Godot Alpha 5 published, 3 December 2026.** `godot-alpha.5` points at
> `9fbc07e`. Five validated milestones are on `godot-development`: `108be1d`
> (story chapters, landmarks, return lanterns), `ebbd921` (steadier movement,
> Star Tree finale, solid pond edges), `e9c2ec6` (collision audit), `9cb775e`
> (solid curios, touch jump hold, reachable Falls leaf) and `f621f92` (next
> chapter spoken after every Starberry). Headless: slice 20, movement 11,
> collision 97, adventure 140, cinematic 9. The release carries a 187.6 MB
> Windows PE32+ executable, a 110 MB Android arm64 APK and eight screenshots
> including the ending. No hardware or child playtest yet.

> **Godot Alpha 6 published, 3 December 2026.** `godot-alpha.6` points at
> `3e968b4`. Workflow run `47008075249` passed prepare, windows-preview,
> android-preview and adventure-alpha-release; the release carries the Windows
> x64 ZIP, the Android arm64 APK, eight HUD screenshots, checksums and credits.
> The branch adds a spoken wonder to every island landmark (five new
> recordings), slightly deeper island lighting, a HUD-visible screenshot tour
> and two new checks: a ground-level meadow walk and a real landmark zap.
> Headless: slice 20, movement 12, collision 103, adventure 140, cinematic 9,
> voice 571 clips (566 referenced, 0 missing). No hardware or child playtest
> yet. See `docs/iterations/59-godot-alpha-6.md`.

> **Godot Alpha 7 quests, 3 December 2026.** The branch now adds five optional
> island quests: the grove's lost letters, the falls counting wheel, the peaks
> remembering stones, the glade's missing story and the cove tidewreck chest.
> `quests.json`, `QuestRules` and `IslandQuest` hold data, rules and 3D; saves add
> sanitised `quests`/`quest_items`; six new GLBs and five screenshots ship. Every
> island now has a composed theme. Headless: slice 20, movement 12, collision
> 103, voice 5, narration 6, opening 22, progression 18, art style 35, moving
> targets 6, music 9, quest 58, adventure 140, cinematic 9. The full Windows and
> Android CI build is the next gate. No hardware or child playtest yet.

> **Godot Alpha 8.1 published, 3 December 2026.** Tag `godot-alpha.8.1`
> points at `120c156`; workflow run `47064881123` passed `prepare`,
> `windows-preview` and `adventure-alpha-release`. The release is a Windows-only
> developer preview: portable ZIP, three current 1152×648 screenshots,
> `SHA256SUMS.txt`, credits, release notes, console instructions and save
> instructions. The ZIP contains the executable, `START-HERE.txt`,
> `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md` and `ASSET_CREDITS.md`. CI ran the
> full headless suite with 0 failures and ran `adventure_smoke` against the
> exported pack with 0 failures. The published assets were re-downloaded and
> every checksum passed. `android-preview` was intentionally skipped. No Windows
> hardware, gamepad, touch, child or listening playtest has been done. See
> `ALPHA9_PROGRESS.md` for the exact remaining work.

> **Godot Alpha 7 published, 3 December 2026.** `godot-alpha.7` points at
> `7cd1b3c`. Workflow run `47035749659` passed prepare, windows-preview,
> android-preview and adventure-alpha-release. The release carries the Windows
> x64 ZIP, the Android arm64 APK, thirteen 1280×720 screenshots, `SHA256SUMS.txt`
> and `ASSET_CREDITS.md`. The release pipeline re-downloaded and checked every
> asset; all checksums passed. Runtime packs exclude `tests/`, `docs/`, `tools/`,
> `releases/` and `build/`, while retaining the quest data, scripts and six
> models. `quest_campaign_smoke.gd` passes 133 checks through the normal arches
> and real controls. This is the playtest checkpoint; no Windows, Android or
> child playtest has been done. See `godot/releases/godot-alpha.7.md`.

> **Godot Alpha 7 baseline notes, 3 December 2026.** The branch now has a shared
> render baseline (`godot/world/render_style.gd`), no bloom or heavy screen-space
> effects, contact shadows on signs/friends/landmarks, wooden sign frames, a
> readable upright grove storybook, a wooden falls wheel, a subtle ground detail
> texture, reticle lock/hit feedback and moving answer stones in Tallybrook
> Falls and Pebblecount Cove. Headless: slice 20, movement 12, collision 103,
> adventure 140, cinematic 9, art style 35, moving targets 6, voice 571 clips.
> Fresh captures are in `godot/docs/screenshots/alpha7/`. Not yet published and
> not yet hardware- or child-tested. See `ALPHA7_PROGRESS.md`.

> **Godot Alpha 4 published, 2 December 2026.** Tag
> [`godot-alpha.4`](https://github.com/kidseib/starlight-hollow/releases/tag/godot-alpha.4)
> points at `cfa77eb` on `godot-development`. Workflow run
> [46953194878](https://github.com/kidseib/starlight-hollow/actions/runs/46953194878)
> passed prepare, Windows preview, Android preview and the release job; the
> release job published Windows ZIP, Android APK, eight screenshots, checksums
> and asset credits, then re-downloaded and verified every file. A second fresh
> download and `sha256sum -c` passed locally. Headless tests: `slice_smoke` 20,
> `adventure_smoke` 135, `cinematic_smoke` 9, voice 551 clips. No hardware or
> child playtest has been done. `ALPHA4_PROGRESS.md` has the measured details
> and the honest gaps.

## Where the project stands

- **The released beta.48 commit is `105c430`; the working tree is clean.** The Sun Clock is published. See `docs/iterations/58-sun-clock.md` and the DEVLOG entry for the measured evidence.
- **Latest published release: [0.1.5-beta.48](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.48)** — run 46589614471; **all six jobs, including publish, were read individually as success**. Target commit `105c430d3d4b69ab2e04d88dec1fb535ccdfc4bd`; published 2026-12-01T07:33:25Z, exactly one prerelease, tag list checked (beta.47 remains previous; no beta.49). CI full suite **270 tests, 270 pass, 0 fail**; sentence coverage, build and budget passed. Package bytes: APK **14,589,563 B**, Windows ZIP **242,744,038 B**, SHA256SUMS **208 B**; both checksums verified from fresh downloads. Both packages carry **767 clips** (beta.47: 749; **+18**), and the shipped JS is **1,236,955 B raw / 329,159 B gzip** in the APK and **1,236,962 B / 329,136 B** in the Windows asar, against the measured 1,254,400 B / 329,728 B ceilings (**17,445 B / 569 B** APK headroom and **17,438 B / 592 B** Windows). Voice bytes **9,880,926 B** APK / **9,877,581 B** Windows against 9,961,472 B; CSS 35,453 B / 8,962 B unchanged. Play frame measured at **230 calls** at 390×844, under the 900-call ceiling with headroom. Previous: beta.47 (run 46569081100, target `758add40`, 749 clips, 262 tests).
- **B-15 is closed in beta.48.** The Sun Clock is the one documented hub world-puzzle exception. `src/game/sundial.js` holds the pure rules and lines, `buildSundial` in `src/world/puzzleArt.js` holds the dial, shadow, sun gate and terrace, and `game.js` binds the existing held-zap path to the one golden handle. Sunrise, midday and sunset are three forgiving rounds; the dial faces the landing path and the gate sits beside it. Solving saves `meadow-sundial`, pays **8 sparkles** once, opens the gate and speaks the **Sunstone** discovery; replay is practice-only. `time` is the sixth adaptive subject and old saves default it. Browser checks covered the approach, instruction bubble, the final live sunrise → midday → sunset solve after the orientation correction, gate open, saved reload and a full replay loop; see `docs/iterations/58-sun-clock.md`.
- **B-18 is closed in beta.47.** The Storykeeper's Tree (beta.46) and The Storykeeper's Library (beta.47) together teach every set 4–7 grapheme once — **e, u, r, b, f, l, ck, ss, ff, j, v, w, y, z, ch, th, ng** in the Library, plus **h, ll, x, sh** at the Tree — all eight sight words **the, and, I, to, go, see, my, you** as whole printed words, four bonds to
twenty (10+10, 12+8, 9+11, 15+5) and three place-value pages (14, 12, 17). The Library is 27 pages in three nine-page books; every page is fully voiced, a wrong stone keeps every lantern and never dims the answer, progress saves per page, and the four-input aim path completed all 27 pages. `lesson.js`, `words-story`, `words-library`, `storyRound`/`storyComplete`, `libraryRound`/`libraryComplete`, `buildStoryTree` and `tests/story-library.test.js` are the code; `docs/iterations/57-curriculum-breadth.md` records the playtests and the measured Library front frame (119 calls at 640×360, 120 at 800×450). The cloud browser cannot rasterise canvas text, so the Library screenshot does not show the stone glyphs; that needs a hardware/child pass.
- **B-14 is closed**: The Sky Writer on the Pattern Peaks sky shelf is a two-letter air-trace. A painted slate demonstrates capital **L** (start at the top, straight down, then across to the right), then capital **T** (across the top first, then down the middle). The child holds the existing zap trigger and follows the glowing path with the reticle, lifting between strokes. A wrong-direction start, backwards drag or off-path wobble never removes earned progress, never counts a miss and never costs a sparkle; it only brings the spoken hint back. A partial stroke resumes after a pause or walk away, and the second letter is only offered after the first is written. `trace.js`, `_beginTrace`/`_updateTrace`/`_demoTrace`/`_finishTraceLetter`, `buildTraceSheet`/`buildTraceWriter`, `Input.traceHeld`, `traceMark`/`traceSlip` and ten tests in `tests/air-trace.test.js` are the code.
- **B-13 is closed**: The Clapping Glade in Storysong Glade is a two-round call-and-response drum puzzle. Pip names *Starberry* (three parts: clap, clap, stomp) and *Starlight Hollow* (four: stomp, clap, tap, clap) and the child copies each rhythm on painted hand, boot and finger drums. The second call waits for the first; wrong drums, ignored demo taps, walking away and a part-copied second round never erase earned beats. Solving opens the glade's flowers and lanterns. `rhythm.js`, `_demoRhythm`/`_answerRhythm`, `buildRhythmGlade` and `rhythmBeat` are the code; six tests live in `tests/rhythm-glade.test.js`.
- **B-16 is closed**: a second zap on a quoted jar opens a painted coin bowl.
  The child taps 10/20/50 coins; the total climbs; the first coin reaching the
  price settles; Momo charges the real price and gives change back in coins and
  words. No wrong coin, no timer, no way to lose sparkles. `payStatus`,
  `coinBreakdown`, `coinChoices`, `payCoinStates` and the three spoken-line
  builders live in `src/game/shop.js`; the tray is in `src/ui/hud.js`; seven
  tests in `tests/market-coins.test.js`. B-16 exposed a real second-purchase
  defect during browser play — every coin stayed disabled after a settled bowl —
  fixed by re-arming from the purse on open.
- **B-17 is closed**: The Broken Span in Pattern Peaks is a two-span measure
  bridge. The near gap is three rungs wide and the far gap five; three planks
  carry two, three and five painted step marks. Zap the matching plank and that
  span seats as a real walkable surface; the first span stays seated while the
  far stones re-arm, so the child measures twice. A wrong plank costs nothing
  and three misses narrow the choices without shuffling a finished span.
  `measureGap`, `plankFits`, `plankLine` and `plankGlyph` live in
  `src/game/measure.js`; the world challenge is `peaks-bridge`; the painted
  plank is in `src/world/textures.js`; the ravine, rungs and surfaces are in
  `src/world/puzzleArt.js`; the flow is in `src/game/game.js`; and the wooden
  `plank()` sound is in `src/engine/audio.js`. Seven tests in
  `tests/measure-bridge.test.js`. Browser play exposed a flat-dock read, a
  half-step seam over the solved bridge, a lookout crystal in the walking line
  and a stale caption; all four were fixed before release.
- **B-10 is closed**: the market is a picture-only shelf of four glass jars. A
  first zap has Momo speak the jar's name, exact price in words and “Zap it again
  to buy it”; a second zap on the same jar buys it. A different jar restarts the
  quote. Mouse/tap, arrows plus Enter/Space, and d-pad/stick plus A/RT all use
  the same aim-and-zap path. `zapShopJar` and `shopTargetId` live in
  `src/game/game.js`; `priceWords`/`priceLine` in `src/game/shop.js`;
  `pollShopPad` in `src/main.js`; five tests in `tests/market-shelf.test.js`.
- **B-08 is closed**: the play HUD renders at most four chips — sparkles,
  discoveries, the tool, and one goal. The basket swaps into the tool chip's slot;
  it never adds a fifth. The goal chip shows progress as growing painted pips
  (berry, sign, ornament) and no fractions or emoji prefixes remain. The real
  defect exposed in browser play was CSS: `.chip { display:inline-flex }` beat
  `.hidden`, so six chips had been painted all along despite iteration 43's
  budget. `.chip.hidden` now wins. `chipPlan`, `goalProgress`, `setGoalProgress`
  and `setBundles` live in `src/ui/hud.js`; `tests/hud-pad-art.test.js` has five
  new tests.
- **B-07 is closed**: the title is a guided demonstration. Pip stands in a little
  meadow between a movement pad and a big eye; a six-second loop shows walk, look
  and zap and then rests, pointing at the one giant Play button. The first touch,
  key or controller button unlocks the voice and Pip names each pose, then invites
  the child to press Play. `src/ui/titleDemo.js` holds the timing and the
  narration; the title's card of key names is gone; mouse, tap, Enter/Space,
  W A S D, arrows and a pad's A/Start all start the game instantly.
- **B-09 is closed**: no pad, sign, counting group or answer card in the game is
  drawn with a platform emoji font. Animals are painted by
  `src/world/animalArt.js`, everything else — moon, sun, leaf, hat, sock, eyes,
  star, flower, apple, berry, wave, ball, palette, sparkle, scales, digits — by
  `src/world/iconArt.js`, through the same `picture` glyph path.
- **beta.23 was prepared but never published**: its Windows job found 0 clips
  because the Kokoro model had been cached inside `node_modules` and ONNX
  Runtime could not read it (Windows error 13). No tag or release exists for it;
  beta.24 is the first release with the Crate Ferry. Nothing was overwritten.
- **beta.38 was built three times**: run 192 was cancelled before its publish job
  when the browser playtest found that a start key narrated a syllable before the
  intro; run 194 failed the smoke gate because the new Play button's CSS
  transform made Playwright's click time out (fixed by pulsing a glow, not a
  moving box). Neither run created a tag or release; each version-only commit was
  reverted and the fix landed. Run 46382423202 passed all six jobs and published
  beta.38. Nothing was deleted or retagged.
- **The game is voiced end to end**: **767 clips shipped in beta.48** (749 in beta.47; +18), baked offline by Kokoro-82M.
  Script compiled by `scripts/voice-script.mjs`, call-site sentences by
  `scripts/voice-extras.mjs`. Four voices: Pip `af_heart`, narrator
  `am_michael`, Momo `af_bella`, creatures `am_puck`. The local bake's families
  are pip 486, momo 178, creature 45, narrator 40 in beta.47; the beta.48
  package carries all 767 clips, with its family counts recorded in the DEVLOG.
- **Eight build-it stations now exist.** The Sound Arch (`grove-sounds`) builds
  *sun*; the Hollow Word Tree builds *cat*; the Whispering Tide Pool builds
  *fish*; the Counting Steps and The Twenty Steps raise crossings for 1–5 and
  16–20; the Twin Spouts skip-count 2/4/6/8/10; the Crate Ferry counts in
  fives; **the Counting Cairn** (`falls-cairn`, kind `next`,
  `  mechanism: 'number-cairn'`) says a number and asks for the stone with the
  number that comes next, fifteen to twenty. **Twenty world challenges** now
  exist: six in the falls, five in the words wood, three in the peaks, two each
  in the grove and cove, one in Lantern Hollow, plus the Sun Clock as the one
  documented meadow hub exception.
- Saves: writes are read back and verified, a failed write is repaired from the
  last checkpoint, and a grown-up can export/restore the adventure as one code.
- Tests: **270 passing, 0 failing** in CI. Build and bundle budget: pass. The
  shipped beta.48 package carries **1,236,955 B JS raw / 329,159 B gzip** in the
  APK and 1,236,962 B / 329,136 B in the Windows asar against the measured
  1,254,400 / 329,728 B ceilings; CSS is 35,453 B raw / 8,962 B gzip against
  61,440 / 20,480; the 767-clip voice library is **9,880,926 B** APK /
  **9,877,581 B** Windows against 9,961,472 B. The raw and gzip ceilings moved
  for the authored curriculum and clip manifest; both reasons are recorded in
  `scripts/check-budget.mjs` and `docs/PERFORMANCE.md`. The shipped package
  bytes are measured after release and are authoritative.
- **Do not ship `v0.1.5-beta.11`'s Windows package**: it was published with an
  empty `dist/voice`. beta.14 fixed the Windows bake path and the Windows job now
  hard-fails under 400 packed clips. The release itself is left in place,
  awaiting the user's decision.
- **Nobody has heard the audio.** beta.47's **63 net-new** lines are the newest
  bytes: 27 Library page questions, 28 success lines (page successes and book
  endings), the instruction and hint, two sight-word clips, the travel line, two
  corrections and a call-site line. Three re-baked page-choice prompts and four
  repaired bare-letter successes replace old files. The first listening checks
  are **ck, ss, ff, ch, th, ng**, the six new sight words and the number
  phrasing; the full list is in `docs/iterations/57-curriculum-breadth.md`. Still unheard:
  beta.46's 32 story lines (**/ks/** for **x**, **ll**, **sh**), the B-14 14
  lines, the four title lines, the B-13 lines, the B-17 lines, the B-16 payment
  lines, the B-10 price lines, the Counting Cairn, the tide pool lines and
  *fish*, the Twin Spouts lines, the cat gate, and the phoneme clips.
- **Still no physical playtest of any build** — no Android device, no Windows PC,
  no child session. B-07's acceptance — 9 of 10 children press Play unaided — is
  exactly what no browser session can establish. The largest unknown.

## Recent iterations

| Iteration | What shipped | Release |
|---|---|---|
| 44 | Hub growth merged, The Twenty Steps, spoken counting demonstrations | beta.31 |
| 45 | The Whispering Tide Pool: third blending word and first digraph (*fish*) | beta.33 |
| 46 | The Counting Cairn: choose the number that comes next, 15→20 | beta.35 |
| 47 | Every animal picture pad painted by the game's own brush; cairn moved off the cliff edge; counting dots only under 1–9 | beta.36 |
| 48 | Every remaining picture pad and counting group painted; the cairn's stair rebuilt as five solid stone steps | beta.37 |
| 49 | The guided title: a hands-off walk/look/zap demonstration, Pip's voice on the first touch, one giant Play and no key-name card | beta.38 |
| 50 | B-08: the HUD truly renders four chips, the basket swaps into the tool slot, and goal progress grows painted pips instead of `0/13` | beta.39 |
| 51 | B-10: a picture-only market shelf; one zap speaks the price, the same jar zapped again buys it, with no text grid | beta.40 |
| 52 | B-16: a second zap opens a coin bowl; painted 10/20/50 coins, spoken totals and change, exact-price charge | beta.42 |
| 53 | B-17: The Broken Span measures three then five; matching planks become real walkable spans, with a forgiving retry and no shuffle of a seated span | beta.43 |
| 54 | B-13: The Clapping Glade copies Starberry in three beats and Starlight Hollow in four; the glade flowers open; bounded publish retries | beta.44 |
| 55 | B-14: The Sky Writer traces capital L then T with the reticle, with a glowing start star, forgiving wrong directions, a phone pause fix and a baked zone line | beta.45 |
| 56 | B-18 slice: The Storykeeper's Tree teaches h/ll/x/sh, the/and, bonds to 20 and place value across nine voiced pages; four input paths; corrected title/play frame measurements | beta.46 |
| 57 | B-18 closes: The Storykeeper's Library adds 27 voiced pages — every remaining set 4–7 grapheme, six sight words, four number pages — on all four input paths; aim theft and camera-under-book fixes | beta.47 |
| 58 | B-15: The Sun Clock sets sunrise, midday and sunset with the held spark, opens a Sunstone terrace, pays 8 sparkles once and adds the Time strand | beta.48 |

`v0.1.5-beta.7`, `.8`, `.10`, `.12`, `.16`–`.19`, `.23`, `.34` and `.41` **do not
exist**: those runs failed or were cancelled and never published. beta.34's run
stopped at the bundle-budget gate after baking the new lines, and beta.35 was the
release that followed the fix. beta.41 was cancelled before publish when browser
play exposed the second-purchase coin reset; beta.42 carries the fix.

## Next concrete action: the child, listening and physical pass

beta.48 is published and its assets, checksums and clip counts are verified. The
next action is not another code slice: it is the human pass that the pipeline
cannot provide.

B-15's only unproven acceptance is a child turning the shadow with captions off
and no reading; the browser path is not a child session. B-18's only unproven acceptance is a child playing the 27 Library pages with
captions off and no reading. B-07 and B-08 child-comprehension acceptance still
need a child, and B-13/B-14/B-16/B-17 each need that same child pass. A listening
pass starts with the 18 new Sun Clock lines — the three **sunrise / midday /
sunset** asks, their hints and successes, the final success, replay invitation,
practice success and Sunstone discovery — then beta.47's 63 Library clips
(**ck, ss, ff, ch, th, ng**, the six sight words and the number phrasing), then
beta.46's 32 story lines, the B-14 lines and the four title lines.

The physical playtest still comes before device-only tuning (B-06). Controller
and touchscreen paths were driven through real browser events but still have no
hardware evidence. The publish job bounds its re-download with four attempts and
linear backoff; beta.46 verified on attempt 1.

## Things that will bite you

- **Never write a large file through the contents API.** It truncates around
  7 kB. `DEVELOPMENT_LOG.md` (~165 kB), `src/game/game.js` (100 kB) and
  `src/world/puzzleArt.js` (54 kB) have all been damaged this way.
  - Append to the log with the **Append development log** workflow (defaults
    point at the latest iteration; change them each time).
  - Edit large files with fragment files plus a small apply script and a
    `workflow_dispatch` workflow that runs it, tests, builds and commits.
  - Verify pushed blobs with `git cat-file -s origin/main:<path>`.
- **A workflow cannot push changes to `.github/workflows/`** with GITHUB_TOKEN.
  Edit workflow files through the API. Also: a Python heredoc inside a `run: |`
  block breaks YAML if its lines are not indented with the block — put multi-line
  payloads in a separate file and read them, as `patches/` did.
- **A budget check needs a build first.** `check:budget` reads `dist/`; after a
  clean checkout it fails with “no bundle”. Build, then check.
- **Voice cache**: the key hashes `src/dialogue.js`, `src/voice-lines.js`,
  `src/content.js`, `src/game/*.js`, the two voice scripts — any gate change
  rebakes all 767 clips. beta.48 baked three copies independently (tests, APK,
  Windows), roughly 53 minutes per OS. The Linux cache is restored by Linux
  jobs; the Windows cache is not cross-OS, so Windows still bakes its own copy.
  The manifest ships no sentence text (hash only).
- **The Windows bake needs a writable model cache.** `bake-voice.mjs` sets
  `transformers.env.cacheDir` to `.voice-cache/hf/`; without it Windows fails
  with `system error number 13` and, because the step is `continue-on-error`, the
  job only fails later at the package gate.
- **The boot-and-play gate now waits for the scenery batcher.** It presses Play,
  waits for `state === 'play'`, polls until the draw-call count stops moving
  (≤20 s), then judges the median of 60 frames. Before batching the same scene
  costs ~980 calls, after ~95; the old fixed delay was timing the batcher, which
  is why the gate was flaky. Do not replace it with a sleep.
- **The publish job now retries its own re-download.** `scripts/verify-release.sh`
  makes four bounded attempts with 5/10/15 s backoff, re-downloading and
  checksumming from scratch each time. `tests/release-verify.test.js` proves a
  transient stream error recovers, while a missing asset or bad checksum still
  fails after every attempt. Do not relax the checksum or remove the retry.
- Never hand-edit `main` while the release pipeline is building from it.
- **A push made with the Actions `GITHUB_TOKEN` does not start another
  workflow.** A helper workflow that commits and pushes to `main` lands the code
  but triggers no Release run, because GitHub suppresses runs caused by that
  token. Dispatch `release.yml` (bump `prerelease`) after such a push, or push
  with a user token. Commits made through the API *do* create Release runs; end
  their messages with `[skip release]`.
- The bake is best-effort; the Windows job hard-fails under 400 clips, and the
  coverage step guards every authored line.
- `onnxruntime-node` needs `ONNXRUNTIME_NODE_INSTALL_CUDA=skip`; runners have no
  `ffmpeg`. `public/voice/`, `dist/` and `src/spoken-lines.js` are gitignored
  artifacts; `src/voice-lines.js` is committed.

## Leave the next agent a note

After each pass, update this file with the current release and commit, checks
actually run, unresolved device feedback, and the next concrete action. Record
the detail in `docs/iterations/NN-*.md`, player-facing words in `CHANGELOG.md`,
and move priorities in `ROADMAP.md`. Chat-local files do not carry into another
agent's checkout.

## Alpha 9.1 publication blocker (2026-12-03)

The Alpha 9.1 completion pass is finished and gated locally, but the cloud
sandbox has **read-only GitHub access**: `git push` fails with
`could not read Username for 'https://github.com'`, and the GitHub integration
can only write single files through its contents API, not this 19-file commit.
No release was published.

State:

- Local branch `godot-development`, current HEAD (message "Record the Alpha 9.1 publication blocker and handoff [release]"; it carries the 19-file Alpha 9.1 change as well as this note). Its parent is `79ed2e6`.
- Remote `origin/godot-development` is **ef21e28**, two housekeeping commits on
  top of `79ed2e6` (a build-transfer workflow was added and removed). Rebase is
  clean because those commits only touch `.github/workflows/apply-alpha91.yml`.
- Validated locally: suite 25/25, routes A/B/C 23/70/73 checks, Grove visual
  13 checks, Windows x64 export plus embedded-pack adventure smoke.
- Built artifact: `godot/build/windows/StarlightHollow.exe` (PE32+ x86-64,
  embedded pack). Screenshots: `godot/build/qa/a91j/`.

To publish from a machine with credentials:

```bash
git fetch origin
git rebase origin/godot-development
git push origin godot-development
```

The pushed commit message contains `[release]`, so
`.github/workflows/godot-playtest.yml` runs the full gate, exports Windows,
captures screenshots, writes checksums and publishes `godot-alpha.9.1` as a
prerelease. Afterwards verify the tag, the assets and `CAPTURE.txt`, then start
9.2 (Falls and Peaks).

## 8 December 2026, 15:40 — chapter 2 measured (latest)

- **HEAD** `156d83e`, branch `godot-development`, tree clean.
- **Stamp** `builds/2026-12-08_1500_11.22-ch2-measured-dev/` (EXE 197,229,248 B,
  SHA-256 `158e248d…`), with `qa/chapter-two` (both runs), `qa/variants`,
  `qa/suite` + `suite.log`, and six stills.
- **Chapter 2 is measured.** Cold boot on the Meadow spawn: ask shown 11.9 s,
  hint 20.1–20.6 s, payoff 21.3–21.8 s, 4 interactions, 11.0/min, payoff frame 19.4–20.8 ms
  with none over budget. Returning child (chapter 1 done): ask queued 0.0 s,
  shown 7.1 s, hint 15.3–15.8 s, payoff 16.5–17.0 s.
- **Second boot proved:** `STARLIGHT_QA_RESUME=1` against the same save base —
  paid, silent, no zap target, sleeper awake (8 checks). This found and fixed a
  real bug: `add_child` before `setup` meant a reloaded lantern never read its
  own flag.
- **Variant count:** 22 material keys for 1,018 meshes; no cut attempted.
- **Next concrete action:** run `tools/qa/qa_chapter_two.gd` with
  `STARLIGHT_QA_RESUME=1` after any change to `meadow_lantern.gd`, then the
  packaged `qa_first_five` for the veil numbers. The gate is still red by design
  (2,500 / 22,000).

## 11.24 — Meadow return beat (2026-12-09)

- `godot/world/return_lantern.gd` is new: built at boot and hidden, follows
  `checkpoint.story["star-lantern-lit"]` in `island_runtime.tick`, prints
  `RETURN_LANTERN` on wake and `RETURN_LANTERN_STATE` within 8 m.
- `OPENING_LAMP_SPOTS` / `OPENING_LAMP_LINES` in `island_runtime.gd` hold one
  zone today (meadow). Adding grove/words is a two-line change, but prove the
  walk first: only `meadow.tscn` exists as a scene.
- `qa_meadow_return.gd` is the pattern to copy: watch every distinct HUD
  caption during the walk (the clue arrives 1.4 s after a find), then reload the
  same save and re-walk the secret.
- The collector raises a secret's declared `at` by the ground height. A treasure
  more than 1.85 m above the child's feet never pays: check the node's global
  position, not the JSON.

## 11.24 returns (2026-12-09)

- `qa_returns_walk.gd` is the three-zone walk. The zones are a star: every
  island has one arch home, so Grove → Meadow → Words is the child's route.
  Do not call `game._travel("words")` from the Grove; it has no such arch.
- Chapter 2 resume needs the **same** `STARLIGHT_QA_SAVE_BASE` as the cold run.
  Without it the resume sees a new save and 4 checks fail for the wrong reason.
- Stills: `builds/2026-12-09_2310_11.24-returns-dev/screenshots/`. The bell is
  visible; the two Grove/Words frames do not show their objects.

## 11.24 final (2026-12-09)

- The three return shapes now exist in `island_runtime.gd` (`bell`, `paperstar`,
  `pebble`). A trophy type with no branch falls through to the generic orb — if a
  find looks like a gold egg, its branch is missing.
- `qa_return_visibility.gd` measures screen position and clear rays from the path
  and doubles as the still probe (`zone-path` at 6 m, `zone-close` at 2 m).
- `return_lantern.gd` has no periodic print. Debug prints inside the payoff
  window cost chapter 1 real seconds; keep them out of busy paths.
