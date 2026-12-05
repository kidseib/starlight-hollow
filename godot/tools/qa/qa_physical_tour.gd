extends SceneTree

## Native capture pass for the 10.9 physical lessons. Run it windowed through
## qa.ps1 -Scenario so the real renderer and the shipped glyph atlas are used.

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var out := "build/qa/physical"
var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	game = GAME.instantiate()
	game.save_base = "user://physical-tour-%d" % Time.get_ticks_usec()
	root.add_child(game)
	explorer = game.explorer
	await _frames(6)
	game._enter()
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _frames(6)
	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	await _frames(8)

	var shape: ShapeStation = game.station
	explorer.position = shape.to_global(Vector3(-0.6, 0.3, 6.4))
	_aim(shape.global_position + Vector3.UP * 1.2)
	await _frames(20)
	await _capture("physical-shape-stones")

	var color := _lesson("meadow-color")
	if color != null:
		explorer.position = color.to_global(Vector3(-0.8, 0.3, 8.2))
		_aim(color.global_position + Vector3.UP * 1.4)
		await _frames(24)
		await _capture("physical-color-stones")
		var blue := 0
		for i in color.choices.size():
			if str(color.choices[i].key) == str(color.answers[0]):
				blue = i
		explorer.position = color.item_nodes[blue].global_position + Vector3.UP * 0.2
		_aim(color.fixture.global_position + Vector3.UP * 0.8)
		await _frames(10)
		await _capture("physical-color-carrying")
		explorer.position = color.fixture.global_position + Vector3(0, 0.25, 1.15)
		_aim(color.fixture.global_position + Vector3.UP * 0.5)
		await _frames(20)
		await _capture("physical-color-solved")

	game._travel("grove")
	await _frames(18)
	var sun := _lesson("grove-sun")
	if sun != null:
		explorer.position = sun.to_global(Vector3(-1.6, 0.3, 6.6))
		_aim(sun.global_position + Vector3.UP * 1.4)
		await _frames(22)
		await _capture("physical-grove-sun")
	var letter := _lesson("grove-b")
	if letter != null:
		explorer.position = letter.to_global(Vector3(0.8, 0.3, 7.4))
		_aim(letter.global_position + Vector3.UP * 1.4)
		await _frames(22)
		await _capture("physical-grove-b")
		var target := 0
		for i in letter.choices.size():
			if str(letter.choices[i].key) == str(letter.answers[0]):
				target = i
		explorer.position = letter.item_nodes[target].global_position + Vector3.UP * 0.2
		_aim(letter.fixture.global_position + Vector3.UP * 0.8)
		await _frames(10)
		await _capture("physical-grove-b-carrying")

	await _stop()
	print("Physical tour: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _lesson(id: String) -> LessonStation:
	for item: LessonStation in game.island.lessons:
		if item.definition.id == id:
			return item
	return null


func _aim(point: Vector3) -> void:
	var offset := point - explorer.camera.global_position
	explorer.rotation.y = atan2(-offset.x, -offset.z)
	explorer.camera.rotation.x = atan2(offset.y, Vector2(offset.x, offset.z).length())


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := out.path_join(name + ".png")
	var result := root.get_texture().get_image().save_png(path)
	if result != OK:
		errors += 1
		push_error("Could not save " + path)
	else:
		print("CAPTURE: ", path)


func _stop() -> void:
	if is_instance_valid(game):
		game.explorer.set_active(false)
		game.voice.stop()
		game.sound.stop()
		await process_frame
		OS.delay_msec(120)
		await process_frame
		game.queue_free()
		await process_frame
