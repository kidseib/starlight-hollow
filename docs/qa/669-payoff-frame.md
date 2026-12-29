# 669 — where the lit payoff frame's time goes (measurement only)

Date: 29 December 2026. Branch `godot-development`, start HEAD `7b58a18` (workspace tip at commit time `419b694`).
Base: 668 quiet-host runs on the shipped sealed EXE `godot-alpha.11.118` (208,638,144 bytes, SHA-256
`54f06eb618a957cd4755c2c44b9f049848386a6c29bae550d7b1ac10926fc827`): ring shown 24.45 / 24.03 / 23.93 / 24.62 ms,
ring hidden 23.47 / 23.91 ms, ring adds 0.02 ms; the lit payoff frame is the miss, the 22.2 ms check is not a gate
entry and its budget did not move. No game code, no check, no threshold and no budget changed in 669.

## 1. Method

Probe `docs/qa/665/scripts/qa_665_payoff.gd` (probe copy of `qa_opening_loop`, runs against the shipped EXE pack
with `docs/qa/665/scripts/packed-665.sh on`, 1200x690, D3D12, Dummy audio, fresh data root per run). 669 added
logging and probe-only switches (all off unless set):

| Switch / log | What it does | Where |
| --- | --- | --- |
| `QA669_TRACE=1` | per-frame row `F669 n [LIT] t= ms= draws= setup= card= caplen= caph= vplay= clip= q= now_lit= guide= gtime=` for lit and >17.8 ms frames; `F669_TRACE` and `F669_BENCH` lines | probe only |
| `F669_BENCH` | idle-time per-call cost of `_is_story_clip`, `_voice_stream_id`, `_prompt_on_channel`, `_parked_story_waits`, `_opening_speech_protected`, `_opening_arc`, `catalog.clip().get_length()` | probe only |
| `QA669_DARK_LOOK=1` | before the first lit frame draw: `sl.lit=false; sl._apply_lit(); sl.lit=true` (lit look not drawn on that frame) | probe only |
| `QA669_PREWARM_LIT=1` | draw the lit look 2 frames before the mark, then revert | probe only |
| `QA669_NO_TURN=1` | hold the probe's `_turn_to` / `_pitch_to` until after the window print | probe only |
| `QA669_QUIET_BEFORE=<gap>` | stop the voice channel (suppress_finish) at that distance to DEST and print `was_playing`, `stop_ms`, `post_playing` | probe only |
| `STARLIGHT_QA_NO_VOICE=1` | existing game switch: `_speak` keeps caption, skips `voice.stream`/`voice.play` | game (11.118) |
| `STARLIGHT_QA_CAPTION_TEXT_ONLY=1` | existing game switch: `_speak` keeps voice, lays out 8 caption chars | game (11.118) |

Quiet runs only (first run after a 25–35 s pause, avg 16.8–16.9 ms, p95 18–20 ms). Logs in `docs/qa/669/`.
All 9 logs in `docs/qa/669/`: `fails: 0`, 0 script/parse errors; PASS lines 36 (baseline and most switches), 35 (`no-voice`), 32 (`caption-textonly` — the 8-character caption switch skips the 4 checks that match caption text). All payoff, handoff, next-want, save and destination checks pass; the `no-voice` log adds `PASS: The lit payoff has no frame over budget (max 20.6 ms)`.

## 2. Per-frame breakdown around the lit payoff moment

Quiet baseline `docs/qa/669/669-base2-on.log` (631 samples, avg 16.81, p95 18.99, over 2):

| Frame | t (ms, since mark) | ms | What |
| --- | --- | --- | --- |
| 575 | 9606.9 | 16.43 | walking, 60 Hz cap |
| 576 | 9623.0 | 16.45 | walking |
| 577 **LIT** | 9639.4 | **23.73** | `_light_lantern()` runs on this frame; draws 157, setup 0.43; card=true, caption 69 chars, vplay=true, clip=`opening-lantern-lit`, line queue 1, guide=true, gtime=12.0 |
| 578–610 | 9656→10202 | 14.5–17.3 | normal, caption card visible, ring tween running |
| 611–613 | 10218.8 | **23.25** (612), 22.89 (611 base-on) | at +0.58 s after LIT; draws 109 |
| 614+ | 10245 | 16–17 | normal |

Other quiet runs place the same two over-budget frames at the same two events:

