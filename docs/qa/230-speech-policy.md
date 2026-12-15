# 230 — the speech policy, named

A safety job. No player sees a change. A narration line's third slot was read
by a bare index at one place and written by hand at five, so nothing said what
it meant; now one named value says it, and a probe compares the old rule with
the new one line for line.

State before: `HEAD = origin = acaae74` (`229: the new file is 231 lines, not
214`), tree clean, branch `godot-development`.

> `docs/qa/213-words-light.md` was read as the brief asked. It is about the
> Words zone's own light and ground furniture and does not mention this slot.

## 1. What the slot really was

A narration line is a plain `Array`:

| slot | holds |
| --- | --- |
| 0 | clip id — the key in the voice catalog, or `""` for a caption-only line |
| 1 | caption — the words the child reads and hears |
| 2 | **optional speech policy** — absent, `true`, or `"must"` |

A missing slot is not a policy value; it is the default. The three meanings,
as `_record` in `meadow.gd` read them before this piece:

| third slot | meaning | old code |
| --- | --- | --- |
| absent | speak now, ending whatever is on the channel | `marker = null` |
| `true` | wait for the current line to end — a conversation | `marker is bool and bool(marker)` |
| `"must"` | take the channel now, even over a story line | `marker is String and String(marker) == "must"` |
| anything else | speak now (the same as absent) | neither test is true |

So the brief's picture is right in shape, with one correction: it is not a
**three-slot line** everywhere. The authored data is a **two-slot** line, and
the third slot is added by code at the moment the line is emitted, or never.

**The data carries no marker at all.** The probe walked every array the content
catalog, the Meadow's zone definition and `IslandRuntime.ZONE_LANTERNS` hold:
**1,692 arrays, 855 lines, 855 of them two-slot (CUT), 0 with a third slot.**
All three policies are therefore built in code, which is why the table below
has five code sites and not a single content entry.

## 2. Every site found, before the change

**Reads of slot three — 1 site.**

| file:line | what it did |
| --- | --- |
| `godot/world/meadow.gd:1158` | `var marker = line[2] if line.size() > 2 else null`, then two tests, both in `_record()` |

**Writes of slot three — 5 sites in game code, plus 1 in a probe's data.**

| file:line | value | meaning |
| --- | --- | --- |
| `godot/world/meadow.gd:2507` | `spec.found + ["must"]` | FORCE — a discovery's line |
| `godot/world/adventure/island_oddities.gd:414` | `[line[0], line[1], true]` | WAIT — Wick and Honey's duet |
| `godot/world/adventure/island_runtime.gd:723` | `[line[0], line[1], true]` | WAIT — the beachcomber's reviews |
| `godot/world/adventure/starlight_lantern.gd:590` | `[..., ..., true]` | WAIT — the "next lantern" want |
| `godot/world/adventure/star_finale.gd:260` | `[..., ..., true]` | WAIT — Honey's post-game line |
| `godot/tools/qa/qa_voice_channel.gd:11` | `const WAITING := [..., true]` | WAIT — probe data fed to `_record` |

That is the whole surface: one read, five writes, one constant in a probe.
There is no dialogue system here to grow into, and none was built.

## 3. What was introduced, and why that shape

**`godot/world/adventure/speech_policy.gd`** (new, `class_name SpeechPolicy`,
`extends RefCounted`):

```gdscript
enum Mode { CUT, WAIT, FORCE }
const MUST := "must"

static func of(line: Array) -> int          # the one boundary that reads slot three
static func waiting(line: Array) -> Array   # line + [true]
static func forced(line: Array) -> Array    # line + ["must"]
static var unknown_count := 0               # distinct unrecognised values seen
```

`_record` now reads:

```gdscript
var policy: int = SpeechPolicy.of(line)
if policy == SpeechPolicy.Mode.WAIT and voice.playing:
	line_queue.append([str(line[0]), str(line[1])])
	return
...
_speak(..., str(line[1]), policy == SpeechPolicy.Mode.FORCE)
```

