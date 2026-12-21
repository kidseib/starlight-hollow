# Piece 515 — Hit/miss sound softened again; arch signs and in-world glyphs depth-test

Tester report (kidseib2, session on build `godot-alpha.11.82`): *"the sound is still so sharp and awful when u miss or hit something idk which it is but its awful and the signs u made u see them threw objects klike the signs draw over stuff"*.

Branch `godot-development`; start HEAD = origin `71be141` (tree clean); code commit `67e4376`; no export, no Desktop change, no build clone touched. Record of 492 (the earlier sound pass) is `docs/qa/492-hit-miss-sound.md`; the old sign trade-off was already written down in `docs/qa/320-arch-name.md` ("`no_depth_test` on the plate and label means the sign draws over anything in front of it").

## A. Hit and miss sound

### A1. Sources and whether 11.82 had the 492 change

- **Hit**: `zap_hit`, played from `meadow.gd` `explorer.zap_fired` handler (`sound.effect("zap_hit")` when `explorer.current_target` is valid).
- **Miss**: `zap`, played on every shot; a miss plays this alone. A hit plays `zap` and `zap_hit` together on the same frame (the `effects` player, `max_polyphony = 4`).
- Both are synthesised in `godot/world/adventure/adventure_sound.gd` (`_shot_clip(hit)` since 492).
- **11.82 did contain the 492 change.** Commit `47b9224` ("492: replace the shot hit and miss pips with soft shaped clips and guard them", 2026-12-20) is an ancestor of `c968b06` (`git merge-base --is-ancestor 47b9224 c968b06` true), and the 11.82 stamp commit `8443c01b5a6dbae81676583d211f4fa9ce23dd8f` in the export clone `starlight-build-11.82` has `_shot_clip` three times in `adventure_sound.gd`. The WAV dump of the current tree matches the 492 "after" numbers exactly (`zap` -29.50 dBFS, `zap_hit` -20.00 dBFS, centroids 222 / 262 Hz), so the 11.82 build played the 492 clips. What kidseib2 heard was the 492 pair.

### A2. Before (492 clips in 11.82), measured

`qa_audio_levels.gd` writes the real clip buffers as 16-bit mono WAV (`godot/build/qa/515/before/`); `godot/tools/audio/measure_sfx_515.mjs` (new) and `measure_sfx_492.mjs` read them. "Played hit" is `zap + zap_hit` summed from the same start (what the game plays on a hit); "played miss" is `zap` alone. Attack = first sample at 90% of peak; "above 4 kHz" is the Hann-windowed FFT power share above 4 kHz, whole clip and first 50 ms.

| Clip | Seconds | Peak dBFS | RMS dBFS | K50 dBFS | Attack to 90% | Peak time | Centroid Hz | <500 Hz | 500 Hz–2 kHz | >4 kHz whole | >4 kHz first 50 ms | Step/peak | Clipped |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `zap` (miss, played miss) | 0.130 | -29.50 | -41.66 | -37.92 | 8.0 ms | 10.2 ms | 222 | 98.2% | 1.6% | 0.03% | 0.03% | -18.5 dB | 0 |
| `zap_hit` (hit clip) | 0.200 | -20.00 | -33.39 | -28.52 | 6.1 ms | 7.6 ms | 262 | 97.0% | 2.9% | 0.01% | 0.01% | -19.2 dB | 0 |
| **played hit** (`zap`+`zap_hit`) | 0.200 | **-18.49** | -32.99 | — | 12.7 ms | 12.9 ms | 260 | 97.1% | 2.9% | 0.01% | 0.01% | -19.5 dB | 0 |

10 ms RMS envelope relative to peak (dB), `zap`: `-9,-4,-8,-11,-14,-17,-21,-24,-27,-30,-35,-43,-60`.
10 ms RMS envelope relative to peak (dB), `zap_hit`: `-8,-7,-8,-11,-10,-13,-13,-15,-18,-18,-20,-23,-23,-23,-26,-28,-30,-34,-42,-65`.