| Run | lit frame (n, ms) | second over frame (n, ms, t after LIT) | over | max | avg / p95 |
| --- | --- | --- | --- | --- | --- |
| `669-base2-on` (baseline) | 577, 23.73 | 612, 23.25 (+0.58 s) | 2 | 23.73 | 16.81 / 18.99 |
| 668 ring hidden | lit 23.47 / 23.91 | +0.6 s frame | 1–2 | 23.91 | 16.82 / 18.23 |
| `dark-look` | 577, 24.88 | 612, 23.51 (+0.59 s) | 2 | 24.88 | 16.87 / 19.60 |
| `prewarm-lit` | 580, 23.70 (579 22.09 alt.) | 613, 23.46 | 2 | 23.70 | 16.96 / 22.09 |
| `no-voice` | 576, 19.82 | none (n=611 is 20.58) | **0** | 20.58 | 16.75 / 19.72 |
| `caption-textonly` | 577, 20.16 (8-char caption) | 612, 23.59 (+0.58 s), 613, 22.34 | 2 | 23.59 | 16.84 / 20.16 |
| `no-turn` | 576, 21.13 | **611, 25.91 (+0.59 s)** | 1 | 25.91 | 16.80 / 17.95 |
| `quiet-before` (gap 8.92) | 577, 23.55 | 611, 24.01 (+0.58 s) | 2 | 24.01 | 16.94 / 20.13 |
| `quiet-before63` (gap 6.20) | 577, 21.30 | 612, 23.58 (+0.59 s) | 1 | 23.58 | 16.82 / 19.91 |

So there are **two** over-budget frames per quiet run: the lit frame itself (23.55–24.88 ms) and a frame
~0.58–0.59 s later (22.89–25.91 ms).

## 3. Cost split of the lit frame (in-game marks, quiet runs)

`PERF payoff` (all inside `_light_lantern()` on the lit frame) and `PAYOFF_COST`/`SPEAK_COST`, quiet runs:

| Part | ms | Notes |
| --- | --- | --- |
| frame base (render + script), no payoff | 16.4–17.1 | normal walking frames 575/576 |
| `PERF payoff total` | 6.4–7.0 (3.8 when channel quiet; 2.7 no-voice) | +16.8 base = 23.2–23.8 measured |
| — `rec1` = `game._cut_line_for(["opening-lantern-lit", …])` | **4.74 / 4.91 / 5.00 / 5.24 / 5.25** (playing); **2.36** (quiet channel, gap 6.20); **1.62** (8-char caption); **2.18** (no-turn); **1.14** (no-voice) | the speech step for the payoff line |
| — inside rec1, game's own `SPEAK_COST` spans | len 0.00; voice (`voice.stream=clip; voice.play()`) 0.43–0.81; hud (`NarrationLog.add("playing")` + `hud.say`) 0.15–0.34 | 0.6–1.1 ms total |
| — inside rec1, `parse` (`SpeechPolicy.parse`) | 0.01–0.02 | reported |
| — inside rec1, not covered by any game span | **3.4–4.2** (playing) / ~1.6 (quiet channel) | see §4 |
| — ring tween (`create_tween` scale 1→9, transparency, 1.4 s) | 0.8–1.0 | 668: ring visible/hidden pair differs 0.02 ms |
| — sound: `effect("restore")` 0.03 + `set_zone("wishing-lights")` 0.03–0.04 + `honey.cheer` 0.08–0.20 | 0.5–0.7 (audio block), 0.08–0.20 cheer | prewarmed at Words arrival (637) |
| — `_celebrate` | 0.31–0.45 | |
| — `_apply_lit()` (lit look, socket/emission, hoops, motes, beam) | **0.06–0.10** | |
| — `progress.story[...]` mark (save deferred `payoff_save_due=2`) | 0.00–0.01 | `PAYOFF_SAVE after_payoff_ms=38.8–43.6 write_ms=1.70–2.22` — next frames, not lit frame |
| — `rec2` (`_record` next-want, parked) | 0.04–0.08 | |
| — `_protect_handoff(12.0)` | 0.00 | |
| — guide (`_guide_to_arch`, `guide_time=12.0`) | 0.00–0.01 | |

No mesh, light, material or particle node is created on the lit frame: `_apply_lit()` (0.06–0.10 ms) only
swaps state on nodes created at arrival; draws 157 on the lit frame against 157 before (draws change only at
the +0.58 s frame, 157→109 when the camera turns).

## 4. Each hypothesis, one switch per run

All runs: same probe, same budget 22.2 ms, quiet host (avg 16.75–16.96, p95 18–22.1).

