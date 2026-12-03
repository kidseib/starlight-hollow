# Starlight Hollow — Alpha 9 progress

**Active phase: Alpha 9.1 — The Sleeping Star Tree.**
This file is the authoritative tracker for the native Godot track. Update it at
every milestone and after any interruption. Alpha 8 is closed; its history is
archived at `docs/archive/ALPHA8_PROGRESS.md` and must not be resumed.

- Brief: `docs/ALPHA9.1-REFERENCE.md` (transcription of
  `docs/reference/Starlight_Hollow_Alpha_9_1_Agent_Reference.docx`)
- Branch: `godot-development`
- Published baseline: `godot-alpha.8.5`, tag `960aa64`
- Engine: `/workspace/tools/Godot_v4.7.2-stable_linux.x86_64`
- QA findings: `QA_REPORT.md`, `qa-defects.json`
- Working directory for engine commands: `godot/`

## 1. Mission for Alpha 9

One complete 20–30 minute opening adventure that a five-to-seven-year-old can
finish alone, played with normal input from a fresh save: Sunbeam Meadow →
Letterleaf Grove → back to the Meadow. It is a production benchmark, not a
prototype: authored places, expressive characters, storytelling, animation,
sound and visible world transformation. Educational activities are consequences
of the adventure, never a shooting gallery.

## 2. Checkpoints

| Checkpoint | Scope | Status |
| --- | --- | --- |
| 9.1 | The Sleeping Star Tree — Meadow and Grove | in production |
| 9.2 | The River of Numbers — Falls and Peaks | not started |
| 9.3 | Stories and Secrets — Storysong and Cove | not started |
| 9.4 | The Wishing Lights — Hollow, finale and postgame | not started |
| 9.5 | Connected campaign validation, refinement, balancing | not started |

These are production checkpoints, not stopping points. Do not ask for owner
feedback between them.

## 3. Alpha 9.1 beats and acceptance

| Beat | Target | Player outcome | Status |
| --- | --- | --- | --- |
| Opening cinematic | 2 min | Understand why the Star Tree matters | existing, needs staging/voice work |
| Meet Honey | 4 min | Learn movement and interaction | existing, needs a real demonstration route |
| Rescue Mossy | 5 min | Help a friend and discover a secret | working (Alpha 8.5) |
| Restore first branch | 4 min | See the hub change; unlock Grove | working; transformation is thin |
| The Lost Letters | 10 min | Rescue Letterlings, form SUN, find Star Seed | working (Alpha 8.5); pickups too uniform |
| Return of the light | 5 min | Restore tree; celebrate; reveal Falls | missing: no return beat or tree restoration |

Acceptance (from the brief, not yet met unless a row below says so):

1. Opening establishes story and motivation; the first meaningful interaction
   is understandable within 60 seconds of gaining control.
2. At least five distinct purposeful interactions.
3. Three recognizable expressive characters (Honey, Mossy, Grove Guardian).
4. Two optional secrets or discoveries.
5. Intentional Meadow and Grove layouts with recognizable landmarks.
6. Natural educational activities and a visible world transformation.
7. Continuous music, narration and interaction sound; forgiving retries.
8. Ordinary-input progression from a fresh save to the next chapter, no
   `unlockall`, no teleport shortcuts, no state mutation.
9. Reliable portable saves, reloads, collision and developer tools.
10. Fresh screenshots and, where practical, short recordings.

## 4. What already works and must not be rebuilt

Verified in the Alpha 8.5 pass (see `docs/archive/ALPHA8_PROGRESS.md`):

- Mossy Puff rescue (Leafwhisk on tangled vines), her homecoming and resident
  behaviour.
- Leafwhisk Letterling rescues, ordered S-U-N arch, socket progress, refusal and
  completion feedback, Starberry reward and grove→falls travel.
- Portable storage, developer console, save/reload, codex, comfort settings.
- Graphical QA harness: `godot/tools/qa/qa_run.sh`, `run_suite.sh`,
  `run_playthroughs.sh` (scenarios A/B/C).

## 5. Alpha 8 defects carried into Alpha 9

Fix these inside the regional work they belong to. They must not consume a
milestone of their own.

| ID | Severity | What | Where it belongs |
| --- | --- | --- | --- |
| QA-008 | P2 | Grey slabs baked into the falls rim mesh | 9.2 (Falls) |
| QA-020 | P3 | Pale stone discs repeat across islands | any regional art pass |
| — | P2 | Wide light/dark wedge banding on island ground | terrain generator pass |
| — | P2 | Dark seam where the island mesh meets the horizon | terrain/horizon pass |
| — | P2 | Landmarks are primitive blockouts | 9.1 Meadow/Grove, then each region |
| — | P2 | Signboard/quiz clutter repeats identical station furniture | 9.1 |

## 6. Validation gates (mandatory, every checkpoint)

1. `godot/tools/qa/run_suite.sh` — full suite, 0 failures.
2. `tests/quest_campaign_smoke.gd` — campaign chain intact.
3. `tools/qa/run_playthroughs.sh` — scenarios A, B and C all 0 failures.
4. A graphical capture of the changed area, inspected by eye.
5. Windows export builds and its resource pack boots (Linux engine check).

A red gate is never reported as green. If the container is recycled, reinstall
the tooling and re-run rather than trusting earlier output.

## 7. Next action

Begin the 9.1 Meadow pass: Star Tree as the principal landmark, an authored
Honey demonstration route for the first 60 seconds, and a Grove Guardian at the
grove arch who introduces the Lost Letters. Then build the return-of-the-light
beat with a visible tree restoration and the Falls reveal.
