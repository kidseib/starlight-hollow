# Starlight Hollow — master plan

_Established 29 November 2026 from the 0.1.5-beta.3 source and published builds._

This file is the long-form design and release standard: what the game is, the
acceptance criteria and the release checklist. The **active order of work** is
owned by `MISSION_STATE.md` and `ROADMAP.md`. `AGENTS.md` holds the permanent rules for working on the code;
`docs/BACKLOG.md` holds the itemised work; `docs/QUALITY_AUDIT.md` holds the
evidence behind every claim here.

> **The active product is the native Godot build on `godot-development`.**
> `MISSION_STATE.md` and `ROADMAP.md` hold its live phase and Beta 1 roadmap;
> the web-era milestones and measurements below are retained as the history of
> the 0.1.5-beta.48 build, not as the current order of work.

---

## 1. Mission

**An outstanding first-person adventure that a five-to-ten-year-old chooses to
play again, where learning is a verb in the world and never a quiz between
worlds.**

Three tests decide whether a feature belongs:

1. **Can a child who cannot read use it alone?** Every objective, control and
   puzzle must be understandable from speech, pictures and demonstration.
2. **Would a child ask for it again tomorrow?** Exploration, discovery and
   surprise come before repetition and reward tables.
3. **Is it kind?** No failure, no timers, no loss, no advertising, no accounts,
   no purchases, no network.

## 2. Where the game stands (measured, 1 Dec 2026)

> **Archived web measurement.** The numbers below describe the 0.1.5-beta.48
> Electron build, not the Godot build. The active state is `MISSION_STATE.md`.

| Measure | Value | How it was measured |
|---|---|---|
| Source | 45+ modules, vanilla JS + Three.js | repository |
| Tests | **270 passing**, 0 failing, ~1.3 s | `npm test` |
| Production bundle | **1,236,955 B JS (329,159 B gzip)**, 35,453 B CSS in the shipped APK; voice clips bake in CI | `npm run build` + `scripts/check-budget.mjs`; package bytes measured after release |
| Budget | 1,225 kB raw / 322 kB gzip JS; 9,728 kB voice | `scripts/check-budget.mjs` (measured ceilings) |
| Content | 7 places, 29 signs, **20 world challenges** (one meadow hub exception), 13 keepsakes, 6 ornaments, 4 gifts | `src/content.js`, `src/game/worldPuzzles.js` |
| Platforms | Windows x64 ZIP, Android debug APK, web | published releases |
| Voice | **767 authored Kokoro clips** shipped in beta.48; installed speech only as fallback | `scripts/voice-script.mjs`, CI bake |
| Physical playtests | **none recorded** | `HANDOFF.md`, release notes |

## 3. The three structural problems

These are the reason the game is not yet what the mission describes. Everything
in the backlog descends from them.

1. **The voice is the teacher, and the teacher is a robot.** Runtime TTS cannot
   teach phonics ("B" is spoken *bee*, not /b/), cannot act, is the same voice for
   every character, and on Android fails silently when no offline voice is
   installed. → `docs/ADR-002-voice.md`.
2. **The learning verb never changes.** Nearly every sign is *zap one of three
   pads*. Difficulty only changes hint timing, not the task. → mechanic families
   in `docs/CURRICULUM.md`.
3. **The interface still assumes reading.** Eight HUD chips, a title screen of
   key bindings, a text market. → non-reading onboarding work.

## 4. Order of work

> **Archived web order.** M0–M9 below are the web build's milestones. The active
> milestone order is `ROADMAP.md`.

The sequence is deliberate: **stability → usability → gameplay → voice and
sound → art**. Art polish comes last because a beautiful game that crashes or
cannot be understood is worth less than a plain one that can.

| # | Milestone | Size | Exit criterion |
|---|---|---|---|
| M0 | **Truth and tooling** (this iteration) | done | Pipeline publishes a verified prerelease from a green main; docs match reality; baselines recorded |
| M1 | **Stability and device truth** | 2–3 wk | 20 device-hours on target Android hardware with no crash and no flicker; audio survives background/resume; save survives kill-during-write |
| M2 | **Voice foundation** | 3 wk | 100% of child-facing lines play from bundled audio, including on a device with no TTS voice at all; phonics spot-check passes |
| M3 | **Non-reading usability** | 2 wk | 9/10 children aged 5–10 solve the first sign unaided within 90 s in a moderated test |
| M4 | **Mechanic depth** | 4–5 wk | Four new activity families shipped and playable on keyboard, mouse, touch and gamepad; ≥40% of signs no longer `pick` |
| M5 | **Curriculum breadth** | 3–4 wk | Time, money, measurement, place value, letter formation and decodable texts each have at least one world activity — all six now exist, with time in the Sun Clock |
| M6 | **World and characters** | 4–6 wk | Every island has one landmark set piece and one vertical route; creatures react to the child |
| M7 | **Together and grown-ups** | 3–4 wk | Pip helper-mode co-op, three child profiles, accessibility pass |
| M8 | **Art polish** | 4 wk | Cohesive handcrafted pass; no repeated hero asset within an island |
| M9 | **Release readiness** | 2 wk | The checklist in §6 is fully green on both platforms |