| # | Candidate cause | Switch | Lit frame ms | rec1 ms | `_light_lantern` total ms | Frames over 22.2 in window | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | baseline | none | 23.73 (base2); 26.15 (base-on, over [26.1, 22.9]) | 5.00 / 5.24 | 6.5 / 6.8 | 2 (lit, +0.58 s) | — |
| 1 | 660 payoff ring | `QA665_HIDE_RING=1` (668) | 23.47 / 23.91 | 4.99 | 6.6 | 1–2 | **not the cause** (0.02 ms paired) |
| 2 | lit look drawn on the frame (socket material/emission, hoops, motes, beam, fog/shadow state) | `QA669_DARK_LOOK=1` | **24.88** | 5.25 | 7.0 | 2 (24.9, 23.5) | **not the cause** — frame unchanged with the dark look drawn, draws still 157 |
| 3 | first-use pipeline / warm of the lit look on that frame | `QA669_PREWARM_LIT=1` | **23.70** | 4.91 | 6.4 | 2 (23.7, 23.5; 580 22.09) | **not the cause** |
| 4 | caption / HUD caption layout (69 chars) | `STARLIGHT_QA_CAPTION_TEXT_ONLY=1` (8 chars, voice on) | **20.16** | 1.62 | 3.2 | 2 (23.59 +0.58 s, 22.34) | **not the cause of the overshoot** (hud 0.15–0.34 ms); caption length moves rec1 by ~0.7 ms only |
| 5 | the speech step's guard helpers | `F669_BENCH=1` (idle) | — | — | — | — | `_is_story_clip` 0.006–0.015, `_voice_stream_id` 0.001–0.002, `_prompt_on_channel` 0.001–0.004, `_parked_story_waits` 0.0003–0.011, `_opening_speech_protected` 0.001–0.002, `_opening_arc` 0.0006–0.001, `catalog.clip().get_length()` 0.001–0.002 ms → **not the cause** |
| 6 | `voice.stop()` of the near line inside `_cut_line_for` | `QA669_QUIET_BEFORE=6.3` (stop at 6.20 m, 1.2 m before the trigger) | **21.30** | **2.36** | 3.8 | **1** (only 23.58 at +0.59 s) | stop itself is **0.01 ms** (`F669_QUIET_BEFORE was_playing=true gap=6.20 stop_ms=0.01 post_playing=false`) → not the stop call; but the *playing* channel at the payoff adds 2.4–2.9 ms to rec1 (partly inside `_record`/`_speak` on the `voice.playing` branches and/or engine stream swap) |
| 7 | the voice clip playback (start + later mix) | `STARLIGHT_QA_NO_VOICE=1` | **19.82** | 1.14 | 2.7 | **0** (max 20.58) | **the cause of both over frames**: no voice → lit frame 19.82 and no second frame |
| 8 | probe's `_turn_to`/`_pitch_to` at the mark | `QA669_NO_TURN=1` | 21.13 | 2.18 | 3.8 | 1 (**25.91 at +0.59 s**, 611) | **not the cause of the second frame**: the +0.59 s frame stays with no turn |
| 9 | quiet channel at the mark (near line ended earlier) | `QA669_QUIET_BEFORE=8.92` | 23.55 | 4.74 | 6.2 | 2 | a line restarts between 8.92 m and payoff in that run; gap 6.20 is the clean case (#6) |

## 5. What the numbers say

1. **Lit frame (23.55–24.88 ms).** The whole overshoot over the 16.8 ms walking frame is `_light_lantern()`:
   6.4–7.0 ms, of which `_cut_line_for` (the payoff speech step) is 4.7–5.25 ms, the ring tween 0.8–1.0 ms,
   sound restore/zone + cheer 0.6–0.9 ms, `_celebrate` 0.3–0.45 ms, lit look 0.06–0.10 ms, everything else
   ≤0.08 ms. Render-side parts (lit look, socket/emission, hoops, beam, motes, ring, caption card) are excluded
   by switches 1–4: dark look 24.88, prewarm 23.70, ring hidden 23.47–23.91, short caption 20.16.
2. **What is inside `_cut_line_for`'s 4.7–5.25 ms.** Covered by the game's own spans: voice start
   `voice.stream=clip; voice.play()` 0.43–0.81 ms, caption/HUD + narration-log line 0.15–0.34 ms, parse
   0.01–0.02 ms. `voice.stop()` itself is 0.01 ms. The remaining **3.4–4.2 ms** sits in `_record`/`_speak`
   outside those spans and is paid only when a voice clip is playing on the channel at the mark: with the
   channel stopped 1.2 m before the trigger rec1 falls to 2.36 ms (lit frame 21.30, under budget), with the
   8-char caption to 1.62 ms, with NO_VOICE to 1.14 ms. The guard helpers are ≤0.015 ms each when idle
   (`F669_BENCH`). The sealed 11.118 EXE has no sub-span inside `_record`/`_speak` to split it further.
3. **Second over-budget frame at +0.58–0.59 s (22.89–25.91 ms).** Present in every run where the payoff
   voice clip plays (baseline, ring hidden, dark-look, prewarm, caption-textonly, quiet-before, quiet-before63
   and no-turn) and absent with `STARLIGHT_QA_NO_VOICE=1` (0 over, max 20.58). It is not the probe's turn
   (no-turn: 25.91 at 611, `before_turn`/`after_turn` at n=611) and carries no `_light_lantern` work (`PERF
   payoff total=3.8` in that run). It coincides with the playing Ogg payoff clip in the audio path ~0.6 s in.
4. So the probe-only check (lit-frame budget 22.2 ms, window counts every frame over it) stays red on this
   machine for two reasons that are both the voice playback: the speech step on the lit frame when a clip is
   playing, and the +0.59 s frame of the playing payoff clip.

## 6. Decision — no game code changed in 669

- **No game code, check, threshold, budget or build changed.** 11.118 stays on the Desktop and in the stamp
  (208,638,144 bytes, SHA-256 `54f06eb6…fc827`).
- Reason: the overshoot is not one game-code step with a clear small fix. The measured game-code part of the
  speech step is ~1 ms (voice start + caption); the 3.4–4.2 ms that dominates it is outside every existing game
  span and has no `voice.stop()` component (0.01 ms), so it cannot be named to a line from the sealed EXE, and
  the window's second over-budget frame (+0.59 s, 23.3–25.9 ms) follows the playing voice clip and would remain
  even if the lit frame were brought under 22.2 ms. A fix without a named cause would be a guess, and a code
  change would need a new build (gate ~50 min) that cannot be proven inside this piece's 90-minute cap.
- The check is not a gate entry; its 22.2 ms budget and every other bar are unchanged.

## 7. Where the next piece starts

1. Add sub-span logging inside `meadow._record` / `_speak` (around `NarrationLog.add("queued")`,
   `island.note_line`, `catalog.clip`, `_capture_cut`, the `voice.playing` guard block, `voice.stream = clip`
   and `voice.play()`, `hud.say`) and rebuild an EXE, then repeat `QA669_TRACE=1` quiet runs with a clip
   playing and with `QA669_QUIET_BEFORE=6.3` to name the 2.4–2.9 ms playing-channel difference.
2. Measure the +0.59 s frame with a switch that starts the payoff clip 2–3 frames after the lit frame (e.g.
   deferred `_cut_line_for`) and check whether it stays at clip-start + 0.59 s; then decide the target
   (start the payoff voice off the lit frame; or an owner decision on whether the check's window should count
   the lit frame only — the budget itself is not to be moved by this piece).
3. Do not re-test the lit look, ring, prewarm, caption length or the guard helpers: excluded in §4.

## 8. What is not proven

- Which statement inside `_record`/`_speak` holds the 3.4–4.2 ms (`rec1` outside the game's own spans) when a
  clip is playing at the mark.
- The engine mechanism of the +0.59 s frame (only that it tracks the playing payoff voice clip and disappears
  with `STARLIGHT_QA_NO_VOICE=1`).
- Whether a game-code fix exists that brings both frames under 22.2 ms on this host; none was attempted.
- Why the `QA669_QUIET_BEFORE=8.92` run still saw a playing channel at the mark (gap 6.20 is the clean case).
- Slow-host runs (avg 22–23, p95 31–35 ms) were not re-tested with the switches; all switch numbers are
  quiet-host first runs.

## 9. Evidence files

- Probe: `docs/qa/665/scripts/qa_665_payoff.gd` (logging + `QA669_*` switches).
- Runner: `docs/qa/669/run-669-switches.sh`, progress `switches-progress.txt`, `switches.done`.
- Logs (`docs/qa/669/`): `669-base-on.log`, `669-base2-on.log`, `dark-look.log`, `prewarm-lit.log`,
  `no-voice.log`, `caption-textonly.log`, `no-turn.log`, `quiet-before.log`, `quiet-before63.log` (each with
  `-console.txt` and `-stderr.log`).
