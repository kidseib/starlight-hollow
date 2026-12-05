# 69 — Mission mode preparation

5 December 2026 · no gameplay changes

## Purpose

Prepare Starlight Hollow for extended unattended development: persist the
standing instructions, replace the old fixed-length session schedule, reconcile
the roadmap toward Beta 1, verify the workspace and toolchain, and leave a
durable checkpoint that a fresh context can resume from. This pass deliberately
changes no gameplay.

## What changed

- **`AGENTS.md`** — the header now names the native Godot product and
  `MISSION_STATE.md`; the old "Alpha 9 runs autonomously … 9.1 through 9.5"
  framing is gone. `§13` is the Mission-mode production mandate: current release
  rules (`godot-alpha.N` / `N.N` only, free tag, `[release]`, notes path),
  lighting allowed within a measured budget, education defined as a physical verb,
  Windows QA commands and current milestone gates. `§14` replaces the 120-minute
  session table with the continuous mission contract: no artificial stop; commit
  every 5–10 minutes; every turn end is a safe pause; genuine stop conditions;
  audit and verification limits; one heavy job at a time.
- **`MISSION_STATE.md`** — new durable checkpoint: resume commands, standing
  order, authority and limits, verified environment, verification ledger, what is
  true now, the Beta 1 milestone plan, the ten workstreams, the ordered
  next-action queue and known traps.
- **`ROADMAP.md`** — the Alpha 9 production section is replaced by the Mission
  mode road to Beta 1 (10.9, 11.0–11.7, 12.0, Beta 1 RC) and the ten
  workstreams. Alpha 8.5–10.8 are recorded as done.
- **`docs/BACKLOG.md`** — the stale "after Alpha 4" table is replaced by the
  W-01…W-15 workstream items; the web tables are explicitly archived.
- **`HANDOFF.md`** — points at `MISSION_STATE.md` and records the preparation.
- **`ALPHA9_PROGRESS.md`** — marked as Alpha 9/10 history, not the live plan.
- **`PLAN.md`** — notes that the native Godot build is the active product and
  raises the target age to 5–10.

## Verified

- Prepared from `624967d`; the preparation commit `0706e60` is pushed and the
  remote branch matches it.
- `git push --dry-run origin godot-development` reports everything up to date
  (write credentials work).
- Godot `4.7.2.stable.official.ed1daf0bf` launches; Windows export templates are
  installed; Blender 4.5.3, portable Node 22.14, the Kokoro bake dependencies and
  `scripts/bake-godot-voice.mjs` are present.
- Remote tag `godot-alpha.10.8` resolves to `1b15127`.
- Full headless suite at preparation: **`SUITE PASSED`, 29 scripts, 0 failures**,
  exit 0 (`godot/build/qa/mission-prep/`).

## Not verified

- No Windows export or packaged-EXE launch was run this turn; the last local
  export and the packaged benchmark were on the 10.8 build.
- No human listening, loudness, controller, touch or child session.
- No gameplay or art changed, so no new capture was needed.

## Next

`godot-alpha.10.9 — Learning by Doing`: inventory the 29 station lessons
(19 `pick`) and 18 staged puzzles, convert the seven Meadow and Grove stations
to physical verbs, add the lesson-verb budget check, then run the full milestone
gate and publish.
