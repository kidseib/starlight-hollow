# Native visual evidence for Alpha 11.2's first find: the Meadow Moon Kettle.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _boot()
	await _skip_cinematic()
	game.island.hour.apply_hour("night", false)
	await _frames(4)
	var kettle := game.island.secrets.get("meadow-kettle") as Node3D
	_check(kettle != null and kettle.visible, "The Moon Kettle is visible at night")
	if kettle != null:
		explorer.global_position = kettle.global_position + Vector3(2.4, 0, 2.4)
		# The title/intro camera can still be the current camera after a quick
		# Play click; this shot is about the player's own view.
		explorer.camera.make_current()
		_aim_at(kettle.global_position + Vector3(0, 0.25, 0))
		# Hold the still before proximity turns the kettle into a discovery.
		game.island.set_process(false)
		await _frames(3)
		var ray := PhysicsRayQueryParameters3D.create(kettle.global_position + Vector3.UP * 8.0, kettle.global_position + Vector3.DOWN * 8.0)
		ray.collision_mask = 1
		var hit := explorer.get_world_3d().direct_space_state.intersect_ray(ray)
		print("KETTLE at=%s ground=%s player=%s camera=%s visible=%s screen=%s pitch=%.3f children=%d" % [
			kettle.global_position, hit.get("position", Vector3.ZERO), explorer.global_position, explorer.camera.global_position,
			str(kettle.is_visible_in_tree()), explorer.camera.unproject_position(kettle.global_position),
			explorer.camera.rotation.x, kettle.get_child_count(),
		])
		await _capture("meadow-moon-kettle")
	await _shutdown()
