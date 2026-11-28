# Starlight Hollow — agent handoff

Updated: 2026-11-28. This is the short, current-state note for the next agent. Read
`AGENTS.md` for project rules, then use `DEVELOPMENT_LOG.md`, `ROADMAP.md` and
`docs/GAME_DESIGN.md` for the full history and design. Verify release status on GitHub;
older log entries describe what was true when they were written.

## Where the project stands

- `main` has the current source. The public [0.1.5-beta.3 prerelease](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.3) has a Windows x64 ZIP and an Android test APK, with patch notes in the release and `CHANGELOG.md`.
- The shared game includes Pip's contextual spoken directions, a goal speaker button, and a short retry pause. After three wrong choices, sign pads and world-puzzle stones change slots and reactivate without losing earned progress.
- Android has a native offline English TTS plugin and a fixed WebGL render size/dark backing intended to address reported silence and intermittent flicker. Its debug APK uses `com.starlighthollow.game.test`, so it has a separate save from the earlier public app. Windows uses an installed Web Speech voice; its ZIP contains an unsigned portable EXE and installer.
- At beta.3, 115 Node tests, the Vite build, Android debug build, and the GitHub Windows/Android release workflow passed. The APK and Windows package have **not** had a verified physical-device playtest. Do not treat successful builds as proof that flicker, voice quality or child usability is fixed.

## Best next checks

1. On the reported Android device, check flicker during play and after background/resume; check sound, spoken objectives and the Pause sound test. If flicker persists, capture device model, Android version and logcat around the event.
2. Watch a young child try the goal speaker and three-miss reshuffle. Record where instructions or the moving choices are confusing, then adjust from that observation.
3. On Windows hardware, try the portable EXE and installer, offline speech, save/reopen and controls. For a full Windows installer build, use `.github/workflows/windows-beta.yml` on GitHub's Windows runner; Linux packaging needs Wine.

## Leave the next agent a note

After each meaningful work pass, update **this file** with the current release/commit, what changed, checks actually run, unresolved device feedback, and the next concrete action. Keep it short and replace stale status. Append implementation evidence to `DEVELOPMENT_LOG.md`; update `CHANGELOG.md` for player-facing changes and `ROADMAP.md` when priorities move. Commit and push these notes with the code, because chat-local files do not carry into another agent's checkout.
