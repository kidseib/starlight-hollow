# Piece 561 — independent pre-build audit of `4f6ec8b` before build `godot-alpha.11.94`

23 December 2026. Branch `godot-development`, start HEAD `4f6ec8b1657bc2bac7b3299508cd141b03418711`
(pulled; `HEAD` = `origin/godot-development`; tracked tree clean). Read only: no game code,
probe, scene, save, export script or version change; no export; no stamp. `godot/VERSION` and
`project.godot` `config/version` stay `godot-alpha.11.75`. Only this record is committed.

**VERDICT: GO for build `godot-alpha.11.94`.** No blocking defect found. Three new observations
(O3–O5), no new defect (D37+ none). Carry-over D33 (low, from 556) is still open and unchanged.

## 1. What was run

- `git fetch origin`; `git rev-parse HEAD` = `git rev-parse origin/godot-development` =
  `4f6ec8b1657bc2bac7b3299508cd141b03418711`; `git status --porcelain` empty.
- Two throw-away worktrees (ignored `.worktrees/`, since removed):
  - red: `git worktree add --detach .worktrees/561-red 99cdeea` (the guards do not exist at
    `99cdeea`; they were copied from `4f6ec8b` into `godot/tools/qa/` there, uncommitted, so
    the same guard scripts ran against the `99cdeea` game code — the same before/after set-up
    as 560 section 3, and the same as `build/qa/560/logs/*-red.log`).
  - green: `git worktree add --detach .worktrees/561-green 4f6ec8b`.
- Guards, headless, same command on both worktrees:
  `STARLIGHT_QA_GRABBER=0 Godot_v4.7.2-stable_win64_console.exe --headless --audio-driver Dummy --path <worktree>/godot --script res://tools/qa/<guard>.gd -- <out>`.
  Logs: `godot/build/qa/561/guards/` (ignored). Note: `--import` touched `.import` line endings in
  the fresh worktree (`git diff` empty, `git status` M); `git checkout -- .` restored the
  tracked files (no content difference) and `git status --porcelain` was empty before and after
  the suite run.
- Full suite on the green worktree (`4f6ec8b`):
  `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/561-suite -Godot <abs console exe>`
  from `.worktrees/561-green`. Summary copied to `godot/build/qa/561/suite-summary.txt`
  (ignored):
  ```
  suite run 2026-12-23 21:54:56 UTC
  commit=4f6ec8b1657bc2bac7b3299508cd141b03418711
  tree=clean
  entries=98
  pass-lines=4624
  fail-lines=0
  exit=0
  verdict=SUITE PASSED
  ```
  98 logs, 4,624 `^PASS` lines, 0 `^FAIL` lines, 0 failing scripts (the one `failure(s)` line
  that is not 0 is `qa_360_fixture_unguarded`, the intentional loud-crash guard fixture:
  `4 check(s), 2 failure(s)`, handled by the runner as expected). Entry count unchanged: 98
  before and after; the three 560 guards are standalone and not in `run_suite.sh` (98 entries
  parsed; `grep 560` in `run_suite.sh` none).
- Audit probes (headless, ignored `godot/build/qa/561/work/`): `p561_d34.gd`,
  `p561_d35.gd` (modes `hold`, `resume0`, `resume3`, `live`), `p561_d36.gd`,
  `p561_d36b.gd` (modes `story`, `discovery`, `sign`), `p561_meadow.gd`, `p561_resume.gd`
  (fixtures `words-live`, `peaks-live`, `cove-live`, `hollow-live`, `hollow-path`). Logs in
  `godot/build/qa/561/probes/` (ignored).
- Read: `docs/qa/560-prompt-priority.md`, `docs/qa/559-walk-11.93.md`, the three guard scripts,
  and the full diff `99cdeea..4f6ec8b` for the five changed game files (and the whole diff stat).

## 2. Claim check

### D34 — Cove shell pill beats the chest pill (PROVEN)

- Code (`island_quest.gd`): the treasure branch with empty hands now asks `_nearby_item(at)`
  (visible, un-placed item, `distance < 4.6`) and returns `_item_prompt(id)`; `_item_prompt`
  is the old loop body, word for word; the 5.0 m chest gate (`< 5.0`) and the 4.6 m item reach
  are the old values.
- Guards: `qa_560_d34_cove_pill` red on `99cdeea` **16 checks / 4 failures**, exit 1; green on
  `4f6ec8b` **16 / 0**, exit 0. Four red failures: the shell pill loses to the chest pill at
  (-0.99, 19.55) and (-2.00, 20.20), with the whisk out and stowed.
