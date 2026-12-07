extends SceneTree

## Before/after evidence for the 11.15 Falls and Cove lift. Frames the two
## learning rows, the two hero landmarks and the two character corners from the
## same cameras before and after the slice. Run windowed, not headless.

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var out := "build/qa/zone-lift"
var after := false
var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		out = args[0]
	if args.size() > 1 and args[1] == "after":
		after = true
	DirAccess.make_dir_recursive_absolute(out)
	game = GAME.instantiate()
	game.save_base = "user://zone-lift-%d" % Time.get_ticks_usec()
	root.add_child(game)
	explorer = game.explorer
	await _frames(8)
	game._enter()
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	# The real first run raises the black loading veil while it warms every
	# first-view prop. Wait for that handoff instead of photographing the veil.
	for i in 900:
		if not game.warmup_running and game.warmup_done:
			break
		await physics_frame
	if is_instance_valid(game.explorer):
		game.explorer.set_active(true)
	await _frames(12)
	if after:
		# A return visit, not a star earned during this load: this is the same
		# gate IslandRuntime uses to build the post-star keepsake.
		game.progress.stars["falls"] = true
		game.progress.stars["cove"] = true
		# Stars imply the visit is complete, including the shard pickup. Without
		# this the uncollected shard shrine sits in front of the return prop and
		# reads as if the keepsake were inside it.
		game.progress.shards["moon"] = true
		game.progress.shards["shell"] = true
	for zone in ["falls", "cove"]:
		game._travel(zone)
		await _frames(18)
		if is_instance_valid(game.explorer):
			game.explorer.set_active(true)
		await _shot_row(zone)
		await _shot_landmark(zone)
		await _shot_character(zone)
		if after:
			await _shot_keepsake(zone)
	await _stop()
	print("Zone lift capture: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _shot_row(zone: String) -> void:
	var id := "falls-count" if zone == "falls" else "cove-count"
	var station := _lesson(id)
	if station == null:
		errors += 1
		push_error("Missing " + id)
		return
	# A converted row puts its loose stones on a 4.8 m ring; a 6 m camera is
	# inside that ring and hides two stones behind the viewer. Pull back on the
	# after pass so the physical layout is readable.
	var gap := 9.4 if after else 6.0
	var at := station.to_global(Vector3(0, 0, gap))
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim(station.global_position + Vector3.UP * 2.30)
	await _frames(6)
	await _capture("%s-row" % zone)


func _shot_landmark(zone: String) -> void:
	var landmark: Node3D = game.island.landmark
	var at := landmark.global_position + Vector3(0, 0, 10.5)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim(landmark.global_position + Vector3.UP * 2.6)
	await _frames(6)
	await _capture("%s-landmark" % zone)


func _shot_character(zone: String) -> void:
	var node: Node3D = game.island.wick_bench if zone == "falls" else game.island.beachcomber
	if after:
		node = game.island.inventor if zone == "falls" else game.island.beachcomber
	if node == null:
		errors += 1
		push_error("Missing character in " + zone)
		return
	var at := node.global_position + Vector3(0, 0, 5.4 if after else 4.6)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim(node.global_position + Vector3.UP * (1.25 if after else 0.85))
	await _frames(6)
	await _capture("%s-character" % zone)


func _shot_keepsake(zone: String) -> void:
	var keepsake: Node3D = game.island.keepsake
	if keepsake == null:
		errors += 1
		push_error("Missing post-star keepsake in " + zone)
		return
	var at := keepsake.global_position + Vector3(0, 0, 7.2)
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.08, at.z)
	explorer.camera.make_current()
	_aim(keepsake.global_position + Vector3.UP * 1.45)
	await _frames(6)
	await _capture("%s-keepsake" % zone)


func _lesson(id: String) -> LessonStation:
	for item: LessonStation in game.island.lessons:
		if str(item.definition.get("id", "")) == id:
			return item
	return null


func _aim(point: Vector3) -> void:
	var offset := point - explorer.camera.global_position
	explorer.rotation.y = atan2(-offset.x, -offset.z)
	explorer.camera.rotation.x = atan2(offset.y, Vector2(offset.x, offset.z).length())


func _capture(name: String) -> void:
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await RenderingServer.frame_post_draw
	var path := out.path_join(name + ".png")
	var result := root.get_texture().get_image().save_png(path)
	game.hud.visible = hud_was
	game.hud.queue_redraw()
	if result != OK:
		errors += 1
		push_error("Could not save " + path)
	else:
		print("CAPTURE: ", path)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _stop() -> void:
	if is_instance_valid(game):
		game.explorer.set_active(false)
		game.voice.stop()
		game.sound.stop()
		await process_frame
		OS.delay_msec(100)
		await process_frame
		game.queue_free()
		await process_frame
