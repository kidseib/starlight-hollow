extends SceneTree

const MEADOW := preload("res://world/meadow.tscn")

var errors := 0
var meadow: Node3D
var explorer: Explorer
var station: ShapeStation


func _initialize() -> void:
	# This test reads the live HUD settings; isolate them so a previous Comfort
	# choice (caption size, remap) cannot fail an unrelated narration check.
	StoragePaths.configure_test_root("user://slice-smoke-settings-%d" % Time.get_ticks_usec())
	call_deferred("_run")


func _run() -> void:
	meadow = MEADOW.instantiate()
	meadow.save_base = "user://slice-smoke-%d" % Time.get_ticks_usec()
	root.add_child(meadow)
	explorer = meadow.get_node("Explorer")
	station = meadow.get_node("ShapeStation")
	await _frames(3)
	_check(not explorer.active, "Start screen holds movement")
	await _capture("title")
	_key(KEY_ENTER, true)
	await _frames(2)
	_key(KEY_ENTER, false)
	_check(explorer.active and meadow.get_node("Explorer/Voice").playing, "Enter starts and plays the recorded tutorial")
	var spawn := explorer.position
	_key(KEY_W, true)
	await _frames(98)
	_key(KEY_W, false)
	_check(explorer.position.distance_to(spawn) > 6, "Keyboard walks over imported terrain")
	_check(explorer.is_on_floor(), "Imported terrain has functioning floor collision")
	# The first-adventure sunbeams wake the optional shape sign.
	meadow.opening.rescue_ready = true
	for beam in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		meadow.opening.collect(beam)
	await _frames(3)
	# 406: a non-story line no longer cuts a playing story line inside the
	# armed opening arc. Enter starts the opening story lines, so let them
	# finish before testing the shape station's prompt and hints below. Same
	# intent and checks; wait-only.
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline and (meadow.voice.playing or not meadow.line_queue.is_empty() or not meadow.queued_recording.is_empty()):
		await process_frame
	await _frames(2)
	explorer.position = station.to_global(Vector3(0.0, 0.35, 4.0))
	await _frames(20)
	_check(station.prompted, "Approach plays the shape lesson")
	await process_frame
	var hud: Control = meadow.get_node("Screen/HUD")
	_check(hud.caption_card.visible and hud.caption_card.size.y <= 100.0, "Narration caption fits its lower-screen panel")
	await _capture("lesson")
	var screen_centers: Array[Vector2] = []
	for pad in station.pad_nodes:
		var point := explorer.camera.unproject_position(pad.global_position)
		var ray := PhysicsRayQueryParameters3D.create(explorer.camera.global_position, pad.global_position, 2)
		var hit := explorer.camera.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.get("collider") != pad:
			print("DBG slice pad hit=", hit.get("collider"), " pad=", pad, " camera=", explorer.camera.global_position, " point=", hit.get("position"))
		_check(hit.get("collider") == pad, "Answer tile is visible and targetable from the approach")
		screen_centers.append(point)
	for i in screen_centers.size():
		for j in range(i + 1, screen_centers.size()):
			_check(screen_centers[i].distance_to(screen_centers[j]) > 40.0, "Answer tiles do not overlap on screen")
	_point_at(station.pads[1].global_position)
	await _zap_key()
	_check(station.misses == 1 and not station.solved, "Circle registers a loss-free miss through aim and zap")
	await _zap_key()
	_check(station.misses == 2 and meadow.get_node("Explorer/Voice").stream == station.lesson.hint, "Second miss plays triangle hint")
	_point_at(station.pads[0].global_position)
	await _frames(3)
	var spots := explorer.controls()
	_touch(3, spots.move + Vector2(30, 0), true)
	await _frames(2)
	var thumb_active := explorer.thumb.x > 0.2
	_touch(4, spots.zap, true)
	await _frames(3)
	_touch(4, spots.zap, false)
	_touch(3, spots.move, false)
	await _frames(2)
	_check(thumb_active and explorer.thumb == Vector2.ZERO and station.solved, "Touch can move and zap concurrently, then releases movement")
	_check(meadow.get_node("Screen/HUD").complete, "Solved state is reflected in the HUD")
	await _capture("solved")
	var look_from := root.get_visible_rect().size * Vector2(0.71, 0.44)
	_touch(6, look_from, true)
	var yaw := explorer.rotation.y
	var drag := InputEventScreenDrag.new()
	drag.index = 6
	drag.position = look_from + Vector2(40, 0)
	drag.relative = Vector2(40, 0)
	root.push_input(drag, true)
	_touch(6, drag.position, false)
	_check(absf(explorer.rotation.y - yaw) > 0.15 and explorer.look_finger == -1, "Touch drag turns the camera and releases look")
	_touch(5, spots.pause, true)
	await _frames(2)
	_touch(5, spots.pause, false)
	_check(not explorer.active, "Touch pauses")
	_key(KEY_ESCAPE, true)
	await _frames(2)
	_key(KEY_ESCAPE, false)
	_check(explorer.active, "Escape resumes")
	explorer.position.y = -22.0
	await _frames(3)
	_check(explorer.position.distance_to(spawn) < 1.0 and station.solved, "Fall recovery preserves progress")
	meadow.get_node("Explorer/Voice").stop()
	await create_timer(0.12).timeout
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [meadow.save_base, slot])
	meadow.sound.stop()
	OS.delay_msec(75)
	meadow.queue_free()
	StoragePaths.clear_test_root()
	await process_frame
	print("Slice smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _point_at(target: Vector3) -> void:
	# look_pitch is the state the look input sets; the chase camera rewrites the
	# child rotation every frame, so only look_pitch aims both views.
	var eye: Vector3 = explorer.camera.global_position
	if explorer.third_person:
		eye = explorer.global_position + Vector3(0, 1.45, 0)
	var offset := target - eye
	explorer.rotation.y = atan2(-offset.x, -offset.z)
	explorer.look_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())
	explorer.camera.rotation.x = explorer.look_pitch


func _zap_key() -> void:
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(2)


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _touch(index: int, pos: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = pos
	event.pressed = down
	root.push_input(event, true)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _capture(name: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(args[0].path_join(name + ".png"))
	_check(result == OK, "Saved %s screenshot" % name)


func _check(condition: bool, description: String) -> void:
	if not condition:
		errors += 1
		push_error(description)
	else:
		print("PASS: ", description)
