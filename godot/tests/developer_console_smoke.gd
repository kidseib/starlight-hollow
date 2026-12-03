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
    _check(console.output.text.contains("legacyimport"), "Help lists legacy import")
    console._run("status")
    _check(console.output.text.contains("profile=dev"), "Status reports the developer profile")

    var original_mask: int = game.explorer.collision_mask
    var original_layer: int = game.explorer.collision_layer
    console._run("noclip on")
    _check(game.explorer.collision_mask == 0, "Noclip disables player collision")
    console._run("noclip off")
    _check(game.explorer.collision_mask == original_mask and game.explorer.collision_layer == original_layer,
        "Noclip restores the original mask and layer")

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
    console._run("audioreplay")
    _check(console.output.text.contains("Replaying") or console.output.text.contains("No valid"), "Audio replay is safe")
    console._run("legacyimport")
    _check(console.output.text.contains("No legacy save") or console.output.text.contains("Imported"), "Legacy import is explicit and safe")

    console._run("triggers")
    _check(is_instance_valid(console.overlay), "Trigger overlay can be shown")
    console._run("triggers")
    _check(not is_instance_valid(console.overlay), "Trigger overlay can be hidden")

    console._run("lighting default")
    _check(console.output.text.contains("simple default lighting"), "Lighting default restores the baseline")

    var quest_id: String = game.catalog.quests.values()[0].id
    game.progress.quests[quest_id] = true
    console._run("questreset " + quest_id)
    _check(not game.progress.quests.has(quest_id), "Quest reset clears the selected quest")

    console._run("report")
    _check(console.output.text.contains("Saved "), "Developer report is written locally")

    console._run("savepath")
    _check(console.output.text.contains("profile=dev") and console.output.text.contains("save: "),
        "Save path reporting names the developer store")
    console._run("bogus")
    _check(console.output.text.contains("Unknown command"), "Unknown commands are rejected with a hint")
    console._submit("fps")
    console._submit("status")
    _check(console.history.size() >= 2, "Command history grows")
    console.input.text = "savep"
    console._complete()
    _check(console.input.text == "savepath ", "Tab completion fills a unique command prefix")
    console.input.clear()

    console._run("fps")
    _check(console.output.text.contains("fps=") or console.output.text.contains("fps "), "Performance stats report")
    console._run("quests")
    _check(console.output.text.contains("quest") or console.output.text.contains("Quest"), "Quest listing reports")
    console._run("inspect")
    _check(console.output.text.contains("zone") or console.output.text.contains("Zone"),
        "Object inspection reports the scene around the player")
    console._run("screenshot")
    _check(console.output.text.contains("Saved ") or console.output.text.contains("Screenshot unavailable"),
        "Screenshot export reports a clear outcome")
    console._run("respawn")
    await _frames(10)
    _check(game.explorer.global_position.distance_to(game.spawn.origin) < 2.0,
        "Respawn returns the player to the island spawn")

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
