# Playtest protocol

No published build has been played on physical hardware or by a child. That is
the single largest unknown in the project, and this document exists to close it
in a repeatable way. **Fill in the results tables with real observations. Leave
cells blank rather than guessing.**

## What a session needs

- One child aged 5–7 who has not seen the game.
- One adult who takes notes and does not help unless the child asks twice.
- 45 minutes, a charged device, sound on, network off.
- A phone on the table recording audio (with the parent's permission) for speech
  timing, not for publishing.

## Session script

| Phase | Minutes | What happens | What to watch |
|---|---|---|---|
| Cold start | 2 | Launch from the home screen | Time to title, splash, first frame |
| Onboarding | 5 | Child is told only: "This is a game. See what you can do." | Do they find Play? Do they understand the goal? |
| First sign | 5 | Say nothing | Time to first solved sign; do they use the speaker? |
| Free play | 15 | Follow the child | What they ignore, what they return to, where they get stuck |
| Prompted tasks | 8 | "Show me how you jump / switch tool / find a treasure" | Control discovery |
| Interview | 5 | "What were you doing? What was your favourite part? What was boring?" | Vocabulary, comprehension |
| Device checks | 5 | Background/resume, volume, rotation, save and reopen | Audio, state, flicker |

Do not prompt during free play. Count how long a child is idle before they ask
for help; that number is the usability metric.

## Observation rubric

Record one row per child per build.

| Field | Notes |
|---|---|
| Build / commit | |
| Device / OS | |
| Child age (years, months) | |
| Reads independently? | yes / a little / no |
| Found Play unaided | yes / no, seconds |
| Solved first sign unaided | yes / no, seconds |
| Used the goal speaker | yes / no |
| Idle > 60 s without a hint | count |
| Explained the goal in own words | quote |
| Favourite moment | quote |
| "Boring" moment | quote |
| Got stuck | where, for how long |
| Asked to play again | yes / maybe / no |

## Device matrix

Run the checks on each row before a stable release.

| Device | OS | Launch | 30-min stability | Audio after resume | Flicker | Frame pacing | Installer/shortcut |
|---|---|---|---|---|---|---|---|
| Android low-end reference | | | | | | | n/a |
| Android mid (Pixel 6a class) | | | | | | | n/a |
| Windows 10 laptop, iGPU | | | | | | | |
| Windows 11 desktop | | | | | | | |

## Android checks (exact commands)

```bash
adb install -r Starlight-Hollow-Android-<version>.apk
adb logcat -c
# play for two minutes, then:
adb shell dumpsys gfxinfo com.starlighthollow.game.test
adb logcat -d | grep -iE 'chromium|gl|flicker|ANR|FATAL'
```

For flicker, record the device model, Android version, the exact screen, and a
screen recording. A report without those is not actionable.

## Windows checks

1. Run `Starlight-Hollow-Portable.exe` from a folder with a space in its path.
2. Install with `Starlight-Hollow-Setup.exe`, launch from the Start menu, uninstall.
3. Disable the network adapter and confirm the game still plays and speaks.
4. Try an Xbox controller: movement, look, zap, tool switch, jump, pause.
5. Change display scaling to 125% and 150%.

## Recording results

Append a section to `docs/iterations/NN-*.md` with the tables filled in and any
new defect as a `QA-` item in `docs/BACKLOG.md`. A playtest that produces no
change is still worth recording — it is evidence.

## Safety and privacy

- Never publish a child's name, face, voice or location.
- Quote speech anonymously ("Child A").
- Delete raw recordings after the notes are written unless the parent asks
  otherwise.
