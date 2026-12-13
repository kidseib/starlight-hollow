# 234 — the exported build closes cleanly with the cache on

Piece 234, 13 December 2026. Branch `godot-development`, start
`4f52bf5f9bab6176ccdb29156a9236b3865a9f10` (HEAD = origin, tree clean).

Piece 233 stopped the 11.53 pack because the exported build did not close: rc
127 three times on the headless check probe, 139 once on the entry probe, and a
window log 28,431 lines long that ended in the middle of a word. This piece names
the cause, fixes it in the smallest way that keeps the cache, and proves the fix
on a new export. **No zip was sealed and no build was given to the child.**

## 1. The cause, and the line that shows it

Two things were wrong, and both come from the same fact: the cache holds up to
two built `IslandRuntime`s **outside the tree** (`_retire_island` calls
`remove_child`, and the node lives on only in `island_cache`).

**1a. Nothing freed them when the game closed.** A normal island is a child of
the root, so the tree frees it during shutdown. A cached island is not a child
of anything, so it survived into teardown with all its meshes, materials,
multimeshes and textures still borrowed from the rendering server. The GL
storage was then destroyed under them: 14,116 `Buffer … leaked` and 29
`Texture … leaked` lines, then the process died while printing them.

The editor shows the same leak without crashing, which is why the suite never
saw it. Same probe, same tree, editor, headless, cache on and cache off:

| Run | `ERROR` lines | `RID allocations … leaked at exit` lines | rc |
| --- | --- | --- | --- |
| editor, 170 probe, **cache on** | **20** | **11** | 0 |
| editor, 170 probe, **cache off** | **0** | **0** | 0 |

**1b. A buried zone was still listening to the child.** `FunPass` connected
`player.landed`, `player.wall_touched` and `player.zap_fired` once, in `_ready`,
and never disconnected. The Meadow's fun layer therefore kept hearing the
explorer land while the child was in the Falls, and the engine printed the exact
backtrace:

```
ERROR: Condition "!is_inside_tree()" is true. Returning: Transform3D()
   at: get_global_transform (scene/3d/node_3d.cpp:649)
   GDScript backtrace (most recent call first):
       [0] _burst (res://world/fun_pass.gd:624)
       [1] _on_landed (res://world/fun_pass.gd:539)
       [2] _physics_process (res://player/explorer.gd:593)
ERROR: Playback can only happen when a node is inside the scene tree
   at: play_basic (scene/audio/audio_stream_player_internal.cpp:145)
   GDScript backtrace (most recent call first):
       [0] _play (res://world/fun_pass.gd:577)
       [1] _on_landed (res://world/fun_pass.gd:540)
       [2] _physics_process (res://player/explorer.gd:593)
```

Two `_burst` lines (`burst.global_position`, `burst.restart()`), one `_play`
line for the transform and one for `play()`: that is the group of four errors
that appeared twice in the 233 log.

## 2. The fix, and why it is the smallest one

The cache itself is untouched: same two zones, same fingerprint rule, same
`CACHE221 hit` path. Three small changes:

| File | Change |
| --- | --- |
| `godot/world/meadow.gd` | New `_drop_island_cache()`: silences each cached zone and `free()`s it, then clears the list. Called from `_notification(NOTIFICATION_WM_CLOSE_REQUEST)` and from a new `_exit_tree()`. Both paths are guarded, so a double call is harmless. |
| `godot/world/meadow.gd` | `_retire_island()` now calls `node.stop_audio()` on the zone it buries, so a cached zone is silent as well as inert. |
| `godot/world/fun_pass.gd` | The three connections move out of `_ready()` into `_enter_tree()`, with a new `_exit_tree()` that disconnects them. A buried zone stops listening; a returned zone listens again. |
| `godot/world/adventure/island_runtime.gd` | New `stop_audio()`: stops every `AudioStreamPlayer` and `AudioStreamPlayer3D` under the island. |

Nothing about the return path changed, and the numbers below show it: the second
return to the Meadow in the new suite entry is **the same node instance**, not a
rebuild.

## 3. The new suite entry, and its bite test

`godot/tools/qa/qa_234_close_clean.gd`, entry name `close_clean`. It walks
Meadow → Falls → Words → Meadow twice, then lands once and lets the process
close. The first round is a first visit to both islands, so arriving writes each
island's `story-…-arrive` key and the Meadow is correctly freed (piece 227's
rule); the second round is the ordinary return and must be a cache hit. It
checks: no zone cached at the start, one cached after the first departure, two
after the third zone, a buried zone's fun layer unplugged and out of the tree,
the return is the cached node, the returned fun layer listening again.

**Both runners now fail this entry on any `^ERROR` line** (`run_suite.sh` and
`windows/qa.ps1`), because the exit code alone cannot see this on the editor
build — that build returned 0 while printing 20 errors.

**Bite test, same probe, same command, the game files stashed and restored:**

| Tree | rc | `ERROR` lines | Checks | `ObjectDB … leaked at exit` |
| --- | --- | --- | --- | --- |
| old (fix stashed) | **1** | **13** | 15, **1 failure** | **15,055** |
| new | **0** | **0** | 15, **0 failures** | 6 |

The failing check on the old tree was
`FAIL: a buried zone's fun layer is unplugged from the child's landing`; the
twelve other error lines were the `RID allocations … were leaked at exit` group.

**Said plainly: this entry runs on the editor**, because that is the engine the
suite runs. It catches the leak and the buried sound (both are `ERROR` lines in
the editor log, and it fails on the old tree, as shown). **It cannot reproduce
the exported-build crash**, which is why section 4 exists: the crash is proven on
the EXE, not by the suite.