What the numbers show: 492 removed the treble (0.0% above 5 kHz, centroid 222–262 Hz) but kept (1) a fast attack — 90% of peak at 6–8 ms in the single clips, 12.7 ms in the played hit — and (2) a loud level: the played hit peaks at **-18.49 dBFS**, the same as the loudest effect in the game (`land`, -18.00), 11.5 dB above the -30 LUFS music bed. So the player still got a near-instant, loud pop on top of quiet music. That is the measured difference from the brief's "slow attack, soft, distinctly below the music".

### A3. What I changed (`godot/world/adventure/adventure_sound.gd`)

`_shot_clip(hit)` rebuilt; `ZAP_PEAK_DB` -29.5 → **-34.0**, `ZAP_HIT_PEAK_DB` -20.0 → **-25.0**.

| | Hit (`zap_hit`) | Miss (`zap`) |
|---|---|---|
| Length | 0.240 s (was 0.200) | 0.160 s (was 0.130) |
| Body | pitched "boop": 196 → 147 Hz, fundamental 0.84 + fifth 0.10 + second harmonic 0.06 | dull "thup": 147 → 110 Hz at 0.55 weight, mostly low-passed air (0.85) |
| Attack | raised-cosine 18 ms (was 8 ms) | raised-cosine 22 ms (was 11 ms) |
| Decay tau | 70 ms | 34 ms |
| Air | two cascaded one-pole low-passes, cut 0.12 (~420 Hz) at 0.24 mix | same two-stage low-pass, cut 0.13 (~456 Hz) at 0.85 mix |
| Smoothing | final one-pole low-pass on the whole clip (0.22) | same |
| Tail | raised-cosine 75 ms + 4 ms zero-slope fade at both ends | raised-cosine 55 ms + 4 ms fade at both ends |
| Peak target | **-25.0 dBFS** | **-34.0 dBFS** |

Deterministic (seeds 51501 / 51502), 16-bit mono 22050 Hz, same `AudioStreamWAV` shape, same clip names and API (`zap`, `zap_hit`, `effect()`). No new asset file, so `godot/ASSET_CREDITS.md` is unchanged.

### A4. After, measured the same way (`godot/build/qa/515/after/`, log `after-515.log`)

| Clip | Seconds | Peak dBFS | RMS dBFS | K50 dBFS | Attack to 90% | Peak time | Centroid Hz | <500 Hz | 500 Hz–2 kHz | >4 kHz whole | >4 kHz first 50 ms | Step/peak | Clipped |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `zap` (miss, played miss) | 0.160 | **-34.00** | -47.66 | -43.61 | **19.0 ms** | 19.3 ms | 140 | 99.6% | 0.4% | 0.00% | 0.00% | -26.2 dB | 0 |
| `zap_hit` (hit clip) | 0.240 | **-25.00** | -36.28 | -31.17 | **19.3 ms** | 19.6 ms | 180 | 100.0% | 0.0% | 0.00% | 0.00% | -23.7 dB | 0 |
| **played hit** (`zap`+`zap_hit`) | 0.240 | **-22.47** | -35.91 | — | 19.2 ms | 19.5 ms | 179 | 100.0% | 0.0% | 0.00% | 0.00% | -24.4 dB | 0 |

10 ms RMS envelope relative to peak (dB), `zap`: `-20,-6,-8,-10,-11,-14,-17,-19,-22,-24,-27,-30,-35,-41,-53,-70` — the first 10 ms is 20 dB under the peak (slow rise), peak at 19 ms, then a smooth decay to -70 dB.
10 ms RMS envelope relative to peak (dB), `zap_hit`: `-14,-5,-5,-6,-7,-8,-10,-11,-12,-13,-14,-16,-17,-18,-20,-20,-22,-24,-26,-29,-33,-40,-49,-63` — slow rise, flat rounded top through ~40 ms, smooth tail to -63 dB.
Played hit envelope: `-18,-6,-7,-8,-9,-10,-12,-13,-14,-16,-17,-18,-19,-20,-22,-23,-24,-27,-28,-31,-36,-42,-52,-65`.

