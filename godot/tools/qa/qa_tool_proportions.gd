extends "res://tools/qa/qa_base.gd"

## Playtest evidence for held-tool proportions. Each tool is held in the same
## camera and spot, its projected share of screen height is printed from the
## geometry that actually draws, and the stills include one frame with both
## models at authored scale so the pair can be judged together.

const TAN_HALF_FOV := 0.7002075


func _scenario() -> void:
	for i in 3000:
		if explorer.active and game.entered and not game.warmup_running:
			break
		await physics_frame
	await _skip_cinematic()
	await _frames(6)
	_check(explorer.active and game.entered and not game.warmup_running, "The child is in control after the covered warmup")
	_check(root.get_camera_3d() == explorer.camera, "The player camera is current after the warmup")
	var spot := Vector3(0.0, game._ground_at(0.0, 24.0) + 0.08, 24.0)
	explorer.global_position = spot
	explorer.rotation.y = 0.0
	explorer.camera.make_current()
	_aim_at(Vector3(0, 3.2, 0))
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _frames(10)
	_check(explorer.blaster.visible and not explorer.whisk.visible, "The Starbolt is held")
	_report("Starbolt", explorer.blaster)
	await _capture("proportions-01-starbolt-held")
	await _tap(KEY_Q)
	await _frames(6)
	_check(explorer.using_whisk and explorer.whisk.visible and not explorer.blaster.visible, "The Leafwhisk is held")
	_report("Leafwhisk", explorer.whisk)
	await _capture("proportions-02-leafwhisk-held")
	await _tap(KEY_Q)
	await _frames(4)

	# Both models at the scale the scene uses, on open grass in one frame.
	var centre := Vector3(spot.x + 1.0, game._ground_at(spot.x + 1.0, spot.z - 4.0) + 0.55, spot.z - 4.0)
	var blaster_copy := _stand_in("res://assets/models/blaster.glb", centre + Vector3(-0.62, -0.1, 0), explorer.blaster.scale)
	var whisk_copy := _stand_in("res://assets/models/leafwhisk.glb", centre + Vector3(0.72, -0.1, 0), explorer.whisk.scale)
	await _frames(4)
	_note("Starbolt staged size=%s  Leafwhisk staged size=%s" % [_bounds(blaster_copy, true).size, _bounds(whisk_copy, true).size])
	# The held copies belong to the player camera behind this one; stow them so
	# the staged frame shows only the two world-scale models.
	explorer.blaster.visible = false
	explorer.whisk.visible = false
	var camera := Camera3D.new()
	camera.fov = 55.0
	game.add_child(camera)
	camera.global_position = centre + Vector3(0, 0.55, 1.7)
	camera.look_at(centre + Vector3(0, -0.1, 0), Vector3.UP)
	camera.current = true
	await _frames(6)
	await _capture("proportions-03-both-together")
	camera.queue_free()
	explorer.blaster.visible = true
	game.hud.visible = hud_was
	game.hud.queue_redraw()


## Print the drawn size, the scale the scene uses and the projected share of
## screen height at the tool's distance from the eye. Meshes with a fully
## transparent material are excluded: the Leafwhisk GLB carries one that never
## draws but is 2.2 m tall.
func _report(label: String, root: Node3D) -> void:
	var authored := _bounds(root, false).size
	var held := _bounds(root, true).size
	var distance := -root.position.z
	var share := held.y / (2.0 * distance * TAN_HALF_FOV)
	_note("%s authored=%s held=%s scene_scale=%s distance=%.2f projected_height=%.0f%%" % [
		label, str(authored), str(held), str(root.scale), distance, round(share * 100.0)])


func _bounds(root: Node3D, global: bool) -> AABB:
	var total := AABB()
	var first := true
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if not _draws(mesh):
			continue
		var box: AABB = mesh.global_transform * mesh.get_aabb() if global else mesh.get_aabb()
		total = box if first else total.merge(box)
		first = false
	return total


func _draws(mesh: MeshInstance3D) -> bool:
	for i in mesh.mesh.get_surface_count():
		var material := mesh.mesh.surface_get_material(i) as StandardMaterial3D
		if material != null and material.albedo_color.a <= 0.001:
			return false
	return true


func _stand_in(path: String, at: Vector3, scale_by: Vector3) -> Node3D:
	var node := (load(path) as PackedScene).instantiate()
	node.scale = scale_by
	game.island.add_child(node)
	node.global_position = at
	return node
