extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    game = GAME.instantiate()
    game.save_base = "user://developer-console-%d" % Time.get_ticks_usec()
    root.add_child(game)
    await _frames(5)
    game._begin_play()
    await _frames(8)

    _check(game.profile == "dev", "Editor/headless runs use the isolated developer profile")
    _check(is_instance_valid(game.developer_console), "Developer console exists in developer mode")
    var console: DeveloperConsole = game.developer_console
    console.open()
    _check(console.visible, "Console opens")
    _check(not game.explorer.active, "Opening the console releases gameplay input")
    console._run("help")
    _check(console.output.text.contains("teleport"), "Help lists teleport")
    console._run("status")
    _check(console.output.text.contains("profile=dev"), "Status reports the developer profile")

    var original_mask: int = game.explorer.collision_mask
    console._run("noclip on")
    _check(game.explorer.collision_mask == 0, "Noclip disables player collision")
    console._run("noclip off")
    _check(game.explorer.collision_mask == original_mask, "Noclip restores the original mask")

    console._run("teleport grove")
    await _frames(18)
    _check(game.island.id == "grove", "Console teleports through the normal travel path")

    console._run("collision")
    _check(is_instance_valid(console.overlay), "Collision overlay can be shown")
    var overlay_count := console.overlay.get_child_count()
    _check(overlay_count > 0, "Collision overlay draws real shapes")
    console._run("collision")
    _check(not is_instance_valid(console.overlay), "Collision overlay can be hidden")

    console._run("audio")
    _check(console.output.text.contains("No narration events") or console.output.text.contains("playing"), "Audio history is readable")

    console.close()
    _check(not console.visible, "Console closes")
    _check(game.explorer.active, "Closing the console restores gameplay input")

    game.queue_free()
    await process_frame
    print("Developer console smoke: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _frames(count: int) -> void:
    for i in count:
        await physics_frame


func _check(result: bool, message: String) -> void:
    if result:
        print("PASS: ", message)
    else:
        errors += 1
        push_error(message)