M8 and M9 are the only milestones that may be reordered; the rest are
dependencies.

## 5. Acceptance criteria

> **Archived web acceptance and release rules.** The quality bars below still
> apply where relevant, but the release mechanics describe the archived web
> pipeline. The native release rule is `AGENTS.md` §13.

A milestone is not done because code merged. These are the numbers.

### Voice and sound
- 100% of child-facing lines resolve to a bundled audio file; a build fails if one does not.
- A device with **no** installed speech voice still plays every line.
- No two lines overlap; every line is replayable in one tap; longest line ≤ 8 s.
- Music ducks under speech and returns within 0.35 s.
- 60-word pronunciation spot-check passes a listening panel (phonics first).

### Child usability
- 9/10 children aged 5–10 solve the first sign with no adult help in ≤ 90 s.
- 8/10 can say what they are trying to do when asked mid-play.
- No child idles > 60 s without a hint (instrumented).
- No child-facing text is required to progress.

### Performance
- Android: p95 frame time ≤ 33 ms on the reference mid-range device; ≥95% frames in budget.
- Windows: 60 fps at 1080p on Intel UHD 620-class hardware.
- Cold start ≤ 6 s; peak RSS ≤ 450 MB; APK ≤ 60 MB; no hitch > 100 ms in 30 min.

### Stability
- Crash-free sessions ≥ 99.5% over 20 device-hours.
- 1,000-case randomised save fuzz loads without throwing.
- Kill-during-write recovery works 100% of the time.

### Release
- Prereleases publish from `godot-development` through the Godot workflow when the commit carries `[release]`, with Windows ZIP, screenshots and SHA-256SUMS.
- Published tags are immutable; stable promotion is explicit and owner-gated.
- The pipeline re-downloads and verifies what it published.

## 6. Release-readiness checklist

> **Archived web checklist.** The native milestone gates are in `AGENTS.md` §13;
> this list remains the eventual 1.0 standard where it applies.

Only M9 may tick these. Anything unticked is stated plainly in the release notes.

- [ ] Every acceptance criterion in §5 verified on hardware, not inferred
- [ ] Windows: portable EXE, installer, uninstall, shortcut, offline play with network disabled
- [ ] Windows: speech, music, controller, 1280×720 and 1920×1080, laptop iGPU
- [ ] Android: install, launch, 30-minute session, background/resume, rotation, low storage
- [ ] Android: flicker absent on the device that reported it, with logcat evidence
- [ ] Android: release-signed AAB/APK with a versionCode above every published build
- [ ] Saves: upgrade from 0.1.5-beta.3, corrupt-save recovery, profile isolation
- [ ] Voice: phonics panel sign-off; no overlapping or truncated lines in a full playthrough
- [ ] Accessibility: text scale, calm motion, colour-blind pads, caption size
- [ ] Privacy: no network calls during play (verified with a proxy), no data collected
- [ ] Docs: CHANGELOG, HANDOFF, ROADMAP, PLAN and AGENTS agree with the build
- [ ] `docs/PLAYTEST.md` completed and signed by a real child session

## 7. Dependencies and unknowns

| Item | Needs | Blocks |
|---|---|---|
| Flicker root cause | The affected Android device + logcat | M1 sign-off |
| Voice recordings | A chosen voice source (free options in ADR-002) | M2 |
| Child playtest | One child, one adult, one device, 45 min | M3, M9 |
| Windows playtest | Any Windows 10/11 machine | M9 |
| Signed Android builds | Keystore + four GitHub secrets | Store distribution only |

No hardware blocks documentation, tooling, voice physics, content authoring or
refactoring. Those continue regardless.

## 8. What this plan refuses to do

- Rebuild working systems. The save format, progression, garden, workshop,
  secrets and hub growth are good and stay.
- Migrate engines without a measured reason (`docs/ADR-001-engine.md`).
- Add monetisation, accounts, analytics, or anything that phones home.
- Trade kindness for engagement mechanics: no streaks, timers, energy or loss.
