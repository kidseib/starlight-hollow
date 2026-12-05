# Starlight Hollow — Mission State

**Status: RELEASED — Alpha 11.0 is tagged and pushed as `godot-alpha.11.0` at `c4a263e` (`c4a263efb71cd1369c7499efb595e16f55e03285`). The records checkpoint `ec9c4ee` follows the tag; because tags are immutable, a checkout of the tag shows the earlier pre-release records, and HEAD is authoritative. The tag was not moved. The cold open, the post-Cove QA fix, the 50-check opening, the 31-script suite, the 13-check cinematic, the 25-check full native opening capture (19 **scripted** route checks, 33 s) and the release campaign are green. The 11.0 Windows export reports version `godot-alpha.11.0` and its packaged smoke passes.**
Updated: 5 December 2026 · Branch `godot-development` · Release HEAD `c4a263e` (records checkpoint on top)
Last published: `godot-alpha.11.0` at `c4a263e`
Version: `godot-alpha.11.0` (released)
Current milestone: **11.1 — Every Island Has an Hour (11.0 released)**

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
| Voice bake | `scripts/bake-godot-voice.mjs`; deps in `.toolchain/voice` (kokoro-js 1.2.1, ffmpeg); 154 current clips in the manifest, 759 `.ogg` files on disk (superseded bakes included) |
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
| 5 Dec 2026 | Full headless suite (`-Out build/qa/alpha10.9-a`) on `6bd7a2b` | **PASS — 31 scripts, 0 failures**, including `lesson_budget` and `physical_lessons`; logs under `godot/build/qa/alpha10.9-a/` |
| 5 Dec 2026 | `qa_complete_campaign` native scenario | **PASS — 102 checks, 0 failures** in `build/qa/alpha10.9-campaign4/`; its final walk used the temporary placement fallback |
| 5 Dec 2026 | `qa_complete_campaign` after the heading, clean re-entry and walk assertion | **PASS — 103 checks, 0 failures** in `build/qa/alpha10.9-campaign6/`; the walk PASS is real |
| 5 Dec 2026 | Full suite on the fixed tree (`-Out build/qa/alpha10.9-b`) | **PASS — 31 scripts, 0 failures**, including carry geometry, step-back and shape-content parity |
| 5 Dec 2026 | First `[release]` push `68850bf` | **CI FAILED** at `windows-preview`: the headless campaign solved `grove-b` by accident; no tag created |
| 5 Dec 2026 | Grove B nook moved west, off the S-letterling route | **FIXED**; exact CI headless campaign now **103 checks, 0 failures** with the walk PASS |
| 5 Dec 2026 | Full suite after the move (`-Out build/qa/alpha10.9-c`) | **PASS — 31 scripts, 0 failures** |
| 5 Dec 2026 | Windows export after the move | **PASS — 192,464,704 bytes**, 05:04 UTC; packaged smoke exit 0, 118.0 FPS mean / 8.36 ms p95 |
| 5 Dec 2026 | Windowed campaign after the move | **PASS — 103 checks, 0 failures, 349 s**; no practice solved, walk PASS |
| 5 Dec 2026 | Corrected release run `47482547824` | **SUCCESS**; tag `godot-alpha.10.9` at `24a808c`; 62 assets verified, Windows zip 116.4 MB, checksums present |
| 5 Dec 2026 | Follow-up CI run `47484288073` on `15ccd71` | **SUCCESS**; windows-preview ran all 31 suite gates plus the cinematic and campaign checks; no publish (no `[release]`) |
| 5 Dec 2026 | Final release audit | **FOUND** the Windows job was missing `arrival_view`/`storage_recovery` and the record said 49 captures (actual 54); both fixed and the follow-up CI run is green |
| 5 Dec 2026 | 11.0 First Spark slice (`e203db5`) | **IMPLEMENTED** — sapling at `(-6.5, 24.5)`, spark at 3.55 m, hint radius 6.5 m; saved discovery + sanitizer whitelist; 152 baked clips |
| 5 Dec 2026 | First Spark audit fix (`a86ae75`) | **FIXED** — release tween no longer overwritten by the bob; hint and payoff use FIFO `_queue_or_record`; sapling has a solid trunk; payoff rebaked to say “spark” |
| 5 Dec 2026 | `opening_smoke` after the fix | **PASS — 34 checks, 0 failures**, including solid trunk, hint queued/served, spark Y actually rising, unchanged sunbeam path and reload |
| 5 Dec 2026 | Full suite after the fix (`build/qa/alpha11.0-b`) | **PASS — 31 scripts, 0 failures** |
| 5 Dec 2026 | Native First Spark capture (`build/qa/first-spark4/`) | **CAPTURED** — spark reads inside the sapling and the payoff caption/flight inspected; no human playtest |
| 5 Dec 2026 | `qa_first_fifteen` native scenario (`build/qa/first-fifteen6/`) | **PASS — 19 checks, 0 failures** in a **scripted** 32 s from the first control to the open Grove arch; First Spark true, three sunbeams, gate open; real mouse aim and keys, no teleporting; the timer includes three capture waits; not a child's pace |
| 5 Dec 2026 | Four timed-route captures (`build/qa/first-fifteen6/`) | **INSPECTED** — spawn, spark, first beam and gate at 800×450; the real-aim spark frame and the gate (kept payoff, no stale progress) were checked |
| 5 Dec 2026 | `opening_smoke` after the stale-line purge | **PASS — 38 checks, 0 failures**, including the seeded stale-line, spark-payoff and non-opening-line queue checks |
| 5 Dec 2026 | Full suite after the route and purge (`build/qa/alpha11.0-e`) | **PASS — 31 scripts, 0 failures** |
| 5 Dec 2026 | Independent audit #2 | **FOUND** the missing timed route and stale facts; route built and facts fixed |
| 5 Dec 2026 | Independent audit #3 | **FOUND** the route's direct-setter aim and the kept spark hint; real mouse aim and exact payoff retention fixed; 19/19, 38/38 and 31/0 rechecked |
| 5 Dec 2026 | Independent audit #1 | **FOUND** the carry overlap, the step-back reset and the *blaster* wording; all three fixed and covered by assertions |
| 5 Dec 2026 | Windows export (`build/windows-alpha10.9`) | **PASS — 192,464,704 bytes**, version `godot-alpha.10.9`, `BUILD.txt` recorded |
| 5 Dec 2026 | Packaged EXE boot and benchmark | **PASS — exit 0**, 118.0 FPS mean, 8.35 ms p95, 784 mean draw calls, 124 MB video memory at 1920×1010 on the dev Radeon |
| 5 Dec 2026 | Cold-open voice bake | **PASS — 154/154 clips available**; 2 new clips (`opening-cold-open-ahem`, `opening-cold-open-sunbeams`), 152 cached |
| 5 Dec 2026 | `opening_smoke` cold-open proof | **PASS — 50 checks, 0 failures** with the beat; disabled hook **47 pass / 3 failures, exit 1**; with the old 7.0 s duration the all-line fit assertion fails **49 pass / 1 failure, exit 1**; with the old omitted-duration fallback the omitted-duration check fails **49/1**; every line is checked for a shipped clip, fitting before the beat end, and non-overlap |
| 5 Dec 2026 | `cinematic_smoke` with the cold open and forced captions | **PASS — 13 checks, 0 failures**, including both cold-open lines and captions visible while the explorer is inactive |
| 5 Dec 2026 | Full headless suite (`build/qa/alpha11.0-release-suite`) | **PASS — 31 scripts, 0 failures**, including `opening` at 50/50; logs under `godot/build/qa/alpha11.0-release-suite/` |
| 5 Dec 2026 | Continuous native opening capture (`build/qa/first-fifteen-full-final4/`) | **PASS — 25 checks, 0 failures, 76 s**; cold-open captions, the “z z z” snore and the complete second line, First Spark and open gate visible; **scripted** route **19/19, 33 s** with real aim, not a child's pace |
| 5 Dec 2026 | **Alpha 11.0 release tag** | **PUSHED — `godot-alpha.11.0` → `c4a263e`**; release code commit; no tag existed before; tag is immutable; no GitHub Release page/assets were generated by this pass. A tag checkout predates the records checkpoint `ec9c4ee`; HEAD is authoritative and the tag was not moved |
| 5 Dec 2026 | Alpha 11.0 Windows export (`godot/build/qa/windows-alpha.11.0-release`) | **PASS — 192,614,568 bytes**, version `godot-alpha.11.0`; `BUILD.txt` and the packaged report both say 11.0 |
| 5 Dec 2026 | Alpha 11.0 packaged smoke | **PASS — exit 0**, packaged version `godot-alpha.11.0`, 116.4 FPS mean / 8.59 ms mean / 8.33 ms p95, 628 mean draw calls, 129.5 MB video memory at 1920×1010 |
| 5 Dec 2026 | Post-Cove probe with the old workaround removed | **OBSERVED — active=true, modal=false, book=false, start=false, queue=0, voice=true, travel=false, yaw=-1.23**. The old second Meadow load was a central-spawn teleport; the straight walk from the south-west Cove return crossed the garden and stopped 9.4 m short after 47 dodges. Replaced with path waypoints. |
| 5 Dec 2026 | Native `qa_complete_campaign` after the post-Cove route fix (`build/qa/post-cove-final/`) | **PASS — 103 checks, 0 failures, 358 s**; clean arrival, both optional discoveries, all five stars, and the real “walks from the meadow arch to the Star Tree” PASS |
| 5 Dec 2026 | Native `qa_complete_campaign` on the Alpha 11.0 release code (`build/qa/post-cove-alpha11.0/`) | **PASS — 103 checks, 0 failures, 357 s** on `c4a263e`; clean arrival, both optional discoveries, all five stars after reload, and the real walk PASS |
| 5 Dec 2026 | Native `qa_first_fifteen` standalone (`build/qa/first-fifteen-final/`) | **PASS — 19 checks, 0 failures, scripted 32 s route** (53 s total); real keys and mouse aim; First Spark true, 3/3 sunbeams, open gate; not a child's pace |
| 5 Dec 2026 | Human listening, loudness, controller, touch, child | **NONE** — open evidence gaps |

