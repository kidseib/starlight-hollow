extends "res://tools/qa/qa_base.gd"

## The pond bank walking line: the child's own route along path 4 from the
## Meadow trail to the water, one still every metre at eye height, plus the
## 12 m / 8 m / 4 m pair the landmark bar asks for.
##
## Eye height is GROUND + 1.45 m (the Explorer's camera height). The stills are
## shot from the walking line itself, not from a free camera, so a bank tree in
## the way is a real blockage and not a composition choice.
##
## STARLIGHT_QA_BRIDGE_OLD=1 shoots the same cameras against the old plank deck
## and the unthinned bank, so the before/after pair shares its viewpoint.

const BRIDGE := Vector3(-13.0, -1.36, 7.5)
const EYE := 1.45
## Path 4 samples, from the trail bend toward the water.
const LINE := [
	Vector3(-4.6, 0, 16.0), Vector3(-5.6, 0, 15.0), Vector3(-6.6, 0, 13.9),
	Vector3(-7.6, 0, 12.9), Vector3(-8.6, 0, 11.8), Vector3(-9.6, 0, 10.8),
	Vector3(-10.6, 0, 9.8), Vector3(-11.6, 0, 8.7), Vector3(-12.6, 0, 7.7),
	Vector3(-13.6, 0, 6.7), Vector3(-14.6, 0, 5.6),
]


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(2.0)
	await _frames(10)
	var found := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		print("LINE no MeadowWorld")
		return
	var old := OS.get_environment("STARLIGHT_QA_BRIDGE_OLD") == "1"
	if old:
		_build_legacy_deck()
	# Draw calls of the frame before the walk: the cost baseline.
	await _frames(3)
	var base_calls := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	print("LINE eye_height=%.2f mode=%s base_calls=%d" % [EYE, "old" if old else "new", base_calls])
	var prefix := "walk-old" if old else "walk-new"
	for i in LINE.size():
		var at: Vector3 = LINE[i]
		var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
		var dist := Vector2(eye.x - BRIDGE.x, eye.z - BRIDGE.z).length()
		await _capture_from(eye, BRIDGE + Vector3(0, 0.55, 0), "%s-%02d-%.0fm" % [prefix, i, dist])
		if i % 3 == 0:
			var calls := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			print("LINE %d at=%s dist=%.1f calls=%d" % [i, str(eye.round()), dist, calls])
	# The three bar distances, aimed at the deck, from the same line.
	# Distances are measured from the near deck end along the walking line.
	var along := Vector2(0.625, 0.781)
	var bar := [12.0, 8.0, 4.0]
	for d in bar:
		var step := 4.2 + float(d)
		var at := Vector3(BRIDGE.x + along.x * step, 0, BRIDGE.z + along.y * step)
		var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
		await _capture_from(eye, BRIDGE + Vector3(0, 0.55, 0), "%s-bar-%02dm" % [prefix, int(d)])
	print("LINE done")


func _find_named(node: Node, wanted: String) -> Node:
	if node.name == wanted:
		return node
	for child in node.get_children():
		var hit := _find_named(child, wanted)
		if hit:
			return hit
	return null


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


## The placeholder, exactly as it was built before this pass (13 planks, two
## rails, ten posts), for the before stills.
func _build_legacy_deck() -> void:
	var deck := Node3D.new()
	deck.name = "LegacyPondDeck"
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("#8f5c3e")
	wood.roughness = 0.9
	for i in 13:
		var plank := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.58, 0.14, 4.6)
		plank.mesh = box
		plank.material_override = wood
		plank.position = Vector3(-3.8 + i * 0.62, -1.34, 0.0)
		deck.add_child(plank)
	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var rail_box := BoxMesh.new()
		rail_box.size = Vector3(8.0, 0.16, 0.16)
		rail.mesh = rail_box
		rail.material_override = wood
		rail.position = Vector3(0.0, -0.62, side * 1.85)
		deck.add_child(rail)
		for i in 5:
			var post := MeshInstance3D.new()
			var post_box := BoxMesh.new()
			post_box.size = Vector3(0.18, 1.25, 0.18)
			post.mesh = post_box
			post.material_override = wood
			post.position = Vector3(-3.8 + i * 1.9, -1.10, side * 1.85)
			deck.add_child(post)
	deck.position = BRIDGE
	deck.rotation.y = atan2(5.0, -4.0)
	var bridge := _find_named(root, "PondBridge")
	if bridge:
		bridge.visible = false
	game.add_child(deck)
