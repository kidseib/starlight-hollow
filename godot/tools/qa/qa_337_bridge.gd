extends "res://tools/qa/qa_base.gd"

## Piece 337: the rebuilt authored pond bridge is the visible body.
## Four child-eye stills at 1280x720, HUD hidden:
##   337-bridge-12m       334's bridge approach camera on path 4 at 12 m
##   337-bridge-8m        the same camera at 8 m
##   337-bridge-on-deck   standing on the deck looking across to the far gate
##   337-bridge-far-bank  standing at the far ramp foot on the far bank, looking back
## Checks the visible authored mesh (not a hidden mesh), its seven surfaces and
## its length along the walking route, and that the 334 code-built body and its
## hidden-GLB workaround are gone. The deck collider is checked unchanged.
##
##   qa.ps1 -Out build/qa/337/stills -Scenario tools/qa/qa_337_bridge.gd

const EYE := 1.45
const BRIDGE := PondBridgeFrame.CENTRE
const ALONG := PondBridgeFrame.ALONG


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var found := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		_check(false, "The Meadow world exists")
		return

	var bridge := world.get_node_or_null("PondBridge") as Node3D
	_check(bridge != null, "The Meadow scene carries PondBridge")
	if bridge == null:
		return
	var visible_meshes: Array[MeshInstance3D] = []
	var hidden_meshes: Array[MeshInstance3D] = []
	for node in bridge.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null:
			continue
		if item.is_visible_in_tree():
			visible_meshes.append(item)
		else:
			hidden_meshes.append(item)
	var surfaces := 0
	for item in visible_meshes:
		surfaces = maxi(surfaces, item.mesh.get_surface_count())
	var ext := _axis_extents(visible_meshes)
	print("BRIDGE337 visible=%d hidden=%d surfaces=%d meshes=%s" % [
		visible_meshes.size(), hidden_meshes.size(), surfaces,
		", ".join(visible_meshes.map(func(m: MeshInstance3D) -> String: return String(m.name)))])
	print("BRIDGE337 extents along=%.2f across=%.2f height=%.2f root_pos=%s root_yaw=%.4f" % [
		float(ext["along"]), float(ext["across"]), float(ext["height"]),
		str(bridge.global_position.round()), bridge.global_rotation.y])
	_check(visible_meshes.size() >= 1, "The authored bridge mesh is visible under PondBridge (%d visible, %d hidden)" % [visible_meshes.size(), hidden_meshes.size()])
	_check(hidden_meshes.is_empty(), "No hidden bridge mesh remains under PondBridge (%d hidden)" % hidden_meshes.size())
	_check(surfaces >= 7, "The visible authored mesh keeps its seven material surfaces (%d)" % surfaces)
	_check(float(ext["along"]) > 11.0, "The visible authored bridge spans deck and both ramps along the path (%.2f m)" % float(ext["along"]))
	_check(float(ext["across"]) > 3.0, "The visible authored bridge has its deck and parapet width across the path (%.2f m)" % float(ext["across"]))
	_check(not world.has_method("_bridge_body_read"), "The 334 code-built bridge body builder is removed")
	# The deck collider stays exactly as 334/earlier left it.
	var deck := world.get_node_or_null("PondBridgeDeck") as StaticBody3D
	var deck_shape := deck.get_child(0) as CollisionShape3D if deck != null and deck.get_child_count() > 0 else null
	var deck_box := deck_shape.shape as BoxShape3D if deck_shape != null else null
	_check(deck_box != null and deck_box.size.is_equal_approx(Vector3(8.2, 0.18, 3.36)),
		"The deck collider footprint is unchanged (8.2 x 0.18 x 3.36)")
	_check(deck != null and deck.position.is_equal_approx(PondBridgeFrame.CENTRE + Vector3(0.0, -0.08, 0.0)),
		"The deck collider position is unchanged")

	var arch: Vector3 = world.arch_point()
	var gate_ground: float = world.height_at(arch.x, arch.z)
	var look_gate := Vector3(arch.x, gate_ground + 1.95, arch.z)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)

	# 1-2: the two 334 bridge approach cameras, on path 4 looking to the far gate.
	for d in [12.0, 8.0]:
		var tag := "337-bridge-%dm" % int(d)
		var step: float = PondBridgeFrame.DECK_HALF + 0.1 + float(d)
		var at := Vector3(BRIDGE.x + ALONG.x * step, 0.0, BRIDGE.z + ALONG.y * step)
		var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
		await _shoot(cam, eye, look_gate, tag)
		print("BRIDGE337_VIEW %s eye=%s look=%s deck_distance=%.2f" % [
			tag, str(eye.round()), str(look_gate.round()),
			Vector2(at.x - BRIDGE.x, at.z - BRIDGE.z).length()])

	# 3: standing on the deck near the crown, looking across to the far gate.
	var reach := 2.4
	var deck_at := Vector3(BRIDGE.x + ALONG.x * reach, 0.0, BRIDGE.z + ALONG.y * reach)
	var hump: float = 0.16 * cos(clampf(reach / 4.2, -1.0, 1.0) * PI * 0.5)
	var deck_eye := Vector3(deck_at.x, PondBridgeFrame.DECK_TOP + hump + EYE, deck_at.z)
	await _shoot(cam, deck_eye, look_gate, "337-bridge-on-deck")
	print("BRIDGE337_VIEW 337-bridge-on-deck eye=%s look=%s reach=%.2f" % [
		str(deck_eye.round()), str(look_gate.round()), reach])

	# 4: at the far ramp foot on the far bank, looking back across the deck.
	var along3 := Vector3(ALONG.x, 0.0, ALONG.y)
	var far_at: Vector3 = BRIDGE - along3 * (PondBridgeFrame.RAMP_OUT + 0.05)
	var far_ground := maxf(world.height_at(far_at.x, far_at.z), PondBridgeFrame.DECK_TOP - PondBridgeFrame.RAMP_RISE)
	var far_eye := Vector3(far_at.x, far_ground + EYE, far_at.z)
	var look_back := BRIDGE + Vector3(0.0, 0.55, 0.0)
	await _shoot(cam, far_eye, look_back, "337-bridge-far-bank")
	print("BRIDGE337_VIEW 337-bridge-far-bank eye=%s look=%s foot=%s" % [
		str(far_eye.round()), str(look_back.round()), str(far_at.round())])

	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(2)
	print("BRIDGE337_DONE stills=4 bridge_arch=%d chevrons=%d" % [
		game.get_tree().get_nodes_in_group("bridge_arch").size(),
		game.get_tree().get_nodes_in_group("deck_chevron").size()])


