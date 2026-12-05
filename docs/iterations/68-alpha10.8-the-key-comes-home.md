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
