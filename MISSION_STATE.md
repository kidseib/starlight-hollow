# Starlight Hollow — Mission State

**Status: READY for unattended Mission mode.**
Updated: 5 December 2026 · Branch `godot-development`
Prepared from: `624967d` ("Let a scene keep its own voice")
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
sed -n '1,120p' MISSION_STATE.md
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
| Blender | `.toolchain/blender-4.5.3-windows-x64/blender.exe` |
| Node | `.toolchain/node/node-v22.14.0-win-x64/node.exe` (portable, not on PATH) |
| Voice bake | `scripts/bake-godot-voice.mjs`; deps in `.toolchain/voice` (kokoro-js 1.2.1, ffmpeg); 741 clips in `godot/assets/adventure_voice` |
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
| 5 Dec 2026 | Workspace clean on `godot-development`, HEAD `624967d`, remote branch identical | PASS |
| 5 Dec 2026 | GitHub write access (`git push --dry-run`) | PASS |
| 5 Dec 2026 | Godot 4.7.2 launches and reports its version | PASS |
| 5 Dec 2026 | Blender 4.5.3, Windows export templates, portable Node, voice bake deps present | PASS |
| 5 Dec 2026 | Remote `godot-alpha.10.8` tag = `1b15127` | PASS |
| 5 Dec 2026 | Full headless suite at preparation (`build/qa/mission-prep`) | **PASS — 29 scripts, 0 failures** (see `godot/build/qa/mission-prep/`) |
| 5 Dec 2026 | Windows export / packaged EXE launch | **NOT RUN this turn**; last local export and packaged benchmark were on the 10.8 build |
| 5 Dec 2026 | Human listening, loudness, controller, touch, child | **NONE** — open evidence gaps |

Prior-turn evidence that may be trusted but not re-verified today:
`godot-alpha.10.8` assets, checksums and clip counts were verified after
publication; `finale_smoke` 63 checks and the campaign harness 102 checks passed
on the release candidate.

---

## 6. What is true now

- **Seven places:** Sunbeam Meadow (hub), Letterleaf Grove, Tallybrook Falls,
  Pattern Peaks, Storysong Glade, Pebblecount Cove, Lantern Hollow. Five island
  adventures, a Star Tree finale at the tree, two story endings, persistent
  postgame.
- **The mystery pays off.** `star_finale.gd` owns key → confession → turn →
  wake; `MysteryTrail` arms it in any island order; postgame saves rebuild it
  dormant. Admiral Pinch, Wick and Honey answer the ending.
- **Voice:** 741 baked Kokoro clips as shipped assets. A changed line is a new
  content-addressed clip; missing clips fall back to a chirp, never to TTS.
- **Tests:** 29 headless scripts in the suite, including `adventure_smoke`,
  `qa_complete_campaign` (102 checks), `finale_smoke` (63), `honey_personality`,
  `mystery_trail`, `story_flags`, save and lifecycle gates.
- **Performance:** packaged EXE measured at 75.6 FPS mean / 13.2 ms median /
  15.2 ms p95 at 1920×1080, **740 mean draw calls**, 120 MB video memory, on
  this machine. Main-memory usage is still unmeasured (`MEMORY_STATIC` reports 0).
- **The largest content gap:** 37 of the authored lesson definitions are
  answer-row shaped — **24 `pick` + 13 `sequence`** in
  `godot/world/adventure/content.json`. They are furniture with a quiz beside
  the authored story beats. This is the 10.9 target.
- **Open evidence gaps:** no human listening or loudness pass; no physical
  controller or touch pass; no child session; no packaged-EXE full campaign
  replay this turn; Windows build was not re-exported this turn.

---

## 7. Roadmap to Beta 1 and beyond

`ROADMAP.md` holds the same order in short form; `docs/BACKLOG.md` holds the
workstream detail. Milestones are flexible: a version ships when its defining
feature and gates are done, not on a date. Every release bundles one defining
feature, the coherence fixes it exposes, and one quality slice so lighting,
audio and performance do not starve.