The five write sites call `SpeechPolicy.waiting(...)` / `SpeechPolicy.forced(...)`.
Each builder appends the **same value the literal appended**, so the arrays are
identical, element for element, to the ones the old code made.

**Why keep the slot and name it at the boundary**, rather than convert the data
at load:

- The lines are not one table. They live in `content.json` dictionaries, in the
  zone definitions, in save-facing story records and in a handful of literals.
  Converting them at load would mean walking and copying 855 lines and touching
  every reader, on the boot path, for a change no player can see.
- The slot is the data's own shape, and old saves and old content keep working
  because nothing about the shape moved. A line written before this piece reads
  the same after it.
- `of()` is one static call, allocates nothing, and returns an `int` enum that
  compares as an integer. The recognised paths touch no dictionary; only an
  unrecognised value allocates a key, once per distinct value.

**A value nobody recognises is not guessed.** `of()` returns `CUT` for it —
which is exactly what `_record` did before, because the old rule tested for a
true bool and for `"must"` and treated every other value as absent — and the
parser reports one `push_error` line per distinct value (a `SPEECH321` engine
ERROR line at parse time, not a hard failure; the line still runs as CUT).
Since piece 321 the line reads (the old stdout `SPEECH230 unknown policy=…`
line is gone):

```
ERROR: SPEECH321 bad speech policy 'wait' (typeof 4): a line's third slot must be absent (CUT), true (WAIT) or "must" (FORCE); the line runs as CUT
```

`unknown_count` counts distinct values, not lines, so a bad line repeated a
thousand times is still one entry and one log line. The probe proves that: three
calls with the same bad value give `logged=1`.

**Where the bare index remains — two reads, both on purpose.**

| file:line | why |
| --- | --- |
| `godot/world/adventure/speech_policy.gd:73` | the boundary itself; it is the one function allowed to read slot three |
| `godot/tools/qa/qa_230_speech_policy.gd:107` | the probe's copy of the old rule, which is what the comparison runs against |

No other `.gd` file in `res://world`, `res://tools`, `res://tests` or `res://ui`
reads slot three by index: the probe scans all **306** files, strips comments and
quoted strings, and finds exactly those two, with **0 stray**.

## 4. The comparison

`godot/tools/qa/qa_230_speech_policy.gd`, `godot/build/qa/230-probe/run.log`:
**19 checks, 0 failures, 35 s.**

**The sweep** — every array in the catalog, the Meadow's definition and the
lantern table goes through the old rule (a line-for-line copy of the three that
read `line[2]`) and the new one:

```
S230_SWEEP arrays=1692 lines=855 cut=855 wait=0 force=0 mismatch=0 order_same=true
```

Same policy for all 1,692 arrays, same 855 lines, same order, no difference.

**The five write sites** — each builder against the literal it replaced:

```
S230_BUILD wait_equal=true wait=["opening-lantern-next", "I wonder who lit the other return lanterns. Let's go find them.", true] force_equal=true force=["secret-meadow-kettle", "The kettle sings when the moon comes up.", "must"]
```

**Edge cases the data does not hold** — `[]`, one slot, two slots, `true`,
`false`, `"must"`, `"wait"`, `1`, `null`, and a fourth slot:

```
S230_EDGES cases=10 mismatch=0
S230_UNKNOWN logged=1
```

**The real `_record` in a booted Meadow**, with a story line holding the channel:

```
S230_E2E busy=true caption_a='You did it!' wait_q=1 wait_cap_same=true force_kept=1 force_cut=true force_cap='Almost! Try once more.' cut_kept=0 cut_cut=true cut_cap='Almost! Try once more.'
S230_E2E_OLD wait=1 force=2 cut=0 agree=true
```

WAIT sits on the queue and leaves the caption alone; FORCE cuts in and keeps the
story line that was holding for its turn; CUT cuts in and drops it. The old rule
names the same three cases.

**Sources:**

```
S230_SOURCES files=306 bare_index=2 kept=2 stray=[]
```

## 5. Performance

No renderer, material, shader or frame path was touched; the only work added is
one static call where a bare index stood. Measured anyway, on the same machine.

