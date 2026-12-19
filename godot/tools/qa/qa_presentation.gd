extends "res://tools/qa/qa_base.gd"
## Arrival composition and close views of the original Honey meshes.


func _scenario() -> void:
	await _skip_cinematic()
	await _frames(14)
	# 441: the Sun Gate is the Meadow's one arrival gate; the old welcome arch is retired.
	_check(game.world.has_node("MeadowSunGate") and game.world.find_child("star_tree_alpha8", true, false) != null, "Meadow shows its one arrival gate (Sun Gate) and the Star Tree")
	await _capture("01-meadow-arrival")
	_unlock_all()
	_cross_arch("grove")
	await _frames(30)
	var honey: Honey = game.island.honey
	_check(is_instance_valid(honey.body) and honey.body.mesh.get_surface_count() >= 2, "Honey uses the sculpted body with integrated bands")
	_check(honey.wing_left_root.has_node("LeftUpper") and honey.wing_right_root.has_node("RightUpper"), "The sculpted wing lobes remain independently articulated")
	honey.react("curious", 2.8)
	await _frames(13)
	honey.set_process(false)
	explorer.set_active(false)
	var forward := honey.global_basis.z.normalized()
	var side := honey.global_basis.x.normalized()
	explorer.position = honey.global_position + forward * 2.03 - Vector3.UP * 1.50
	_aim_at(honey.global_position + Vector3.UP * 0.18)
	await _frames(8)
	await _capture("02-honey-face")
	explorer.position = honey.global_position + forward * 1.32 + side * 1.46 - Vector3.UP * 1.48
	_aim_at(honey.global_position + Vector3.UP * 0.12)
	await _frames(8)
	await _capture("03-honey-wings-and-cloth")