| Milestone | Defining feature | Gate evidence |
|---|---|---|
| **10.9 Learning by Doing** | Replace the first quiz-shaped lessons with physical verbs; add a lesson-verb budget | Meadow + Grove converted, pick count down, campaign QA + suite green, native capture, Windows export |
| **11.0 The First Fifteen Minutes** | Cold open with humour, mystery and a discovery before the first gate | Timed fresh-save route; 3 discoveries before first gate; spoken-only objectives; capture |
| **11.1 Every Island Has an Hour** | Per-island lighting, atmosphere and environmental storytelling | Five distinct moods captured; draw calls within +10% of baseline; no framerate regression |
| **11.2 Secrets Worth Telling** | Exploration, collectibles, replayability and postgame reasons to return | 10 new finds, 3 return reasons, collection ledger, no dead ends |
| **11.3 Faces and Places** | Original Blender landmarks, props and expressive animation replace placeholders | Top 10 placeholders replaced; sources/hashes/credits recorded; captures |
| **11.4 Honey and the Others** | Relationships, visual comedy and supernatural encounters | Every island has a character beat; 2 hauntings; postgame relationships evolve |
| **11.5 Sound That Carries** | Music, ambience, SFX and voice balance | Loudness map, ambience beds, no overlapping lines in a capture audit |
| **11.6 Hands and Eyes** | Movement, camera, targeting, controller, UI and accessibility | All four inputs on every core action; remap; caption scale; camera never traps |
| **11.7 Forty Frames of Headroom** | Draw calls, memory and frame pacing for the ROG Ally Z1 | ≤450 mean draw calls, p95 ≤16.6 ms at 1080p, memory measured and bounded |
| **12.0 The Whole Story** | Campaign, mystery, finale and postgame refinement | Three fresh packaged saves (both endings + unusual order), save matrix, pacing |
| **Beta 1 RC** | Content complete, fix-only | No P0/P1, hardware matrix, offline verification, accessibility, release checklist |
| **Beyond** | 1.0 candidate and post-launch content | Owner decision |

### The ten workstreams

| ID | Workstream | First concrete action |
|---|---|---|
| W1 | Education as physical play | Inventory the 37 pick/sequence lessons; convert Meadow and Grove first; add the budget test |
| W2 | First 15 minutes | Storyboard the cold open; one discovery before the first gate; remove the first quiz prompt |
| W3 | Exploration, secrets, collectibles, replay | Add a second layer of finds that reward curiosity, not checklists; give the postgame three returns |
| W4 | Lighting, scenery, atmosphere, storytelling | Give each island an hour and a mood; capture day/dusk; keep the frame budget |
| W5 | Original Blender assets and animation | Replace the ten most visible placeholders; add expressive idles and reactions |
| W6 | Honey, NPCs, comedy, supernatural | Give Honey a running scheme and the others opinions; stage two hauntings |
| W7 | Music, ambience, SFX, voice balance | Measure loudness across the four voices; add ambience beds; verify ducking |
| W8 | Movement, camera, targeting, controller, UI, accessibility | Controller glyphs and remap; camera collision; caption scale; one-switch feasibility |
| W9 | Performance for the Ally | Profile the busiest scene; cut draw calls; measure memory |
| W10 | Campaign, mystery, finale, postgame | Full-campaign save matrix and pacing; refine the two endings and the postgame loop |

Cross-cutting rules: W9 checks every milestone's budget; W7 checks every new
line for overlap and loudness; W8 checks every new interaction on all four
inputs.

---

## 8. Next-action queue

Take the first item that is not done. Keep this list short and concrete.

1. **10.9 / W1 — inventory and convert the first lessons.**
   Read `godot/world/adventure/content.json` and `lesson_station.gd`. For each
   `pick`/`sequence` lesson on the main path, decide its physical replacement
   (carry, sort, stack, pour, weigh, tune, trace, lure, light, climb, build).
   Convert Meadow (`meadow-shape`, `meadow-color`) and Grove
   (`grove-b`, `grove-f`, `grove-sun`, `grove-m`, `grove-cat`) first. Keep solved
   saves solved; keep every existing reward; keep the approach corridor and aim
   ray clear. Acceptance: each converted lesson is solved by a physical action,
   not by zapping an answer row; `qa_complete_campaign` and `adventure_smoke`
   still pass; a native capture shows the new interaction.
2. **10.9 / W1 — make the budget measurable.**
   Add a headless check that counts quiz-shaped lessons and fails above the
   agreed budget (start at 37, require a decrease each milestone). It must read
   the shipped content, not a hand-maintained list.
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
- New speech baked (`node scripts/bake-godot-voice.mjs`) and imported
  (`--headless --path godot --import`) before any test that plays it.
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
