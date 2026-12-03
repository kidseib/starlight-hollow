extends SceneTree

## Regression: the island ground collider must never stand on a pattern pad.
## Before the fix every pad on Pattern Peaks activated on arrival, granting
## quest progress and praise narration without any player input.

const GAME := preload("res://world/meadow.tscn")

var errors := 0
var game
var explorer: Explorer
var base := "user://quest-pad-body-%d" % Time.get_ticks_usec()


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    _boot()
    await _frames(4)
    game._begin_play()
    await _frames(4)
    for id: String in game.catalog.star_order:
        game.progress.stars[id] = true
    game.island.refresh_portals()
    game._travel("peaks")
    await _frames(10)

    var quest: IslandQuest = game.island.quest
    _check(quest != null, "Peaks quest exists")
    _check(quest.activated.is_empty(), "Ground collider does not activate pads on arrival")
    _check(quest.sequence_index == 0, "Pattern sequence stays at step 0 on arrival")

    var spoken := [0]
    quest.narrated.connect(func(_line: Array) -> void: spoken[0] += 1)
    await _frames(30)
    _check(spoken[0] == 0, "Arrival speaks no quest narration")

    var sun: Node3D = quest.item_nodes["peaks-pad-sun"]
    explorer.position = sun.global_position + Vector3.UP * 0.2
    await _frames(10)
    _check(quest.activated.has("peaks-pad-sun"), "Explorer stepping on the sun pad still works")
    _check(spoken[0] > 0, "Stepping on the pad speaks praise")

    _report()


func _boot() -> void:
    game = GAME.instantiate()
    game.save_base = base
    root.add_child(game)
    explorer = game.explorer


func _frames(count: int) -> void:
    for i in count:
        await physics_frame


func _check(result: bool, message: String) -> void:
    if result:
        print("PASS: ", message)
    else:
        errors += 1
        print("FAIL: ", message)


func _report() -> void:
    print("QA quest_pad_body_smoke: %d failure(s)" % errors)
    quit(1 if errors > 0 else 0)