Before → after: attack to 90% 6.1 → 19.3 ms (hit) and 8.0 → 19.0 ms (miss); played hit peak -18.49 → **-22.47 dBFS** (4.0 dB quieter); single hit peak -20.00 → -25.00 (5.0 dB quieter); miss peak -29.50 → -34.00 (4.5 dB quieter, 9.0 dB under the hit clip, 11.5 dB under the played hit); energy above 4 kHz in the first 50 ms 0.01–0.03% → 0.00%; largest sample step -18.5 / -19.2 dB under peak → -26.2 / -23.7 dB under peak; first and last samples exactly 0; no clipped sample.

Against the mix (constants in `adventure_sound.gd`): music bed -30 LUFS, ambience -38 LUFS, voice -16 LUFS. The hit's K50 (-31.17 dBFS) is **1.2 dB under the music bed** and the played hit's peak (-22.47 dBFS) is 6.5 dB under the voice LUFS figure; the miss's K50 (-43.61) is 13.6 dB under the music and its peak 18 dB under the voice. Under narration the effects player ducks a further 10 dB.

Burst / busy (QA guard `qa_492_hit_miss_guard.gd`, real buffers summed as the effects player sums them):
10 hits + 10 misses at 120 ms spacing: peak **-22.47 dBFS**, RMS -36.18, loudest 400 ms K-weighted -33.04, 0 clipped, headroom 22.47 dB (was -18.49 / -30.53). Busy moment shot + hit + pickup chime: peak **-19.77 dBFS** at bus 1.0 (was -16.98), -24.21 at 0.6, -30.23 at 0.3, -29.77 ducked 10 dB.

### A5. Same-family sounds checked

`godot/tools/audio/measure_sfx_515.mjs godot/build/qa/515/before tool gust wind sneeze`:

| Cue | Seconds | Peak dBFS | Attack to 90% | Centroid Hz | >4 kHz whole / first 50 ms | Step/peak | Note |
|---|---|---|---|---|---|---|---|
| `tool` (tool switch on Q / pad B) | 0.100 | -21.92 | 17.0 ms | 952 | 0.82% / 0.85% | -5.8 dB | two-pip 660→940 Hz blip with 10% raw noise; not the shot, not in the fire path; **left unchanged** |
| `gust` (wind puff that moved something) | 0.620 | -22.05 | 310 ms | 1462 | 9.65% / 9.07% | -8.1 dB | gradual noise swell (310 ms attack), unchanged |
| `wind` (puff that moved nothing) | 0.850 | -26.93 | 310 ms | 1458 | 9.61% / 9.08% | -7.4 dB | gradual noise swell, unchanged |
| `sneeze` (Mossy Puff zap reaction) | 0.160 | -21.27 | 70.5 ms | 1513 | 9.20% / 9.04% | -8.1 dB | smooth noise envelope, unchanged |

There is no separate charge sound and no separate muzzle sound in the code: `zap` is the fire sound of every shot and `zap_hit` is the hit answer, and both are rebuilt above. `tool` has the steepest sample step of the family (-5.8 dB under its peak) and no low body; I did not rebuild it because it is the tool-switch cue, not the shot, and the report names hit/miss. If a player still hears a click when switching tools, `tool` is the next cue to soften.

### A6. Guard updated (not weakened)

`godot/tools/qa/qa_492_hit_miss_guard.gd` keeps every 492 check and moves the targets to the 515 spec: hit peak in [-27, -23] dBFS, miss peak ≤ -32 dBFS and ≥ 7 dB under the hit, miss K50 and RMS ≥ 7 dB under the hit, attack to 90% in 8–28 ms (was 3–15), added **≤ 0.5% energy above 4 kHz in the first 50 ms**, added **played hit (zap + zap_hit) ≤ -21 dBFS**, plus the old edge/step/tail/band/burst/busy/game-wiring checks. Run on its own: **34 check(s), 0 failure(s)**, exit 0 (`godot/build/qa/515/hit_miss.log`). The 492 clips would fail the new guard on peak (hit -20.0), attack (6.1 ms), played hit (-18.49) and the new first-50 ms check would pass; the old pips would fail attack, peak-time and band checks as before.

## B. Signs drawing over things

### B1. Cause, as measured

Code search for `no_depth_test = true` across `godot/world` found the arch name sign stack and the in-world quest glyphs:

