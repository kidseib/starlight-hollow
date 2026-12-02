extends SceneTree

const MEADOW := preload("res://world/meadow.tscn")

var errors := 0

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game: Node3D = MEADOW.instantiate()
	game.save_base = "user://narration-smoke-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(4)
	game._enter()
	var catalog: AdventureContent = game.catalog
	var first: AudioStream = catalog.clip(catalog.lines.praise[0])
	var second: AudioStream = catalog.clip(catalog.lines.retry[0])
	game._speak(first, "You did it!")
	_check(game.voice.stream == first, "First narration owns the single voice channel")
	_check(game.hud.caption.text == "You did it!", "Caption mirrors the first clip")
	game._speak(second, "Almost! Try once more.")
	_check(game.voice.stream == second, "Second narration replaces the first on the same channel")
	_check(not game.voice.stream_paused and game.voice.playing, "Narration plays without a second player")
	_check(game.hud.caption.text == "Almost! Try once more.", "Caption mirrors the replacement clip")
	_check(is_instance_valid(game.voice) and game.voice.get_parent() == game.get_node("Explorer"), "The explorer owns the one speech player")
	print("Narration smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _check(condition: bool, description: String) -> void:
	if not condition:
		errors += 1
		push_error(description)
	else:
		print("PASS: ", description)
