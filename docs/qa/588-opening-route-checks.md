# 588 — Opening route checks (`qa_380_flow`, `qa_386_flow`)

Piece 588 settles the red route checks left over from piece 587. No build, no
version stamp, no Desktop change, no game code change.

## 1. What was run first

Read `docs/qa/587-book-prompt-and-test-debt.md` and the logs in
`docs/qa/587/probes/` (`qa_380_flow.log`, `qa_386_flow.log`,
`qa_380_flow-on-HEAD.log`). Both probes matched `qa_380_flow-on-HEAD.log`: the
same six red checks each, on the current tree.

## 2. Root cause of all 12 red checks

All 12 were **stale probes**, not game defects. Two stale route assumptions
caused them, in this order.

1. **Old Q tap after the rescue (piece 509).** Both probes tapped `Q` after
   Mossy Puff was freed, to stow the Leafwhisk. Piece 509 (`fd520ce`, "put the
   Leafwhisk away when the rescue ends", `meadow.gd:_on_rescue_cleared`) now
   puts the Leafwhisk away automatically when `rescue_ready` becomes true. The
   probe's Q tap therefore **took the Leafwhisk back out**, so every later zap
   (Mossy Puff, the golden bud, the held lantern) only swung the whisk. The
   first and third sunbeams, the opening, the lantern, its story flag and the
   Grove arrival then failed in one cascade.
2. **Old third-person aim rule (piece 491).** The lantern checks aimed with
   `_turn_to` + `_pitch_to`, which point the child's head ray. Since piece 491
   the third-person shot travels along the chase camera's centre ray, so from
   the probe's 3 m stand the reticle missed the small lantern target. A real
   player puts the reticle on the lantern and holds `E`; the lantern catches.
   The probe now aims with `_aim_shot_at` (the same helper the newer probes
   use) and still holds a real `E` key.

No aim rule, assist, named-target order, cone, reach, angle, tolerance or perf
threshold was changed. No game code was changed. No check was deleted or
relaxed: every original assertion is kept, plus one new check in each probe
that asserts the 509 auto-stow rule.

## 3. The 12 red checks

| Probe | Check | What it asserted (plain words) | Decision | What changed | New count |
|---|---|---|---|---|---|
| `qa_380_flow` | The route wakes the first sunbeam | Zapping Mossy Puff with the Starbolt wakes the first sunbeam. | stale | Probe asserts the 509 auto-stow after the rescue and taps Q only if the whisk is still out; the Mossy zap keeps its real mouse/key input. | PASS (1/1) |
| `qa_380_flow` | The route looks up and wakes the third sunbeam | Zapping the golden bud wakes the third sunbeam. | stale | Same auto-stow fix; the bud zap is unchanged. | PASS |
| `qa_380_flow` | Three sunbeams complete the opening on the route | After the third sunbeam `opening_ready()` is true. | stale | Same auto-stow fix; assertion unchanged. | PASS |
| `qa_380_flow` | The first lantern catches on a real held zap | Standing at the Meadow lantern and holding a real `E` lights it. | stale | Same auto-stow fix, plus the lantern is aimed by `_aim_shot_at` under the 491 third-person shot rule; real `E` hold unchanged. | PASS |
| `qa_380_flow` | The Grove portal arrives in Letterleaf Grove | Walking into the unlocked Grove arch carries the child to Letterleaf Grove. | stale | Same auto-stow fix; the lantern now lights so the arch unlocks; walk unchanged. | PASS |
| `qa_380_flow` | The Meadow lantern is saved in the story flags | `story["lantern-meadow"]` is true after the lantern lights. | stale | Same auto-stow and lantern-aim fix; assertion unchanged. | PASS |
| `qa_386_flow` | The route wakes the first sunbeam | Zapping Mossy Puff with the Starbolt wakes the first sunbeam. | stale | Probe asserts the 509 auto-stow after the rescue and taps Q only if the whisk is still out; the Mossy zap keeps its real mouse/key input. | PASS |
| `qa_386_flow` | The route looks up and wakes the third sunbeam | Zapping the golden bud wakes the third sunbeam. | stale | Same auto-stow fix; the bud zap is unchanged. | PASS |
| `qa_386_flow` | Three sunbeams complete the opening on the route | After the third sunbeam `opening_ready()` is true. | stale | Same auto-stow fix; assertion unchanged. | PASS |
| `qa_386_flow` | The first lantern catches on a real held zap | Standing at the Meadow lantern and holding a real `E` lights it. | stale | Same auto-stow fix, plus aiming by `_aim_shot_at` under the 491 rule; real `E` hold unchanged. | PASS |
| `qa_386_flow` | The Grove portal arrives in Letterleaf Grove | Walking into the unlocked Grove arch carries the child to Letterleaf Grove. | stale | Same auto-stow and lantern-aim fix; walk unchanged. | PASS |
| `qa_386_flow` | The Grove storybook wick exists | The Grove storybook star wick node exists after arriving in Grove. | stale | The probe now actually arrives in Grove because the earlier cascade is fixed; assertion unchanged. | PASS |

### Checks exposed after the cascade cleared

Once `qa_386_flow` reached Grove, two checks that had never run before were
reached and settled:

| Probe | Check | Decision | What changed | New count |
|---|---|---|---|---|
| `qa_386_flow` | The Grove lantern catches on a real held zap | stale (old head-ray aiming, piece 491) | Grove lantern now aimed with `_aim_shot_at`; real `E` hold unchanged. | PASS |
| both | The Leafwhisk is put away when the rescue ends (new check) | new guard for the 509 rule | Added after the rescue: asserts `not explorer.using_whisk`, then taps Q only if it is still out. | PASS |

`qa_386_flow` now runs to the end of its route (26 checks: Grove wick, Grove
lantern, return arch, pinwheel puff, hold-to-look honey drop, crouch pickup,
puff miss, hint badge), all green.

## 4. Probe runs (windowed, real harness)

Commands from `godot/`:

- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out build/qa/588/probes -Scenario tools/qa/qa_380_flow.gd`
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out build/qa/588/probes -Scenario tools/qa/qa_386_flow.gd`

Results (logs in `docs/qa/588/probes/`):

- `qa_380_flow`: **13 checks, 0 failures**, exit 0, 45 s.
- `qa_386_flow`: **26 checks, 0 failures**, exit 0, 98 s.

Last probe runs had zero `TURN_CLOSURES`, `LOOK_FALLBACKS` and `MOVE_FALLBACKS`
in the 386 log; the 380 log shows `LOOK_FALLBACKS=0 MOVE_FALLBACKS=0
TURN_CLOSURES=0`. The lantern-aim log line shows the aim ray hit the lantern
static body with `blocked=false whisk=false`.

## 5. Suite note

`qa_380_flow` and `qa_386_flow` are **not** entries in
`godot/tools/qa/run_suite.sh` (they were not suite entries before this piece
either; piece 587 recorded the same). They were run as standalone windowed
probes above. The suite entry count is therefore unchanged at 110; adding
these two windowed probes would make it 112.

## 6. Full clean-tree suite

Run through the real Windows harness from `godot/`:
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Out build/qa/588-suite`, on the clean tree at commit `31c4924`. Summary in
`docs/qa/588/suite/suite-summary.txt` (values copied as they are):

```
suite run 2026-12-25 08:48:31 UTC
commit=31c492491b3239b3185df7cdac8e83211ba15d46
tree=clean
entries=110
pass-lines=4863
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=110 / pass-lines=4863 / fail-lines=0 / exit=0 / tree=clean — SUITE
PASSED.** No suite log has a `FAIL` line. The console summary is in
`docs/qa/588/suite/588-suite-console.log`. Both flow probes are green as
standalone runs above; they are not suite entries, so the suite entry count is
still 110.

## 7. What is still not proven

- No build, no version stamp, no Desktop update: the sealed Desktop 11.99
  build is untouched.
- The probes exercise injected mouse/key input through the real windowed
  harness, not a person at a keyboard; touching the lantern with a physical
  mouse was not tested.
- `qa_388_grove_speech` still uses the old `_turn_to` + `_pitch_to` lantern
  hold on its own route; it is not in the suite and was not changed here. The
  same stale aiming may exist in other unregistered windowed probes that hold
  the zone lantern.
- No touch, gamepad, sound or Ally hardware test was made.