- `godot/world/adventure/island_runtime.gd` `_add_portal` (the arch name sign above every land arch, hub and lands):
  - `title.no_depth_test = true` (the `Label3D` name, line 4012 before this change);
  - `frame_mat.no_depth_test = true` on both `TitleFrame` quads (wood and cream border, line 4051);
  - `plate_mat.no_depth_test = true` on `TitlePlate` (the dark field, line 4070).
  With `no_depth_test` on, the label and the two plates were drawn after the depth test was skipped, so they covered every tree, wall, hill or prop between camera and arch. `docs/qa/320-arch-name.md` lines 75–78 and 212 record that this was chosen in 320 so the arch's ring and the wind column could not cut the sign, and list "draws over anything in front of it" as a known cost.
- `godot/world/adventure/island_quest.gd`: `glyph.no_depth_test = true` on the in-world item glyph pictures (line 518) and the pad badge glyphs (line 558) — sprites that also drew over anything in front of them.

Every other in-world sign was already depth-tested (`no_depth_test` false or default): `character_beat.gd` (sign, footnote, plaque), `wick_bench.gd`, `island_keepsake.gd`, `moon_market.gd`, `page_puff_story.gd` (card titles, header, ending sign), `regional_ending.gd`, `wishing_lights.gd`, `island_oddities.gd` (explicit `no_depth_test = false`). Two non-sign labels keep `no_depth_test = true` on purpose: the opening cinematic's "z z z" comic label (`intro_cinematic.gd`) and the camera-held carried-item icon (`island_quest.gd` `_show_carried`, attached to the camera; the developer console label is dev-only). None of those is a world sign.

### B2. The change

- `island_runtime.gd` `_add_portal`: `title.no_depth_test = false`, `frame_mat.no_depth_test = false`, `plate_mat.no_depth_test = false`. Everything else about the stack is unchanged: the title sits at local z 0.62, the plate at z 0.50, the frames at 0.47 / 0.50 (plus the 462 depth offsets), 0.49–0.62 m in front of the arch plane; `render_priority` stays 0 (wind column air) → 1.2 / 1.5 (frames) → 2 (plate) → 3 (outline) → 4 (fill). Depth testing now hides the sign behind world geometry while the stack order and the wind column priority are kept.
- `island_quest.gd`: both in-world glyphs set `no_depth_test = false`.
- Guards that encoded the old rule were updated to the new one:
  - `godot/tools/qa/qa_458_flicker.gd` `_title_layers_line`: frames are identified as billboard `QuadMesh` siblings without requiring `no_depth_test`; the check now **fails** if `TitlePlate`, any `TitleFrame` material or the arch `title_label` has `no_depth_test` true, and still fails if the stack planes are under 15 mm apart in depth.
  - `godot/tools/qa/qa_490_hub_guard.gd`: one new check per hub arch that the title label, plate material and every `TitleFrame` material have depth testing on (33 → **39 checks**).
- New windowed pixel probe `godot/tools/qa/qa_515_sign_depth.gd` (not added to `run_suite.sh`; the headless guards above are in the suite).

### B3. What the probe proved

Run: `qa_515_sign_depth.gd` windowed D3D12, 1280×720, `godot/build/qa/515/signs/console.log`: **83 check(s), 0 failure(s), 121 s, exit 0**, `SIGN515 SUMMARY signs=63 failed=0`.

For each sign: the probe stands a free camera in front of the sign (tries angles and two distances until the sign draws and a full-view opaque magenta blocker 0.45 m in front of the lens fills the frame), then captures the frame with the sign shown and the frame with it hidden, both behind the blocker, and counts changed pixels inside the sign's rect. **`over_blocker_px = 0` for all 63 signs tested**, with the blocker confirmed covering the rect in every case (`probe_px≈(0.98, 0.00, 0.98)`); before the change a no-depth-test sign would show its own `sign_px` (130–315,000 px) over the blocker. Each sign also had to draw (`sign_px` > threshold) from its stand, so the zero is not a hidden label.

