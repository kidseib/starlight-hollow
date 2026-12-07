extends "res://tools/qa/qa_base.gd"

## W-09 after-stills: the Lantern Hollow moon observatory and the repeated
## authored portal arch, framed from a child's eye height on the path.

var _pending_camera: Camera3D


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()
	game.progress.wishes = 1
	game.island.unlock_hollow()
	await _frames(6)

	# The Meadow arch is the first repeated portal a child meets.
	var meadow_arch: Node3D = null
	for portal: Node3D in game.island.portals:
		if portal.get_meta("destination") == "grove":
			meadow_arch = portal
			break
	if meadow_arch != null:
		_frame(meadow_arch.global_position + Vector3.UP * 2.55, 8.2)
		await _frames(8)
		await _capture("meadow-arch")


	game._travel("hollow")
	await _frames(26)
	_check(game.island.id == "hollow", "Reached Lantern Hollow")
	if is_instance_valid(game.island.landmark):
		_frame(game.island.landmark.global_position + Vector3.UP * 2.35, 8.0, Vector3(0.5, 0, 1))
		await _frames(10)
		await _capture("hollow-moon")
		# A low angle from the path sells the ring and the plinth.
		_frame(game.island.landmark.global_position + Vector3.UP * 2.0, 5.4, Vector3(0.25, 0, 1))
		await _frames(8)
		await _capture("hollow-moon-close")
		if is_instance_valid(game.island.portals[0] if not game.island.portals.is_empty() else null):
			_frame(game.island.portals[0].global_position + Vector3.UP * 2.4, 7.2)
			await _frames(8)
			await _capture("hollow-arch")


func _frame(target: Vector3, distance: float, facing := Vector3(0.45, 0.0, 1.0)) -> void:
	var camera := Camera3D.new()
	camera.fov = 62.0
	root.add_child(camera)
	var direction := facing
	direction.y = 0.0
	if direction.length_squared() < 0.01:
		direction = Vector3(0.45, 0.0, 1.0)
	direction = direction.normalized()
	var from := target + direction * distance + Vector3(0, 0.95, 0)
	camera.global_position = from
	camera.look_at(target)
	camera.current = true
	_pending_camera = camera
