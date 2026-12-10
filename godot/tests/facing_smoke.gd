extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var errors := 0
var base := "user://facing-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(4)
	game._enter()
	await _frames(4)
	# The Alpha 8 hub hides the lesson station until the opening sunbeams are
	# gathered; walk that real gate before auditing sign facing.
	game.opening.rescue_ready = true
	for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.opening.collect(beam)
	game._set_opening_visibility()
	await _frames(8)
	# Sign facing is judged from the first-person eye.
	if explorer.third_person:
		explorer.toggle_view()
		await _frames(3)

	await _check_station(game.station, "Shape sign")
	var lesson: LessonStation = game.island.lessons[0]
	await _check_station(lesson, "Lesson sign")

	game.queue_free()
	await process_frame
	print("Facing smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _check_station(station: Node3D, label: String) -> void:
	var pads: Array = station.pad_nodes if station is ShapeStation else station.targets
	# Physical lessons have no answer targets. Probe their fixed replay target,
	# so this gate still proves the station itself is aimable while the loose
	# stones are free to bob and turn.
	if station is LessonStation and station.targets.is_empty():
		pads = [station.center_target]
	var fixed: Array[Vector3] = []
	for pad: Node3D in pads:
		fixed.append(pad.global_position)
	var root_yaw := station.rotation.y
	for angle in [0.0, 1.5708, 3.1416, 4.7124]:
		var offset := Vector3(cos(angle) * 6.4, 0.0, sin(angle) * 6.4)
		explorer.position = station.global_position + offset
		await _frames(18)
		_check(is_equal_approx(station.rotation.y, root_yaw), "%s keeps its hitboxes world-stable at angle %.1f" % [label, angle])
		var cards := station.find_children("*", "FaceCamera", true, false)
		_check(not cards.is_empty(), "%s has camera-facing cards at angle %.1f" % [label, angle])
		for card: Node3D in cards:
			var toward := (explorer.camera.global_position - card.global_position).normalized()
			if card.global_position.distance_to(explorer.camera.global_position) > 0.1:
				_check(card.global_basis.z.dot(toward) > 0.92, "%s card faces the player at angle %.1f" % [label, angle])
		for i in pads.size():
			_check(pads[i].global_position.distance_to(fixed[i]) < 0.01, "%s pad %d stays in place at angle %.1f" % [label, i, angle])
	var clear := false
	for radius in [4.0, 5.0, 6.0, 7.0]:
		for step in 16:
			var angle := TAU * step / 16.0
			explorer.position = station.global_position + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
			await _frames(4)
			_aim(pads[0].global_position)
			await _frames(2)
			explorer.aim.force_raycast_update()
			if explorer.aim.get_collider() == pads[0]:
				clear = true
				break
		if clear:
			break
	_check(clear, "%s is zappable from a clear walk-up approach" % label)


func _aim(point: Vector3) -> void:
	var offset := point - explorer.camera.global_position
	explorer.rotation.y = atan2(-offset.x, -offset.z)
	explorer.camera.rotation.x = atan2(offset.y, Vector2(offset.x, offset.z).length())


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