| Land | Sign types tested (all `over_blocker_px=0`) |
|---|---|
| meadow (hub) | arch_title ×6 (the six hub arches), market labels ×8 ("other" in the log: MoonMarket balance/price labels) |
| grove | arch_title ×1, character_beat ×3 (sign, footnote, plaque), quest_glyph ×6 |
| falls | arch_title ×1, wick_bench ×3 (sign, footnote, plaque), quest_glyph ×6 |
| peaks | arch_title ×1, character_beat ×2 (sign, footnote), quest_glyph ×6 |
| words | arch_title ×1, page_story ×3 (2 card titles + ending sign/header set), oddities_sign ×1, regional_ending ×2, quest_glyph ×6 |
| cove | arch_title ×1, regional_ending ×1, quest_glyph ×3 |
| hollow | arch_title ×1, wishing_lights ×1 ("Celebration book"), market labels not retested (Meadow only) |

Total 63: arch_title 12 (6 hub + 1 per land), market 8, character_beat 5, wick_bench 3, page_story 3, oddities 1, regional_ending 3, wishing_lights 1, quest_glyph 27. Stills for the first of each zone/type are in `godot/build/qa/515/signs/` (`515-<zone>-<type>-occluded.png`, each with the magenta blocker behind the hidden sign), plus the six hub readability stills.

Hub arch names stay readable and are not clipped into the arch (same probe, front stand at fit distance, 1280×720): ink pixels in the full frame vs over bare world, and dark plate pixels vs the projected plate quad.

| Hub arch | Label ink px over plate / over world | Ratio | Plate dark px / expected px | Ratio |
|---|---|---|---|---|
| Letterleaf Grove | 30,929 / 31,843 | 0.971 | 314,498 / 331,214 | 0.950 |
| Tallybrook Falls | 31,380 / 32,367 | 0.970 | 315,050 / 331,214 | 0.951 |
| Pattern Peaks | 26,828 / 27,809 | 0.965 | 315,050 / 331,214 | 0.951 |
| Storysong Glade | 33,234 / 34,456 | 0.965 | 315,050 / 331,214 | 0.951 |
| Pebblecount Cove | 34,889 / 36,001 | 0.969 | 315,050 / 331,214 | 0.951 |
| Lantern Hollow | 28,895 / 29,846 | 0.968 | 315,050 / 331,214 | 0.951 |

The 2.9–3.5% ink difference is anti-aliased glyph edges blending differently over a dark plate than over bright world; the 4.9–5.0% plate difference is the plate's blended rim (thresholds 0.94 / 0.90; a clipped bar of the arch ring across a glyph or plate would remove far more). I opened `515-hub-letterleaf-grove-read.png`: the two-line name is complete and centred on the intact dark plate with the wood and cream frame; the arch top sits below the plate. One thin white foreground streak (a bird/particle in front of the sign at that moment) crosses the plate and the letter "r" — that is a real object between camera and sign, which is the intended new behaviour. The archived 320/318 letter-contrast probe was not re-run.

Not drawable, skipped: `CharacterBeatPlaque` in the Peaks. Its local position is (0, 0.36, 0.48) and the front hearth stone is centred at (0, 22, 0.44) with radius 0.25 scaled 1.1 × 0.72 × 0.9 (z 0.215–0.665, y 0.04–0.40), so the plaque is inside the stone and draws no pixel from any stand, depth test or not. The probe logs `SIGN515 SKIP zone=peaks type=character_beat ... reason=plaque sits inside the hearth front stone` and does not count it. The Grove plaque is visible and passed. Not fixed (pre-existing art, outside this piece).

### B4. Focused runs after the change

- `hit_miss` (qa_492_hit_miss_guard.gd) headless: **34 checks, 0 failures**, exit 0.
- `hub_clarity` (qa_490_hub_guard.gd) headless: **39 checks, 0 failures**, exit 0.
- `flicker` (qa_458_flicker.gd) headless: **63 checks, 0 failures**, exit 0 (`zone <name> title layers clear in depth` for all seven zones).
- `qa_515_sign_depth.gd` windowed D3D12: **83 checks, 0 failures**, exit 0, 121 s.

### B5. Full suite

Full suite in a fresh folder `godot/build/qa/515-suite` (console `godot/build/qa/515-suite-console.log`), started after the code commit `67e4376` was made:

