extends SceneTree

## Native capture for the 11.0 First Spark. Run it windowed through qa.ps1
## -Scenario so the real renderer and shipped glyph atlas are used.

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var out := "build/qa/first-spark"
var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	game = GAME.instantiate()
	game.save_base = "user://first-spark-%d" % Time.get_ticks_usec()
	root.add_child(game)
	explorer = game.explorer
	await _frames(6)
	game._enter()
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _frames(8)

	var sapling: Node3D = game.opening.spark_sapling
	var spark: Node3D = game.opening.spark
	if not is_instance_valid(sapling) or not is_instance_valid(spark):
		errors += 1
		push_error("First Spark is missing")
	else:
		explorer.position = sapling.global_position + Vector3(3.4, 0.0, 5.2)
		_aim(spark.global_position)
		await _frames(240)
		await _capture("first-spark")
		if is_instance_valid(game.opening.spark_target):
			game.opening.spark_target.zap()
			await _frames(28)
			await _capture("first-spark-freed")
		else:
			errors += 1
			push_error("First Spark has no zap target")

	await _stop()
	print("First Spark capture: %d failure(s)" % errors)
	quit(1 if errors else 0)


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
