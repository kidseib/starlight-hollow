extends "res://tools/qa/qa_base.gd"

## Piece 611 scratch capture: stills of the rebuilt WindPerch from the walk
## path and the pads. Windowed D3D12 1280x720, HUD hidden, one free camera per
## shot. Evidence only; not guarded, not in the suite.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_611_stills.gd -- <out dir>


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	print("V611_ENV adapter=%s api=%s window=%s renderer=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))])
	if not await _go("falls"):
		print("V611_FAIL zone=falls")
		_complete()
		return
	await _seconds(1.2)
	var island = game.island
	var wp: Node3D = island.wind_perch
	if wp == null:
		print("V611_FAIL node=WindPerch")
		_complete()
		return
	var g: float = wp.position.y
	var tree: Node = game.get_tree().current_scene if game.get_tree().current_scene != null else game
	# [name, camera eye, look target]
	var shots := [
		["611-arrival-path", Vector3(0.4, g + 1.75, 32.4), Vector3(14.0, g + 3.2, 24.0)],
		["611-walk-path", Vector3(3.2, g + 1.65, 29.2), Vector3(14.0, g + 3.0, 24.0)],
		["611-walk-path-perch", Vector3(8.4, g + 1.55, 27.6), Vector3(14.0, g + 3.0, 24.0)],
		["611-shelf-pad", Vector3(6.2, g + 1.75, 25.4), Vector3(14.0, g + 3.4, 24.0)],
		["611-ledge-shelf", Vector3(1.9, g + 2.0, 26.4), Vector3(14.0, g + 3.4, 24.0)],
		["611-pad-south", Vector3(9.2, g + 1.85, 28.4), Vector3(14.0, g + 3.6, 24.0)],
		["611-pad-north", Vector3(7.0, g + 1.75, 20.2), Vector3(14.0, g + 3.4, 24.0)],
		["611-cap", Vector3(10.2, g + 8.4, 27.8), Vector3(14.0, g + 5.6, 24.0)],
	]
	for s: Array in shots:
		await _shot(tree, s[1], s[2], String(s[0]))
	print("V611_DONE")
	_complete()


func _shot(tree: Node, eye: Vector3, target: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.make_current()
	await _frames(6)
	await _capture(name)
	print("V611_STILL %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f)" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z])
	cam.queue_free()
	await _frames(1)
