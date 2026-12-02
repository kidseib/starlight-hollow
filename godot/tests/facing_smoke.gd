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

	await _check_side(game.station, Vector3(6.2, 0.35, 0.0), "Shape sign")
	await _check_side(game.station, Vector3(-5.4, 0.35, 2.4), "Shape sign")
	var lesson: LessonStation = game.island.lessons[0]
	await _check_side(lesson, Vector3(-5.8, 0.35, 1.0), "Lesson sign")

	game.queue_free()
	await process_frame
	print("Facing smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _check_side(station: Node3D, offset: Vector3, label: String) -> void:
	var player_at: Vector3 = station.to_global(offset)
	explorer.position = player_at
	await _frames(18)
	var look := station.global_position + Vector3.UP * 2.2
	var aim := look - explorer.camera.global_position
	explorer.rotation.y = atan2(-aim.x, -aim.z)
	explorer.camera.rotation.x = atan2(aim.y, Vector2(aim.x, aim.z).length())
	await _frames(6)
	var facing: Vector3 = station.global_transform.basis.z
	var toward: Vector3 = (explorer.global_position - station.global_position).normalized()
	_check(rad_to_deg(facing.angle_to(toward)) < 18.0, "%s turns toward the player from the side" % label)
	var pads: Array = station.pad_nodes if station is ShapeStation else station.targets
	for i in pads.size():
		var pad: Node3D = pads[i]
		_check(explorer.camera.is_position_in_frustum(pad.global_position), "%s pad %d stays visible from the side" % [label, i])
		_aim(pad.global_position)
		await _frames(3)
		explorer.aim.force_raycast_update()
		_check(explorer.aim.get_collider() == pad, "%s pad %d is zappable from the side" % [label, i])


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