- Probe `p561_d34` (exact 559 `cove-live` fixture, **18 / 0**): at (-0.99, 19.55) 3.3 m from
  shell 3 / 1.8 m from the chest pill `✦  Uncover the shell`; at (-2.00, 20.20) shell pill;
  whisk stowed `Q  Leafwhisk  •  swirl the buried shell free`; far side (-5.4, 22.0) shell pill;
  (-1.0, 16.0) no shell in reach → `✦  Bring a lost piece to the Tidewreck Chest`; boundary
  shell 4.50 m / chest 4.50 m → shell wins; shell 4.70 m / chest 4.90 m → chest pill (item
  reach unchanged); carried shell is hidden and the pill is `Click  place the shell at the
  Tidewreck Chest`; after placing shell 3 the chest pill is back and no shell pill; shell 2
  (9, 23) unchanged.

### D35 — Hollow hourglass hint waits on the bell card (PROVEN)

- Code: `island_hour.hint_hold` + `hold_hint(seconds)` (longest call wins), decremented in
  `tick`, early return while positive; `wishing_lights.BELL_HINT_HOLD := 2.5`,
  `bell_hint_hold` set on a new bell in `_ring_bell` (not on re-touching a lit bell) and
  decremented in `tick`; `hour_hint_hold()` returns 0 for not-ended / wish-complete / welcome
  unlit, `maxf(bell_hint_hold, 0.5)` while the bell card is up, else `bell_hint_hold`;
  `island_runtime.tick` feeds it before `hour.tick`. Radius 5.4 m, one-shot latch, cooldown
  and hint text unchanged.
- Guards: `qa_560_d35_hourglass_hint` red on `99cdeea` **20 / 5**, exit 1; green on `4f6ec8b`
  **20 / 0**, exit 0.
- Probe `p561_d35`:
  - `hold` (**15 / 0**): 559 `hollow-path` + welcome gate, card `Make the bells sing 0 / 3`:
    after **8.0 s** at the hourglass `hinted=false`, `hint_hold` 0.48–0.5 (stays positive, held
    by the card — no leak, no fire). Ring amber, violet, jade: at the hourglass `bell_hold=2.18`
    about 0.32 s after the third bell, `hinted=false`; the hint fires when `bell_hold` reaches 0
    (**2.20 s** of waiting after standing, ~2.5 s after the last bell) with caption `A little
    hourglass! …`; `hour_hint_hold()` then returns 0.00. Travel to the Meadow and back to the
    Hollow (Hollow is rebuilt from the save) and stand at the glass: card `Send your wish to the
    moon`, `hinted=true` — held state does not stick, no stuck card.
  - `resume0` (**6 / 0**): resumed with welcome lit, 0 bells → after **3.0 s** at the glass
    `hinted=false`, `hint_hold=0.48`.
  - `resume3` (**5 / 0**): resumed with welcome + 3 bells and pattern solved → hint fires at
    once near the glass, card `Send your wish to the moon`.
  - `live` (**5 / 0**): 559 `hollow-live` (`ended:false`) → hint still fires near the glass
    (hour_hint_hold returns 0 when not ended; same as 559).
- No forever hold by inspection: the card hold applies only while `ended`, welcome lit and
  `< 3` bells; after the third bell the hold decays `2.5 → 0`; wish complete returns 0; unlit
  welcome returns 0; the hint latch is one-shot and does not queue anything on its own.

### D36 — Starberry pickup line wins the caption (PROVEN)

- Code: `_mossy_tick` returns unless the live island is `meadow`; `_collect_berry` sends the
  outro (or `catalog.lines.found`) through `_say_berry_line`, which parses
  `SpeechPolicy.forced(line)`, logs `queued`, notes it on the island and calls `_speak(..., true)`.
  Every outro and `lines.found` is a two-slot line (so `forced` adds the third slot `"must"`
  and `parse` returns FORCE); `SpeechPolicy.unknown_count` stayed unchanged in the probes.
- Guards: `qa_560_d36_berry_caption` red on `99cdeea` **18 / 6**, exit 1; green on `4f6ec8b`
  **18 / 0**, exit 0.