Prior-turn evidence that may be trusted but not re-verified today:
`godot-alpha.10.8` assets, checksums and clip counts were verified after
publication; `finale_smoke` 63 checks and the campaign harness passed on that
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
- **Voice:** 154 current Kokoro clips (the manifest) as shipped assets; the `.ogg` files on disk include superseded content-addressed bakes. A changed line is a new clip; a missing clip falls back to a chirp, never to TTS. The two cold-open clips are `opening-cold-open-ahem` (2.975 s) and `opening-cold-open-sunbeams` (3.075 s).
- **11.0 opening:** Honey now meets a snoring Star Tree before the first control; the tree shows “z z z”, a leaf falls, and she decides “sunbeams first, manners later.” The three-line cinematic and the 8.6 s cold open are captioned while the explorer is inactive. The full native capture is `build/qa/first-fifteen-full-final4/`.
- **Tests:** 31 headless scripts in the suite, including `opening_smoke` (50 checks: the cold open, every line's clip and fit, non-overlap, the omitted-duration fallback, First Spark, malformed/out-of-order guards and the stale-line purge), `adventure_smoke`, `lesson_budget`, `physical_lessons`, `finale_smoke` (63 checks), `honey_personality`, `mystery_trail`, `story_flags`, save and lifecycle gates. `qa_complete_campaign` is a separate native 103/0 gate, not one of the 31; `cinematic_smoke` is 13/13; the native first-fifteen route is 19/19 in a **scripted** 32 s standalone (33 s inside the full opening capture). The 33 s is a **scripted route with perfect input and three capture waits**, not a child's pace.
- **Open design follow-ups from audit 3 (non-blocking):** `ColdOpen` owns beat duration/line times while `IntroCinematic` also hardcodes the 13.4 s end and `[0.35, 4.8, 9.2]`, so a future timing change has two owners; `HUD.force_captions` is a public mutable flag set and cleared by the cinematic. The earlier claim that the member default alone fixed omitted duration was false; the `setup()` fallback is now `+6.0 s`, with a regression.
- **Performance:** the 10.8 baseline was 75.6 FPS mean / 13.2 ms median / 15.2
  ms p95, 740 mean draw calls, 120 MB video memory at 1920×1080. The 10.9
  packaged smoke reports **118.0 FPS mean / 8.36 ms p95, 784 mean draw calls,
  124 MB video memory** at 1920×1010 on this machine. The 11.0 release packaged
  smoke reports **116.4 FPS mean / 8.33 ms p95, 628 mean draw calls, 129.5 MB
  video memory** at the same window. Main memory is still unmeasured
  (`MEMORY_STATIC` reports 0).
- **Physical lessons:** the opening path now teaches by doing. **7 of 29
  station lessons are physical** (`carry`/`step`): both Meadow stops and all
  five Grove stops. No answer row remains in Meadow or Grove. The carry stones
  ring the clearing at 4.8 m and the hollow sits at 2.55 m, so no stone can be
  picked up and delivered in one walk; the step lessons treat an already-placed
  letter as checking your work, not a miss. The Grove B nook moved west of the
  S-letterling route after the first release job showed the campaign could solve
  it in passing. **22 stations remain quiz-shaped**
  in Falls, Peaks, Words and Cove. **14 of 18 staged puzzles** still carry
  `pick`/`sequence`, but five of those are already physical crossings; nine are
  answer rows. `docs/education-inventory.md` names every one and its proposed
  verb; `lesson_budget_smoke.gd` holds the count and only allows it to fall.
- **Open evidence gaps:** no human listening or loudness pass; no physical
  controller or touch pass; no child session; no packaged-EXE full campaign
  replay. The Windows build is exported and smoke-tested, not played through.

---

## 7. Roadmap position

**Now:** 11.0 is **released** as tag `godot-alpha.11.0` at `c4a263e`. The cold
open, post-Cove route fix, full native opening capture, 50-check opening,
31-script suite and 13-check cinematic are green, and the release campaign is
**103/0 in 357 s** on that code. The 11.0 Windows export and packaged smoke both
report `godot-alpha.11.0`; the smoke passes at 116.4 FPS mean / 8.33 ms p95. The
unproven items are human/child evidence (listening, child-paced play,
controller/touch). **Next milestone:** 11.1 Every Island Has an Hour, then 11.2
Secrets Worth Telling.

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

1. ~~Publish 10.9.~~ **DONE** — tag `godot-alpha.10.9` at `24a808c`, release
   run `47482547824`, 62 assets verified. Start at item 2.
2. ~~11.0 / W2 — the first fifteen minutes.~~ **DONE AND RELEASED** as tag
   `godot-alpha.11.0` at `c4a263e`. The cold-open beat, post-Cove route fix and
   full native opening capture are in `1d31013` with the timing/assertion/fallback
   fixes in `9dcbf93`, `2d3748a` and `9147692`; the versioned release is
   `c4a263e`. `opening_smoke` 50/0, full suite 31/0, cinematic 13/0, native
   opening capture 25/0 with the **scripted** 19/19 route in 33 s, release campaign 103/0
   in 357 s. The 11.0 Windows export and packaged smoke both report 11.0. The
   open evidence is human/child listening, pacing, controller and touch.
3. **Next milestone — 11.1 Every Island Has an Hour (W-06), on top of the 11.0 release.** Give every island
   an authored hour, palette, fog cards and emissive accents; capture five moods
   and keep draw calls within +10% of the 10.8 baseline.
4. **Later lesson slice — Falls and Peaks (W-04).** Convert `falls-count`,
   `falls-order`, `falls-sub` with the wheel and sluice, then `peaks-ab`,
   `peaks-aab`, `peaks-memory3` with the song-stones. Lower the budget in the
   same commit as each conversion.
5. **If blocked, pivot to W9:** profile the busiest scene (Lantern Hollow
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