## 4. The new export, and every run beside 233's

`godot/build/windows-11.53b-turn/StarlightHollow.exe`, exported with the same
preset and the same script as the 11.52 pack, from commit `13c08f1` with the tree
clean.

| Item | Value |
| --- | --- |
| EXE size | **208,482,128 B** |
| EXE sha256 | `f98bef17d12c2fb964a2271800fd92db29b040ed86eacae53c7a27fcb23f33aa` |
| Version | `alpha.11.53`, one hit (unchanged) |

| Run (shipped EXE, headless unless said) | 233's build | **this build** |
| --- | --- | --- |
| 170 check probe, run 1 | rc **127**, 8 errors | rc **0**, **0** errors |
| 170 check probe, run 2 | rc **127**, 8 errors | rc **0**, **0** errors |
| 170 check probe, run 3 | rc **127**, 8 errors | rc **0**, **0** errors |
| entry probe, run 1 | rc **139** | rc **0**, 0 errors |
| entry probe, run 2 | rc **127** | rc **0**, 0 errors |
| window run 1920×1050 | rc **127**, **28,431** lines, ends mid-word | rc **0**, **122** lines, ends on `ok=true` |
| window log `ERROR` lines | 14,156 | **0** |
| window run checks | 38 of 38 | **38 of 38**, nine 1920×1050 stills |

The window log's last two lines are now its own result and the drop:

```
BUILD170_EXPORT ok=true checks=38 failures=0 stills=[…nine…]
CACHE234 drop cached=2 mem_mb=0.0
```

The headless 170 runs print `CACHE234 drop cached=2` once each, and the entry
runs print `CACHE234 drop cached=1` each.

**What remains.** The entry probe path still prints two shutdown notices:
`WARNING: 10 ObjectDB instances were leaked at exit` and `ERROR: 2 resources
still in use at exit`. **They are not the cache:** the same probe with
`STARLIGHT_QA_NO_ZONE_CACHE=1` prints the same two lines and returns 0, and the
170 probe prints neither. `2 resources still in use at exit` is recorded in 176's
note as a normal shutdown complaint of an 11.44 build, so it is old and not this
piece's. They are reported, not hidden, and they are not a crash and not a leak
of a cached zone.

## 5. Suite

`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Out build/qa/234-suite`, once, on the committed tree:

```
suite run 2026-12-13 05:11:16 UTC
commit=13c08f10470e831db6b1e78df0e1c72757991d84
tree=clean
entries=69
pass-lines=3109
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Beside 232's green run (68 entries, 3,094 pass-lines): **one more entry and
fifteen more pass-lines**, none skipped, none weakened. The new entry's own line:
`ok   close_clean (0 failures)`, 15 checks, 0 `ERROR` lines in its log.

## 6. Route

`qa_215_words_route.gd`, 1920×1080, `QA_QUALITY=low`, three runs,
`godot/build/qa/234/route/r1–r3.log`:

| run | fps mean | p99 | ms_max | slow seconds | frames below 45 |
| --- | --- | --- | --- | --- | --- |
| 1 | 92.1 | 16.7 | **144.3** | **0 of 60** | 7 |
| 2 | 91.2 | 16.8 | **133.1** | **0 of 60** | 6 |
| 3 | 89.7 | 16.9 | **136.1** | **0 of 60** | 8 |

No slow second, and no frame above 250 ms in any run.

## 7. Cached returns, all six zones, on the EXE

`--qa-219-entry --qa-zone=<id> --qa-rounds=3`, two runs per zone, twelve runs,
`godot/build/qa/234/cache/`. Rounds 2 and 3 are the cached returns.

| Zone | first entry (not cached) | cached return, worst frames | frames over 100 ms |
| --- | --- | --- | --- |
| meadow | 27.3 / 25.9 ms build | 6.9–12.4 ms | 0 |
| falls | 780.0 / 764.7 ms build, 2 over 100 | 6.9–12.4 ms | 0 |
| words | 743.7 / 705.9 ms build, 2 over 100 | 6.9–12.4 ms | 0 |
| peaks | 678.5 / 688.2 ms build, 2 over 100 | 6.9–12.4 ms | 0 |
| grove | 654.0 / 674.9 ms build, 2 over 100 | 6.9–7.1 ms | 0 |
| cove | 867.2 / 870.5 ms build, 2 over 100 | 6.9–12.4 ms | 0 |

**Twenty-four cached visits. Frames over 100 ms: 0. Worst cached frame 12.4 ms,
worst cached first frame 19.2 ms.** The first entry of each zone is unchanged in
kind from 227: about 0.65–0.87 s of build, two frames over 100 ms and one frozen
gap of 241–266 ms, behind the entry veil.

## 8. What is still not proven

- **Nobody has played this build.** No child, no pad, no touch, no speaker.
- **One machine, one adapter** (AMD Radeon Graphics), one window size.
- **The suite entry runs on the editor**, so it proves the leak and the buried
  sound are gone there; **the crash is proven only by the EXE runs in §4**.
- **The two shutdown notices on the entry probe are unexplained** beyond the
  cache-off control above. They are not errors in play and not a leak of a
  cached zone, but no one has traced which two resources they are.
- **No zip was built, no `SHA256SUMS`, no pack sealed.** `windows-11.53-turn/`
  (the 233 export) was not touched, and neither was 11.52 or its zip.
- The stills were written to a temporary folder and were not looked at; they are
  not part of any pack.

Logs are on disk (gitignored): `build/qa/234-exe/` (the EXE runs),
`build/qa/234-bite/` (old and new probe), `godot/build/qa/234-suite/` (the suite),
`build/qa/234/route/` and `build/qa/234/cache/`.
