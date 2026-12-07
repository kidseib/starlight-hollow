extends SceneTree

## Before/after stills for 11.16: Bramble Puff's dell, Snow Puff's warm spot,
## the Peaks pattern row and the Storysong letter sequence. Run windowed with
## `-- before` or `-- after`; the same cameras are used in both worktrees.

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var shot_camera: Camera3D
var out := "build/qa/character-conversion"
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
	game.save_base = "user://character-capture-%d" % Time.get_ticks_usec()
	root.add_child(game)
	explorer = game.explorer
	await _frames(8)
	game._enter()
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	for i in 900:
		if not game.warmup_running and game.warmup_done:
			break
		await physics_frame
	if game.character_beat_previews_built != 1:
		errors += 1
		push_error("The loading veil did not warm both character beats once")
	for clip_id in ["story-grove-bramble-nap", "story-grove-bramble-nap-repeat",
			"story-peaks-warm-inside", "story-peaks-warm-inside-repeat"]:
		if not game.catalog.recordings.has(clip_id):
			errors += 1
			push_error("The loading veil did not decode " + clip_id)
	print("PREWARM: character beats=%d, decoded clips=%d" % [
		game.character_beat_previews_built, game.catalog.recordings.size()])
	game.explorer.set_active(true)
	# A free camera avoids the player collider being pushed out of a hillside
	# (and the first-person body sitting under every wide station shot).
	shot_camera = Camera3D.new()
	shot_camera.fov = 60.0
	root.add_child(shot_camera)
	shot_camera.make_current()

	game._travel("grove")
	await _frames(18)
	_hide_companion()
	await _shot_beat("grove")
	await _shot_friend("grove")

	game._travel("peaks")
	await _frames(18)
	_hide_companion()
	await _shot_beat("peaks")
	await _shot_friend("peaks")
	await _shot_station("peaks-ab", "peaks-pattern")

	game._travel("words")
	await _frames(18)
	_hide_companion()
	await _shot_station("words-cat", "words-letter")

	await _stop()
	print("Character/conversion capture: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _hide_companion() -> void:
	for node in root.find_children("*", "Honey", true, false):
		node.visible = false
		node.set_process(false)


func _shot_beat(zone: String) -> void:
	var beat: Node3D = null
	if is_instance_valid(game.island):
		beat = game.island.get("character_beat") as Node3D
	if after:
		if beat == null:
			errors += 1
			push_error("Missing character beat in " + zone)
			return
		# Photograph the earned state: page, light and changed board are the
		# authored result, not the unread "NAPPING/STOKING" sign.
		beat.target.zap()
		await _frames(8)
		var camera_at: Vector3 = beat.global_position + beat.global_transform.basis.z * 6.2 + beat.global_transform.basis.x * 0.6 + Vector3.UP * 2.0
		_frame_at(camera_at, beat.global_position + Vector3.UP * 0.95, zone + "-beat", 52.0)
		await _frames(7)
		await _capture(zone + "-beat")


func _shot_friend(zone: String) -> void:
	if not is_instance_valid(game.island):
		return
	var friend: Node3D = null
	var friend_id := "Friend3" if zone == "grove" else "Friend0"
	friend = game.island.friends_by_id.get(friend_id) as Node3D
	if friend == null:
		errors += 1
		push_error("Missing resident in " + zone)
		return
	# Frame the resident's corner from the path. The after pass deliberately
	# uses a wider shot so the authored prop and the resident are both in frame.
	var gap := 8.2 if after else 6.4
	_frame_at(friend.global_position + Vector3(0, 2.3, gap), friend.global_position + Vector3.UP * 1.0, zone + "-resident")
	await _frames(7)
	await _capture(zone + "-resident")


func _shot_station(id: String, label: String) -> void:
	var station: LessonStation = null
	for item: LessonStation in game.island.lessons:
		if str(item.definition.get("id", "")) != id:
			continue
		# The Words zone also has a Hollow Word Tree puzzle whose internal id is
		# words-cat; the converted station is the "Word building" one.
		if id == "words-cat" and str(item.definition.get("subject", "")) != "Word building":
			continue
		station = item
		break
	if station == null:
		errors += 1
		push_error("Missing station " + id)
		return
	# Lesson stations are only visible near the player. Keep the player at the
	# approach while the free camera records from its wider, clear angle. Nearby
	# residents are hidden so they do not stand in front of the answer cards.
	for node in root.find_children("*", "StorybookCreature", true, false):
		if node.global_position.distance_to(station.global_position) < 8.0:
			node.visible = false
	if is_instance_valid(game.island):
		for friend in game.island.friends:
			if is_instance_valid(friend):
				friend.visible = false
	explorer.global_position = station.to_global(Vector3(0, 0, 5.0))
	var gap := 7.4 if after else 6.8
	var side := 6.0 if label == "words-letter" else 0.0
	var eye := 3.2 if label == "words-letter" else 2.2
	var target := station.global_position + Vector3.UP * (0.7 if label == "words-letter" else 1.6)
	if label == "words-letter":
		target += Vector3(1.2, 0.1, 0.2)
		gap = 5.0
	_frame_at(station.to_global(Vector3(side, eye, gap)), target, label, 78.0 if label == "words-letter" else 70.0)
	await _frames(7)

	await _capture(label)


func _frame_at(at: Vector3, look: Vector3, _label: String, fov := 70.0) -> void:
	shot_camera.global_position = at
	shot_camera.look_at(look, Vector3.UP)
	shot_camera.fov = fov
	shot_camera.make_current()


func _capture(name: String) -> void:
	var hud_was: bool = game.hud.visible
	var body_was: bool = game.explorer.visible
	game.hud.visible = false
	# The first-person body sits right under the camera and masks the nearest
	# pad in a wide station shot. The camera remains current while hidden.
	game.explorer.visible = false
	shot_camera.make_current()
	await RenderingServer.frame_post_draw
	var path := out.path_join(name + ".png")
	var result := root.get_texture().get_image().save_png(path)
	game.explorer.visible = body_was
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