- Probe `p561_d36` (559 `peaks-live` + pads stepped as in 559, **18 / 0**): at the hub Puff's
  xz in Peaks `mossy_greet_cd=0.0` and no Puff caption while the Puff is at home; with a lesson
  caption up (`hud.say`) the pickup caption is `The peaks are steady again! One Starberry is
  yours.`; narration events show `queued:story-peaks-complete:peaks` and
  `playing:story-peaks-complete.ogg:peaks` — **one** start, no double; `queued_recording` is the
  wake/home line (not the berry line); that follow-up plays when the berry clip ends; the
  fallback `lines.found` speaks `You found a Starberry! Beautiful work!` with no policy error;
  travel to the Meadow then gives `greet_cd=10.41` (wave fires) with the Puff at home.
- Probe `p561_meadow` (**5 / 0**): 559 `meadow` fixture with the opening-arc flag cleared: the
  hub Puff at home still greets (`greet_cd=10.01`) and the narration log shows
  `creature-intro-44a7651a.ogg` playing in zone `meadow` (the fact is still spoken; a nearby
  Honey line then replaces the caption, which is the existing speech rule). The early return is
  safe in Meadow.
- Probe `p561_d36b` (Peaks pickup against a line already playing, **7 / 0** each):
  - `story`: `story-peaks-arrive` playing → berry line is the caption; events show the arrival
    clip cut, berry clip started once; the arrival line is not replayed.
  - `discovery`: forced `secret-hidden-6169e7e2` (Kite) playing → berry caption wins; the
    discovery line is cut and not replayed.
  - `sign`: forced `praise-47aa2927` (`You did it!`) playing → berry caption wins; cut, not
    replayed.
  (See O3: FORCE always cuts the playing line; no double; the follow-up line still speaks.)

### Its own numbers and state (PROVEN / matches)

- Guard red/green counts match 560 section 3: 16/4, 20/5, 18/6 red; 16/0, 20/0, 18/0 green.
  The tracked logs in `docs/qa/560/logs/` carry the same check/failure totals.
