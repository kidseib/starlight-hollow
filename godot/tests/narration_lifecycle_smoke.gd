extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    game = GAME.instantiate()
    game.save_base = "user://narration-lifecycle-%d" % Time.get_ticks_usec()
    root.add_child(game)
    await _frames(5)
    game._begin_play()
    await _frames(8)
    NarrationLog.events.clear()

    game._record(game.catalog.lines.praise)
    await _frames(2)
    _check(game.voice.playing, "A valid narration starts")
    _check(_has_status("playing"), "Playback is recorded in the narration log")

    game._travel("grove")
    await _frames(12)
    _check(_has_status("cancelled"), "Travelling cancels the previous narration")
    _check(game.queued_recording.is_empty() and game.line_queue.is_empty(), "Travelling clears pending narration")
    _check(not _current_is(game.catalog.lines.praise[0]), "The previous zone's line is not still playing")

    for id: String in game.catalog.star_order:
        game._travel(id)
        await _frames(4)
        game._record(game.catalog.lines.praise)
        game._travel("meadow" if id != "meadow" else "grove")
        await _frames(4)
        _check(_has_status("cancelled"), "Rapid travel cancels the previous line in " + id)
        _check(game.line_queue.is_empty(), "Rapid travel leaves no queued line in " + id)

    game.queue_free()
    await process_frame
    print("Narration lifecycle smoke: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _current_is(id: String) -> bool:
    return game.voice.stream != null and game.voice.stream.resource_path.get_file().begins_with(id)


func _has_status(status: String) -> bool:
    for event in NarrationLog.events:
        if event.status == status:
            return true
    return false


func _frames(count: int) -> void:
    for i in count:
        await physics_frame


func _check(result: bool, message: String) -> void:
    if result:
        print("PASS: ", message)
    else:
        errors += 1
        push_error(message)
