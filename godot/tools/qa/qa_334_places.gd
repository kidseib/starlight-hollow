extends "res://tools/qa/qa_base.gd"

## Piece 334: the market and the bridge from the approach, before and after.
## Four fixed free cameras at a child's eye height, the same positions for the
## baseline and the changed world, plus the sightline from the bridge approach
## to the far gate and the draw call / primitive count in each frame.
##
##   qa.ps1 -Out build/qa/334/before-stills -Scenario tools/qa/qa_334_places.gd
##   qa.ps1 -Out build/qa/334/after-stills  -Scenario tools/qa/qa_334_places.gd

const EYE := 1.45
const BRIDGE := PondBridgeFrame.CENTRE
const ALONG := PondBridgeFrame.ALONG
const MARKET_APPROACH_X := 1.15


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

	var stalls := game.get_tree().get_nodes_in_group("village_stall")
	var centre := Vector2.ZERO
	var n := mini(3, stalls.size())
	for i in n:
		var p: Vector3 = (stalls[i] as Node3D).global_position
		centre += Vector2(p.x, p.z)
	centre /= float(maxi(n, 1))
	_check(n == 3, "Three square stalls form the market centre (%d)" % n)

	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)

	# The two market approach stands on the walked path from the north.
	for spec in [["334-market-16m", 20.6], ["334-market-10m", 14.0]]:
		var tag: String = spec[0]
		var z: float = spec[1]
		var eye := Vector3(MARKET_APPROACH_X, world.height_at(MARKET_APPROACH_X, z) + EYE, z)
		var look := Vector3(centre.x, world.height_at(centre.x, centre.y) + 1.35, centre.y)
		await _shoot(cam, eye, look, tag)
		print("AFF334 market_stand=%s eye=%s look=%s distance=%.2f" % [
			tag, str(eye.round()), str(look.round()),
			Vector2(MARKET_APPROACH_X - centre.x, z - centre.y).length()])

	# The two bridge approach stands on path 4, looking across the deck to the
	# far gate. d is metres from the near deck end (deck half span 4.1 m).
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = world.height_at(arch.x, arch.z)
	var lantern := world.find_child("BridgeArchLantern", true, false) as Node3D
	var look_gate := Vector3(arch.x, gate_ground + 1.95, arch.z)
	for d in [12.0, 8.0]:
		var tag := "334-bridge-%dm" % int(d)
		var step: float = PondBridgeFrame.DECK_HALF + 0.1 + float(d)
		var at := Vector3(BRIDGE.x + ALONG.x * step, 0.0, BRIDGE.z + ALONG.y * step)
		var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
		await _shoot(cam, eye, look_gate, tag)
		print("AFF334 bridge_stand=%s eye=%s look=%s deck_distance=%.2f" % [
			tag, str(eye.round()), str(look_gate.round()),
			Vector2(at.x - BRIDGE.x, at.z - BRIDGE.z).length()])

	# Where the far gate, its lantern, and the bridge crown are seen from the
	# three approach stands on path 4: the first solid hit on each ray.
	var space := (game.get_world_3d() as World3D).direct_space_state
	var targets := {
		"banner": Vector3(arch.x, gate_ground + 3.05, arch.z),
		"lantern": (lantern as Node3D).global_position if is_instance_valid(lantern) else Vector3(arch.x, gate_ground + 2.6, arch.z),
		"crown": BRIDGE + Vector3(0.0, 0.35, 0.0),
	}
	for d: float in [12.0, 8.0, 4.0]:
		var step: float = PondBridgeFrame.DECK_HALF + 0.1 + float(d)
		var at := Vector3(BRIDGE.x + ALONG.x * step, 0.0, BRIDGE.z + ALONG.y * step)
		var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
		for key in targets:
			var query := PhysicsRayQueryParameters3D.create(eye, targets[key])
			query.collide_with_areas = false
			var hit := space.intersect_ray(query)
			if hit.is_empty():
				print("AFF334_SIGHT %.0fm %s -> nothing" % [d, key])
			else:
				var node: Node = hit.collider as Node
				print("AFF334_SIGHT %.0fm %s -> %s parent=%s at=%s" % [
					d, key, str(node.name), str(node.get_parent().name), str(hit.position.round())])

	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(2)
	var focal := game.get_tree().get_nodes_in_group("market_focal")
	_check(focal.size() >= 20, "The taller striped canopy stands as the market centre (%d pieces)" % focal.size())
	var chevrons := game.get_tree().get_nodes_in_group("deck_chevron")
	_check(chevrons.size() == 10, "The deck carries five direction chevrons (10 arms)")
	_check(world.get_node_or_null("PondBridgeRead") != null, "The repaired bridge body is in the world")
	var hang := world.get_node_or_null("MarketHangingLanterns") as MultiMeshInstance3D
	var swayed := false
	if hang != null and hang.multimesh != null and hang.multimesh.instance_count > 0:
		var before := hang.multimesh.get_instance_transform(0)
		await _frames(14)
		var after := hang.multimesh.get_instance_transform(0)
		swayed = not before.is_equal_approx(after)
	_check(swayed, "Hanging goods sway between frames")
	print("AFF334_DONE thu_stalls=%d bridge_arch=%d market_read=%d market_focal=%d deck_chevron=%d" % [
		VillageStalls.count(),
		game.get_tree().get_nodes_in_group("bridge_arch").size(),
		game.get_tree().get_nodes_in_group("market_read").size(),
		focal.size(),
		chevrons.size(),
	])


func _shoot(cam: Camera3D, eye: Vector3, look: Vector3, tag: String) -> void:
	cam.global_position = eye
	cam.look_at(look, Vector3.UP)
	cam.make_current()
	await _frames(10)
	await _capture(tag)
	var info := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("AFF334_STILL %s draws=%d prims=%d" % [tag, info, prims])
	var png := out_dir.path_join(tag + ".png")
	_check(FileAccess.file_exists(png), "%s still was written" % tag)