- Suite on the committed tree `7dbcead`: `docs/qa/560/logs/suite-summary.txt` =
  `commit=7dbcead…`, `entries=98`, `pass-lines=4624`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`; `tree=dirty` there is explained by the untracked `docs/qa/560/`
  folder added while it ran. Same code as `4f6ec8b`, and my own clean-tree run on `4f6ec8b`
  reproduces `entries=98 / pass-lines=4624 / fail-lines=0 / exit=0 / tree=clean`.
- `HEAD` = `origin/godot-development` = `4f6ec8b`.

## 3. Side effects looked for

- **D34 chest pill still reachable:** yes, with no shell in reach (3.6 m at (-1.0, 16.0), and
  boundary chest 4.90 m / shell 4.70 m) and after shell 3 is placed; with a shell in hand the
  place pill shows; no change to story/letters/wheel/pattern branches (`_item_prompt` is the old
  loop body; `_nearby_item` is the old loop condition).
- **D35 hold can be prolonged but not stuck forever:** while the bell card is up the hold stays
  at 0.5 s by design (8.0 s probe); it ends when the third bell rings (fires ~2.5 s later) or
  when the wish is complete or the welcome lantern is unlit. Resume near the hourglass: 0 bells
  held, 3 bells fires, `ended:false` fires. Travel away and back: state reloads, hint fires at
  the quiet time. Only theoretical gap: travel to another land and back inside 2.5 s of a bell
  rebuilds the Hollow and resets `bell_hint_hold`, so the hold would not survive the trip; the
  travel veil makes that window practically unreachable (see O5).
- **D36 caption interactions:** no double speech; one berry start per pickup; follow-up
  wake/home line still plays; lesson caption, Puff fact, discovery line, sign line and story
  line are all replaced by the berry caption at pickup (FORCE cuts the playing line, the cut
  line is not resumed — O3). Closing card: cannot co-occur — the closing card needs the Hollow
  celebration book (Hollow zone), and a Starberry pickup happens only in the other lands
  (`_collect_berry` from `island_runtime._collect_berry`, which frees the berry before emitting,
  so a second call in the same frame sees no berry — no double pickup). Not tested by probe
  because the two cannot be in one zone at once; by code inspection they share no path beyond
  the one speech channel, which the berry line takes.
- **`_mossy_tick` early return in Meadow:** safe — Meadow still greets and speaks the fact
  (probe `p561_meadow` 5/0). Observation O4: `mossy_greet_cd` no longer counts down while in
  another land, so a greet that was mid-cooldown when the child left can wait out its remaining
  seconds (up to ~11 s) after returning to the Meadow.

## 4. Diff scope, leakage and leftovers

- Diff `99cdeea..4f6ec8b` (29 files): 5 game scripts (`island_quest.gd`, `island_runtime.gd`,
  `wishing_lights.gd`, `island_hour.gd`, `meadow.gd`), 3 guards + `.uid` (6 files), docs
  (`docs/qa/560-prompt-priority.md`, 6 probe logs, suite summary, 8 stills), `HANDOFF.md`,
  `MISSION_STATE.md`. **Nothing outside the three fixes moved**: no save code, no scene file,
  no export script, no `run_suite.sh`, no version file, no art/wording/range/timing change.
- No test-only code or fixture leaked into the game tree: the five game-file diffs contain only
  the fix code and their comments; the fixture JSON lives only in the three guard scripts.
- Earlier killed suite run (`godot/build/qa/560-suite`) left nothing tracked: `git ls-files
  godot/build` still lists only the two old `godot/build/qa/343/*.txt` files; no tracked path
  contains `560-suite`; the tracked `docs/qa/560/logs/suite-summary.txt` is from the recorded
  `560-suite2` run. `godot/build/qa/560*` is ignored.
- Version and clean state: `godot/VERSION` = `godot-alpha.11.75`; `project.godot`
  `config/version` same; no 11.94 stamp; main tree clean after this record's commit.

## 5. Save/resume with the 559 walk fixtures

The exact files `C:/Users/error/freebuff/build/qa/559-scratch/data/walk/{words-live,peaks-live,cove-live,hollow-live,hollow-path}.json`
were each loaded as the slot-0 save (probe `p561_resume`):

| fixture | loaded zone / checkpoint | new rules on resume | result |
|---|---|---|---|
| `words-live` | words / 901, ended false | quest open, ending posts built, spawn (0,32) reaches play | **4 / 0** |
| `peaks-live` | peaks / 902, ended false | no hub Puff greet at (2.4, 9.4); pads stepped as in 559 → berry waiting; with the Puff fact playing the pickup caption is `The peaks are steady again! One Starberry is yours.` | **5 / 0** |
| `cove-live` | cove / 903, ended false | at (-0.99, 19.55) pill `✦  Uncover the shell` (not the chest pill) | **4 / 0** |
| `hollow-live` | hollow / 904, ended false | hourglass hint fires near the stand | **4 / 0** |
| `hollow-path` | hollow / 906, ended true, pattern solved | near the stand no bell card → hint fires; welcome lit (bell card `Make the bells sing 0 / 3`) reset latch → after 2.5 s still `hinted=false`, `hint_hold=0.48` | **7 / 0** |

## 6. Defects and observations

- **D37+:** none. No blocking defect. Verdict GO.
- **O3 (observation, low, by design of FORCE):** the forced berry line cuts any clip playing at
  the moment of pickup (story arrival/outro, discovery, sign/lesson) and the cut line is not
  replayed; the berry line itself starts once and the wake/home follow-up still plays. Rare
  (the Starberry requires the land's quest/lessons first); the berry reward taking the channel
  is the intended D36 rule.
- **O4 (observation, low):** `mossy_greet_cd` is frozen while the Meadow is cached in another
  land (the early return runs before the decrement), so a greet mid-cooldown can be delayed up
  to its remaining ~11 s after returning to the Meadow. Meadow greet and fact still work.
- **O5 (observation, theoretical):** `bell_hint_hold` lives on the rebuilt Hollow instance; a
  trip away and back inside 2.5 s of a bell would lose the remaining hold. The travel veil makes
  that window unreachable in normal play.
- **Carry-over:** D33 (LOS ignores solids ≤ 2.0 m on every axis; low, non-blocking in 556) is
  unchanged by 560 and not re-numbered. Not a regression; still open as a low item.

## 7. What could not be proved here

- No sealed EXE or windowed hand walk was run in this audit (headless guards, headless probes,
  headless suite on a clean `4f6ec8b` worktree only). The 560 hand stills in `docs/qa/560/stills/`
  were not re-viewed or re-shot.
- No sound was heard; captions and narration-log events were read, not listened to.
- Closing-card overlap was judged by code and zone geography, not by a probe (the two cannot
  happen in one zone).
- The O5 travel-window case and the exact millisecond of the 2.5 s hold across a real USB
  frame pacing were not measured by hand; headless probe values are reported as measured.
- D33 behaviour was not re-probed (unchanged code, already recorded in 556).