```
suite run 2026-12-21 16:51:28 UTC
commit=67e43761b098dd8d91e8cd04bc06cbc40d7d1641
tree=dirty
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

98 entries ok, 0 FAIL (`guard_fixture` the expected loud crash); `adventure`, `quest`, `quest_campaign` 0 failures. `tree=dirty` is recorded honestly: the only untracked files while the suite ran were this record (`docs/qa/515-sound-and-signs.md`) and the Godot-generated `godot/tools/qa/qa_515_sign_depth.gd.uid`; `git diff HEAD` was empty, so every tracked file the suite ran on was the committed `67e4376` code tree. The +0 pass lines vs 11.82's 4,624 is because `hit_miss` keeps 34 checks (was 31), `hub_clarity` adds 6 (33 → 39) and no check was removed or loosened; suite entry count stays 98 (the new pixel probe is a focused stand-alone probe, not a new suite entry). The new pixel probe itself is run separately as B4 above.

## Files changed

- `godot/world/adventure/adventure_sound.gd` — new `_shot_clip` shape, `ZAP_PEAK_DB = -34.0`, `ZAP_HIT_PEAK_DB = -25.0`.
- `godot/world/adventure/island_runtime.gd` — arch title, TitleFrame and TitlePlate `no_depth_test = false`; comments updated.
- `godot/world/adventure/island_quest.gd` — in-world item glyph and pad badge glyph `no_depth_test = false`.
- `godot/tools/qa/qa_492_hit_miss_guard.gd` — 515 level/attack/head-4 kHz targets and the played-hit check.
- `godot/tools/qa/qa_458_flicker.gd` — sign layers must depth-test (frames no longer selected by `no_depth_test`).
- `godot/tools/qa/qa_490_hub_guard.gd` — six depth-test checks for the hub arch sign layers.
- `godot/tools/qa/qa_515_sign_depth.gd` (new) — windowed pixel sign-depth probe.
- `godot/tools/audio/measure_sfx_515.mjs` (new) — measurement tool (bun) for the tables above; not part of the game.
- `docs/qa/515-sound-and-signs.md` — this record.

No change to the shooting code, the reticle, `VERSION`, any asset, credits, the pack allowlist, the Desktop or any build clone.

## What is not proven

- **Nobody has listened to the new sounds by ear.** I cannot listen. The evidence is the WAV numbers and the 10 ms envelopes above: slower attack, lower peak, no energy above 4 kHz, zero first/last step. Whether the hit now reads as a friendly soft "boop" and the miss as a dull quiet "thup" to a child, at play volume with music under it, needs one human listen (hit, miss, and a short burst).
- **Which sound kidseib2 meant.** They could not say hit or miss. Both shot cues are rebuilt. Other sounds in the shot moment were measured and left alone (`coin` on many zap targets still has centroid 1306 Hz, 8.5% at 2–5 kHz, step/peak -4.1 dB — it is the pickup chime, not the shot; `tool` is described above). If the sharpness they heard was actually the target's `coin`/`sneeze` or `tool`, this pair change will not remove it.
- **The 11.82 question** is answered from the git tree and the 492 measurement match, not by running the stamped EXE's pack internals: 11.82 contained the 492 clips.
- **The occlusion probe used an opaque magenta quad as the object in front of each sign**, not a tree or a wall. It proves the depth test is on and hides the sign behind an opaque object at the same depth buffer; it does not photograph a sign behind an actual tree. Trees, trunks and most props are opaque, so the same depth test applies. Translucent objects that are drawn after the sign (render priority > 4) could still overlay it; none was tested.
- **The probe forced hidden signs visible** (e.g. a post-star keepsake, a page-story card state) with ancestors' visibility saved and restored, and ran on a fresh save at 1280×720 on the D3D12 machine only; not 1920×1080, not GL fallback, not other aspect ratios.
- **The Peaks `CharacterBeatPlaque` was not tested** because it sits inside its hearth stone (see B3); that is an existing art defect, not fixed.
- **Hub signs were checked for readability from one front stand each at 1280×720**, not from behind, side-on, or at other resolutions; one foreground streak crossed the Grove plate in its still.
- **No export, no Desktop build and no child playtest** were made in this piece (per brief); the 11.82 build on the Desktop still has the old clips and old sign depth setting until the next build piece stamps this.
