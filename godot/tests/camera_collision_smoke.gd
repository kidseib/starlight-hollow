extends SceneTree

## The camera is first-person, so a tight doorway must not leave the eye inside
## the prop. A sphere probe pushes it out; when the prop is removed it eases
## back to the authored eye height.

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var errors := 0
var base := "user://camera-collision-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(5)
	game._begin_play()
	await _frames(12)
	# This gate is about the first-person eye against a doorway.
	if game.explorer.active and game.explorer.third_person:
		game.explorer.toggle_view()
		await _frames(3)

	var camera := explorer.camera
	_check(explorer.camera_push.length() < 0.08, "The camera starts at the authored eye height")

	# A solid block overlapping the right side of the eye sphere. Its near face
	# is exactly at the eye, which is the doorway/observatory clipping case.
	var solid := StaticBody3D.new()
	solid.name = "CameraCollisionProbe"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.6, 0.6, 0.6)
	shape.shape = box
	solid.add_child(shape)
	# Parented to the world (not the explorer) so the physics server sees a
	# normal static body at the eye, exactly like a wall or telescope prop.
	game.add_child(solid)
	solid.global_position = camera.global_position + Vector3(0.3, 0.0, 0.0)
	# Keep the test prop out of the player body so the only thing being measured
	# is the camera probe, while the solid stays visible to that probe.
	explorer.add_collision_exception_with(solid)
	await _frames(8)
	var pushed := camera.global_position
	_check(pushed.distance_to(solid.global_position) >= 0.30,
		"The eye is pushed out of a solid at camera height (%.2f m from centre)" % pushed.distance_to(solid.global_position))
	_check(explorer.camera_push.length() >= 0.08,
		"The collision leaves a measurable safe offset (%.2f m)" % explorer.camera_push.length())

	solid.queue_free()
	await _frames(40)
	_check(explorer.camera_push.length() < 0.06,
		"The camera returns to the authored eye height when the solid clears (%.2f m offset)" % explorer.camera_push.length())
	_check(camera.position.distance_to(Vector3(0, 1.42, 0)) < 0.09,
		"Returned camera is at eye height, not left displaced")

	game.queue_free()
	await process_frame
	print("Camera collision smoke: %d failure(s)" % errors)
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