**Route** (`qa_215_words_route.gd`, 1920×1080, `QA_QUALITY=low`), three runs,
`godot/build/qa/230/route/r1–r3.log`:

| run | fps mean | p99 | ms_max | slow seconds |
| --- | --- | --- | --- | --- |
| 1 | 127.7 | 13.3 ms | **139.8 ms** | **0 of 60** |
| 2 | 105.4 | 15.6 ms | **203.5 ms** | **0 of 60** |
| 3 | 104.9 | 15.9 ms | **142.0 ms** | **0 of 60** |

No slow second, and no frame above the ~250 ms watch line. Run 2's 203.5 ms is
the largest frame of the three and is inside the line.

**Cached returns** (`qa_219_entry.gd`, `--qa-zone`, 3 rounds, 2 runs per zone,
1920×1050, `godot/build/qa/230/entry/`), to the first frame, rounds 2 and 3:

| zone | run 1 | run 2 | worst frame | frames over 100 ms |
| --- | --- | --- | --- | --- |
| meadow | 23.8 / 23.8 | 18.7 / 19.3 | 18.1 | 0 |
| grove | 27.3 / 41.5 | 31.1 / 30.1 | 22.8 | 0 |
| falls | 38.4 / 34.5 | 75.1 / 33.7 | 68.2 | 0 |
| peaks | 50.7 / 35.1 | 53.9 / 37.4 | 34.0 | 0 |
| words | 45.5 / 53.7 | 45.9 / 39.9 | 50.6 | 0 |
| cove | 49.3 / 50.8 | 42.6 / 39.6 | 38.3 | 0 |

All six zones hit their cache (`CACHE221 hit` in every log), and **no cached
visit has a frame over 100 ms** (24 visits). 14 of the 24 first frames are inside
30–50 ms; five are below (the four Meadow rounds at 18.7–23.8 and one Grove round
at 27.3) and five are above 50, at 50.7–75.1 — the Falls' 75.1 round also holds
the worst frame of the table, 68.2 ms, and that is reported rather than tuned.

**Start** (`qa_180_fill.gd`, 1280×720), against the 8,000 ms bar for idle and the
10,000 ms bar for eight busy PowerShell loops:

| sample | total | processes | bar |
| --- | --- | --- | --- |
| idle, in a batch after three route runs | **9,188** | 275 | 8,000 — **1,188 ms over** |
| idle, same batch | **9,234** | 275 | 8,000 — **1,234 ms over** |
| idle, quiet desktop | **6,448** | 265 | under by 1,552 |
| 8 loops, in the batch | **8,632** | 275 | under by 1,368 |

The brief asked for a quiet read: the third sample is it. The first two ran
straight after the route runs, with the machine still settling, and are reported
as a busy batch, not as a quiet one. 229 read 6,423 / 6,510 quiet on the previous
tree; 6,448 here is the same number, so this piece did not move the boot.

## 6. Suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/230-suite` on `4279403`, tree clean:

```
commit=42794031dce3d09852ff41d44c783be872019188
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**The same as 229: 68 entries and 3,094 pass-lines**, 0 fail-lines.

## 7. What is not proven

- **No child heard any of it, and nothing was played by hand.** The comparison
  proves the rule; the three booted cases prove the wiring. The five write sites
  were not each driven in play — that needs the duet, the beachcomber, the
  starred `star_finale` line, the lit-lantern beat and a discovery, in that save
  state, none of which this probe reached.
- **GDScript's enum is an `int`.** A wrong integer at a call site is not a
  compile error; only the comparisons against `SpeechPolicy.Mode` are. The
  protection is the name and the one boundary, not the type system.
- **The source scan runs from `res://`.** It needs the `.gd` sources, so it
  works in this project folder and would find nothing in an exported build.
- **The quiet start is one sample.** 6,448 ms is one run, not a distribution.
- **The marker's meaning is a convention, not a schema.** Nothing stops a future
  line from writing `"must"` by hand; only the probe's scan and a reviewer do.
