# Iteration 68 — Alpha 10.8: the key comes home

## What was wrong

The mystery's payoff stopped one beat short. Honey confessed on the fifth
island, the key of starlight appeared in the hollow, and the Star Tree woke when
the child walked near it with every star. The key was a prop in a postgame room
with nothing to open, and the tree's waking had no character in it at all: the
most important moment in the story was a proximity trigger.

## What changed

- **`world/adventure/star_finale.gd`** (new): the scene at the tree. Five
  stages — dormant, ready, talking, waiting for the zap, turning, awake. It owns
  the key, the brass lock plate on the trunk, the confession timing and the
  key's flight. Honey is staged with a new `Honey.hold_at` so she is in frame
  while she talks instead of narrating from behind the camera.
- **`world/adventure/finale_rules.gd`** (new): the pure rule. Armed at five
  islands in any order, never when `ended`, never with a star missing, and it
  asserts the key has been earned first.
- **`world/meadow.gd`**: the ending trigger now runs the scene; walking into a
  trigger is only a fallback for a save whose beat node failed to build.
  `_wake_star_tree()` is the single owner of the one-per-save ceremony.
- **`world/adventure/honey_lines.json`**: pools `key` (3), `key_after` (1) and
  `after` (4), plus `pinch-boot-pair`, `pinch-tree` and `wick-tree`. 11 new
  clips, 132 total.
- **`world/adventure/honey_lines.gd`**: `script()` returns a pool in authoring
  order. Ambient lines are picked at random; a confession is not.
- **`world/adventure/beachcomber.gd`**: `postgame` flag, postgame greeting and
  general replies, a second boot beside the bucket, and `review_allowed()` as a
  static rule.
- **`world/adventure/inventor.gd`**: `postgame` flag; his after-lines lead the
  queue so his first word after the ending is about it.
- **`world/adventure/island_runtime.gd`**: the hollow's key object is gone; the
  key belongs where it is used. Beachcomber and Wick receive `checkpoint.ended`,
  and Honey's ambient region becomes `after` once the tree is awake.
- **`world/adventure/island_oddities.gd`**: the argument's flag is written after
  the final line's playing time, not when it is released.
- **`tools/qa/qa_hollow_capture.gd`**: grants the main-path stars, travels home,
  refreshes the finale, and captures `tree-key` and `tree-woke`.

## Why the scene is at the tree and not in the hollow

The hollow only opens after the tree wakes (the meadow's guide points at the
moon arch only when `ended`), so the key could never be seen before the ending
it was supposed to pay off. Moving it to the tree makes the object part of the
finale rather than a postgame souvenir, and keeps every progression order: at
five stars the tree is always in the meadow, whether the last star came from the
Cove, the Glade or the Grove.

## The one interaction

The key drops to the lock and is the only zappable thing in the scene. It is
armed only in the `waiting` stage, so a child cannot zap it before Honey has
finished, and a single turn takes it out of the world for good. The tree wakes
when the narrator's sentence about the key has finished (clip length + 0.15 s)
rather than on a fixed timer, because a 1.05 s timer cut the line in half — the
same defect the island commentary was fixed for in 10.7.

## Verified

- `tests/finale_smoke.gd`, 50 checks: rule cases (orders, postgame, missing
  star, extra stars), staging (dormant, armed, in-range once, offer, one turn,
  one wake, spent), Admiral earshot boundaries, the duet flag timing, and that
  all 11 new clips exist.
- Full headless suite on the release commit.
- Native Windows capture: `tree-key`, `tree-woke`.

## Not verified

- No human listening pass, no loudness comparison between the four Kokoro
  voices, no controller, touch or child playtest.
- The capture runs with `--audio-driver Dummy`; it proves what is drawn, not
  what is heard.

## What the two audits changed

The first audit found the defect that mattered: the finale was built once at
boot with an empty save, so the child who earned the fifth star in one sitting
walked up to a dormant key and the game dead-ended before `progress.ended`.
`StarFinale.refresh()` is now called from `Meadow._refresh_status`, and
`adventure_smoke` turns the key with a real E-key zap rather than a method call.
It also found the lock plate standing in every island's grass; the beat now
travels with the meadow through `set_active()`, which owns visibility and the
key's collision layer together.

The second audit found four things worth fixing, all in this build:

- **The final line of the Falls argument still counted as heard when it was cut
  by a zap.** `IslandOddities.note_line` is called from the meadow's single
  speaking channel, so a line that interrupts the payoff cancels the save write.
  `finale_smoke` now interrupts line five and proves the flag stays absent.
- **Island oddities did not answer the ending.** Each of the five now has one
  postgame reaction, once per visit: humming trees, a showing-off boiler, the
  fourth note in tune, a sign that rewrites itself, and a tide that returns
  things. Four new narrator clips, one written sign.
- **Honey's closer could be deferred to the next visit** by travelling inside a
  1.4 s window. It is now queued immediately behind the ending and invitation.
- **The release note claimed the celebration book wakes at the tree.** It does
  not; the book belongs to Lantern Hollow. The sentence is gone.

The first two release jobs for this milestone failed before creating a tag. The
cause was the full-campaign QA harness still expecting the Star Tree to wake on
proximity; it now drives the confession and the turn. **`godot-alpha.10.8` is
published from `1b15127`** (green run, 2026-12-05T02:23Z), tag immutable.

## After publication

Two defects found while auditing the published tree are fixed on the way to
10.9, not retagged into 10.8:

- Honey's ambient quips could cut the Falls two-hander's last line. While
  `IslandOddities.performing()` is true, the practice stations' greetings, her
  hints and her quips all hold their tongues, so the line that makes the save
  call the argument heard is never half-heard.
- She could stay parked at the offered key for the rest of the session. She now
  goes with the child if they walk more than 12 m away.

`qa_hollow_capture` waits for the save to record the argument rather than for a
fixed number of frames, and prints the beat's state if it ever does not. The
Windows CI job now also runs `finale_smoke`, `honey_personality_smoke`,
`mystery_trail_smoke` and `story_flags_smoke`, so the finale's own gate can no
longer be skipped by a green run.