func _axis_extents(meshes: Array[MeshInstance3D]) -> Dictionary:
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var a_min := INF
	var a_max := -INF
	var c_min := INF
	var c_max := -INF
	var y_min := INF
	var y_max := -INF
	for item in meshes:
		var box := item.mesh.get_aabb()
		for i in 8:
			var p: Vector3 = item.global_transform * box.get_endpoint(i)
			var da := p.x * along.x + p.z * along.z
			var dc := p.x * across.x + p.z * across.z
			a_min = minf(a_min, da)
			a_max = maxf(a_max, da)
			c_min = minf(c_min, dc)
			c_max = maxf(c_max, dc)
			y_min = minf(y_min, p.y)
			y_max = maxf(y_max, p.y)
	return {"along": a_max - a_min, "across": c_max - c_min, "height": y_max - y_min}


func _shoot(cam: Camera3D, eye: Vector3, look: Vector3, tag: String) -> void:
	cam.global_position = eye
	cam.look_at(look, Vector3.UP)
	cam.make_current()
	await _frames(10)
	await _capture(tag)
	var info := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("BRIDGE337_STILL %s draws=%d prims=%d" % [tag, info, prims])
	var png := out_dir.path_join(tag + ".png")
	_check(FileAccess.file_exists(png), "%s still was written" % tag)
