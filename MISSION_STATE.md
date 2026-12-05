# Starlight Hollow — Mission State

**Status: READY for unattended Mission mode.**
Updated: 5 December 2026 · Branch `godot-development`
Prepared from: `624967d` · Audited through: `7b92d91` · HEAD: the commit containing this file
Version: `godot-alpha.10.8` · Last published: `godot-alpha.10.8` at `1b15127`
Next milestone: **`godot-alpha.10.9` — Learning by Doing**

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
| Blender | `.toolchain/blender-4.5.3-windows-x64/blender.exe` present; not launched this turn |
| Node | `.toolchain/node/node-v22.14.0-win-x64/node.exe` (portable, not on PATH) |
| Voice bake | `scripts/bake-godot-voice.mjs`; deps in `.toolchain/voice` (kokoro-js 1.2.1, ffmpeg); 136 current clips in the manifest, 741 `.ogg` files on disk (superseded bakes included) |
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
| 5 Dec 2026 | Prepared from `624967d`; commits `0706e60`, `19f64fa` and `7b92d91` pushed, remote branch identical | PASS |
| 5 Dec 2026 | GitHub write access (`git push --dry-run`) | PASS |
| 5 Dec 2026 | Godot 4.7.2 launches and reports its version | PASS |
| 5 Dec 2026 | Blender 4.5.3, Windows export templates, portable Node, voice bake deps present | PASS |
| 5 Dec 2026 | Remote `godot-alpha.10.8` tag = `1b15127` | PASS |
| 5 Dec 2026 | Full headless suite (`-Out build/qa/mission-prep`) on `0706e60` | **PASS — 29 scripts, 0 failures**; later commits are docs-only; logs under `godot/build/qa/mission-prep/` |
| 5 Dec 2026 | Windows export / packaged EXE launch | **NOT RUN this turn**; last local export and packaged benchmark were on the 10.8 build |
| 5 Dec 2026 | Human listening, loudness, controller, touch, child | **NONE** — open evidence gaps |

Prior-turn evidence that may be trusted but not re-verified today:
`godot-alpha.10.8` assets, checksums and clip counts were verified after
publication; `finale_smoke` 63 checks and the campaign harness passed on the
release candidate (the preparation log has 206 passing assertions).

---

## 6. What is true now

- **Seven places:** Sunbeam Meadow (hub), Letterleaf Grove, Tallybrook Falls,
  Pattern Peaks, Storysong Glade, Pebblecount Cove, Lantern Hollow. Five island
  adventures, a Star Tree finale at the tree, two story endings, persistent
  postgame.
- **The mystery pays off.** `star_finale.gd` owns key → confession → turn →
  wake; `MysteryTrail` arms it in any island order; postgame saves rebuild it
  dormant. Admiral Pinch, Wick and Honey answer the ending.
- **Voice:** 136 current Kokoro clips (the manifest) as shipped assets; the 741
  `.ogg` files on disk include superseded content-addressed bakes. A changed
  line is a new clip; a missing clip falls back to a chirp, never to TTS.
- **Tests:** 29 headless scripts in the suite, including `adventure_smoke`,
  `qa_complete_campaign` (206 passing assertions in the preparation log),
  `finale_smoke` (63 checks), `honey_personality`, `mystery_trail`,
  `story_flags`, save and lifecycle gates.
- **Performance:** packaged EXE measured at 75.6 FPS mean / 13.2 ms median /
  15.2 ms p95 at 1920×1080, **740 mean draw calls**, 120 MB video memory, on
  this machine. Main-memory usage is still unmeasured (`MEMORY_STATIC` reports 0).
- **The largest content gap:** all **29 station lessons** are answer-row shaped
  — **19 `pick`, 4 `sequence`, 2 `pattern`, 4 `memory`** in
  `godot/world/adventure/content.json` (each zone's `stations`). **14 of the 18
  staged puzzles** also carry `pick`/`sequence` (5 `pick`, 9 `sequence`); 3 are
  `pages` and 1 is `rhythm`. Most staged puzzles are physical already (crossings,
  spouts, bridges, the story tree); audit them individually. The 29 station
  lessons are the 10.9 target.
- **Open evidence gaps:** no human listening or loudness pass; no physical
  controller or touch pass; no child session; no packaged-EXE full campaign
  replay this turn; Windows build was not re-exported this turn.

---

## 7. Roadmap position

**Now:** 10.9 not started. **Next three:** 10.9 Learning by Doing → 11.0 The
First Fifteen Minutes → 11.1 Every Island Has an Hour.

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

1. **10.9 / W1 — inventory and convert the first lessons.**
   Read `godot/world/adventure/content.json` and `lesson_station.gd`. For each
   of the 29 station lessons — and any staged puzzle that is only an answer row —
   decide its physical replacement (carry, sort, stack, pour, weigh, tune,
   trace, lure, light, climb, build), and write the classification to
   `docs/education-inventory.md` (id, kind, zone, proposed verb, existing reward).
   Convert Meadow (`meadow-shape`, `meadow-color`) and Grove
   (`grove-b`, `grove-f`, `grove-sun`, `grove-m`, `grove-cat`) first. Keep solved
   saves solved; keep every existing reward; keep the approach corridor and aim
   ray clear. Acceptance: each converted lesson is solved by a physical action,
   not by zapping an answer row; `qa_complete_campaign` and `adventure_smoke`
   still pass; a native capture shows the new interaction.
2. **10.9 / W1 — make the budget measurable.**
   Add a headless check that counts quiz-shaped station lessons and fails above
   the agreed budget (start at 29 stations, 19 of them `pick`; require a decrease
   each milestone). It must read the shipped content, not a hand-maintained list.
3. **10.9 / W1 — second slice.** Convert the next 4–6 lessons in Tallybrook
   Falls, preferring the ones that already have a physical prop (wheel, sluice,
   spouts, bridge) so the quiz row disappears without new art.
4. **10.9 gate.** Full suite, native capture of every converted lesson, Windows
   export, audit, fixes, then `godot/VERSION` → `godot-alpha.10.9`, release note
   `godot/releases/godot-alpha.10.9.md`, commit with `[release]`, verify the tag
   and assets, then start 11.0.
5. **11.0 / W2 — the first fifteen minutes.** A cold open that establishes the
   tree, Honey's scheme and one mystery; a discovery before the first gate; no
   reading required. Measure the route and capture it.
6. **If blocked, pivot to W9:** profile the busiest scene (Lantern Hollow
   festival or the Falls) on the packaged EXE and record the top draw-call
   owners. Do not wait for CI.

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
