extends "res://tools/qa/qa_base.gd"

## Playtest evidence for held-tool proportions. The tester reported that the
## Starbolt's size compared with the Leafwhisk was wrong. This capture shows
## each tool in first person from the same clear patch of path, then both models
## at their authored world scale in one shot so the ratio can be judged against
## the grass, the props and the companion instead of a feeling.

const BLASTER_SCALE := Vector3(0.48, 0.48, 0.48)
const WHISK_SCALE := Vector3.ONE


func _scenario() -> void:
	# The cold open hands control over in its own time; wait for the real handoff
	# instead of photographing the tail of the cinematic with a stowed tool.
	for i in 3000:
		if explorer.active and game.entered and not game.warmup_running:
			break
		await physics_frame
	await _skip_cinematic()
	await _frames(6)
	_check(explorer.active and game.entered and not game.warmup_running, "The child is in control after the covered warmup")
	_check(root.get_camera_3d() == explorer.camera, "The player camera is current after the warmup")
	# Open ground on the path, clear of the Star Tree trunk and benches.
	var spot := Vector3(0.0, game._ground_at(0.0, 24.0) + 0.08, 24.0)
	explorer.global_position = spot
	explorer.rotation.y = 0.0
	explorer.camera.make_current()
	_aim_at(Vector3(0, 3.2, 0))
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _frames(10)
	_check(explorer.blaster.visible and not explorer.whisk.visible, "The Starbolt is held")
	var blaster_box := _model_bounds(explorer.blaster)
	_diag(explorer.blaster)
	await _capture("proportions-01-starbolt-held")

	await _tap(KEY_Q)
	await _frames(6)
	_check(explorer.using_whisk and explorer.whisk.visible and not explorer.blaster.visible, "The Leafwhisk is held")
	var whisk_box := _model_bounds(explorer.whisk)
	_diag(explorer.whisk)
	await _capture("proportions-02-leafwhisk-held")
	await _tap(KEY_Q)
	await _frames(4)

	# Both models as the child would meet them in the world: authored scale,
	# standing on the grass, photographed from a fixed side camera.
	var centre := Vector3(spot.x + 1.0, game._ground_at(spot.x + 1.0, spot.z - 4.0) + 0.6, spot.z - 4.0)
	var left := _stand_in("res://assets/models/blaster.glb", centre + Vector3(-0.65, -0.1, 0), BLASTER_SCALE)
	var right := _stand_in("res://assets/models/leafwhisk.glb", centre + Vector3(0.75, -0.1, 0), WHISK_SCALE)
	var honey_box := AABB()
	if is_instance_valid(game.island.honey):
		honey_box = _model_bounds(game.island.honey)
	await _frames(4)
	_note("blaster held size=%s" % [blaster_box.size])
	_note("whisk held size=%s" % [whisk_box.size])
	_note("blaster authored size=%s scale=%s" % [_authored_size(left), BLASTER_SCALE])
	_note("whisk authored size=%s scale=%s" % [_authored_size(right), WHISK_SCALE])
	_note("Honey size=%s" % [honey_box.size])
	var camera := Camera3D.new()
	camera.fov = 55.0
	game.add_child(camera)
	camera.global_position = centre + Vector3(0, 1.15, 3.4)
	camera.look_at(centre + Vector3(0, -0.15, 0), Vector3.UP)
	camera.current = true
	await _frames(6)
	await _capture("proportions-03-both-at-world-scale")
	game.hud.visible = hud_was
	game.hud.queue_redraw()


func _diag(root: Node3D) -> void:
	var camera: Camera3D = root.get_viewport().get_camera_3d()
	_note("DIAG %s in_tree=%s visible=%s camera=%s warmup_running=%s done=%s entered=%s" % [root.name, root.is_visible_in_tree(), root.visible, camera.name if camera else "none", str(game.warmup_running), str(game.warmup_done), str(game.entered)])
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var screen: Vector2 = camera.unproject_position(mesh.global_position) if camera else Vector2.ZERO
		_note("DIAG   %s visible=%s in_tree=%s at=%s screen=%s size=%s" % [mesh.name, mesh.visible, mesh.is_visible_in_tree(), str(mesh.global_position), str(screen), str(mesh.get_aabb().size)])


func _model_bounds(root: Node3D) -> AABB:
	var total := AABB()
	var first := true
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var box: AABB = mesh.global_transform * mesh.get_aabb()
		total = box if first else total.merge(box)
		first = false
	return total


func _authored_size(root: Node3D) -> Vector3:
	var total := AABB()
	var first := true
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var box: AABB = mesh.get_aabb()
		total = box if first else total.merge(box)
		first = false
	return total.size


func _stand_in(path: String, at: Vector3, scale_by: Vector3) -> Node3D:
	var packed: PackedScene = load(path)
	var node := packed.instantiate()
	node.scale = scale_by
	game.island.add_child(node)
	node.global_position = at
	return node
