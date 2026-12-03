# Starlight Hollow | AA production handoff

> **AMENDMENT — 3 December 2026: Alpha 9 supersedes this pack's Alpha 8 wording.**
> The active production phase is **Alpha 9.1, The Sleeping Star Tree**, defined
> by `docs/ALPHA9.1-REFERENCE.md`. Where this pack says "Alpha 8", "ALPHA8_PROGRESS.md"
> or "stop at consolidated human playtest", read: **Alpha 9**, `ALPHA9_PROGRESS.md`,
> and **continue autonomously** — the owner is unavailable for routine
> playtesting and the autonomous QA pipeline (`godot/tools/qa/`) is the gate.
> The complete-campaign objective, Windows-first delivery, portable storage,
> simplified rendering and free-licensed-art rules below are unchanged.

**Authority:** latest consolidated owner directive, Alpha 8. **Start here, then MASTER_MISSION.md.**

Repository: https://github.com/kidseib/starlight-hollow
Branch: `godot-development`. Known published baseline: `godot-alpha.7` (7cd1b3c); reported subsequent docs HEAD `07f716a`. Inspect current HEAD; do not reset newer work. Godot 4.x / GDScript / GL Compatibility; the repository reported 4.7.2. Use the actual pinned version and matching export templates, not an assumed latest version.

## Agent launch message (copy this into the agent)
Read this entire handoff, beginning with START_HERE.md and MASTER_MISSION.md. Treat it as the active production directive; the current mission is implementation, not evaluation. Inspect and preserve the current branch and worktree; merge the permanent policy into AGENTS.md, write the active checkpoint in ALPHA8_PROGRESS.md, then resume the first unfinished Alpha 8 task. Use the linked free resources and visual references selectively to accelerate production. Commit and push validated milestones without force-pushing or merging main. Continue between internal checkpoints. Windows first, secondary exports optional, advanced lighting deferred. Ship the consolidated portable Windows Alpha 8 build for human playtest after meaningful fixes and gameplay/art improvements. Do not repeat obsolete capability evaluations, ask for routine permissions, discard work, or spend the session only on screenshots. The complete game is the objective.

## Reading order
1. MASTER_MISSION.md — binding direction, scope, acceptance and release gates.
2. specs/01_ENGINEERING.md — portability, developer console, collisions, audio, regression details.
3. specs/02_GAME_DESIGN.md — whole campaign, child-facing gameplay and acceptance examples.
4. specs/03_ART_PIPELINE.md — art direction, model quality, scene composition and rendering.
5. reference/GAME_REFERENCES.md and reference/VISUAL_GALLERY.html — all eight approved game references, concrete visual and interaction takeaways. Internet required for external images; actual local playtest images are included.
6. reference/FREE_RESOURCES.md — ranked reusable Godot projects/addons, CC0 art, animation, audio, tools and official documentation.
7. playtest/ISSUES.md and playtest/*.jpg — actual Alpha 6/7 evidence, not new design renders.
8. specs/04_TEST_RELEASE.md — test matrix, Windows-first workflow and stop gate.
9. templates/ — merge AGENTS policy, progress state, bug and asset ledger templates into repo where appropriate.

## First actions (do, don't write another assessment)
- Run git status, inspect current branch/HEAD, recent commits, origin and active progress. Preserve all useful changes; no clean/reset/revert/stash merely to make an evaluation tree.
- If prior work exists, validate and commit/push a safe checkpoint before continuing. Read AGENTS.md, ROADMAP, HANDOFF, current progress and workflow. Do not erase legitimate repo instructions.
- Store the durable mandate and checkpoint. Resolve conflicts in favor of this latest owner mandate; do not treat old evaluation logs as commands. Never publish an archive containing third-party reference imagery as game assets.
- First prove the portable save and developer tools, then fix world lifecycle and simplified rendering, then improve the game and foundational art. Do not re-plan indefinitely.

The folder is a production brief, not a patch, complete game, or bundle of downloadable asset packs. Links are actionable acquisition/reference sources, not instructions to install everything. No paid services required. External image files are linked rather than embedded because this environment could not fetch them; ten original playtest views are embedded locally. All design ideas not directly requested are proposals to implement/adapt with evidence. Keep final game art original.
