extends "res://tools/qa/qa_base.gd"

## The Meadow pond bridge: the authored model, seen from the trail at a child's
## eye height at 8 m and at 4 m, with one still of the flat plank placeholder
## rebuilt from its old numbers for the before/after pair.
##
## The placeholder is rebuilt by this probe only, from the same 13 planks, two
## rails and ten posts the world used before the authored model, so the pair is
## shot from the same two cameras. Nothing is compared by eye here: the checks
## prove the model node, its seven material surfaces, its span and that no
## plank-sized box mesh is left in the decreed bridge footprint.

const BRIDGE := Vector3(-13.0, -1.36, 7.5)
const EYE := 1.45


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(2.0)
	await _frames(10)

	var bridge := game.get_node_or_null("MeadowWorld/PondBridge")
	if bridge == null:
		# The Meadow world may be reached through the island host; search once.
		bridge = _find_named(root, "PondBridge")
	_check(bridge != null, "The Meadow scene carries the authored PondBridge node")
	if bridge == null:
		return
	var surfaces := 0
	var span := 0.0
	var planks := 0
	for node in bridge.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh:
			surfaces = maxi(surfaces, item.mesh.get_surface_count())
	var bounds := AABB()
	var first := true
	for node in bridge.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null:
			continue
		var box := item.global_transform * item.mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	span = bounds.size.x
	print("BRIDGE node=%s surfaces=%d span=%.2f at=%s" % [bridge.name, surfaces, span, str(bridge.global_position.round())])
	_check(surfaces >= 7, "The model keeps all seven material surfaces (%d)" % surfaces)
	_check(span > 8.0, "The bridge spans the old 8.2 m deck footprint (%.2f m)" % span)

	# No plank from the old deck remains in the world scene.
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.is_ancestor_of(game):
			continue
		var mesh := item.mesh as BoxMesh
		if mesh == null:
			continue
		if mesh.size.is_equal_approx(Vector3(0.58, 0.14, 4.6)):
			planks += 1
	_check(planks == 0, "No placeholder plank is left in the scene (%d found)" % planks)
	var legacy := _build_legacy_deck()

	# Before: the placeholder rebuilt at the same spot, from the old numbers.
	var world := _find_named(root, "MeadowWorld") as MeadowWorld
	var eye8 := Vector3(BRIDGE.x, 0.0, BRIDGE.z + 7.6)
	var eye4 := Vector3(BRIDGE.x, 0.0, BRIDGE.z + 3.6)
	if world:
		eye8.y = world.height_at(eye8.x, eye8.z) + EYE
		eye4.y = world.height_at(eye4.x, eye4.z) + EYE
	print("BRIDGE eye8=%s eye4=%s" % [str(eye8.round()), str(eye4.round())])
	await _capture_from(eye8, BRIDGE + Vector3(0, 0.5, 0), "bridge-00-before-8m")
	legacy.queue_free()
	await _frames(4)
	# After: the authored bridge, the same two cameras.
	await _capture_from(eye8, BRIDGE + Vector3(0, 0.5, 0), "bridge-01-after-8m")
	await _capture_from(eye4, BRIDGE + Vector3(0, 0.3, 0), "bridge-01-after-4m")
	# A closer three-quarter view for the shape itself.
	var eye3 := Vector3(BRIDGE.x + 4.6, 0.0, BRIDGE.z + 4.6)
	if world:
		eye3.y = world.height_at(eye3.x, eye3.z) + EYE + 0.2
	await _capture_from(eye3, BRIDGE + Vector3(0, 0.2, 0), "bridge-02-after-three-quarter")


## A still from a camera at the trail side, at the player's lens, then back to
## the player camera.
func _capture_from(at: Vector3, look_at: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = at
	cam.look_at(look_at, Vector3.UP)
	cam.make_current()
	await _frames(4)
	await _capture(name)
	cam.queue_free()
	if game.explorer.camera:
		game.explorer.camera.make_current()
	await _frames(2)


func _find_named(root: Node, wanted: String) -> Node:
	if root.name == wanted:
		return root
	for child in root.get_children():
		var hit := _find_named(child, wanted)
		if hit:
			return hit
	return null


## The placeholder, exactly as the world built it before this pass: 13 planks,
## two straight rails and ten square posts. QA only.
func _build_legacy_deck() -> Node3D:
	var root := Node3D.new()
	root.name = "LegacyPondDeck"
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("#8f5c3e")
	wood.roughness = 0.9
	for i in 13:
		var plank := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.58, 0.14, 4.6)
		plank.mesh = box
		plank.material_override = wood
		plank.position = Vector3(-22.0 + i * 0.62, -1.34, 8.0)
		root.add_child(plank)
	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var rail_box := BoxMesh.new()
		rail_box.size = Vector3(8.0, 0.16, 0.16)
		rail.mesh = rail_box
		rail.material_override = wood
		rail.position = Vector3(-18.2, -0.62, 8.0 + side * 1.85)
		root.add_child(rail)
		for i in 5:
			var post := MeshInstance3D.new()
			var post_box := BoxMesh.new()
			post_box.size = Vector3(0.18, 1.25, 0.18)
			post.mesh = post_box
			post.material_override = wood
			post.position = Vector3(-22.0 + i * 1.9, -1.10, 8.0 + side * 1.85)
			root.add_child(post)
	game.add_child(root)
	return root
